# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as ParalogueReader or StageScenarioReader.
      class StoryMapReader < IReader
        def self.base_path = 'Common/SRPG/StageScenario/'

        def parse
          nb = overview_long(0x08, 0x575328d11a57cb1D)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            insert('url_ids', Array.new(2) { get_string })
            read_avail('avail')
            read_int('sort_id', 0x3983F63D)
            read_int('num_id', 0xB8884244)
            read_bool('paralogue', 0xB6)
            skip(0x05) # 0xFD3E451AEC
            read_byte('book', 0x29)
            skip(0x01) # padding
            count = overview_int(8, 0x092DFD01)

            # Actually, 3 objects with the following block.
            # Reading only the first here because of redundancy
            read_array('required')
            count.times { read_string }
            finish
            skip(0x04) # required count
            skip(0x04) # padding
            count = overview_int(0x10, 0x2F416DFF)
            read_array('maps')
            count.times do |i|
              # The only non-redundant elements. Therefore moving the object here
              prepare_object
              3.times do |j|
                arr_ptr = overview_long(@stack[-2][1] - 0x08 + (j * 0x28) - @i)
                next if arr_ptr.zero?

                stage = StageReader.new(@buff, arr_ptr + (i * 0x78)).object
                insert(stage['diff'], stage)
              end
              finish
            end
            finish
            skip(0x08) # array of count sbyte(0x2E) (0/-1)
            skip(0x04) # maps count
            skip(0x01) # 0xC4 (isParalogue)
            skip(0x03) # padding

            skip(0x50) # The previous block repeated twice
            finish
          end
          finish
        end
      end
    end
  end
end
