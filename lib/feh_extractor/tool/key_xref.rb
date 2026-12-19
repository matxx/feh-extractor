# frozen_string_literal: true

module FehExtractor
  module Tool
    # Cross-references the XOR keys of the fields read by this repo with those of another extractor, to find names
    # for the fields still called `unknown*` here. A field is identified by its XOR key, which is the same in every
    # extractor: a key of 2 bytes or more is matched in every file of the other extractor, a 1-byte key (too common)
    # only in the classes sharing at least 2 multi-byte keys with the class of the unknown field (not counting the keys
    # of the shared structs, such as stats or availabilities, found in several classes here). The matches are hints:
    # the other extractor may have misread a field, or named it after a guess.
    #
    # Reads the field definitions of:
    # - Ruby and Python readers: `read_int('name', 0x0EBDB832)`, `[:u32, 'name', 0x0EBDB832]`;
    # - C# readers: `Name = new UInt32Xor(0x32, 0xB8, 0xBD, 0x0E);` (little-endian key bytes).
    class KeyXref
      Field = Data.define(:file, :line, :scope, :name, :key, :size) do
        def multi_byte? = size > 1
        def unknown? = KeyXref.unknown_name?(name)
        def to_s = "#{file}:#{line} #{name}"
      end

      Match = Data.define(:field, :names)

      QUOTED_FIELD = /\(\s*['"](?<name>\w+)['"],\s*(?<key>0x\h+)\b|\[:\w+,\s*['"](?<name>\w+)['"],\s*(?<key>0x\h+)\]/
      CS_FIELD = /\b(?<name>\w+)\s*=\s*new\s+\w*Xor\((?<bytes>\s*0x\h+(?:\s*,\s*0x\h+)*\s*)\)/
      CLASS_LINE = /^\s*(?:public\s+|abstract\s+)*class\s+(\w+)/
      SOURCE_GLOB = '**/*.{rb,py,cs}'

      # Placeholder names: `unknown1`, `_unknow1`, `_int2`, `byte_29`...
      def self.unknown_name?(name) = name.match?(/unknow|\A_|\Abyte_\d+\z/i)

      # Every field definition found in the source files under `dir`.
      def self.scan(dir)
        Dir.glob(File.join(dir, SOURCE_GLOB)).flat_map { |path| scan_file(path, path.delete_prefix("#{dir}/")) }
      end

      def self.scan_file(path, file)
        scope = file
        File.foreach(path, encoding: 'BINARY').with_index(1).flat_map do |text, line|
          text = text.dup.force_encoding(Encoding::UTF_8).scrub
          scope = "#{file}:#{Regexp.last_match(1)}" if text =~ CLASS_LINE
          parse_line(text).map { |name, key, size| Field.new(file:, line:, scope:, name:, key:, size:) }
        end
      end

      # `[name, key, size in bytes]` of each field defined on a line of source.
      def self.parse_line(text)
        text.to_enum(:scan, QUOTED_FIELD).map { quoted_field(Regexp.last_match) } +
          text.to_enum(:scan, CS_FIELD).map { cs_field(Regexp.last_match) }
      end

      def self.quoted_field(match)
        [match[:name], Integer(match[:key]), [(match[:key].size - 1) / 2, 1].max]
      end

      def self.cs_field(match)
        bytes = match[:bytes].split(',').map { |b| Integer(b.strip) }
        [match[:name], bytes.each_with_index.sum { |b, i| b << (8 * i) }, bytes.size]
      end

      def initialize(own, other)
        @own = own
        @other_by_key = other.group_by(&:key)
        @other_keys_by_scope = keys_by_scope(other)
      end

      # The unknown fields of `own` with a name in `other` (ignoring the names that are unknown there too).
      def matches
        own_keys_by_scope = anchor_keys_by_scope
        @own.select(&:unknown?).filter_map do |field|
          names = candidates(field, own_keys_by_scope.fetch(field.scope, Set.new)).reject(&:unknown?)
          Match.new(field:, names: names.uniq { |f| [f.file, f.name] }) unless names.empty?
        end
      end

      private

      def candidates(field, own_keys)
        found = @other_by_key.fetch(field.key, []).select { |f| f.multi_byte? == field.multi_byte? }
        return found if field.multi_byte?

        found.select { |f| (@other_keys_by_scope.fetch(f.scope, Set.new) & own_keys).size >= 2 }
      end

      # The multi-byte keys of each class of `own`, without the keys found in more than 2 classes.
      def anchor_keys_by_scope
        keys = keys_by_scope(@own)
        shared = keys.values.flat_map(&:to_a).tally.select { |_, count| count > 2 }.keys
        keys.transform_values { |set| set - shared }
      end

      def keys_by_scope(fields)
        fields.select(&:multi_byte?).group_by(&:scope).transform_values { |f| f.to_set(&:key) }
      end
    end
  end
end
