# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Celestial Stone shops (`Common/HeavenlyShootingStarShop/`).
      class HeavenlyShootingStarShop < Base
        include RewardPayload

        AVAIL_FIELDS = [
          [:time, 'start', 0xDC0DA236C537F660], [:time, 'finish', 0xC8AD692AFABD56E9],
          [:i64, 'avail_sec', 0x7311F0404108A6E0], [:i64, 'cycle_sec', 0x6B227EC9D51B5721], [:skip, 0x08],
        ].freeze
        FIELDS = [
          [:string, 'currency'], [:read_avail_fields, 'avail'], [:read_entries, 'entries'],
          [:u32, 'entry_count', 0x2D089F09], [:skip, 0x04],
        ].freeze
        ENTRY_FIELDS = [
          [:read_reward, 'reward'], [:u32, 'payload_size', 0x2B8A8BD4], [:u16, 'cost', 0xE147],
          [:u16, 'max_count', 0x1548],
        ].freeze

        def self.base_path = 'Common/HeavenlyShootingStarShop/'

        def parse
          read_root_list(0x4C642BB6) { read_fields(FIELDS) }
        end

        private

        def read_avail_fields(key)
          prepare_object(key)
          read_fields(AVAIL_FIELDS)
          finish
        end

        def read_entries(key)
          count = overview_int(0x08, 0x2D089F09)
          read_array(key)
          count.times do
            prepare_object
            read_fields(ENTRY_FIELDS)
            finish
          end
          finish
        end

        def read_reward(key) = read_reward_payload(key, size_xor: 0x2B8A8BD4)
      end
    end
  end
end
