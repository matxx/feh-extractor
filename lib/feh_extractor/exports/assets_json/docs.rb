# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Generates one Markdown page per format (for the repository wiki) from the code: the class comment (the
      # reverse-engineering notes of the format) and a table per field list (constants named `*FIELDS*`). A format can
      # declare the size in the struct of the fields read by its own methods in `FIELD_SIZES` (e.g. 8 for a pointer),
      # so the offsets of the next fields can be given.
      class Docs
        SIZES = { u8: 1, i8: 1, bool: 1, u16: 2, i16: 2, u32: 4, i32: 4, u64: 8, i64: 8, string: 8, time: 8,
                  stats: 0x10, }.freeze
        TYPES = {
          string: 'ID string pointer', time: 'timestamp (int64)', stats: '`stats_tuple`', skip: 'padding / unknown',
        }.freeze

        # Wiki page name of a format, from its asset path (e.g. `Common-SRPG-Person`).
        def self.page_name(format)
          path = format.base_path.chomp('/')
          path += "/#{format.file_pattern}" unless format.file_pattern == '*'
          path.tr('/', '-')
        end

        def self.formats = Base.descendants.sort_by { |format| page_name(format) }

        def initialize(format)
          @format = format
        end

        def page
          tables = field_lists.map { |name, fields| table(name, fields) }
          [header, notes, *tables, hertzdevil_names].compact.join("\n\n") << "\n"
        end

        private

        def header
          files = @format.file_pattern == '*' ? '*' : @format.file_pattern
          <<~MD.chomp
            # #{self.class.page_name(@format)}

            Files: `files/assets/#{@format.base_path}#{files}.bin.lz`, dumped by `#{@format.name.demodulize}`.
          MD
        end

        # The comment right above the class definition, without the `#` markers.
        def notes
          text = class_comment.map { |line| line.strip.delete_prefix('#').delete_prefix(' ') }.join("\n").strip
          text.empty? ? nil : text
        end

        def class_comment
          lines = File.readlines(source_file)
          index = lines.index { |line| line.match?(/^\s*class #{@format.name.demodulize}\b/) }
          lines[0...index].reverse.take_while { |line| line.strip.start_with?('#') }.reverse
        end

        def source_file = Object.const_source_location(@format.name).first

        def field_lists
          lists = @format.constants(false).grep(/FIELDS/).sort.map { |name| [name, @format.const_get(name)] }
          lists.select { |_, value| value.is_a?(Array) && value.all?(Array) }
        end

        # The fields named as in HertzDevil's dumps for the versions of book 7 (`Base::HERTZDEVIL_FIELDS`).
        def hertzdevil_names
          fields = @format::HERTZDEVIL_FIELDS
          return if fields.empty?

          rows = fields.map do |ours, (type, key, xor)|
            "| `#{ours}` | `#{key}` | `#{type}` | #{xor_text(type, xor)} |"
          end
          ["## Names before v#{AssetsJson::OUR_NAMES_SINCE}", '',
           "Book 7 is dumped with the names of HertzDevil's dumps for these fields:", '',
           '| Field | HertzDevil field | Type | XOR key |', '| --- | --- | --- | --- |', *rows,].join("\n")
        end

        def table(name, fields)
          offset = 0
          rows = fields.map do |type, key, xor|
            row = row(offset, type, key, xor_text(type, xor))
            offset = next_offset(offset, type, key)
            row
          end
          ["## `#{name}`", '', '| Offset | Type | JSON field | XOR key |', '| --- | --- | --- | --- |',
           *rows,].join("\n")
        end

        def row(offset, type, key, xor)
          at = offset ? format('0x%02X', offset) : '?'
          field = type == :skip ? '' : "`#{key}`"
          type_name = TYPES[type] || (SIZES.key?(type) ? "`#{type}`" : "see `#{type}`")
          type_name = "#{type_name} (#{key} bytes)" if type == :skip
          "| #{at} | #{type_name} | #{field} | #{xor} |"
        end

        def xor_text(type, xor)
          case xor
          when Integer then "0x#{xor.to_s(16).upcase.rjust((SIZES[type] || 1) * 2, '0')}"
          when Array then "#{xor.size}-byte cipher"
          else ''
          end
        end

        def field_sizes = @format.const_defined?(:FIELD_SIZES, false) ? @format::FIELD_SIZES : {}

        def next_offset(offset, type, key)
          return nil if offset.nil?
          return offset + key if type == :skip

          size = SIZES[type] || field_sizes[type]
          size ? offset + size : nil
        end
      end
    end
  end
end
