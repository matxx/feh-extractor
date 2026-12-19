# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Training Tower strata of `Common/SRPG/StageEncount`.
      class SrpgStageEncount < Base
        REWARDS = 8
        FIELDS = [
          [:string, 'id_tag'], [:read_prerequisites, 'prerequisites'],
          [:u32, 'stratum', 0x29A204F3], [:u16, 'stamina', 0x9A33], [:u8, 'difficulty', 0xD6], [:u8, 'stars', 0x63],
          [:u8, 'min_lv', 0x8C], [:u8, 'max_lv', 0x04], [:u8, 'skill_count', 0x31], [:bool, 'one_hero', 0x80],
          [:skip, 0x04], [:read_clear_rewards, 'clear_rewards'], [:read_daily_rewards, 'daily_rewards'],
        ].freeze
        CLEAR_REWARD_FIELDS = [
          [:bool, 'is_great', 0xB3], [:bool, '_unknown1', 0x45], [:u16, 'count', 0xD5D3],
          [:u16, 'probability', 0x39CD], [:skip, 0x02],
        ].freeze
        DAILY_REWARD_FIELDS = [
          [:bool, 'is_crystal', 0xDE], [:bool, '_unknown1', 0x9A], [:u16, 'count', 0x6218],
          [:u16, 'probability', 0xF61D], [:skip, 0x02],
        ].freeze

        def self.base_path = 'Common/SRPG/'
        def self.file_pattern = 'StageEncount'

        def parse
          read_root_list(0x9A6B0CD0BC4C369B) { read_fields(FIELDS) }
        end

        private

        # Pointer to the stage ids, followed by their count.
        def read_prerequisites(key)
          count = overview_int(0x08, 0x092DFD01)
          read_array(key)
          count.times { read_string }
          finish
          skip(0x08)
        end

        def read_clear_rewards(key) = read_rewards(key, CLEAR_REWARD_FIELDS)
        def read_daily_rewards(key) = read_rewards(key, DAILY_REWARD_FIELDS)

        def read_rewards(key, fields)
          prepare_array(key)
          REWARDS.times do
            prepare_object
            read_fields(fields)
            finish
          end
          finish
        end
      end
    end
  end
end
