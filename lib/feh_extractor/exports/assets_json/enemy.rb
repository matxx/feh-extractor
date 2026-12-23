# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Enemy-only units (`enemy_definition`). FehWikiBot names `is_npc` `is_kiran` (and does not read it).
      # `face_folder` and `unit_folder`: see `Person`.
      class Enemy < Base
        FIELDS = [
          [:string, 'id_tag'], [:string, 'roman'], [:string, 'face_folder'], [:string, 'unit_folder'],
          [:string, 'top_weapon'], [:string, 'assist1'], [:string, 'assist2'], [:string, '_unknown1'],
          [:time, 'timestamp', 0xBDC1E742E9B6489B], [:u32, 'id_num', 0x422F41D4], [:read_is_npc, 'is_npc'],
          [:u8, 'weapon_type', 0xE4], [:u8, 'tome_class', 0x81], [:u8, 'move_type', 0x0D],
          [:bool, 'random_allowed', 0xC4], [:bool, 'is_boss', 0x6A], [:bool, 'refresher', 0x2A],
          [:bool, 'is_enemy', 0x13], [:skip, 0x01],
          [:stats, 'base_stats'], [:stats, 'growth_rates'],
        ].freeze

        def self.base_path = 'Common/SRPG/Enemy/'

        def parse
          read_root_list(0x62CA95119CC5345C) { read_fields(FIELDS) }
        end

        private

        # 32-bit boolean.
        def read_is_npc(key)
          insert(key, get_int(0x6D154FF7) != 0)
        end
      end
    end
  end
end
