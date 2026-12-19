# frozen_string_literal: true

module FehExtractor
  module Readers
    module Skills
      class SkillTimingReader < IReader
        def self.base_path = 'Common/SRPG/SkillTiming/'

        def parse
          nb = overview_long(0x08, 0x3E41121CB7CF990B)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_int('value', 0xD03373D7)
            assert_padding(4)
            finish
          end
          finish
        end
      end
    end
  end
end
