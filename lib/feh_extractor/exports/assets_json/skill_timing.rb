# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Skill activation timings (`skill_timing`): hashed timing names and their internal ids.
      class SkillTiming < Base
        FIELDS = [[:string, 'id_tag'], [:u32, 'value', 0xD03373D7], [:skip, 0x04]].freeze

        def self.base_path = 'Common/SRPG/SkillTiming/'

        def parse
          read_root_list(0x3E41121CB7CF990B) { read_fields(FIELDS) }
        end
      end
    end
  end
end
