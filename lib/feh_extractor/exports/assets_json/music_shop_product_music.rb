# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Concert Hall music (`Common/MusicShop/ProductMusic/`).
      class MusicShopProductMusic < Base
        include RewardPayload

        FIELDS = [
          [:string, 'id_tag'], [:string, 'reward_id'], [:read_reward, 'reward'], [:u32, 'payload_size', 0x9B2E2FEA],
          [:u32, 'id_num', 0xADD38491], [:u32, 'game', 0xA8B4FB56], [:i32, 'cost', 0x4876D710],
        ].freeze

        def self.base_path = 'Common/MusicShop/ProductMusic/'

        def parse
          read_root_list(0x5C8B0FBC3932FF7B) { read_fields(FIELDS) }
        end

        private

        def read_reward(key) = read_reward_payload(key, size_xor: 0x9B2E2FEA)
      end
    end
  end
end
