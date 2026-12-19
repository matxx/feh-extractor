# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as SDReader.
      class SummonerDuelsReader < IReader
        def self.base_path = 'Common/SRPG/RealTimePvP/Fave/'

        def parse
          nb = overview_long(0x08, 0x5C24DEA5CC489268)
          read_array
          nb.times do
            prepare_object # 0x70
            read_string('id_tag')
            read_avail('avail')
            skip(0x20) # Unknown pointers (see the Python version for the partial structure)
            read_list('tier_rewards', 0x1EEA0687).times do
              prepare_object
              read_reward('reward', 0xE8DD3CF9)
              read_int('tier', 0xD200E204)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            read_list('rank_rewards', 0x591810F7).times do
              prepare_object
              read_reward('reward', 0x785F977F)
              read_int('rank_hi', 0x0D70C748)
              read_int('rank_lo', 0xDBDDF690, signed: true)
              assert_padding(4)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            skip(0x10)
            finish
          end
          finish
        end
      end
    end
  end
end
