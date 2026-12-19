# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Aether Raids structures (`Common/SkyCastle/FacilityData/`).
      class SkyCastleFacilityData < Base
        FIELDS = [
          [:string, 'id_tag'], [:string, 'sprite'], [:string, 'broken_sprite'], [:skip, 0x08],
          [:string, 'next_structure'], [:string, 'prerequisite'], [:string, 'unknown6'], [:string, 'unknown9'],
          [:string, 'group_id'], [:string, 'cost_type'], [:string, 'resort_id'],
          [:u32, 'unknown2', 0xE8DEB197], [:i8, 'unknown29', 0x6E], [:i8, 'unknown30', 0xC6], [:skip, 0x02],
          [:i32, 'unknown3', 0xC10C8895], [:i32, 'unknown4', 0xFD2EB2DC], [:i32, 'unknown5', 0xACF3CFB7],
          [:u32, 'terrain_id', 0x94DD6C4A], [:u32, 'unknown7', 0x40608585], [:u32, 'unknown8', 0xD5E4CF95],
          [:u32, 'level', 0x2F49485D], [:u32, 'cost', 0x9A43DD98], [:skip, 0x04], [:u32, 'ar_tier', 0x00F70B9F],
          [:u32, 'move_type', 0x51C7230F], [:u32, 'a0', 0x470C8300], [:u32, 'range', 0xEBBB944C],
          [:bool, 'is_offensive', 0x61], [:u8, 'category', 0x5D], [:i8, 'unknown18', 0x8D], [:i8, 'unknown19', 0xB2],
          [:u8, 'move_flags', 0x5D], [:u8, 'unknown21', 0xA5], [:u8, 'unknown22', 0xB5], [:u8, 'unknown23', 0x29],
          [:u8, 'unknown24', 0x68], [:u8, 'unknown25', 0xE9], [:u8, 'unknown26', 0x99], [:u8, 'unknown27', 0x1F],
        ].freeze

        def self.base_path = 'Common/SkyCastle/FacilityData/'

        def parse
          read_root_list(0x69670863) { read_fields(FIELDS) }
        end
      end
    end
  end
end
