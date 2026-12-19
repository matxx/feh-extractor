# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Blessed Gardens (`blessing_garden`). `_unknown1` (always 0, left out like the other unknown zeros) is a guessed
      # name.
      class BlessingGarden < Base
        include SequentialScenario

        FIELDS = [
          [:string, 'id_tag'], [:read_prerequisites, 'prerequisites'], [:u32, 'prereq_count', 0x092DFD01],
          [:skip, 0x04], [:read_avail, 'avail'], [:opt_u32, '_unknown1', 0xA07EB690], [:u32, 'sort_id', 0x86AB0591],
          [:u32, 'season', 0xE66B5B80], [:skip, 0x04], [:read_sequential_scenario, 'scenario'],
        ].freeze

        def self.base_path = 'Common/SRPG/BlessingGarden/'

        def parse
          read_root_list(0xDBBCAFADD8195CDD) { read_fields(FIELDS) }
        end
      end
    end
  end
end
