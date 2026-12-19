# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as AABReader or AutoCoopReader.
      class AffinityAutoBattlesReader < IReader
        def self.base_path = 'Common/AutoCoop/'

        def parse
          nb = overview_long(0x08, 0x747094F0BFBE7E38)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('map_id')
            read_array('rewards')
            10.times do
              prepare_object
              read_reward('reward', 0x4A0E84C3)
              read_int('score', 0x46965D28)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            read_array('stages')
            3.times do
              prepare_object
              read_int('diff', 0x32C4A2FF)
              read_int('base_score', 0xDC95390F)
              read_int('rarity', 0x7B2B5CC2)
              read_int('level', 0x26B85FAE)
              assert_bytes(0x08, 0xA8F9D1B3E9293058, 'extra')
              finish
            end
            finish
            assert_bytes(0x10, 0xA7BE5310ABCA4C44F16F2B02ECA0000E, 'block1')
            2.times { assert_bytes(0x10, 0x00000000CE381B856F4162ACC24EFDEB, 'block2') }
            2.times { assert_bytes(0x08, 0x66E55F3C841AA60A, 'block3') }
            assert_bytes(0x04, 0xAE23FD90, 'int1')
            assert_padding(0x04)
            read_array('daily_rewards')
            6.times do
              prepare_object
              read_reward('reward', 0x33287F60)
              assert_padding(0x04)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            assert_bytes(0x04, 0x35F7601C, 'int2')
            assert_padding(0x04)
            read_avail('avail')
            assert_bytes(0x08, 0x641861218D8C2487, 'block4')
            read_mask('entries', 3, 0xA04C3F)
            assert_bytes(0x05, 0x20BE28C5E8, 'block5')
            finish
          end
          finish
        end
      end
    end
  end
end
