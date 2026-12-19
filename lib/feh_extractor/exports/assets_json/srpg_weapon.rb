# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Weapon classes (`weapon_class_definition`) of `Common/SRPG/Weapon`.
      class SrpgWeapon < Base
        FIELDS = [
          [:string, 'id_tag'], [:read_sprite_base, 'sprite_base'], [:string, 'base_weapon'],
          [:u32, 'index', 0x90D3410C], [:u8, 'color', 0x2C], [:u8, 'range', 0x8B], [:u8, '_unknown1', 0xD0],
          [:u8, 'sort_id', 0x13], [:u8, 'equip_group', 0xB7], [:bool, 'res_damage', 0x07], [:bool, 'is_staff', 0x78],
          [:bool, 'is_dagger', 0xD7], [:bool, 'is_breath', 0x11], [:bool, 'is_beast', 0xB0], [:skip, 0x02],
        ].freeze

        def self.base_path = 'Common/SRPG/'
        def self.file_pattern = 'Weapon'

        def parse
          read_root_list(0xA7BA17EB6D664C4F) { read_fields(FIELDS) }
        end

        private

        def read_sprite_base(key)
          prepare_array(key)
          2.times { read_string(nil, [0]) }
          finish
        end
      end
    end
  end
end
