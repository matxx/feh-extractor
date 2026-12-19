# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Mjölnir's Strike structures (`Common/Mjolnir/FacilityData/`).
      class MjolnirFacilityData < Base
        FIELDS = [
          [:string, 'id_tag'], [:string, 'sprite'], [:string, 'broken_sprite'], [:skip, 0x08],
          [:string, 'next_mechanism'], [:string, 'prerequisite'], [:skip, 0x10],
          [:u32, 'sort_id', 0x11AA9910], [:u32, 'sort_id2', 0x32514647], [:u32, 'unknown4', 0xE24A118C],
          [:u32, 'unknown5', 0x4A13CF66], [:u32, 'unknown6', 0x7856DAE3], [:u32, 'level', 0xC54D1C6E],
          [:u32, 'cost', 0x85DA15BC], [:skip, 0x08], [:u32, 'a0', 0x69C452D9], [:u32, 'unknown9', 0x743AF47C],
          [:u32, 'range', 0x084CA17F],
          [:u8, 'unknown10', 0x56], [:u8, 'unknown11', 0x70], [:i8, 'unknown12', 0x4E], [:u8, 'unknown13', 0x85],
          [:u8, 'turns', 0x2D], [:bool, 'unknown14', 0x62], [:bool, 'unknown15', 0x2A], [:bool, 'unknown16', 0x7C],
          [:bool, 'is_gateway', 0x39], [:bool, 'is_base', 0xA6], [:bool, 'is_summoner1', 0x1C],
          [:bool, 'is_summoner2', 0x1C], [:bool, 'is_summoner3', 0x1C], [:bool, 'is_summoner4', 0x1C], [:skip, 0x02],
        ].freeze

        def self.base_path = 'Common/Mjolnir/FacilityData/'

        def parse
          read_root_list(0xC6AC9C0F) { read_fields(FIELDS) }
        end
      end
    end
  end
end
