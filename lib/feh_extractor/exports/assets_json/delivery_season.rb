# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Weekly seasons (`Delivery/Season.bin`): a count followed by the season entries, with no pointer.
      class DeliverySeason < Base
        FIELDS = [
          [:time, 'start', 0x98EF923C4DA119B2], [:time, 'finish', 0xFB92ACA910E668EC],
          [:read_pair, ['seasons', 0xFAE01350]], [:read_pair, ['_unknown1', 0x6DC05A3D]],
          [:read_pair, ['aether_seasons', 0xC8190EA5]],
        ].freeze

        def self.base_path = 'Common/Delivery/'
        def self.file_pattern = 'Season'

        def parse
          prepare_array
          get_long.times do
            prepare_object
            read_fields(FIELDS)
            finish
          end
          finish
        end

        private

        # Two uint32 XORed with the same key.
        def read_pair((key, xor))
          prepare_array(key)
          2.times { read_int(nil, xor) }
          finish
        end
      end
    end
  end
end
