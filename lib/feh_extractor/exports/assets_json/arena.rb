# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Arena weeks (a `TaggedList`). Strings use the VG cipher. Like the 7.9 dumps, `_unknown*` fields are dumped only
      # when not 0. A pointer after `unknown3` to 3 encrypted 8-byte entries is not dumped (XOR keys unknown).
      #
      # Layouts:
      # - v0700a..v0701x (`FIELDS_0700`): no `legendary_index`, `unknown1` on 4 bytes, no pointer after `unknown3`;
      # - v0702a..v0809x (`FIELDS_0702`): `legendary_index` and the pointer after `unknown3` added, `unknown1` on 8
      #   bytes;
      # - v0810a and later (`FIELDS`): 8 unknown bytes after `legendary_index` (not dumped).
      class Arena < Base
        include RewardPayload
        include TaggedList

        VG_XOR = [
          0x9A, 0xEC, 0xEE, 0x29, 0x81, 0x9E, 0xC2, 0x42, 0xA1, 0x8D, 0xF3, 0xBD, 0x7B, 0x77, 0xE3, 0xF6, 0x8C, 0xEC,
          0x3B, 0x4D, 0x4F, 0x88, 0x20, 0x3F, 0x63, 0xE3, 0x00, 0x2C, 0x52, 0x1C, 0xDA, 0xD6, 0x42, 0x57, 0x2D, 0x4D,
        ].freeze
        HEAD_FIELDS = [
          [:string, 'id_tag', VG_XOR], [:time, 'start'], [:time, 'finish'],
          [:u32, 'retreat_count', 0xF4648B96], [:u32, 'bonus_book', 0xDD69C9F2],
        ].freeze
        COUNT_FIELDS = [[:u32, 'reward_count'], [:u32, 'tier_count'], [:u32, 'streak_count']].freeze
        LIST_FIELDS = [
          [:read_rewards, 'rewards'], [:read_tiers, 'tiers'], [:read_streaks, 'streaks'], [:read_unknown2, 'unknown2'],
          [:read_unknown3, 'unknown3'],
        ].freeze
        FIELDS_0700 = [
          *HEAD_FIELDS, *COUNT_FIELDS, [:u32, 'unknown1', 0xB82F8AC9], *LIST_FIELDS,
        ].freeze
        FIELDS_0702 = [
          *HEAD_FIELDS, [:i32, 'legendary_index', 0xE86D171A], *COUNT_FIELDS, [:u64, 'unknown1', 0x8DA24CB7B82F8AC9],
          *LIST_FIELDS,
        ].freeze
        FIELDS = [
          *HEAD_FIELDS, [:i32, 'legendary_index', 0xE86D171A], [:skip, 0x08], *COUNT_FIELDS,
          [:u64, 'unknown1', 0x8DA24CB7B82F8AC9], *LIST_FIELDS,
        ].freeze
        REWARD_FIELDS = [
          [:u32, 'score_kind'], [:read_pair, 'score_range'], [:u32, 'orb_count'], [:u32, 'payload_size'],
          [:skip, 0x04], [:read_reward, -0x08],
        ].freeze
        TIER_FIELDS = [[:u32, 'tier'], [:u32, 'score_kind'], [:read_percentiles, 'percentiles']].freeze
        STREAK_FIELDS = [[:u32, 'wins'], [:u32, 'payload_size'], [:read_reward, -0x04]].freeze
        # Dumped only when not 0, like the 7.9 dumps (which never have `_unknown5` and `_unknown8`).
        UNKNOWN3_FIELDS = [
          [:u32, '_unknown5', 0x88379988], [:u16, '_unknown6', 0x6E7A], [:u16, '_unknown7', 0xEE9B],
          [:u64, '_unknown8', 0xAB527B5BB083C8A8],
        ].freeze

        def self.base_path = 'Common/Arena/'

        def self.fields
          if AssetsJson.before?('0702a') then FIELDS_0700
          elsif AssetsJson.before?('0810a') then FIELDS_0702
          else FIELDS
          end
        end

        def parse = read_tagged_list(self.class.fields)

        private

        # Offset of `reward_count` from the `rewards` pointer (`unknown1` is in between).
        def count_off = AssetsJson.before?('0702a') ? -0x10 : -0x14

        def read_rewards(key) = read_struct_list(key, overview_int(count_off), REWARD_FIELDS)
        def read_tiers(key) = read_struct_list(key, overview_int(count_off - 0x04), TIER_FIELDS)
        def read_streaks(key) = read_struct_list(key, overview_int(count_off - 0x08), STREAK_FIELDS)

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

        def read_pair(key)
          prepare_array(key)
          2.times { read_int(nil, 0, signed: true) }
          finish
        end

        def read_percentiles(key)
          prepare_array(key)
          4.times { read_int(nil, 0, signed: true) }
          finish
        end

        # Reward pointer, its size at `size_off` from it.
        def read_reward(size_off) = read_reward_payload('reward', size_off:)

        def read_unknown2(key)
          return unless read_object(key)

          prepare_array('unknown4')
          3.times { read_long }
          finish
          finish
        end

        def read_unknown3(key)
          return unless read_object(key)

          UNKNOWN3_FIELDS.each do |type, name, xor|
            method, = INTEGERS[type]
            value = send(:"get_#{method.to_s.delete_prefix('read_')}", xor)
            insert(name, value) unless value.zero?
          end
          finish
        end
      end
    end
  end
end
