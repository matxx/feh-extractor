# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      # Also known as SummonReader.
      class FocusReader < IReader
        XOR = [
          0x24, 0x38, 0xF8, 0x00, 0x4C, 0xE0, 0x2E, 0x23,
          0x73, 0x83, 0xEF, 0xC4, 0x84, 0x8F, 0xF4, 0xE9,
          0xD2, 0xA5, 0x22, 0x3E, 0xFE, 0x06, 0x4A, 0xE6,
          0x28, 0x25, 0x75, 0x85, 0xE9, 0xC2, 0x82, 0x89,
          0xF2, 0xEF, 0xD4, 0xA3,
        ].freeze

        def self.base_path = 'Common/Summon/'

        def parse
          prepare_object

          nb = overview_long(0x08)
          read_array('summons')
          @i = @stack.last[1] + 0x38
          nb.times do
            read_object
            insert('id_tag', @str_tbl[@i])
            read_string('banner_path', XOR)
            skip(0x08) # units_path: Unreachable path
            read_string('ticket_path', XOR)
            skip(0x08) # ticketL_path
            skip(0x20) # red/blue/green/colorless classes
            skip(0x50)
            skip(0x08) # tips
            skip(0x08) # units
            skip(0x10)
            read_short('sort_id', 0x5F1A)
            skip(0x01) # is_top (0xA5, signed)
            skip(0x01) # category (0x4D^0x64^2)
            skip(0x08) # classes count x4
            skip(0x02)
            read_byte('tips_count', 0xFB)
            read_byte('focus_count', 0x70)
            read_time('start', 0xD8D11EC213CC3ED1)
            read_time('end', 0x4477DFA58F8520A7)
            finish
          end
          finish
          skip(0x08) # count

          %w[list2 list3].each do |key|
            nb = overview_long(0x08)
            read_array(key)
            nb.times do
              prepare_object
              finish
            end
            finish
            skip(0x08) # count
          end

          nb = overview_long(0x08)
          read_array('tips')
          nb.times do
            prepare_object
            read_string('unit', XOR)
            read_string('tip', XOR)
            finish
          end
          finish
          skip(0x08) # count

          finish
        end
      end
    end
  end
end
