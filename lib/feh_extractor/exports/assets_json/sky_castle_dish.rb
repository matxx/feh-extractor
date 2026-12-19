# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Dishes of the Rest & Relaxation cooking event (`Common/SkyCastle/HolidayEventData/Dish/`).
      class SkyCastleDish < Base
        FIELDS = [
          [:string, 'id_tag'], [:read_ingredients, 'ingredients'], [:u32, 'id_num', 0x42547FD3],
          [:u32, 'ingredient_count', 0x18F0D343],
        ].freeze

        def self.base_path = 'Common/SkyCastle/HolidayEventData/Dish/'

        def parse
          read_root_list(0x00608CF0) { read_fields(FIELDS) }
        end

        private

        # 4 ingredient ids (nil when unused).
        def read_ingredients(key)
          prepare_array(key)
          4.times { read_string }
          finish
        end
      end
    end
  end
end
