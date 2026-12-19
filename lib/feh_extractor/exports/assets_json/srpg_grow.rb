# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Growth vectors of `Common/SRPG/Grow`: for each growth amount, 64 bit vectors whose n-th bit tells whether a
      # stat increases at level n. The file has no vectors for a growth amount of 0: like HertzDevil's dumps, they are
      # dumped as a first row of zeros.
      class SrpgGrow < Base
        VECTORS = 64
        XOR = 0xA81E0F1D0CBBE60C

        def self.base_path = 'Common/SRPG/'
        def self.file_pattern = 'Grow'

        def parse
          rows = (self.class.uint(header, 0x04, 4) - overview_long) / (0x08 * VECTORS)
          read_array
          insert(nil, Array.new(VECTORS, 0))
          rows.times do
            prepare_array
            VECTORS.times { read_long(nil, XOR) }
            finish
          end
          finish
        end
      end
    end
  end
end
