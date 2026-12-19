# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Grand Conquests worlds (`gc_world_definition`). Strings use the GC cipher.
      class OccupationWorld < Base
        GC_XOR = [
          0x17, 0xFC, 0xC9, 0xEA, 0x79, 0x69, 0x24, 0xBD, 0xA4, 0x54, 0x0E, 0x58, 0xBD, 0x8B, 0x36, 0xCD, 0xAF, 0xB4,
          0xE2, 0x09, 0x3C, 0x1F, 0x8C, 0x9C, 0xD1, 0x48, 0x51, 0xA1, 0xFB, 0xAD, 0x48, 0x7E, 0xC3, 0x38, 0x5A, 0x41,
        ].freeze
        AREA_FIELDS = [
          [:u32, 'node_id', 0x4B9C4F00], [:u32, 'x', 0x5E426F3A], [:u32, 'y', 0x0F1EDB30], [:bool, 'is_base', 0x10],
          [:u8, 'army', 0x01], [:u16, 'area_no', 0xF783], [:read_area_bonuses, 'area_bonuses'],
          [:string, 'adjacent_area_bonus', GC_XOR], [:string, 'map_id', GC_XOR],
          [:u32, 'neighbour_count', 0x6E5DB6B0], [:read_neighbours, 'neighbours'],
        ].freeze

        def self.base_path = 'Common/Occupation/World/'

        def parse
          prepare_object
          count = overview_long(0x10, 0xEFF5363B7165884B)
          read_fields([[:string, 'image', GC_XOR], [:skip, 0x08], [:u64, 'area_count', 0xEFF5363B7165884B]])
          read_areas(count)
          finish
        end

        private

        # Pointer to `count` pointers to areas.
        def read_areas(count)
          read_array('areas')
          count.times do
            read_object
            read_fields(AREA_FIELDS)
            finish
          end
          finish
        end

        def read_area_bonuses(key)
          prepare_array(key)
          2.times { read_string(nil, GC_XOR) }
          finish
        end

        # `neighbour_count` uint32 (and padding entries up to an odd count, not dumped).
        def read_neighbours(key)
          count = overview_int(-0x04, 0x6E5DB6B0)
          prepare_array(key)
          count.times { read_int(nil, 0x098E6E5E) }
          finish
        end
      end
    end
  end
end
