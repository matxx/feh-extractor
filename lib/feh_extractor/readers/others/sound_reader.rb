# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      class SoundReader < IReader
        XOR = [
          0x5A, 0x60, 0x70, 0x80, 0xA1, 0x92, 0x0C, 0xF5,
          0x27, 0x82, 0x92, 0x58, 0x1A, 0x8A, 0x56, 0x7A,
          0x46, 0xC7, 0xF7, 0xCD, 0xDD, 0x2D, 0x0C, 0x3F,
          0xA1, 0x58, 0x8A, 0x2F, 0x3F, 0xF5, 0xB7, 0x27,
          0xFB, 0xD7, 0xEB, 0x6A,
        ].freeze

        TYPE = { 0x00 => 'Simple', 0x02 => 'Compound', 0x04 => 'Random', 0x10 => 'Alias', 0x18 => 'Alias',
                 92 => '', }.freeze
        KIND = %w[BGM Sound Voice].freeze

        def self.base_path = 'Common/Sound/arc/'

        def parse
          nb = overview_long(0x08, 0x00)
          read_array
          nb.times do
            read_object
            read_string_header('id_tag')
            read_string('name', XOR)
            count = get_byte
            type = TYPE[get_byte(0x08)]
            insert('type', type)
            skip(0x02)
            insert('kind', KIND[get_int])
            prepare_array('list')
            count.times do
              read_object
              if type == 'Alias'
                @i = get_long
                read_string('original', XOR)
              else
                read_string('file', XOR)
                read_string('archive', XOR)
              end
              finish
            end
            finish
            finish
          end
          finish
        end
      end
    end
  end
end
