# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as TDReader or StagePuzzleReader.
      class TacticsDrillsReader < IReader
        TYPE = ['Basics', 'Skill Studies', 'Grandmaster'].freeze

        def self.base_path = 'Common/SRPG/StagePuzzle/'

        def parse
          nb = overview_long(0x08, 0x07c8525a8f13c8558)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_avail('avail')
            read_int('sort_id', 0xBF35E827)
            read_int('num_id', 0xF6336EB6)
            insert('type', TYPE[get_int(0xF2103821)])
            skip(0x04) # padding
            insert('map', StageReader.new(@buff, get_long).object)
            finish
          end
          finish
        end
      end
    end
  end
end
