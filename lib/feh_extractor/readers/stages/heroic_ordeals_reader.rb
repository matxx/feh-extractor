# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as HOReader or HeroTrialReader.
      class HeroicOrdealsReader < IReader
        def self.base_path = 'Common/HeroTrial/'
        def self.from_unique = from_assets('00_first')

        def parse
          nb = self.class.uint(@header, 0x0C, 4)
          skip(0x08) unless @str_tbl.key?(0)
          prepare_array
          nb.times do
            prepare_object
            read_string_header('id_tag')
            insert('diff', Tool::Globals::DIFFICULTIES[get_int(0x7CBD6A60)])
            read_int('dragonflowers', 0x292C2039)
            finish
          end
          finish
        end
      end
    end
  end
end
