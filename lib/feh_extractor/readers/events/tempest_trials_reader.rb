# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as TTReader or SequentialMapReader.
      class TempestTrialsReader < IReader
        def self.base_path = 'Common/SRPG/SequentialMap/'

        def read_unit_bonus(key)
          read_object(key)
          c_unit = overview_int(0x08, 0xf3470912)
          read_array('units')
          c_unit.times { read_string }
          finish
          skip(0x04)
          read_int('bonus', 0x88f82c4b)
          finish
        end

        def parse
          nb = overview_long(0x08, 0x37cfee6c5195437)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('banner_file')
            read_string('id_tag2')
            read_string('scenario_file')
            read_avail('avail')

            read_unit_bonus('unit_bonus1')
            read_unit_bonus('unit_bonus2')

            read_list('survival_bonus', 0xA8F24510).times do
              prepare_object
              read_string('rank')
              read_int('team_lost', 0x88F494D0, signed: true)
              read_int('mult', 0x608B1F2C)
              finish
            end
            finish
            read_list('speed_bonus', 0xA8F24510).times do
              prepare_object
              read_string('rank')
              read_int('extra_turns', 0x88F494D0, signed: true)
              read_int('mult', 0x608B1F2C)
              finish
            end
            finish
            skip(0x08)
            read_list('score_rewards', 0x629988e0).times do
              prepare_object
              read_reward('reward', 0x5a029dec)
              skip(0x04)
              read_string('reward_id')
              read_int('score', 0xf342cbbd)
              skip(0x04)
              finish
            end
            finish
            read_list('rank_rewards', 0xd5f99032).times do
              prepare_object
              read_reward('reward', 0x4db73c78)
              skip(0x04)
              read_string('reward_id')
              read_int('rank_hi', 0xc1805a3c)
              read_int('rank_lo', 0xd5f99032)
              finish
            end
            finish
            read_list('target_bonus', 0xEAF41B8B).times do
              prepare_object
              read_int('target', 0x4e2d3d06)
              read_int('bonus', 0xb48ec15a)
              finish
            end
            finish
            skip(0x08)
            read_list('additional_story_start', 0xF6F3DF55).times { read_time(nil, 0xbb8d539209925b89) }
            finish
            c_sets = overview_int(0x08, 0xc33b272f)
            read_array('sets')
            c_sets.times do
              read_object
              read_string('set_id')
              count = overview_int(0x10, 0x1d2b72cb)
              read_array('battles')
              count.times do
                prepare_object
                c_maps = overview_int(0x08, 0x2031150d)
                read_array('maps')
                c_maps.times { read_string }
                finish
                skip(0x04) # map count
                skip(0x04)
                read_byte('foe_count', 0x4f)
                skip(0x01)
                read_byte('rarity', 0x56)
                read_byte('level', 0x28)
                read_short('hp_factor', 0x4555)
                skip(0x02)
                read_bool('use_random_assist', 0x51)
                read_bool('use_random_passive', 0x9e)
                skip(0x06)
                finish
              end
              finish
              count = overview_int(0x0C, 0x5ee8f0c4)
              read_array('enemies')
              count.times { read_string }
              finish
              skip(0x08) # battle + enemy count
              read_int('difficulty', 0xc28919b6)
              read_int('stamina', 0x7ad1f34)
              read_int('base_score', 0x65fb2a5e)
              read_int('team_count', 0xd4eaabad)
              read_int('turn_limit', 0x0DC968F3)
              finish
            end
            finish
            skip(0x04) # Sets count
            skip(0x04)
            finish
          end
          finish
        end
      end
    end
  end
end
