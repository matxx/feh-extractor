# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      # Also known as AccessoryShopData.
      class AccessoryPurchaseDataReader < IReader
        def self.base_path = 'Common/DressAccessory/ShopData/'

        def parse
          nb = overview_long(0x08, 0x948EEF2C71838C95)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('purchase_id')
            read_reward('granted', 0x58B8C4C2)
            read_int('num_id', 0x1C5214A0)
            prepare_object('required')
            read_int('count', 0x975C6D07)
            kind = Tool::Globals::ITEM_KIND[get_int(0x37E08AFE)]
            insert('kind', kind || "Unknow (#{overview_int(-0x04, 0x37E08AFE)})")
            finish
            finish
          end
          finish
        end
      end
    end
  end
end
