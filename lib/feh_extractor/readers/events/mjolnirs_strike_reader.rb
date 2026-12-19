# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as MSReader or MjolnirBattleDataReader.
      class MjolnirsStrikeReader < IReader
        SEASONS = %w[LightDark DarkLight HeavenLogic LogicHeaven].freeze

        def self.base_path = 'Common/Mjolnir/BattleData/'

        def parse
          skip(0x10)
          nb = @str_tbl.size # The count in the file is not reliable
          prepare_array
          nb.times do
            read_object
            read_string('id_tag')
            read_string('bonus_structure')
            read_string('bonus_structure_next')
            read_string('boss_id')
            read_string('map_id')
            count = overview_int(0xB0, 0xd5a73af1)
            read_array('rewards')
            count.times do
              prepare_object
              read_int('kind', 0xb78d759e)
              read_int('tier_hi', 0x55d7f567)
              read_int('tier_lo', 0xf77f40bc)
              skip(0x04) # Payload
              read_reward('reward', 0x487e08, -4)
              prepare_array('reward_ids')
              2.times { read_string }
              finish
              finish
            end
            finish
            count = overview_int(0xAC, 0xa00d812a)
            read_array('tiers')
            count.times do
              prepare_object
              read_short('score_multiplier', 0xddd9)
              read_short('tier', 0x3472)
              read_byte('percent_down', 0x66, signed: true)
              read_byte('percent_up', 0xe7, signed: true)
              read_byte('percent_2up', 0x39, signed: true)
              read_byte('percent_3up', 0x4e, signed: true)
              finish
            end
            finish
            count = overview_int(0xA8, 0xf6c8b3aa)
            read_array('_unknow1')
            count.times do
              prepare_object
              read_short('_unknow1', 0x23bd)
              read_short('_unknow3', 0x457d)
              skip(0x04) # 0x00
              finish
            end
            finish
            count = overview_int(0xA4, 0xfc7d0e75)
            read_array('_unknow2')
            count.times do
              prepare_object
              insert('_unknow1', self.class.hex(get_short(0x2cdd)))
              read_byte('_unknow2', 0x76)
              read_byte('_unknow3', 0xbe)
              read_byte('_unknow4', 0xa3)
              read_byte('_unknow5', 0xb7)
              skip(0x02) # 0x00
              finish
            end
            finish
            read_avail('avail')
            read_avail('shield_avail')
            read_avail('counter_avail')
            skip(0x04)
            assert_bytes(0x04, 0x27E3B493, 'data[0xC8:]')
            skip(0x04)
            assert_bytes(0x04, 0x99012F7D, 'data[0xD8:]')
            read_mask('origins', 4, 0xc8f81eca)
            assert_bytes(0x04, 0xB7AAB352)
            skip(0x10) # nb rewards,tiers,unknows
            assert_bytes(0x0D, 0xE4EEFBFAFA5DCBBB682F6388C2, 'data[0xF4:]')
            insert('season', SEASONS[get_byte(0x1c)])
            assert_bytes(0x0C, 0xF5F46D42F50F6E8AF4026FD2, 'data[...:]')
            assert_padding(6)
            finish
          end
          finish
        end
      end
    end
  end
end
