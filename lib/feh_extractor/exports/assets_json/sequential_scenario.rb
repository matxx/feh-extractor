# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # `sequential_scenario`: maps fought in a row (Chain Challenges, Squad Assault, Blessed Gardens). To include in a
      # format class.
      module SequentialScenario
        include StageCommon

        # The unknown fields after `keep_team` were always 0 in 7.9 and 11.0, so their names are guesses.
        #
        # `keep_team` is true in the Chain Challenges, where the team is kept from map to map, and false in Squad
        # Assault, where it changes at each map. HertzDevil's dumps read it as `_unknown1` (XOR 0xA5 instead of
        # 0xA4, so the opposite value, left out when 0); FehWikiBot names it `keep_team` too.
        FIELDS = [
          [:string, 'id_tag'], [:read_sequential_maps, 'maps'],
          [:read_sequential_reward, 'reward'], [:u32, 'payload_size', 0xE4189863],
          [:bool, 'keep_team', 0xA4], [:opt_u8, '_unknown2', 0x81], [:u16, 'stamina', 0x5BD0],
          [:u16, 'difficulty', 0x6FE0], [:opt_u16, '_unknown3', 0x38B9], [:opt_u16, '_unknown4', 0x892D],
          [:opt_u16, '_unknown5', 0x7EBB], [:opt_u16, '_unknown6', 0x84FD],
          [:u16, 'stars', 0x9228], [:u16, 'lv', 0xF884], [:u16, 'true_lv', 0x1073],
          [:read_sequential_weps, 'enemy_weps'],
        ].freeze
        HERTZDEVIL_FIELDS = { 'keep_team' => [:opt_u8, '_unknown1', 0xA5] }.freeze
        MAPS_FIELDS = [
          [:string, 'group_id'], [:read_map_ids, 'map_ids'], [:u32, 'map_count', 0x1421ABBE],
          [:u32, 'team_count', 0x597A851B],
        ].freeze
        MAP_ID_FIELDS = [
          [:string, 'map_id'], [:u8, 'rarity', 0xCD], [:u16, 'true_lv', 0xC244], [:u8, 'promotion_tier', 0x01],
          [:u16, 'hp_factor', 0x8926], [:skip, 0x02],
        ].freeze

        private

        # Pointer to a `sequential_scenario`.
        def read_sequential_scenario(key)
          return unless read_object(key)

          read_fields(SequentialScenario::FIELDS)
          finish
        end

        def read_sequential_maps(key)
          return unless read_object(key)

          read_fields(MAPS_FIELDS)
          finish
        end

        def read_map_ids(key) = read_struct_array(key, overview_int(0x08, 0x1421ABBE), MAP_ID_FIELDS)
        def read_sequential_reward(key) = read_reward_payload(key, size_xor: 0xE4189863)

        def read_sequential_weps(key)
          prepare_array(key)
          8.times { read_byte(nil, 0x1A, signed: true) }
          finish
        end
      end
    end
  end
end
