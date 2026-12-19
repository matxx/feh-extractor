# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Arena bonus heroes (same layout as `DeliveryArenaMap`).
      class DeliveryArenaPerson < DeliveryArenaMap
        def self.base_path = 'Common/Delivery/ArenaPerson/'
        def self.keys = %w[hero_id active]
        def self.count_xor = 0x262E757BF8847E21
      end
    end
  end
end
