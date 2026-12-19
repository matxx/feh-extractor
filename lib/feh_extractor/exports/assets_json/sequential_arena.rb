# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Arena Assault weeks. Two kinds of files share the folder:
      # - the schedule (`aEgjRW=39q`): a count followed by `{ id_tag, start, finish }` entries;
      # - the week details: a list of weeks, each labelled in the string table of the file (`_tag`), followed by
      #   schedule entries without times (not dumped).
      # Strings use the VG cipher.
      class SequentialArena < Base
        include RewardPayload

        SCHEDULE_FIELDS = [[:string, 'id_tag', Arena::VG_XOR], [:time, 'start'], [:time, 'finish']].freeze
        FIELDS = [
          [:u32, 'battle_count'], [:u32, 'reward_count'], [:u32, 'chain_count', 0x8FE7D825],
          [:u32, 'max_retreats', 0x6286EE95], [:read_rewards, 'rewards'], [:read_chain_rewards, 'chain_rewards'],
        ].freeze
        REWARD_FIELDS = [
          [:u32, 'score_kind'], [:read_score_range, 'score_range'], [:u32, 'orb_count'], [:u32, 'payload_size'],
          [:skip, 0x04], [:read_reward, -0x08],
        ].freeze
        CHAIN_REWARD_FIELDS = [
          [:u32, 'wins', 0x7681D3B6], [:u32, 'payload_size', 0x230D54F8], [:read_chain_reward, 'reward'],
        ].freeze

        def self.base_path = 'Common/SequentialArena/'

        def parse
          @str_tbl.empty? ? parse_schedule : parse_weeks
        end

        private

        def parse_schedule
          prepare_array
          get_long.times do
            prepare_object
            read_fields(SCHEDULE_FIELDS)
            finish
          end
          finish
        end

        def parse_weeks
          read_root_list(0) do
            insert('_tag', @str_tbl[@i])
            read_fields(FIELDS)
          end
        end

        def read_rewards(key) = read_struct_list(key, overview_int(0x04 - 0x10), REWARD_FIELDS)
        def read_chain_rewards(key) = read_struct_list(key, overview_int(0x08 - 0x18, 0x8FE7D825), CHAIN_REWARD_FIELDS)

        # Pointer to `count` contiguous structs read with `fields`.
        def read_struct_list(key, count, fields)
          read_array(key)
          count.times do
            prepare_object
            read_fields(fields)
            finish
          end
          finish
        end

        def read_score_range(key)
          prepare_array(key)
          2.times { read_int(nil, 0, signed: true) }
          finish
        end

        # Reward pointer, its size at `size_off` from it.
        def read_reward(size_off) = read_reward_payload('reward', size_off:)
        def read_chain_reward(key) = read_reward_payload(key, size_off: -0x04, size_xor: 0x230D54F8)
      end
    end
  end
end
