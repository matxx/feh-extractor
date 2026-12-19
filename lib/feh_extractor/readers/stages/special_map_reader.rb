# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as HeroBattleReader, RivalDomainsReader or StageEventReader.
      class SpecialMapReader < IReader
        def self.base_path = 'Common/SRPG/StageEvent/'

        def parse
          nb = overview_long(0x08, 0xC84AFFA7BB739117)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('banner_id')
            skip(0x08) # str ('V1'/None)
            read_string('rd_bonus')
            skip(0x08) # str (None)
            read_avail('avail')
            read_int('sort_id', 0xA2BDF0B7)
            read_int('num_id', 0xFE6EF6B7)
            count = overview_int(0x08, 0xFDBFB266)
            read_array('maps')
            count.times do
              insert(nil, StageReader.new(@buff, @i).object)
              skip(0x078)
            end
            finish
            skip(0x04) # count
            skip(0x01) # 0x36
            read_bool('rival_domain', 0x34)
            skip(0x02) # padding
            finish
          end
          finish
        end
      end
    end
  end
end
