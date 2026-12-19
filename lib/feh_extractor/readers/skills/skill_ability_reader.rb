# frozen_string_literal: true

module FehExtractor
  module Readers
    module Skills
      class SkillAbilityReader < IReader
        def self.base_path = 'Common/SRPG/SkillAbility/'

        def parse
          nb = overview_long(0x08, 0xC0C3644922CF90AB)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_int('value', 0xA407EF30)
            assert_padding(4)
            finish
          end
          finish
        end
      end
    end
  end
end
