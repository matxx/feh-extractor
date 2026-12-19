# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      class StageReader < EmbeddedReader
        def parse
          prepare_object
          read_string('id_tag')
          read_string('base_id')
          count = overview_int(0x08, 0x092DFD01)
          read_array('required')
          count.times { read_string }
          finish
          skip(0x04) # required count
          skip(0x04) # padding
          read_string('honor_id')
          read_string('name_id')
          read_string('_unknow1')
          read_reward('reward', 0x64645EE2)
          read_mask('origins', 4, 0x67080B02)
          read_short('stamina', 0xBB22)
          skip(0x02)
          insert('diff', Tool::Globals::DIFFICULTIES[get_short(0xC074)])
          skip(0x08)
          read_short('survive', 0x4FCB, signed: true)
          read_short('lights_blessing', 0x3031)
          read_short('max_turn', 0xA743)
          read_short('min_turn', 0x8091)
          read_short('rarity', 0xCBB6)
          read_short('diplay_level', 0x14BA)
          read_short('level', 0xD953)
          read_short('reinforcements', 0x6399)
          read_short('last_enemy_phase', 0x6C4A)
          read_short('max_refreshers', 0x295B, signed: true)
          skip(0x02) # rd_level (0x7C4E, signed)
          skip(0x04) # padding
          prepare_array('enemies')
          8.times do
            insert(nil, Tool::Globals::WEAPON_TYPE[overview_byte(-1, 0x97)]) if get_byte != 0x68
          end
          finish
          finish
        end
      end
    end
  end
end
