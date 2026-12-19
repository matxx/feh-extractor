# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Arena Assault map rotations (same layout as `DeliveryArenaMap`).
      class DeliverySequentialArenaMap < DeliveryArenaMap
        def self.base_path = 'Common/Delivery/SequentialArenaMap/'
      end
    end
  end
end
