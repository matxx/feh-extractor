# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # FriendDouble seasons. Like the 7.9 dumps, the unknown fields are not dumped (they hold 0) except `_unknown20`,
      # an undecoded pointer (to a quest-like struct: availability and `quest_definition`) dumped as its offset in the
      # file, and `_unknown21`, an 8-byte struct of zeros dumped as `{}`.
      class FriendDouble < Base
        include RewardPayload

        AVAIL_FIELDS = [
          [:time, 'start', 0xDC0DA236C537F660], [:time, 'finish', 0xC8AD692AFABD56E9],
          [:i64, 'avail_sec', 0x7311F0404108A6E0], [:i64, 'cycle_sec', 0x6B227EC9D51B5721],
        ].freeze
        FIELDS = [
          [:string, 'season_id'], [:string, 'unit_id'], [:string, 'map_id'], [:skip, 0x08],
          [:read_avail_fields, 'avail'], [:skip, 0x08], [:u32, 'origins', 0xEEF39318], [:skip, 0x3C],
          [:read_unknown20, '_unknown20'], [:read_unknown21, '_unknown21'],
          [:read_rewards, 'score_rewards'], [:read_rewards, 'rank_rewards'], [:skip, 0x08],
        ].freeze
        REWARD_FIELDS = [
          [:read_reward, 'reward'], [:u32, 'payload_size', 0x074E3805], [:i32, 'range_lo', 0x17086719],
          [:i32, 'range_hi', 0x0B5C1465], [:skip, 0x04],
        ].freeze
        REWARD_SIZE = 0x18

        def self.base_path = 'Common/FriendDouble/'

        def parse
          read_root_list(0xC0F4BE0D2ED1F055) { read_fields(FIELDS) }
        end

        private

        def read_avail_fields(key)
          prepare_object(key)
          read_fields(AVAIL_FIELDS)
          finish
        end

        # Offset in the file (body offset + header size).
        def read_unknown20(key) = insert(key, get_long + 0x20)

        def read_unknown21(key)
          insert(key, overview_long.zero? ? nil : {})
          skip(0x08)
        end

        # Pointer to reward ranges. Their count is not known: the payload of the first one follows the array.
        def read_rewards(key)
          read_array(key)
          count = (overview_long - @i) / REWARD_SIZE
          count.times do
            prepare_object
            read_fields(REWARD_FIELDS)
            finish
          end
          finish
        end

        def read_reward(key) = read_reward_payload(key, size_xor: 0x074E3805)
      end
    end
  end
end
