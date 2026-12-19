# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      # Also known as StageBgmHeroTrialReader.
      class HOBGMReader < MapBGMReader
        FILES = %w[00_first v0701b_engage v1009a_color v1010a_halloween].freeze

        def self.base_path = "#{MapBGMReader.base_path}HeroTrial/"

        def self.from_unique
          readers = FILES.map { |f| from_assets(f) }
          first = readers.first
          first.instance_variable_set(:@obj, readers.flat_map { |r| r.object || [] })
          first
        end

        def parse
          nb = overview_int(0x08)
          read_array
          nb.times do
            prepare_object
            read_string_header('origin')
            read_string('bgm_map', XOR)
            read_string('bgm_battle', XOR)
            finish
          end
          finish
        end
      end
    end
  end
end
