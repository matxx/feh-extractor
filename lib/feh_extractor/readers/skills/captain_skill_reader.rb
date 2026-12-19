# frozen_string_literal: true

module FehExtractor
  module Readers
    module Skills
      class CaptainSkillReader < IReader
        def self.base_path = 'Common/SRPG/RealTimePvP/CaptainSkill/'

        def parse
          nb = overview_long(0x08, 0xB77037ED6EBCEC56)
          read_array
          nb.times do
            prepare_object # 0x58
            read_string('id_tag')
            prepare_array('_unknow')
            2.times do
              prepare_object
              read_stat('stats1')
              read_int('_int1', 0xD5B40BF1, signed: true)
              read_short('_int2', 0xCC79)
              read_byte('_int3', 0xE0)
              read_byte('_int4', 0xA6)
              read_byte('_int5', 0x2B)
              read_byte('_int6', 0x66)
              read_byte('_int7', 0x27)
              read_byte('_int8', 0xCB)
              assert_padding(4)
              finish
            end
            finish
            read_int('num_id', 0x54DC7C40)
            read_int('_int6', 0xC3D1B4BF)
            read_int('icon_id', 0x7B344922)
            assert_padding(4)
            finish
          end
          finish
        end
      end
    end
  end
end
