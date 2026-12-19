# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as CCPReader or SequentialTrialSideStoryReader.
      class ParalogueChainChallengeReader < ChainChallengeReader
        def self.base_path = 'Common/SRPG/SequentialTrialSideStory/'
      end
    end
  end
end
