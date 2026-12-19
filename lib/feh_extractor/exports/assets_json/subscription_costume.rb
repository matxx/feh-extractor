# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Resplendent Heroes (`Common/SubscriptionCostume/`).
      class SubscriptionCostume < Base
        FIELDS = [
          [:u64, 'id_num', 0xBFC98CB0CFDCD2D1], [:time, 'avail_start', 0x91F9EBB0B4A90F77],
          [:time, 'avail_finish', 0x75DC9CC8B9ECE87F], [:string, 'hero_id'],
        ].freeze

        def self.base_path = 'Common/SubscriptionCostume/'

        def parse
          read_root_list(0x17E55C54) { read_fields(FIELDS) }
        end
      end
    end
  end
end
