# frozen_string_literal: true

module FehExtractor
  module Readers
    module Units
      class ResplendentHeroReader < IReader
        def self.base_path = 'Common/SubscriptionCostume/'

        def parse
          nb = overview_int(0x08, 0x17E55C54)
          read_array
          nb.times do
            prepare_object
            read_long('num_id', 0xBFC98CB0CFDCD2D1)
            read_time('start', 0x91f9ebb0b4a90f77)
            read_time('end', 0x75dc9cc8b9ece87f)
            read_string('id_tag')
            finish
          end
          finish
        end
      end

      SubscriptionCostumeReader = ResplendentHeroReader
    end
  end
end
