# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      class StructureReader < IReader
        KIND = {
          0 => 'Structures (D)', 1 => 'Traps', 2 => 'Resources', 3 => 'Ornaments', 4 => 'Structures (O)',
          5 => 'R&R Structures', 6 => 'Structure (Resort)', 7 => 'Decoy Traps',
        }.freeze

        def self.base_path = 'Common/SkyCastle/FacilityData/'

        def parse
          nb = overview_long(0x08, 0x69670863)
          read_array
          nb.times do
            prepare_object # 0xA0
            read_string('id_tag')
            read_string('sprite')
            read_string('sprite_broken')
            skip(0x08) # Always null
            read_string('next_id')
            read_string('prev_id')
            skip(0x08) # Always null
            skip(0x08) # For Fortress, prev_prev_id
            read_string('group') # School group
            read_string('required_id')
            read_string('base_id')
            skip(0x20)
            read_int('level', 0x2F49485D)
            read_int('required', 0x9A43DD98)
            skip(0x0C)
            read_int('a0', 0x470C8300)
            read_int('range', 0xEBBB944C)
            read_bool('is_offensive', 0x61)
            insert('kind', KIND[get_byte(0x5D)])
            skip(0x0A)
            finish
          end
          finish
        end
      end
    end
  end
end
