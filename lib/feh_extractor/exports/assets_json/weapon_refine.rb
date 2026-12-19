# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Weapon refines (`weapon_refine_definition`): base and refined weapon, costs and reward.
      class WeaponRefine < Base
        RESOURCE_FIELDS = [[:u16, 'res_type', 0x439C], [:u16, 'count', 0x7444]].freeze

        def self.base_path = 'Common/SRPG/WeaponRefine/'

        def parse
          read_root_list(0x45162C00432CFD73) { read_refine }
        end

        private

        def read_refine
          read_fields([[:string, 'orig'], [:string, 'refined']])
          prepare_array('use')
          2.times { read_resource(nil) }
          finish
          read_resource('give')
          skip(0x04)
        end

        def read_resource(key)
          prepare_object(key)
          read_fields(RESOURCE_FIELDS)
          finish
        end
      end
    end
  end
end
