# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as GraceFestivalReader.
      class DivineGamesReader < IReader
        def self.base_path = 'Common/SRPG/GraceFestival/'

        def read_score_rewards(key, score_key, signed: false)
          read_list(key, 0xF3D3D8A9).times do
            prepare_object
            read_reward('reward', 0x2446DB04)
            read_int(score_key, 0x13D305F9, signed:)
            prepare_array('reward_ids')
            3.times { read_string }
            finish
            finish
          end
          finish
        end

        def parse
          nb = overview_long(0x08, 0xD25455785BD22F09)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_avail('avail')
            assert_bytes(4, 0x7353c3c0 ^ 0x26b600, '[30:34]') # Delta 574848 = 0x08C580
            assert_bytes(4, 0xA205269C, '[34:38]')
            read_list('skills', 0x64C45957).times do |i|
              prepare_object
              read_string('id_tag')
              read_string('sprite_effect1')
              read_string('sprite_effect2')
              read_int('id_num', 0x9904AD46)
              read_int('prev_id', 0x1B263366, signed: true)
              read_int('sort_id', 0x8150A4D6)
              read_int('icon_id', 0xFF0272E5)
              read_int('sort_id2?', 0x51F2AA9D)
              assert_bytes(4, 0x2F3C2CA2, "skills[#{i}][0x2C]")
              read_int('tier', 0x8C3738A5)
              read_int('category', 0x4F7D817A)
              read_stat('stat1')
              read_stat('stat2')
              finish
            end
            finish

            read_object('_obj2')
            assert_bytes(0x8, 0xC8082272CEB592D3, '_obj2[00:08]')
            assert_bytes(0x8, 0xC524DA86FE6E1C0A, '_obj2[08:10]')
            assert_bytes(0x8, 0x8A0FB569D67B6B77, '_obj2[10:18]')
            prepare_array('_arr1')
            3.times { read_int(nil, 0xB7F5B81E) }
            finish
            assert_padding(4)
            finish

            read_list('stages', 0x5A852D66 ^ 5).times do |i|
              prepare_object
              read_int('stage_id', 0x9C054F7B)
              assert_bytes(4, 0x76C16454, "stages[#{i}][4:8]")
              assert_bytes(4, 0x7DB9C3AB, "stages[#{i}][8:C]")
              read_int('min_version', 0x89DEB653)
              read_int('max_version', 0xDEB62BF4)
              assert_padding(4)
              prepare_array('difficulties')
              3.times do |j|
                prepare_object
                assert_bytes(4, 0x7C33D664, "stages[#{i}].difficulties[#{j}][00:04]")
                read_int('level', 0x92E6545D)
                read_int('hp_factor', 0xA5395FC5)
                assert_padding(4)
                finish
              end
              finish
              finish
            end
            finish
            read_score_rewards('score_rewards', 'score')
            read_score_rewards('best_score_rewards', 'score')
            read_score_rewards('rank_rewards', 'rank', signed: true)
            read_int('bonus_version', 0x63357ECB)
            assert_bytes(1, 0x8F, '[-8]')
            assert_bytes(7, 0x9D63E6F5A9D3C2, '[-07:]')
            assert_padding(4)
            finish
          end
          finish
        end
      end
    end
  end
end
