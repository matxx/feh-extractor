# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      class AccessoryAideDataReader < IReader
        def self.base_path = 'Common/DressAccessory/TamerData/'

        def parse
          nb = overview_long(0x08, 0x4D456A353BA30E65)
          read_array
          nb.times do
            prepare_object
            read_string('unit_id')
            read_string('accessory_id')
            finish
          end
          finish
        end
      end
    end
  end
end
