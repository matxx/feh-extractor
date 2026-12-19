# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Heroic Grail heroes (`Common/HolyGrail/`).
      class HolyGrail < Base
        include RewardPayload

        FIELDS = [
          [:u32, 'id_num', 0x741992DD], [:u32, 'max_count', 0x4C126EEC], [:u32, 'payload_size', 0xFD8AFA10],
          [:skip, 0x04], [:read_costs, 'costs'], [:read_reward, 'reward'],
        ].freeze

        def self.base_path = 'Common/HolyGrail/'

        def parse
          read_root_list(0x3F11F28E5E7AE52E) { read_fields(FIELDS) }
        end

        private

        # Pointer to `max_count` costs.
        def read_costs(key)
          count = overview_int(-0x0C, 0x4C126EEC)
          read_array(key)
          count.times { read_int(nil, 0x99406931) }
          finish
        end

        def read_reward(key) = read_reward_payload(key, size_off: -0x10, size_xor: 0xFD8AFA10)
      end
    end
  end
end
