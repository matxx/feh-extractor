# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as HJReader or JourneyReader.
      class HeroesJourneyReader < IReader
        XOR = [
          0x2F, 0x08, 0x66, 0xED, 0x7C, 0x98, 0x34, 0x2A,
          0xE4, 0xAC, 0x41, 0xD1, 0xE5, 0x1F, 0xD2, 0x5E,
          0x28, 0x32, 0x76, 0xDE, 0x87, 0x0A, 0xA7, 0xF9,
          0x44, 0x28, 0x26, 0xC7, 0x25,
        ].freeze

        def self.base_path = 'Common/Journey/Terms/'

        def parse
          nb = get_long(0x00)
          read_array
          nb.times do
            prepare_object # 0x68
            read_string('id_tag', XOR)
            count = overview_int(0x50, 0x148AE2CB)
            read_array('stages')
            count.times do
              prepare_object
              read_int('base_memento', 0x409A5DE6)
              read_short('stamina', 0x43B8)
              read_short('difficulty', 0x4AD8)
              read_short('rarity', 0x978E)
              read_short('level', 0x61CA, signed: true)
              read_short('nb_enemy', 0x3AE3)
              read_short('requirement', 0xA1D1)
              read_int('useHeroicOrdeals', 0x3552B9A6)
              assert_bytes(4, 0x08C74FB4, "stages[#{@stack[-2][0].size - 1}][0x14-0x18]")
              skip(0x08) # payload
              read_reward('reward', 0xB6FBEEDD, -8)
              prepare_array('reward_ids')
              2.times { read_string(nil, XOR) }
              finish
              finish
            end
            finish
            count = overview_int(0x4C, 0xA9124C19)
            read_array('memento_mulptiplier')
            count.times do
              prepare_object
              read_int('drop', 0x5ACB4499)
              read_int('mult', 0xB4CF8F08)
              finish
            end
            finish
            count = overview_int(0x48, 0x87071ACC)
            read_array('rewards')
            count.times do
              prepare_object
              read_int('points', 0xB5898082)
              read_reward('reward', 0x0F1649E1, 0)
              prepare_array('reward_ids')
              2.times { read_string(nil, XOR) }
              finish
              finish
            end
            finish
            count = overview_int(0x44, 0x338F7D50)
            read_array('memento_events')
            count.times do
              read_string(nil, XOR)
              skip(0x08)
            end
            finish
            read_object('unknow1')
            assert_bytes(0x20, 0x225843ec818cf25cdb713f15e9799086ae81013f8ae047f6973761a1377e8ac3)
            finish
            read_avail('avail')
            skip(0x10) # counts
            finish
          end
          finish
        end
      end
    end
  end
end
