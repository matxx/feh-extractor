# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # TwinWorld seasons. The enemy, interval and reward lists always have INTERVAL_COUNT entries (no count found in
      # the file). The XOR keys of the score fields come from their values, the same in every 7.9 season.
      class TwinWorld < Base
        include RewardPayload

        INTERVAL_COUNT = 21
        AVAIL_FIELDS = [
          [:time, 'start', 0xDC0DA236C537F660], [:time, 'finish', 0xC8AD692AFABD56E9],
          [:i64, 'avail_sec', 0x7311F0404108A6E0], [:i64, 'cycle_sec', 0x6B227EC9D51B5721],
          [:u64, '_unknown1', 0xB7],
        ].freeze
        FIELDS = [
          [:string, 'id_tag'], [:string, 'map_id'],
          [:read_list, ['enemy_infos', :read_enemy_info]], [:read_list, ['intervals', :read_interval]],
          [:read_list, ['interval_rewards', :read_interval_reward]], [:read_avail_fields, 'avail'],
          [:i64, 'base_score1', 0x417B5309], [:i64, 'base_score2', 0x13728E9D5E3007DA],
          [:i64, 'base_score3', 0x889F8292B3BA2636], [:i64, 'lv_score_factor', 0x8C34391F7E5F6C90],
          [:i64, 'title_bonus', 0x06C0FDFBB0567AE3], [:i64, 'deployment_bonus', 0x57F0EDF849F6A67C],
          [:i64, 'thief_bonus', 0x88AEF27534152D77],
          [:u64, 'bonus_origins', 0xE0CB0101AFAB1D83], [:u64, 'foe_origins', 0xE0CB0101AFAB1D83],
          [:u64, 'seed', 0x3312083B1F3EB0D5], [:skip, 0x04], [:i32, 'max_attempts', 0x8FE2F7BA], [:skip, 0x10],
        ].freeze
        ENEMY_INFO_FIELDS = [
          [:u32, 'interval', 0xD8CD9C8B], [:read_growth_settings, 'thief_growth_settings'],
          [:read_growth_settings, 'guardian_growth_settings'],
          [:i32, 'lv_offset1', 0x03DB825D], [:i32, 'lv_offset2', 0xB66C225C], [:i32, 'lv_offset3', 0x75423459],
        ].freeze
        CHANGE_FIELDS = [
          [:u32, 'next_interval', 0x6E8276AB], [:u32, 'percentile_lo', 0x57B77318], [:u32, 'percentile_hi', 0x3C0E7041],
          [:skip, 0x04],
        ].freeze
        INTERVAL_REWARD_FIELDS = [
          [:read_reward, 'reward'], [:u32, 'interval', 0x246FF2B3], [:u32, 'interval2', 0x7A8C4D28],
          [:u32, 'payload_size', 0xFB7117F5], [:skip, 0x04],
        ].freeze

        def self.base_path = 'Common/TwinWorld/'

        def parse
          read_root_list(0x32864971) { read_fields(FIELDS) }
        end

        private

        # Pointer to INTERVAL_COUNT contiguous structs, each read with `method`.
        def read_list((key, method))
          read_array(key)
          INTERVAL_COUNT.times do
            prepare_object
            send(method)
            finish
          end
          finish
        end

        def read_enemy_info = read_fields(ENEMY_INFO_FIELDS)

        def read_growth_settings(key)
          prepare_object(key)
          read_fields([[:stats, 'multiplier'], [:stats, 'min_final_growth'], [:stats, 'random_add']])
          finish
        end

        # 4 pointers to interval changes, then the interval.
        def read_interval
          prepare_array('changes')
          4.times do
            next unless read_object

            read_fields(CHANGE_FIELDS)
            finish
          end
          finish
          read_fields([[:u32, 'interval', 0xA0E6F684], [:skip, 0x04]])
        end

        def read_interval_reward = read_fields(INTERVAL_REWARD_FIELDS)
        def read_reward(key) = read_reward_payload(key, size_off: 0x10, size_xor: 0xFB7117F5)

        def read_avail_fields(key)
          prepare_object(key)
          read_fields(AVAIL_FIELDS)
          finish
        end
      end
    end
  end
end
