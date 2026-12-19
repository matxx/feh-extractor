# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Terrains (`terrain_definition`) of `Common/SRPG/Terrain`.
      class SrpgTerrain < Base
        FIELDS = [
          [:u32, 'index', 0xDAE0A1AB], [:i32, 'base_terrain', 0x6FD07DD2], [:i32, 'foe_base_terrain', 0x6FD07DD2],
          [:i8, 'side', 0x21], [:u8, 'terrain_group', 0xCB], [:bool, 'inaccessible', 0x16], [:u8, 'hp', 0xBA],
          [:bool, 'is_wall', 0xA8], [:bool, 'is_liquid', 0x7C], [:bool, 'is_bridge', 0x08], [:bool, 'is_trench', 0x30],
          [:bool, 'is_fortress', 0xDA], [:bool, 'is_rd_terrain', 0xCD], [:bool, 'unknown1', 0xE2],
          [:u8, 'mit_mod', 0xAA], [:u8, 'regen_hp', 0x7D], [:skip, 0x07],
        ].freeze

        def self.base_path = 'Common/SRPG/'
        def self.file_pattern = 'Terrain'

        def parse
          read_root_list(0x22252DA3A87C933C) { read_fields(FIELDS) }
        end
      end
    end
  end
end
