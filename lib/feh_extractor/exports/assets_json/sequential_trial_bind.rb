# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Squad Assault (`sequential_trial_bind`).
      class SequentialTrialBind < Base
        include SequentialScenario

        FIELDS = [
          [:string, 'id_tag'], [:read_prerequisites, 'prerequisites'], [:u32, 'prereq_count', 0x092DFD01],
          [:skip, 0x04], [:read_avail, 'avail'], [:opt_u32, '_unknown1', 0xC9ABD7B5], [:u32, 'sort_id', 0x493928EF],
          [:read_sequential_scenario, 'scenario'],
        ].freeze

        def self.base_path = 'Common/SRPG/SequentialTrialBind/'

        def parse
          read_root_list(0xC83DA1C1EF4B70D1) { read_fields(FIELDS) }
        end
      end
    end
  end
end
