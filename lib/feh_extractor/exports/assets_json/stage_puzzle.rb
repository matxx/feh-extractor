# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Tactics Drills (`stage_puzzle`).
      class StagePuzzle < Base
        include StageCommon

        FIELDS = [
          [:string, 'id_tag'], [:read_avail, 'avail'], [:u32, 'sort_id1', 0xBF35E827], [:u32, 'sort_id2', 0xF6336EB6],
          [:u32, 'difficulty', 0xF2103821], [:skip, 0x04], [:read_scenario, 'scenario'],
        ].freeze

        def self.base_path = 'Common/SRPG/StagePuzzle/'

        def parse
          read_root_list(0x7C8525A8F13C8558) { read_fields(FIELDS) }
        end
      end
    end
  end
end
