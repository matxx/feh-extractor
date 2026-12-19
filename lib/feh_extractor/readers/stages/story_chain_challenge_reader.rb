# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as CCSReader or SequentialTrialMainStoryReader.
      class StoryChainChallengeReader < ChainChallengeReader
        def self.base_path = 'Common/SRPG/SequentialTrialMainStory/'
      end
    end
  end
end
