# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as SDSReader.
      class SummonerDuelsSurvivalReader < SummonerDuelsReader
        def self.base_path = 'Common/SRPG/RealTimePvP/AdvancedRate/'
      end
    end
  end
end
