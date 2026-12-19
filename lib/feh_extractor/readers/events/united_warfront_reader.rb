# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as UWReader or CoopTrialReader.
      class UnitedWarfrontReader < IReader
        def self.base_path = 'Common/CoopTrial/'

        def read_rewards(key, count, xor)
          read_array(key)
          count.times do
            prepare_object
            read_reward('reward', xor)
            assert_padding(0x04)
            prepare_array('reward_ids')
            3.times { read_string }
            finish
            finish
          end
          finish
        end

        def parse
          nb = overview_long(0x08, 0x20156DC9)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            n_diff = overview_int(0x4C, 0xCE2DB314)
            read_array('stages')
            5.times do
              prepare_object
              read_string('map_id')
              read_string('unit_id')
              read_object('maps')
              arr_ptr = get_long
              n_diff.times do |i|
                o = Stages::StageReader.new(@buff, arr_ptr + (i * 0x78)).object
                insert(o['diff'], o)
              end
              finish
              finish
            end
            finish
            read_array('_obj2')
            n_diff.times do
              prepare_object
              insert('diff', Tool::Globals::DIFFICULTIES[get_int(0xECE3DEF9)])
              read_bool('altered_data', 0xB0)
              assert_padding(0x03)
              finish
            end
            finish
            read_rewards('clear_rewards', 1, 0xDF0FEECD)
            read_rewards('stage_rewards', 5 * n_diff, 0x7DEE74A6)
            read_avail('avail')
            assert_bytes(0x04, 0xD087BA10, '&_nStages[0:4]')
            skip(0x01) # nDiff
            assert_bytes(0x07, 0xB2A75BDACE2DB3, '&nDiffs[1:8]')
            assert_bytes(0x04, 0x90B10F7A, '&nDiffs[8,12]')
            assert_bytes(0x04, 0x8F5BCD74, '&nDiffs[12:16]')
            assert_bytes(0x04, 0x45CBD9F0, '&nDiffs[16:20]')
            finish
          end
          finish
        end
      end
    end
  end
end
