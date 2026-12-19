# frozen_string_literal: true

module FehExtractor
  module Readers
    module Skills
      # Also known as WeaponRefineReader.
      class RefineryReader < IReader
        KIND = { 0 => '', 1 => Tool::Globals::ITEM_KIND[19], 2 => Tool::Globals::ITEM_KIND[17],
                 3 => Tool::Globals::ITEM_KIND[18], }.freeze

        def self.base_path = 'Common/SRPG/WeaponRefine/'

        def parse
          nb = overview_long(0x08, 0x45162C00432CFD73)
          read_array
          nb.times do
            prepare_object
            read_string('base_id')
            read_string('refine_id')
            prepare_array('required')
            2.times do
              prepare_object
              insert('kind', KIND[get_short(0x439C)])
              read_short('count', 0x7444)
              finish
            end
            finish
            prepare_object('granted')
            insert('kind', KIND[get_short(0x439C)])
            read_short('count', 0x7444)
            finish
            skip(0x04) # padding
            finish
          end
          finish
        end
      end
    end
  end
end
