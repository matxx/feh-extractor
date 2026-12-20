# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Binding Worlds (`connect_bonds`). `unknown1` is a pointer to an undocumented struct, dumped as its offset in
      # the decompressed file (header included: pointer + 0x20) like HertzDevil did.
      #
      # FehWikiBot reads the first byte after `start_units.heroes` as `lv` (XOR 0x7D), which gives 10 like `lv` here,
      # and leaves out the second one; like HertzDevil's dumps, these are `rarity` (XOR 0x72, 5) and `lv` (XOR 0x0A).
      class ConnectBonds < Base
        include StageCommon

        FIELDS = [
          [:string, 'id_tag'], [:read_avail, 'avail'], [:read_start_units, 'start_units'], [:read_offset, 'unknown1'],
          [:read_enclosures, 'enclosures'], [:read_daily_bonuses, 'daily_bonuses'], [:read_unknown2, 'unknown2'],
        ].freeze
        ENCLOSURE_FIELDS = [
          [:string, 'id_tag'], [:u32, 'id_num', 0x476A7493], [:u32, 'hp_factor', 0xEB36D398],
          [:u32, 'version_min', 0x74C67B3D], [:u32, 'version_max', 0x33F7264A], [:u8, 'difficulty', 0x53],
          [:u8, 'rarity', 0x3B], [:u8, 'lv', 0x65], [:bool, 'generic_foes', 0x1E], [:bool, 'fixed_classes', 0x30],
          [:bool, 'allow_refines', 0xDB], [:u8, 'ally_lv_min', 0xC1], [:u8, 'ally_lv_max', 0x10],
          [:read_enclosure_reward, 'reward'], [:u32, 'payload_size', 0xEB36D398], [:skip, 0x04],
          [:read_suffixes, 'reward_id_suffix'],
        ].freeze
        DAILY_FIELDS = [
          [:read_daily_reward, 'reward'], [:u32, 'payload_size', 0x33287F60], [:skip, 0x04], [:string, 'reward_id'],
          [:skip, 0x10],
        ].freeze

        def self.base_path = 'Common/SRPG/ConnectBonds/'

        def parse
          read_root_list(0xA2233D21B59538BB) { read_fields(FIELDS) }
        end

        private

        def read_start_units(key)
          return unless read_object(key)

          read_string_list('heroes', 4)
          read_fields([[:u8, 'rarity', 0x72], [:u8, 'lv', 0x0A]])
          finish
        end

        def read_offset(key) = insert(key, get_long + 0x20)

        def read_unknown2(key)
          return unless read_object(key)

          read_fields([[:string, 'reward_id'], [:string, 'reward_id2']])
          finish
        end

        def read_enclosures(key) = read_list_header(key, 0x50C874CC, ENCLOSURE_FIELDS)
        def read_daily_bonuses(key) = read_list_header(key, 0x35F7601A, DAILY_FIELDS)
        def read_enclosure_reward(key) = read_reward_payload(key, size_xor: 0xEB36D398)
        def read_daily_reward(key) = read_reward_payload(key, size_xor: 0x33287F60)
        def read_suffixes(key) = read_string_list(key, 3)
      end
    end
  end
end
