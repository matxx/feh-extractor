# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Hall of Forms (`idol_tower`). Since 7.9: `chambers.list[].skill_id_num_min` (-1, or the `id_num` of a skill).
      #
      # `passive_filter_mode` follows the conditions on the skills of the foes: 1 in chambers 0 to 12 (none), 2 in
      # chambers 13 to 24 (`passive_min_sp`, 240 then 300 from 21) and 3 in chamber 25 (`passive_min_sp` and
      # `skill_id_num_min`). HertzDevil's dumps name it `passive_count`, but it is not the number of passives of the
      # foes (only a weapon in chambers 0 to 2, 4 to 6 skills in 3 to 9). FehWikiBot reads it as `passive` with XOR
      # 0x42 instead of 0x43, which gives 0, 3, 2 instead of 1, 2, 3.
      #
      # Layouts: before v0908a, a chamber has no `skill_id_num_min` (nor the 4 bytes after it, `CHAMBER_FIELDS_0700`);
      # from v0908a, `CHAMBER_FIELDS`.
      class IdolTower < Base
        include StageCommon

        FIELDS = [
          [:string, 'id_tag'], [:read_avail, 'avail'], [:read_avail, 'forma_soul_avail'], [:read_forma, 'forma'],
          [:read_chambers, 'chambers'], [:read_daily_bonuses, 'daily_bonuses'],
          [:u32, 'skill_id_num_hide', 0x8C641ADC], [:opt_u8, '_unknown1', 0x56], [:bool, 'is_revival', 0x04],
          [:skip, 0x02],
        ].freeze
        HERTZDEVIL_FIELDS = { 'passive_filter_mode' => [:u8, 'passive_count', 0x43] }.freeze
        CHAMBER_FIELDS = [
          [:string, 'id_tag'], [:skip, 0x08], [:u32, 'id_num', 0xAC3AB736], [:u8, 'difficulty', 0xCB],
          [:u8, 'rarity', 0x69], [:u16, 'true_lv', 0x6E], [:u16, 'hp_factor', 0x1618], [:skip, 0x06],
          [:bool, 'generic_foes', 0xD3], [:bool, 'fixed_classes', 0x3B], [:bool, 'allow_refines', 0x7F],
          [:u8, 'passive_filter_mode', 0x43], [:u32, 'passive_min_sp', 0x4B722738],
          [:i32, 'skill_id_num_min', 0x00138A93], [:skip, 0x04], [:read_chamber_reward, 'reward'],
          [:u32, 'payload_size', 0xAE4D663F], [:skip, 0x04], [:read_suffixes, 'reward_id_suffix'],
        ].freeze
        # Before v0908a.
        CHAMBER_FIELDS_0700 = (CHAMBER_FIELDS[0, 13] + CHAMBER_FIELDS[15..]).freeze
        DAILY_FIELDS = [
          [:read_daily_reward, 'reward'], [:u32, 'payload_size', 0x33287F60], [:skip, 0x04], [:string, 'reward_id'],
          [:skip, 0x10],
        ].freeze

        def self.base_path = 'Common/SRPG/IdolTower/'

        def parse
          read_root_list(0x037CFEE6C5195437) { read_fields(FIELDS) }
        end

        private

        def read_forma(key)
          return unless read_object(key)

          read_string_list('heroes', 4)
          read_fields([[:u8, 'rarity', 0x9E], [:u8, 'lv', 0x2A]])
          finish
        end

        def read_chambers(key)
          read_list_header(key, 0x6AC1C456, AssetsJson.before?('0908a') ? CHAMBER_FIELDS_0700 : CHAMBER_FIELDS)
        end

        def read_daily_bonuses(key) = read_list_header(key, 0x35F7601A, DAILY_FIELDS)
        def read_chamber_reward(key) = read_reward_payload(key, size_xor: 0xAE4D663F)
        def read_daily_reward(key) = read_reward_payload(key, size_xor: 0x33287F60)
        def read_suffixes(key) = read_string_list(key, 3)
      end
    end
  end
end
