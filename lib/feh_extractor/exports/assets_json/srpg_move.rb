# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Move types of `Common/SRPG/Move`, with their movement cost on each terrain (-1: impassable).
      class SrpgMove < Base
        TERRAIN_COUNT = 40
        FIELDS = [
          [:string, 'id_tag'], [:read_move_cost, 'move_cost'], [:u32, 'index', 0xD5025852], [:u8, 'range', 0x80],
          [:skip, 0x03],
        ].freeze

        def self.base_path = 'Common/SRPG/'
        def self.file_pattern = 'Move'

        def parse
          read_root_list(0x20A10C408924170E) { read_fields(FIELDS) }
        end

        private

        # Pointer to one signed byte per terrain of `Common/SRPG/Terrain`.
        def read_move_cost(key)
          read_array(key)
          TERRAIN_COUNT.times { read_byte(nil, 0xB8, signed: true) }
          finish
        end
      end
    end
  end
end
