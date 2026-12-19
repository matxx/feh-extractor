# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as SAReader or SequentialTrialBindReader.
      class SquadAssaultReader < IReader
        def self.base_path = 'Common/SRPG/SequentialTrialBind/'

        def parse
          nb = overview_long(0x08, 0xC83DA1C1EF4B70D1)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            count = overview_int(0x08, 0x092DFD01)
            read_array('required')
            count.times { read_string }
            finish
            skip(0x04) # count
            assert_padding(4)
            read_avail('avail')
            assert_bytes(4, 0xC9ABD7B5)
            read_int('sort_id', 0x493928EF)
            insert('stage', MultiStageReader.new(@buff, get_long).object)
            finish
          end
          finish
        end
      end
    end
  end
end
