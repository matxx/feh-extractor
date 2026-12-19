# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as MSStructureReader or MjolnirFacilityDataReader.
      class MechanismReader < IReader
        def self.base_path = 'Common/Mjolnir/FacilityData/'

        def parse
          nb = overview_int(0x08, 0xC6AC9C0F)
          read_array
          nb.times do
            prepare_object # 0x80
            read_string('id_tag')
            read_string('sprite')
            read_string('broken_sprite')
            read_string('_unknow1')
            read_string('next')
            read_string('prev')
            skip(0x24)
            read_int('level', 0xc54d1c6e)
            skip(0x26)
            assert_padding(0x02)
            finish
          end
          finish
        end
      end
    end
  end
end
