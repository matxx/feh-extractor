# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Sacred Seals that can be forged.
      class SkillAccessoryCreatable < Base
        def self.base_path = 'Common/SRPG/SkillAccessoryCreatable/'

        def parse
          read_root_list(0x0605B9F01A117E27) { read_string('id_tag') }
        end
      end
    end
  end
end
