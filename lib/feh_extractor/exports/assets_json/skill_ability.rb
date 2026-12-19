# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Skill effects (`skill_ability`): hashed effect names and their internal ids.
      class SkillAbility < Base
        FIELDS = [[:string, 'id_tag'], [:u32, 'value', 0xA407EF30], [:skip, 0x04]].freeze

        def self.base_path = 'Common/SRPG/SkillAbility/'

        def parse
          read_root_list(0xC0C3644922CF90AB) { read_fields(FIELDS) }
        end
      end
    end
  end
end
