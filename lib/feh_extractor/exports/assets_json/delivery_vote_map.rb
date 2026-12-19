# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Voting Gauntlet map lists (same layout as `DeliveryArenaMap`).
      class DeliveryVoteMap < DeliveryArenaMap
        def self.base_path = 'Common/Delivery/VoteMap/'
      end
    end
  end
end
