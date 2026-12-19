# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Skill conditions (`skill_limit`): hashed condition names and their internal ids.
      class SkillLimit < Base
        FIELDS = [[:string, 'id_tag'], [:u32, 'value', 0xD634AE66], [:skip, 0x04]].freeze

        def self.base_path = 'Common/SRPG/SkillLimit/'

        def parse
          read_root_list(0xDF7CD7FA9113A32F) { read_fields(FIELDS) }
        end
      end
    end
  end
end
