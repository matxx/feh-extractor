# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Story Chain Challenges (`sequential_trial_story`), with up to 3 lists of scenarios (one per difficulty).
      class SequentialTrialMainStory < Base
        include SequentialScenario

        FIELDS = [
          [:string, 'id_tag'], [:read_prerequisites, 'prerequisites'], [:u32, 'prereq_count', 0x092DFD01],
          [:skip, 0x04], [:read_avail, 'avail'], [:u8, 'is_paralogue', 0x86], [:skip, 0x07],
          [:u32, 'sort_id', 0x69CBCDC0], [:u8, 'book', 0x1B], [:skip, 0x03], [:read_lists, 'lists'],
        ].freeze

        def self.base_path = 'Common/SRPG/SequentialTrialMainStory/'

        def parse
          read_root_list(0xE7FD048635876CE5) { read_fields(FIELDS) }
        end

        private

        # 3 `{ sequential_scenario *list; uint32 count }`.
        def read_lists(key)
          prepare_array(key)
          3.times do
            prepare_object
            read_struct_array('list', overview_int(0x08, 0xE3B3C3EC), SequentialScenario::FIELDS)
            read_fields([[:u32, 'count', 0xE3B3C3EC], [:skip, 0x04]])
            finish
          end
          finish
        end
      end
    end
  end
end
