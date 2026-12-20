# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Accessory shop of Rest & Relaxation (`Common/DressAccessory/ShopData/`).
      #
      # `price_kind` (item kind of the price, not in HertzDevil's dumps) is 33 (R&R Affinity) in every file from 7.0 to
      # 11.0.
      class DressAccessoryShopData < Base
        include RewardPayload

        FIELDS = [
          [:string, 'id_tag'], [:string, 'reward_id'], [:read_reward, 'reward'], [:u32, 'payload_size', 0x58B8C4C2],
          [:u32, 'id_num', 0x1C5214A0], [:u32, 'price', 0x975C6D07], [:u32, 'price_kind', 0x37E08AFE],
        ].freeze

        def self.base_path = 'Common/DressAccessory/ShopData/'

        def parse
          read_root_list(0x948EEF2C71838C95) { read_fields(FIELDS) }
        end

        private

        def read_reward(key) = read_reward_payload(key, size_xor: 0x58B8C4C2)
      end
    end
  end
end
