# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Quests (`quest_group`).
      class Mission < Base
        include RewardPayload

        UNIT_MATCH_FIELDS = [
          [:string, 'hero_id'], [:i32, 'color', 0x4D72AD65], [:i32, 'wep_type', 0x66435BAC],
          [:i32, 'mov_type', 0xE629436F], [:i16, 'lv', 0x4F3F], [:skip, 0x02],
          [:u16, 'blessing', 0x7DB4], [:u16, 'blessed', 0x76B2], [:skip, 0x04],
        ].freeze
        QUEST_FIELDS = [
          [:string, 'quest_id'], [:string, 'common_id'], [:u32, 'times', 0x2CF17A0D], [:u32, 'trigger', 0xE33348DF],
          [:string, 'map_group'], [:u32, 'game_mode', 0x1C0CC0BA], [:i32, 'difficulty', 0xF30584BB],
          [:i32, 'max_allies', 0xABD9C6CA], [:i32, 'survive', 0xC2B141DE], [:read_unknown2, '_unknown2'],
          [:u32, 'game_mode2', 0x418E19A9], [:skip, 0x04], [:string, 'map_id'],
          [:read_unit_match, 'unit_reqs'], [:read_unit_match, 'foe_reqs'],
          [:read_reward, 'reward'], [:u32, 'payload_size', 0x745AD662], [:skip, 0x04],
        ].freeze
        AVAIL_FIELDS = [
          [:time, 'start', 0xDC0DA236C537F660], [:time, 'finish', 0xC8AD692AFABD56E9],
          [:i64, 'avail_sec', 0x7311F0404108A6E0], [:i64, 'cycle_sec', 0x6B227EC9D51B5721],
        ].freeze
        GROUP_FIELDS = [
          [:string, 'id_tag'], [:string, 'title'], [:read_lists, 'lists'], [:read_avail_fields, 'avail'],
          [:skip, 0x08], [:u32, 'difficulties', 0xEEB24E54], [:u32, 'sort_id', 0x7A394CFC],
          [:u32, 'id_num', 0x7E92AD65], [:bool, 'feh_pass_only', 0xC1], [:skip, 0x03],
        ].freeze

        def self.base_path = 'Common/Mission/'

        def parse
          read_root_list(0x034E1E0B704C545B) { read_fields(GROUP_FIELDS) }
        end

        private

        def read_avail_fields(key)
          prepare_object(key)
          read_fields(AVAIL_FIELDS)
          finish
        end

        def read_lists(key)
          count = overview_int(0x30, 0xEEB24E54)
          read_array(key)
          count.times do
            prepare_object
            quest_count = overview_int(0x10, 0xE7B75ABF)
            read_fields([[:string, 'difficulty'], [:read_quests, quest_count], [:u32, 'quest_count', 0xE7B75ABF],
                         [:skip, 0x04],])
            finish
          end
          finish
        end

        def read_quests(count)
          read_array('quests')
          count.times do
            prepare_object
            read_fields(QUEST_FIELDS)
            finish
          end
          finish
        end

        def read_unit_match(key)
          prepare_object(key)
          read_fields(UNIT_MATCH_FIELDS)
          finish
        end

        # Only dumped when not 0, like the 7.9 dumps.
        def read_unknown2(key)
          value = get_long(0x5B)
          insert(key, value) unless value.zero?
        end

        def read_reward(key) = read_reward_payload(key, size_xor: 0x745AD662)
      end
    end
  end
end
