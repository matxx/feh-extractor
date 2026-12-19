# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      class AccessoryReader < IReader
        TYPES = { 1 => 'hat', 0 => 'mask', 2 => 'hair', 3 => 'tiara', 4 => 'aide' }.freeze

        def self.base_path = 'Common/DressAccessory/Data/'

        def parse
          nb = overview_long(0x08, 0xde4c6f0ab07e0e13)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('sprite')
            read_int('num_id', 0xf765ad9c)
            read_int('sort_id', 0x0159b21d)
            insert('type', TYPES[get_byte(0xf6)] || "Unknow (#{overview_byte(-1, 0xf6)})")
            skip(0x02)
            read_bool('summoner', 0xf6)
            assert_bytes(4, 0x981B01B7, '_filler')
            finish
          end
          finish
        end
      end
    end
  end
end
