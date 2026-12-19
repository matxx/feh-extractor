# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      class ChainChallengeReader < IReader
        def parse
          nb = overview_long(0x08, 0xE7FD048635876CE5)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            count = overview_int(0x08, 0x092DFD01)
            read_array('required')
            count.times { read_string }
            finish
            skip(0x04) # reqs count
            assert_padding(4)
            read_avail('avail')
            read_bool('is_paralogue', 0x86)
            assert_bytes(7, 0xD72A9037E824AC)
            read_int('sort_id', 0x69CBCDC0)
            read_byte('book', 0x1B)
            assert_padding(3)
            # Modifying the order
            count = overview_int(0x08, 0xE3B3C3EC)
            stages = Array.new(count) { {} }
            3.times do
              read_pointer
              count.times do |i|
                reader = MultiStageReader.new(@buff, @i)
                stage = reader.object
                stages[i][stage['diff']] = stage
                @i = reader.i
              end
              finish
              skip(0x04) # count
              assert_padding(4)
            end
            insert('stages', stages)
            finish
          end
          finish
        end
      end
    end
  end
end
