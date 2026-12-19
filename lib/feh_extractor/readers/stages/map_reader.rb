# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as SRPGMapReader.
      class MapReader < IReader
        TERRAIN_TYPE = { -1 => nil, 0 => 'Normal', 1 => 'Inside', 2 => 'Desert', 3 => 'Sunset', 4 => 'Snow' }.freeze

        def self.base_path = 'Common/SRPGMap/'

        def read_position
          x = get_short(0xB332)
          y = get_short(0x28B2)
          (x + 97).chr + (y + 1).to_s
        end

        def parse
          prepare_object
          skip(0x04)
          read_int('highest_score', 0xA9E250B1)
          if read_object('terrain')
            read_string('map_id')
            w = get_int(0x6B7CD75F)
            h = get_int(0x2BAA12D5)
            insert('width', w)
            insert('height', h)
            insert('type', TERRAIN_TYPE[get_byte(0x41, signed: true)])
            assert_padding(7)
            prepare_array('ground')
            h.times do
              prepare_array
              # {0: 'Plain', 3: 'Forest', 4: 'Mountain', 5: 'Water', 8: 'Wall'}
              w.times { read_byte(nil, 0xA1) }
              finish
            end
            finish
            finish
          end
          count = overview_int(0x10, 0x9D63C79A)
          read_array('starting_pos')
          count.times do
            insert(nil, read_position)
            skip(0x04) # TODO
          end
          finish
          count = overview_int(0x0C, 0xAC6710EE)
          read_array('units')
          count.times do
            prepare_object
            %w[unit weapon assist special a b c attuned seal accessory].each do |k|
              read_string(k)
            end
            insert('pos', read_position)
            read_byte('rarity', 0x61)
            read_byte('lv', 0x2A)
            read_byte('init_cooldown', 0x1E, signed: true)
            read_byte('max_cooldown', 0x9B, signed: true)
            read_stat('stats')
            read_byte('start_turn', 0xCF, signed: true)
            read_byte('start_group', 0xF4, signed: true)
            read_byte('start_delay', 0x95, signed: true)
            read_bool('break_wall', 0x71)
            read_bool('return_base', 0xB8)
            read_byte('true_lv', 0x85)
            read_bool('playable', 0xD1)
            skip(0x01) # padding
            read_string('spawn_target')
            read_byte('nb_spawn', 0x0A, signed: true)
            read_byte('spawn_turns', 0x0A, signed: true)
            read_byte('spawn_target_remain', 0x2D, signed: true)
            read_byte('spawn_target_kills', 0x5B, signed: true)
            skip(0x04) # padding
            finish
          end
          finish
          skip(0x08) # pos + units count
          read_byte('max_turns', 0xFD)
          read_bool('end_at_ally_phase', 0xC6)
          read_byte('min_turns', 0xEC)
          finish
        end
      end
    end
  end
end
