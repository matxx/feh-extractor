# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Accessories (`Common/DressAccessory/Data/`).
      class DressAccessoryData < Base
        # Since 8.9: two unknown bytes (not dumped) before `summoner`.
        FIELDS = [
          [:string, 'id_tag'], [:string, 'sprite'], [:u32, 'id_num', 0xF765AD9C], [:u32, 'sort_id', 0x0159B21D],
          [:u8, 'acc_type', 0xF6], [:skip, 0x02], [:bool, 'summoner', 0xF6], [:skip, 0x04],
        ].freeze

        def self.base_path = 'Common/DressAccessory/Data/'

        def parse
          read_root_list(0xDE4C6F0AB07E0E13) { read_fields(FIELDS) }
        end
      end
    end
  end
end
