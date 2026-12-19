# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Combat Manual shops (`Common/StockShop/`). `prerequisite` is the JSON path of another
      # target of the file, like `$[0].targets[1]`.
      class StockShop < Base
        include RewardPayload

        SHOP_SIZE = 0x48
        TARGET_SIZE = 0x18
        AVAIL_FIELDS = [
          [:time, 'start', 0xDC0DA236C537F660], [:time, 'finish', 0xC8AD692AFABD56E9],
          [:i64, 'avail_sec', 0x7311F0404108A6E0], [:i64, 'cycle_sec', 0x6B227EC9D51B5721], [:skip, 0x08],
        ].freeze
        FIELDS = [
          [:string, 'currency'], [:string, 'currency2'], [:read_avail_fields, 'avail'], [:read_targets, 'targets'],
          [:u32, 'target_count', 0x2D089F09], [:bool, 'is_permanent', 0xC1], [:u8, 'part', 0x7F], [:skip, 0x02],
        ].freeze
        TARGET_FIELDS = [
          [:read_reward, 'reward'], [:read_prerequisite, 'prerequisite'], [:u32, 'payload_size', 0x2B8A8BD4],
          [:u32, 'cost', 0x1549E147],
        ].freeze

        def self.base_path = 'Common/StockShop/'

        def parse
          index_targets
          read_root_list(0x4C642BB6) { read_fields(FIELDS) }
        end

        private

        # { offset of a target => its JSON path }
        def index_targets
          @targets = {}
          shops = overview_long(0x00)
          overview_long(0x08, 0x4C642BB6).times { |shop| index_shop_targets(shop, shops + (SHOP_SIZE * shop)) }
        end

        def index_shop_targets(shop, base)
          list = self.class.uint(@buff, base + 0x38, 8)
          count = self.class.uint(@buff, base + 0x40, 4) ^ 0x2D089F09
          count.times { |i| @targets[list + (TARGET_SIZE * i)] = "$[#{shop}].targets[#{i}]" }
        end

        def read_avail_fields(key)
          prepare_object(key)
          read_fields(AVAIL_FIELDS)
          finish
        end

        def read_targets(key)
          count = overview_int(0x08, 0x2D089F09)
          read_array(key)
          count.times do
            prepare_object
            read_fields(TARGET_FIELDS)
            finish
          end
          finish
        end

        def read_reward(key) = read_reward_payload(key, size_off: 0x10, size_xor: 0x2B8A8BD4)

        def read_prerequisite(key)
          offset = get_long
          insert(key, offset.zero? ? nil : @targets[offset])
        end
      end
    end
  end
end
