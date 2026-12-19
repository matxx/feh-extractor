# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as FBReader or PortraitReader.
      class ForgingBondsReader < IReader
        XOR = [
          0x2F, 0x08, 0x66, 0xED, 0x7C, 0x98, 0x34, 0x2A,
          0xE4, 0xAC, 0x41, 0xD1, 0xE5, 0x1F, 0xD2, 0x5E,
          0x28, 0x32, 0x76, 0xDE, 0x87, 0x0A, 0xA7, 0xF9,
          0x44, 0x28, 0x26, 0xC7, 0x25, 0x21, 0x06, 0x68,
          0xE3, 0x72, 0x96, 0x3A, 0x24, 0xEA, 0xA2, 0x4F,
          0xDF, 0xEB, 0x11, 0xDC, 0x50, 0x26, 0x3C, 0x78,
          0xD0, 0x89, 0x04, 0xA9, 0xF7, 0x4A, 0x26, 0x28,
          0xC9, 0x2B,
        ].freeze

        def self.base_path = 'Common/Portrait/'

        def parse
          nb = get_long
          prepare_array
          nb.times do
            read_object
            read_string('id_tag', XOR)
            read_string('id_tag2', XOR)
            read_string('title_id', XOR)
            read_string('scenario_id', XOR)
            skip(0x08) # hearts_path
            unitcount = overview_int(0x90, 0xBA6E2D66)
            read_array('units')
            unitcount.times { read_string(nil, XOR) }
            finish
            count = overview_int(0x8C, 0xECA8A241)
            read_array('_unknow1')
            count.times { read_long(nil, 0x88DBEFAC) }
            finish
            count = overview_int(0x88, 0xE8559E6C)
            read_array('stages')
            count.times do
              prepare_object
              read_int('base_point', 0x615CDAF3)
              read_int('unknow1', 0x09B40F9D)
              read_short('difficulty', 0x5B22)
              read_short('rarity', 0x471D)
              read_short('delta_level', 0xA671, signed: true)
              read_short('unknow2', 0xD84B)
              finish
            end
            finish
            count = overview_int(0x84, 0x6F889C0D)
            read_array('bonus_mult')
            count.times do
              prepare_object
              assert_bytes(0x10, 0x00000000377815dce649fb65d07c8fb9, 'bonus_mult[0x00-0x10]')
              read_array('mults')
              3.times do
                prepare_object
                read_int('proba', 0x2E83318E)
                read_int('mult', 0x5122027C)
                finish
              end
              finish
              finish
            end
            finish
            count = overview_int(0x80, 0x52974491)
            read_array('color_bonus')
            count.times { read_long(nil, 0x5B08CD8E) }
            finish
            count = overview_int(0x7C, 0x07C5C47C)
            read_array('score_mult')
            count.times do
              prepare_object
              read_int('drop', 0x5F1684B1)
              read_int('mult', 0x9225CDF9)
              finish
            end
            finish
            count = overview_int(0x78, 0x66A383C2)
            read_array('_unknow3')
            count.times { read_long(nil, 0xD07D040F) }
            finish
            count = overview_int(0x74, 0x54236634)
            read_array('accessories')
            count.times { read_string(nil, XOR) }
            finish
            count = overview_int(0x70, 0x7AA1F6C2)
            read_array('hero_rewards')
            (count * unitcount).times do
              prepare_object
              insert('unit', get_long(0x0100) >> 3)
              read_int('score', 0x37CB7986)
              skip(0x04) # payload
              read_reward('reward', 0x3B9EB0D7, -4)
              prepare_array('reward_ids')
              2.times { read_string(nil, XOR) }
              finish
              finish
            end
            finish
            count = overview_int(0x6C, 0xDD5F9DF4)
            read_array('daily_rewards')
            count.times do
              prepare_object
              skip(0x10)
              skip(0x04) # payload
              read_int('day', 0xA3F0477C)
              read_reward('reward', 0x68236593, -8)
              prepare_array('reward_ids')
              2.times { read_string(nil, XOR) }
              finish
              finish
            end
            finish
            skip(0x18)
            read_avail('avail')
            skip(0x28) # count x10
            skip(0x18)
            finish
          end
          finish
        end
      end
    end
  end
end
