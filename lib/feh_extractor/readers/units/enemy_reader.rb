# frozen_string_literal: true

module FehExtractor
  module Readers
    module Units
      class EnemyReader < IReader
        def self.base_path = 'Common/SRPG/Enemy/'

        def parse
          nb = overview_long(0x08, 0x62ca95119cc5345c)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('character_file')
            read_string('face_folder')
            read_string('unit_folder')
            prepare_object('skills')
            read_string('weapon')
            read_string('assist1')
            read_string('assist2')
            read_string('special')
            finish
            read_time('timestamp', 0xBDC1E742E9B6489B)
            read_int('num_id', 0x422f41d4)
            skip(0x04) # is_kiran (0x6D154FF7)
            read_byte('weapon', 0xe4)
            read_byte('magic', 0x81)
            read_byte('move', 0x0d)
            skip(0x01) # random_allowed (0xc4)
            read_bool('generic', 0x6B)
            read_bool('refresher', 0x2A)
            read_bool('enemy', 0x13)
            skip(0x01) # padding
            read_stat('base_stats')
            read_stat('growth_rates')
            finish
          end
          finish
        end
      end
    end
  end
end
