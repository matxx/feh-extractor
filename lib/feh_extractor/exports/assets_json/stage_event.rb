# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Special maps, Hero Battles and Rival Domains (`stage_event`).
      class StageEvent < Base
        include StageCommon

        FIELDS = [
          [:string, 'id_tag'], [:string, 'banner_id'], [:string, 'rd_tag'], [:string, 'rd_bonus'],
          [:string, '_unknown1'], [:read_avail, 'avail'], [:u32, 'sort_id1', 0xA2BDF0B7],
          [:u32, 'sort_id2', 0xFE6EF6B7],
          [:read_scenarios, 'scenarios'], [:u32, 'scenario_count', 0xFDBFB266], [:skip, 0x01],
          [:bool, 'rival_domains', 0x34], [:skip, 0x02],
        ].freeze

        def self.base_path = 'Common/SRPG/StageEvent/'

        def parse
          read_root_list(0xC84AFFA7BB739117) { read_fields(FIELDS) }
        end

        private

        def read_scenarios(key) = read_struct_array(key, overview_int(0x08, 0xFDBFB266), SCENARIO_FIELDS)
      end
    end
  end
end
