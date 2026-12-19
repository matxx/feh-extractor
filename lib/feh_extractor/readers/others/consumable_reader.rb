# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      class ConsumableReader < IReader
        KIND = { 0 => 'basic', 1 => 'evolved', 2 => 'limited' }.freeze

        def self.base_path = 'Common/SkyCastle/ConsumeItemData/'

        def parse
          nb = overview_long(0x08, 0x995D773A)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('use_convertion')
            read_string('sprite')
            read_avail('avail')
            insert('kind', KIND[get_int(0x5F139C3F)])
            skip(0x04) # Padding
            finish
          end
          finish
        end
      end
    end
  end
end
