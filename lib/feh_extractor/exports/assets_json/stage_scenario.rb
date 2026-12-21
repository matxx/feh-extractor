# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Story chapters and Paralogues (`stage_scenario_list`), each with up to 3 map lists (one per difficulty).
      #
      # `sort_offset` (since book 11; `_unknown2` before, unsigned) is added to `sort_id` to place a chapter in the
      # Paralogues list, sorted by decreasing `sort_id`: only Xenologue 1 (`CXX01`) has one, -10, which puts it below
      # Paralogue 1 (`CX000`) instead of between Paralogues 2 and 3. FehWikiBot names it `sort_id`, and `sort_id`
      # `num_id`.
      class StageScenario < Base
        include StageCommon

        FIELDS = [
          [:string, 'id_tag'], [:string, '_unknown5'], [:string, 'after_url'], [:read_avail, 'avail'],
          [:opt_i32, 'sort_offset', 0x3983F63D], [:u32, 'sort_id', 0xB8884244], [:u8, 'is_paralogue', 0xB6],
          [:skip, 0x03], [:opt_u8, '_unknown3', 0x3E], [:opt_u8, '_unknown4', 0xFD], [:u8, 'book', 0x29], [:skip, 0x01],
          [:read_maps, 'maps'],
        ].freeze
        MAP_FIELDS = [
          [:read_prerequisites, 'prerequisites'], [:u32, 'prereq_count', 0x092DFD01], [:skip, 0x04],
          [:read_map_scenarios, 'scenarios'], [:read_flags, 'flags'], [:u32, 'scenario_count', 0x2F416DFF],
          [:bool, 'is_paralogue', 0xC4], [:skip, 0x03],
        ].freeze

        def self.base_path = 'Common/SRPG/StageScenario/'

        def parse
          read_root_list(0x575328D11A57CB1D) { read_fields(FIELDS) }
        end

        private

        def read_maps(key)
          prepare_array(key)
          3.times do
            prepare_object
            read_fields(MAP_FIELDS)
            finish
          end
          finish
        end

        def read_map_scenarios(key) = read_struct_array(key, overview_int(0x10, 0x2F416DFF), SCENARIO_FIELDS)

        # Pointer to `scenario_count` signed bytes.
        def read_flags(key)
          count = overview_int(0x08, 0x2F416DFF)
          read_array(key)
          count.times { read_byte(nil, 0x2E, signed: true) }
          finish
        end
      end
    end
  end
end
