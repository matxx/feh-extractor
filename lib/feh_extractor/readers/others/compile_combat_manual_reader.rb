# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      # Also known as StockShopReader.
      class CompileCombatManualReader < IReader
        def self.base_path = 'Common/StockShop/'

        def parse
          nb = overview_long(0x08, 0x4C642BB6)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('currency')
            read_avail('avail')
            count = overview_int(0x08, 0x2D089F09)
            read_array('targets')
            ptrs = []
            count.times do
              prepare_object
              ptrs << @i
              read_reward('reward', 0x2B8A8BD4, 16)
              prev_off = get_long
              insert('prev_idx', ptrs.index(prev_off))
              skip(0x04) # payload
              read_int('cost', 0x1549E147)
              finish
            end
            finish
            skip(0x04) # count
            read_bool('limited', 0xC0)
            read_byte('part', 0x7F)
            assert_padding(2)
            finish
          end
          finish
        end
      end
    end
  end
end
