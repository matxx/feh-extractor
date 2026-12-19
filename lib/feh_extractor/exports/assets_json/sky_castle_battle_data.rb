# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Aether Raids weeks (a `TaggedList`). `_unknown5`, `_unknown6` and `_unknown7` are undecoded pointers, dumped as
      # their offset in the file like the 7.9 dumps.
      class SkyCastleBattleData < Base
        include RewardPayload
        include TaggedList

        AVAIL_FIELDS = [
          [:time, 'start', 0xDC0DA236C537F660], [:time, 'finish', 0xC8AD692AFABD56E9],
          [:i64, 'avail_sec', 0x7311F0404108A6E0], [:i64, 'cycle_sec', 0x6B227EC9D51B5721], [:skip, 0x08],
        ].freeze
        FIELDS = [
          [:string, 'id_tag'], [:read_structures, 'bonus_structures'], [:read_structures, 'bonus_structures_next'],
          [:read_heroes, ['bonus_heroes', 0x90, 0x3ABBE738]], [:read_heroes, ['bonus_heroes_next', 0x8C, 0x452D2597]],
          [:read_offset, '_unknown5'],
          [:read_list, ['rewards', 0x80, 0xA12FDAFA, :read_reward_range]],
          [:read_list, ['daily_bonuses', 0x7C, 0x4B57A7A6, :read_daily_bonus]],
          [:read_list, ['tiers', 0x78, 0x5A259EA9, :read_tier]],
          [:read_offset, '_unknown6'], [:read_offset, '_unknown7'],
          [:read_avail_fields, 'avail'], [:read_avail_fields, 'avail_next'],
          [:u32, 'bonus_heroes_count', 0x3ABBE738], [:u32, 'bonus_heroes_next_count', 0x452D2597],
          [:u32, 'reward_count', 0xA12FDAFA], [:u32, 'daily_bonus_count', 0x4B57A7A6],
          [:u32, 'tier_count', 0x5A259EA9], [:i32, 'bonus_book', 0x87335079], [:i32, 'bonus_book_next', 0x0E538D25],
          [:bool, 'is_chaos', 0x59], [:bool, 'is_chaos_next', 0x0D], [:skip, 0x02],
        ].freeze
        # Score and tier bounds are dumped only when set (not INT32_MIN), like the 7.9 dumps.
        RANGE_FIELDS = [
          ['score_hi', 0xCCF7EB25], ['score_lo', 0xE281144D], ['tier_hi', 0x3B04C6BA], ['tier_lo', 0xB89C4EAE],
        ].freeze
        REWARD_TAIL_FIELDS = [
          [:u32, 'payload_size', 0x1982DC81], [:read_reward, [-0x04, 0x1982DC81]],
          [:string, 'reward_id'], [:string, '_unknown1'],
        ].freeze
        DAILY_BONUS_FIELDS = [
          [:string, '_unknown2'], [:string, '_unknown3'], [:u32, 'payload_size', 0x6BAEFF5E], [:skip, 0x04],
          [:read_reward, [-0x08, 0x6BAEFF5E]], [:string, 'reward_id'], [:string, '_unknown4'],
        ].freeze
        TIER_FIELDS = [
          [:u32, 'tier', 0x831CE18D], [:i32, 'lift_minimum', 0xD20139B4], [:i32, 'lift_reset', 0xE5AE3EC8],
          [:i32, 'fort_lv_bonus', 0x58D0C386],
        ].freeze
        INT32_MIN = -0x80000000

        def self.base_path = 'Common/SkyCastle/BattleData/'

        def parse = read_tagged_list(FIELDS)

        private

        def read_structures(key)
          prepare_array(key)
          2.times { read_string }
          finish
        end

        # Pointer to string ids; their count is at `count_off` from the pointer.
        def read_heroes((key, count_off, count_xor))
          count = overview_int(count_off, count_xor)
          read_array(key)
          count.times { read_string }
          finish
        end

        # Pointer to `count` contiguous structs, each read with `method`.
        def read_list((key, count_off, count_xor, method))
          count = overview_int(count_off, count_xor)
          read_array(key)
          count.times do
            prepare_object
            send(method)
            finish
          end
          finish
        end

        def read_reward_range
          read_int('kind', 0x0E5E9970)
          RANGE_FIELDS.each do |key, xor|
            value = get_int(xor, signed: true)
            insert(key, value) unless value == INT32_MIN
          end
          read_fields(REWARD_TAIL_FIELDS)
        end

        def read_daily_bonus = read_fields(DAILY_BONUS_FIELDS)
        def read_tier = read_fields(TIER_FIELDS)

        def read_reward((size_off, size_xor)) = read_reward_payload('reward', size_off:, size_xor:)

        # Offset in the file (body offset + header size) of an undecoded pointer.
        def read_offset(key) = insert(key, get_long + 0x20)

        def read_avail_fields(key)
          prepare_object(key)
          read_fields(AVAIL_FIELDS)
          finish
        end
      end
    end
  end
end
