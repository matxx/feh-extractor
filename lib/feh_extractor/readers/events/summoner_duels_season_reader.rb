# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as SDSeasonReader.
      class SummonerDuelsSeasonReader < IReader
        def self.base_path = 'Common/SRPG/RealTimePvP/Stage/'

        def parse
          nb = overview_long(0x08, 0x47A2B2C786EA31FA)
          read_array
          nb.times do
            prepare_object # 0x58
            read_string('id_tag')
            read_avail('avail')
            read_string('fixed_map_id')
            count = overview_byte(0x18, 0x67)
            read_array('random_map_ids')
            count.times { read_string }
            finish
            count = overview_byte(0x11, 0x42)
            read_array('captain_skills')
            count.times { read_int(nil, 0x7EC25F4B) }
            finish
            count = overview_byte(0x0A, 0x5F)
            read_array('bonus_units')
            count.times { read_string }
            finish
            skip(0x03) # counts x3
            skip(0x05) # padding
            finish
          end
          finish
        end
      end
    end
  end
end
