# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as SDRReader.
      class SummonerDuelsRankedReader < SummonerDuelsReader
        def self.base_path = 'Common/SRPG/RealTimePvP/Rate/'
      end
    end
  end
end
