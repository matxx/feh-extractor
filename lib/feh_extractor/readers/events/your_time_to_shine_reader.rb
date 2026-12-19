# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as YTSReader.
      class YourTimeToShineReader < IReader
        def self.base_path = 'Common/SRPG/YouAreHero/'

        def pos = format('[0x%02x]', @i)

        def parse
          nb = overview_long(0x08, 0x757654160E6E6F41)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('final_battle')
            read_avail('avail')
            assert_bytes(4, 0xFE9504D3, pos)
            assert_bytes(4, 0x723C2229, pos)

            if read_object('status_effect?')
              assert_bytes(8, 0x907EA0A72B8AAAAB, pos)
              count = overview_int(0x08, 0x7A1AE735)
              read_array('ignored?')
              count.times do
                prepare_object
                read_byte('id_num', 0xD7)
                assert_bytes(3, 0xF72503)
                finish
              end
              finish
              skip(0x04) # count
              assert_bytes(4, 0xE622780A, pos)
              assert_bytes(8, 0xCB17D182B8E582E4, pos)
              assert_bytes(8, 0x00000000D26CEC29, pos)
              finish
            end

            read_list('stages', 0x29227C2D).times do |i|
              prepare_object
              read_int('id_num', 0x7D0128CC)
              read_int('hp_factor', 0x8B98E361)
              read_int('min_hero_version', 0xD41A7422)
              read_int('max_hero_version', 0x23ACDAAA)
              read_bool('boss?', 0x3A)
              read_byte('difficulty', 0x57)
              read_byte('rarity', 0xAA)
              read_byte('level', 0xC2)
              read_bool('generic_foes', 0x14)
              skip(1)
              read_bool('allow_refine', 0x1E)
              skip(1)
              read_byte('possible_effects', 0x4A)
              assert_bytes(1, 0x2F, "stages[#{i}][0x19] / #{pos}")

              assert_padding(6)
              read_reward('reward', 0x0571928F)
              assert_padding(4)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish

            read_list('daily_rewards', 0x35F7601A).times do
              prepare_object
              read_reward('reward', 0x33287F60)
              assert_padding(4)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish

            read_int('bonus_version', 0x6D9CF37D)
            assert_bytes(4, 0x7E0E8A4F, pos)
            assert_bytes(4, 0xD2340BE0, "#{pos}, max_hero_id?")
            assert_bytes(4, 0x9DA572CB, "#{pos}, max_skill_id?")
            assert_bytes(4, 0x53777B51, pos)
            assert_padding(4)
            finish
          end
          finish
        end
      end
    end
  end
end
