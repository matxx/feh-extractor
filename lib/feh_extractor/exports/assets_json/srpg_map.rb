# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Maps (`map_definition`). Since 7.10 (v0710a): an 8th skill slot per unit (index 6, attuned skill); 7 slots
      # before.
      class SrpgMap < Base
        UNIT_FIELDS = [
          [:string, 'id_tag'], [:read_skills, 'skills'], [:string, 'accessory'], [:read_position, 'pos'],
          [:u8, 'rarity', 0x61], [:u8, 'lv', 0x2A], [:i8, 'cooldown_count', 0x1E], [:i8, 'max_cooldown_count', 0x9B],
          [:stats, 'stats'],
          [:i8, 'start_turn', 0xCF], [:i8, 'movement_group', 0xF4], [:i8, 'movement_delay', 0x95],
          [:bool, 'break_terrain', 0x71], [:bool, 'tether', 0xB8], [:u8, 'true_lv', 0x85], [:bool, 'is_enemy', 0xD0],
          [:skip, 0x01],
          [:string, 'spawn_check'], [:i8, 'spawn_count', 0x0A], [:i8, 'spawn_turns', 0x0A],
          [:i8, 'spawn_target_remain', 0x2D], [:i8, 'spawn_target_kills', 0x5B], [:skip, 0x04],
        ].freeze

        def self.base_path = 'Common/SRPGMap/'

        def parse
          prepare_object
          player_count = overview_int(0x20, 0x9D63C79A)
          unit_count = overview_int(0x24, 0xAC6710EE)
          read_fields([[:skip, 0x04], [:u32, 'highest_score', 0xA9E250B1], [:read_field_definition, 'field']])
          read_player_pos(player_count)
          read_units(unit_count)
          read_fields([[:u32, 'player_count', 0x9D63C79A], [:u32, 'unit_count', 0xAC6710EE],
                       [:u8, 'turns_to_win', 0xFD], [:bool, 'last_enemy_phase', 0xC7], [:u8, 'turns_to_defend', 0xEC],])
          finish
        end

        private

        def read_field_definition(key)
          return unless read_object(key)

          width = overview_int(0x08, 0x6B7CD75F)
          height = overview_int(0x0C, 0x2BAA12D5)
          read_fields([[:string, 'id'], [:u32, 'width', 0x6B7CD75F], [:u32, 'height', 0x2BAA12D5],
                       [:i8, 'base_terrain', 0x41], [:skip, 0x07],])
          read_terrain(width, height)
          finish
        end

        # `height` rows of `width` terrain indices.
        def read_terrain(width, height)
          prepare_array('terrain')
          height.times do
            prepare_array
            width.times { read_byte(nil, 0xA1) }
            finish
          end
          finish
        end

        # Positions, each followed by 4 bytes of padding.
        def read_player_pos(count)
          read_array('player_pos')
          count.times do
            read_position(nil)
            skip(0x04)
          end
          finish
        end

        def read_units(count)
          read_array('units')
          count.times do
            prepare_object
            read_fields(UNIT_FIELDS)
            finish
          end
          finish
        end

        def read_position(key)
          prepare_object(key)
          read_fields([[:u16, 'x', 0xB332], [:u16, 'y', 0x28B2]])
          finish
        end

        def read_skills(key)
          prepare_array(key)
          (AssetsJson.before?('0710a') ? 7 : 8).times { read_string }
          finish
        end
      end
    end
  end
end
