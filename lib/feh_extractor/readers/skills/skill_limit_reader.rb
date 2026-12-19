# frozen_string_literal: true

module FehExtractor
  module Readers
    module Skills
      class SkillLimitReader < IReader
        def self.base_path = 'Common/SRPG/SkillLimit/'

        def parse
          nb = overview_long(0x08, 0xDF7CD7FA9113A32F)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_int('value', 0xD634AE66)
            assert_padding(4)
            finish
          end
          finish
        end
      end
    end
  end
end
