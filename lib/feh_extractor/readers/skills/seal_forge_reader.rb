# frozen_string_literal: true

module FehExtractor
  module Readers
    module Skills
      # Also known as SkillAccessoryCreatableReader.
      class SealForgeReader < IReader
        def self.base_path = 'Common/SRPG/SkillAccessoryCreatable/'

        def parse
          nb = overview_long(0x08, 0x0605B9F01A117E27)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            finish
          end
          finish
        end
      end
    end
  end
end
