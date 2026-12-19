# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Sacred Seals (`sacred_seal_definition`): upgrade chain and forging costs.
      class SkillAccessory < Base
        FIELDS = [
          [:string, 'id_tag'], [:string, 'next_seal'], [:string, 'prev_seal'],
          [:u16, 'ss_coin', 0xC540], [:u16, 'ss_badge_type', 0xD50F], [:u16, 'ss_badge', 0x8CEC],
          [:u16, 'ss_great_badge', 0xCCFF],
        ].freeze

        def self.base_path = 'Common/SRPG/SkillAccessory/'

        def parse
          read_root_list(0x166B3E4746A9D6D6) { read_fields(FIELDS) }
        end
      end
    end
  end
end
