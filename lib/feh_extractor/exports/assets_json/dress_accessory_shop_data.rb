# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Accessory shop of Rest & Relaxation (`Common/DressAccessory/ShopData/`).
      #
      # `price_kind` (item kind of the price) is 33 (R&R Affinity) in every file from 7.0 to 11.0. HertzDevil never
      # dumped it: it is left out before v0800a so the book-7 dumps stay identical to his.
      class DressAccessoryShopData < Base
        include RewardPayload

        FIELDS = [
          [:string, 'id_tag'], [:string, 'reward_id'], [:read_reward, 'reward'], [:u32, 'payload_size', 0x58B8C4C2],
          [:u32, 'id_num', 0x1C5214A0], [:u32, 'price', 0x975C6D07], [:read_price_kind, 'price_kind'],
        ].freeze

        def self.base_path = 'Common/DressAccessory/ShopData/'

        def parse
          read_root_list(0x948EEF2C71838C95) { read_fields(FIELDS) }
        end

        private

        def read_price_kind(key)
          AssetsJson.before?('0800a') ? skip(0x04) : read_int(key, 0x37E08AFE)
        end

        def read_reward(key) = read_reward_payload(key, size_xor: 0x58B8C4C2)
      end
    end
  end
end
