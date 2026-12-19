# frozen_string_literal: true

require 'openssl'

module FehExtractor
  module Readers
    # Base class for all Reader.
    #
    # Can either be created using the content of a `.bin.lz` file, or by calling
    # the class method `from_assets` with the path of the file, relative to the `/assets/` folder.
    #
    # Holds an `object` property which holds the parsed content when the Reader is valid.
    #
    # Implements several utility methods for parsing, which should *only* be used by the
    # class for parsing the internal binary data:
    # - `skip`: Move the head of the reader forward by n bytes
    # - `insert`: Insert a new element into the list/object
    # - `prepare_(array|object)`: Insert a new array/object into the object and set it as current
    # - `read_(array|object)`: Same as `prepare_*`, but move the head to the position it points
    # - `read_list`: Same as `read_array`. Used for object holding only an array and its size
    # - `finish`: End the current array/object and reset the head to its position before the jump
    # - `overview_*`: Return the element at the given relative position
    # - `get_*`: Return the element at the head, and move the head forward
    # - `read_*`: Insert the element at the head, and move the head forward
    class Reader
      # An error occured on the reader
      class ReaderError < IOError; end
      # An invalid reader was chose for the data
      class InvalidReaderError < ReaderError; end
      # The reader was not completed
      class IncompleteReaderError < ReaderError; end
      # Trying to add a new object on an incompatible reader. Be mindful of the key.
      class InvalidTypeReaderError < InvalidReaderError; end

      DEFAULT_XOR = [
        0x81, 0x00, 0x80, 0xA4, 0x5A, 0x16, 0x6F, 0x78,
        0x57, 0x81, 0x2D, 0xF7, 0xFC, 0x66, 0x0F, 0x27,
        0x75, 0x35, 0xB4, 0x34, 0x10, 0xEE, 0xA2, 0xDB,
        0xCC, 0xE3, 0x35, 0x99, 0x43, 0x48, 0xD2, 0xBB,
        0x93, 0xC1,
      ].freeze

      attr_accessor :buff, :header, :i, :stack

      def initialize(buff)
        buff = Tool::Decompresser.decompress(buff)
        @header = buff.byteslice(0x00, 0x20) || ''.b

        body_size = self.class.uint(@header, 0x04, 4)
        ptr_tbl_count = self.class.uint(@header, 0x08, 4)
        str_tbl_count = self.class.uint(@header, 0x0C, 4)

        @buff = buff.byteslice(0x20..) || ''.b
        @ptr_tbl = []
        @str_tbl = {}

        off_str_tbl = 0x20 + body_size + (ptr_tbl_count * 0x08) + (str_tbl_count * 0x08)
        str_tbl_count.times do |i|
          off = 0x20 + body_size + (ptr_tbl_count * 0x08) + (i * 0x08)
          body_off = self.class.uint(buff, off, 4)
          str_tbl_off = self.class.uint(buff, off + 0x04, 4)
          @str_tbl[body_off] = self.class.decode_string(buff.byteslice(off_str_tbl + str_tbl_off, 0x30) || '')
        end

        @i = 0
        @obj = nil
        @stack = []
      end

      def self.from_assets(path)
        base_path = Config.assets_dir
        if File.file?(path)
          new(File.binread(path))
        elsif File.file?(base_path + path)
          new(File.binread(base_path + path))
        else
          new([])
        end
      end

      # Read an unsigned little-endian integer of `size` bytes at `off` in `str`.
      def self.uint(str, off, size)
        bytes = (str.byteslice(off, size) || '').b
        bytes += "\0".b * (size - bytes.bytesize) if bytes.bytesize < size
        bytes.unpack1({ 1 => 'C', 2 => 'S<', 4 => 'L<', 8 => 'Q<' }.fetch(size) { raise ArgumentError })
      end

      def self.decode_string(str, xor = [0])
        size_xor = xor.size
        s = []
        str.each_byte.with_index do |c, i|
          break if c.zero?

          char = c ^ xor[i % size_xor]
          s << (char.zero? ? c : char)
        end
        s.pack('C*').force_encoding(Encoding::UTF_8).scrub('�')
      end

      def self.hex(value)
        value.negative? ? "-0x#{(-value).to_s(16)}" : "0x#{value.to_s(16)}"
      end

      def valid?
        !@buff.empty?
      end

      def object
        return nil unless valid?
        raise IncompleteReaderError if @obj.nil? || !@stack.empty?

        @obj
      end

      def skip(count)
        @i += count
      end

      # The object currently being filled.
      def current
        @stack.last[0]
      end

      def insert(key, obj)
        if @stack.empty?
          raise InvalidTypeReaderError unless @obj.nil? && (obj.is_a?(Hash) || obj.is_a?(Array))

          @obj = obj
        elsif key.nil? && current.is_a?(Array)
          current << obj
        elsif !key.nil? && current.is_a?(Hash)
          current[key] = obj
        else
          raise InvalidTypeReaderError
        end
      end

      def finish
        raise ReaderError if @stack.empty?

        @i = @stack.last[1] if @stack.last[1] != 0
        @stack.pop
      end

      def read_pointer
        idx = get_long
        @stack << [current, @i]
        @i = idx
        idx != 0x00
      end

      def read_object(key = nil)
        obj = {}
        idx = get_long
        if idx.zero?
          insert(key, nil)
          return false
        end
        insert(key, obj)
        @stack << [obj, @i]
        @i = idx
        true
      end

      def prepare_object(key = nil)
        obj = {}
        insert(key, obj)
        @stack << [obj, 0]
      end

      def read_array(key = nil)
        obj = []
        idx = get_long
        insert(key, obj)
        @stack << [obj, @i]
        @i = idx
      end

      def read_list(key = nil, xor_size = 0, inverse: false)
        read_array(key)
        return 0 if @i.zero?

        idx = overview_long(inverse ? 0x08 : 0x00)
        size = overview_long(inverse ? 0x00 : 0x08, xor_size)
        @i = idx
        size
      end

      def prepare_array(key = nil)
        obj = []
        insert(key, obj)
        @stack << [obj, 0]
      end

      def read_string(key = nil, xor = DEFAULT_XOR) = insert(key, get_string(xor))

      def get_string(xor = DEFAULT_XOR)
        skip(8)
        overview_string(-8, xor)
      end

      def overview_string(off = 0, xor = DEFAULT_XOR)
        idx = overview_long(off)
        return nil if idx.zero?

        self.class.decode_string(@buff.byteslice(idx, 0x100) || '', xor)
      end

      def read_string_header(key = nil) = insert(key, get_string_header)
      def get_string_header = @str_tbl[@i]

      def read_long(key = nil, xor = 0, signed: false,
                    hexa: false)
        insert(key, format_int(get_long(xor, signed:), hexa))
      end

      def get_long(xor = 0, signed: false)
        skip(8)
        overview_long(-8, xor, signed:)
      end

      def overview_long(off = 0, xor = 0, signed: false) = overview(off, 8, xor, signed)

      def read_int(key = nil, xor = 0, signed: false,
                   hexa: false)
        insert(key, format_int(get_int(xor, signed:), hexa))
      end

      def get_int(xor = 0, signed: false)
        skip(4)
        overview_int(-4, xor, signed:)
      end

      def overview_int(off = 0, xor = 0, signed: false) = overview(off, 4, xor, signed)

      def read_short(key = nil, xor = 0, signed: false,
                     hexa: false)
        insert(key, format_int(get_short(xor, signed:), hexa))
      end

      def get_short(xor = 0, signed: false)
        skip(2)
        overview_short(-2, xor, signed:)
      end

      def overview_short(off = 0, xor = 0, signed: false) = overview(off, 2, xor, signed)

      def read_byte(key = nil, xor = 0, signed: false,
                    hexa: false)
        insert(key, format_int(get_byte(xor, signed:), hexa))
      end

      def get_byte(xor = 0, signed: false)
        skip(1)
        overview_byte(-1, xor, signed:)
      end

      def overview_byte(off = 0, xor = 0, signed: false) = overview(off, 1, xor, signed)

      def read_bool(key = nil, xor = 0)
        v = get_byte(xor)
        puts "#{Tool::Globals::WARNING}#{self.class.name.demodulize}: Expected boolean, got 0x#{v.to_s(16)} (#{key})" unless [
          0, 1,
        ].include?(v)
        insert(key, v != 0)
      end

      def get_bool(xor = 0) = get_byte(xor) != 0
      def overview_bool(off = 0, xor = 0) = overview_byte(off, xor) != 0

      def read_mask(key = nil, nb_bytes = 1, xor = 0) = insert(key, get_mask(nb_bytes, xor))

      def get_mask(nb_bytes = 4, xor = 0)
        mask = le_bytes(@i, nb_bytes) ^ xor
        l = (0...(8 * nb_bytes)).select { |i| mask.anybits?(1 << i) }
        skip(nb_bytes)
        l
      end

      def assert_bytes(nb_bytes, xor, key = '_')
        mask = le_bytes(@i, nb_bytes)
        if (mask ^ xor) != 0
          puts "#{Tool::Globals::WARNING}#{self.class.name.demodulize}: Expected 0x#{xor.to_s(16)}, got 0x#{mask.to_s(16)} " \
               "(XOR 0x#{(xor ^ mask).to_s(16)}) (#{key})"
        end
        skip(nb_bytes)
      end

      def assert_padding(nb_bytes)
        unless le_bytes(@i, nb_bytes).zero?
          positions = @stack.reject { |_, i| i.zero? }.map { |_, i| self.class.hex(i - 8) } + [self.class.hex(@i)]
          puts "#{Tool::Globals::WARNING}#{self.class.name.demodulize}: Expected #{nb_bytes} padding not found (#{positions.join(',')})"
        end
        skip(nb_bytes)
      end

      ##################################################################
      # Common structures
      ##################################################################

      def read_stat(key = nil)
        prepare_object(key)
        read_short('hp', 0xD632, signed: true)
        read_short('atk', 0x14A0, signed: true)
        read_short('spd', 0xA55E, signed: true)
        read_short('def', 0x8566, signed: true)
        read_short('res', 0xAEE5, signed: true)
        assert_bytes(0x06, 0x0559291A6457, "#{self.class.name.demodulize}[#{key}+0x0A]")
        finish
      end

      def read_time(key = nil, xor = 0)
        timestamp = get_long(xor)
        time = [0xFFFFFFFFFFFFFFFF, xor].include?(timestamp) ? nil : Tool::Misc.timestamp_to_s(timestamp)
        insert(key, time)
      end

      def read_avail(key = nil)
        if overview_long.zero?
          skip(8)
          insert(key, nil)
        else
          prepare_object(key)
          read_time('start', 0xDC0DA236C537F660)
          read_time('end', 0xC8AD692AFABD56E9)
          current['end'] = Tool::Misc.time_diff(current['end'], 1) if current['end']
          read_long('avail_sec', 0x7311F0404108A6E0, signed: true)
          read_long('cycle_sec', 0x6B227EC9D51B5721, signed: true)
          puts 'Unexpected number on `read_avail`' unless [0xB5, 0xB7].include?(get_long)
          finish
        end
      end

      def read_reward(key = nil, xor_size = 0, off_size = 8)
        size = overview_int(off_size, xor_size) # 0x48 == 72, + 0x10 x K
        skip(4) if off_size.zero?
        off = get_long
        skip(4) if off_size == 8
        puts "Reward size: #{size}" if size != 0 && ((size - 72) % 16) != 0
        obj = nil
        if off != 0
          reward_reader = Utility::RewardReader.new(@buff.byteslice(off, size) || '')
          obj = reward_reader.object if reward_reader.valid?
        end
        insert(key, obj)
      end

      ##################################################################
      # Debug helpers
      ##################################################################

      def all_strings(key = DEFAULT_XOR)
        (0...(@buff.bytesize / 0x08)).to_h do |i|
          [self.class.hex(i * 0x08), self.class.decode_string(@buff.byteslice(i * 0x08, 0x40) || '', key)]
        end
      end

      def all_avails
        get_time = lambda do |xor|
          timestamp = get_long(xor)
          [0xFFFFFFFFFFFFFFFF, xor].include?(timestamp) ? nil : Tool::Misc.timestamp_to_s(timestamp)
        end

        t = {}
        while @i < @buff.bytesize
          start = get_time.call(0xDC0DA236C537F660)
          next unless start

          stop = get_time.call(0xC8AD692AFABD56E9)
          if stop
            t[self.class.hex(@i - 0x10)] = { 'start' => start, 'end' => stop }
          else
            @i -= 0x08
            t[self.class.hex(@i - 0x08)] = { 'start' => start }
          end
        end
        t
      end

      def all_rewards(payload = 0x48)
        i = 0
        t = {}
        while i < @buff.bytesize
          off = self.class.uint(@buff, i, 8)
          i += 8
          next if off.zero?

          reward_reader = Utility::RewardReader.new(@buff.byteslice(off, payload) || '')
          next unless reward_reader.valid?

          t[self.class.hex(i - 0x08)] = reward_reader.object
        end
        t
      end

      private

      def le_bytes(pos, size)
        bytes = (@buff.byteslice(pos, size) || '').b
        bytes.bytes.each_with_index.sum { |b, i| b << (8 * i) }
      end

      def overview(off, size, xor, signed)
        v = self.class.uint(@buff, @i + off, size) ^ xor
        bits = size * 8
        max = (1 << (bits - 1)) - 1
        v -= (1 << bits) if signed && v > max
        v
      end

      def format_int(value, hexa)
        hexa ? self.class.hex(value) : value
      end
    end
  end
end
