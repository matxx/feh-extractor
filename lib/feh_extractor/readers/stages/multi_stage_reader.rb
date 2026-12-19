# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      class MultiStageReader < EmbeddedReader
        def parse
          prepare_object
          read_string('id_tag')
          if read_pointer
            read_string('group_id')
            count = overview_int(0x08, 0x1421ABBE)
            read_array('maps')
            count.times do
              prepare_object
              read_string('map_id')
              read_byte('rarity', 0xCD)
              read_short('level', 0xC244)
              read_byte('promotion_tier', 0x01)
              read_short('hp_factor', 0x8926)
              assert_padding(2)
              finish
            end
            finish
            skip(0x04) # count
            read_int('team_count', 0x597A851B)
          end
          finish
          read_reward('reward', 0xE4189863)
          read_bool('keep_team', 0xA4)
          assert_bytes(1, 0x81)
          read_short('stamina', 0x5BD0)
          insert('diff', Tool::Globals::DIFFICULTIES[get_short(0x6FE0)])
          assert_bytes(8, 0x84FD7EBB892D38B9)
          read_short('rarity', 0x9228)
          read_short('display_level', 0xF884)
          read_short('level', 0x1073)
          prepare_array('enemies')
          8.times do
            insert(nil, Tool::Globals::WEAPON_TYPE[overview_byte(-1, 0x1A)]) if get_byte(0x1A, signed: true) != -1
          end
          finish
          finish
        end
      end
    end
  end
end
