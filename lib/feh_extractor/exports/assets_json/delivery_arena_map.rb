# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Arena map rotations: map ids with their availability. Parent of the other delivery lists of the same layout.
      class DeliveryArenaMap < Base
        AVAIL_FIELDS = [
          [:time, 'start', 0xDC0DA236C537F660], [:time, 'finish', 0xC8AD692AFABD56E9],
          [:i64, 'avail_sec', 0x7311F0404108A6E0], [:i64, 'cycle_sec', 0x6B227EC9D51B5721],
        ].freeze

        def self.base_path = 'Common/Delivery/ArenaMap/'

        # Key of the string and of the availability of each entry.
        def self.keys = %w[map_id avail]

        # XOR of the entry count.
        def self.count_xor = 0x3C9184FEAB25A040

        def parse
          id_key, avail_key = self.class.keys
          read_root_list(self.class.count_xor) do
            read_fields([[:string, id_key], [:read_avail_fields, avail_key], [:skip, 0x08]])
          end
        end

        private

        def read_avail_fields(key)
          prepare_object(key)
          read_fields(AVAIL_FIELDS)
          finish
        end
      end
    end
  end
end
