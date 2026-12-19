# frozen_string_literal: true

module FehExtractor
  module Readers
    module Others
      # Also known as StageBgmReader.
      class MapBGMReader < IReader
        XOR = [
          0x6F, 0xC0, 0x37, 0xBC, 0xC7, 0x6F, 0x04, 0x3B,
          0x6E, 0x7B, 0x76, 0xB8, 0xC7, 0x2E, 0x0E, 0x01,
          0xE6, 0x64, 0x84, 0x2B, 0xDC, 0x57, 0x2C, 0x84,
          0xEF, 0xD0, 0x85, 0x90, 0x9D, 0x53, 0x2C, 0xC5,
          0xE5, 0xEA, 0x0D, 0x8F,
        ].freeze

        def self.base_path = 'Common/SRPG/StageBgm/'

        def parse
          nb = overview_long(0x08)
          read_array
          nb.times do
            prepare_object
            read_string_header('id_tag')
            read_string('bgm_id', XOR)
            read_string('bgm2_id', XOR)
            read_string('unknow_id', XOR)
            read_bool('genericBossMusic')
            count = get_byte
            read_bool('_unknow1')
            skip(0x05)
            prepare_array('boss_bgms')
            count.times do
              prepare_object
              read_string('boss', XOR)
              read_string('bgm', XOR)
              finish
            end
            finish
            finish
          end
          finish
        end
      end
    end
  end
end
