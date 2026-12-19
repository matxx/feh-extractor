# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as POLReader or BoardGameReader.
      class PawnsOfLokiReader < IReader
        def self.base_path = 'Common/SRPG/BoardGame/'

        def index_in_parent = @stack[-2][0].size - 1

        def parse
          nb = overview_long(0x08, 0x8C04448B9C6192D6)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_avail('avail')
            count = overview_byte(0x48, 0xEF)
            read_array('round_avails')
            count.times { read_avail }
            finish
            read_array('rounds')
            3.times do
              next unless read_object

              read_string('id')
              assert_bytes(4, 0xA384B52D, "rounds[#{index_in_parent}][0:4]")
              assert_padding(4)
              read_mask('weapons', 4, 0x818A089F)
              read_mask('weapon_groups', 2, 0xFBC0)
              assert_bytes(2, 0x130C, "rounds[#{index_in_parent}][14:16]")
              finish
            end
            finish
            skip(0x08)
            read_list('bonus_definition', 0xC87BBD8B).times do
              prepare_object
              assert_bytes(8, 0x00601C756E18F7E5, "bonus_definition[#{index_in_parent}][0:8]")
              read_mask('weapons', 4, 0x513D6037)
              assert_padding(4)
              finish
            end
            finish
            read_list('pve_definition', 0xE237DACF).times do
              prepare_object
              read_array('units')
              2.times { read_string }
              finish
              read_mask('series', 2, 0x4F8B)
              assert_bytes(2, 0xE846, "pve_defintion[#{index_in_parent}][10:12]")
              read_bool('_bool', 0x2A)
              assert_padding(3)
              finish
            end
            finish
            read_list('_unknow2', 0x84054BEC) # Content not parsed
            finish
            read_list('score_rewards', 0xDFF84DE4).times do
              prepare_object
              read_reward('reward', 0xCC34B2C1)
              read_int('score', 0x610A90E7)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            read_list('tier_rewards', 0xEF13BB46).times do
              prepare_object
              read_reward('reward', 0x04B8F8FE)
              read_byte('tier', 0x39)
              assert_padding(3)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            read_list('tiers', 0x58902F22).times do
              prepare_object
              prepare_array('move_condition')
              4.times do
                prepare_object
                read_short('new_tier', 0xE324, signed: true)
                read_short('percent_to', 0x6DA5, signed: true)
                read_short('percent_from', 0x5C75, signed: true)
                assert_padding(2)
                finish
              end
              finish
              read_short('tier', 0xC476)
              assert_padding(6)
              finish
            end
            finish
            skip(0x01) # nbRound
            assert_bytes(7, 0x000000000000F9)
            finish
          end
          finish
        end
      end
    end
  end
end
