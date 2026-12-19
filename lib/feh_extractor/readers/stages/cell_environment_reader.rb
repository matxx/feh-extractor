# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as BattleBgReader.
      class CellEnvironmentReader < IReader
        def self.base_path = 'Common/SRPG/BattleBg/'

        def parse
          nb = overview_long(0x08, 0x3926EEACBF6214E0)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag', [0])

            i = get_long
            i, @i = @i, i
            TerrainReader::CATEGORY.each do |cat|
              read_object(cat)
              read_string('background', [0])
              read_string('walking_sound', [0])
              finish
            end
            @i = i

            finish
          end
          finish
        end
      end
    end
  end
end
