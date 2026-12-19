# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as SSReader or ExplorerReader.
      class SeersSnareReader < IReader
        def self.base_path = 'Common/SRPG/Explorer/'

        def parse_stage
          prepare_object
          # 3 x 0x08 bytes, as follow
          insert('_flag', Array.new(3) { |i| overview_byte((0x08 * i) + 0x00, 0xA9) })
          insert('level', Array.new(3) { |i| overview_byte((0x08 * i) + 0x01, 0x2C) })
          insert('boss_level', Array.new(3) { |i| overview_byte((0x08 * i) + 0x02, 0xAD) })
          insert('factor1', Array.new(3) { |i| overview_short((0x08 * i) + 0x04, 0xDCDC) })
          insert('factor2', Array.new(3) { |i| overview_short((0x08 * i) + 0x06, 0xAD36) })
          skip(0x18) # previously read
          read_array('_unknow2')
          6.times { insert(nil, self.class.hex(get_int)) }
          finish
          # 3 x 0x04 bytes, as follow
          insert('min_rift_vessels', Array.new(3) { |i| overview_short((0x04 * i) + 0x00, 0x35EC) })
          insert('max_rift_vessels', Array.new(3) { |i| overview_short((0x04 * i) + 0x02, 0xF403) })
          skip(0x0C) # previously read
          insert('_unknow3', Array.new(3) { self.class.hex(get_short(0x40BA)) })
          assert_padding(6)
          skip(0x08)
          read_byte('id', 0x51)
          skip(0x08)
          assert_padding(7)
          read_reward('reward', 0xACF0DE36)
          assert_padding(4)
          prepare_array('reward_ids')
          3.times { read_string }
          finish
          read_reward('advanced_reward', 0x875BB721)
          assert_padding(4)
          prepare_array('reward_ids2')
          3.times { read_string }
          finish
          finish
        end

        def parse
          nb = overview_long(0x08, 0xECECA9F1A69E0B27)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')

            prepare_object('final_boss')
            %w[unit weapon assist special a b c seal].each { |k| read_string(k) }
            read_array('enemies')
            5.times { read_string }
            finish
            finish

            read_avail('avail')
            read_time('start2', 0x843E97F6BDC9CCB3)

            if read_object('stages')
              read_array('stages')
              30.times { parse_stage }
              finish
              read_array('_unknow1')
              7.times do
                prepare_array
                3.times { read_short(nil, 0x8488) }
                finish
                assert_padding(0x02)
              end
              finish
              read_array('_skillCost')
              6.times { read_int(nil, 0xF7E435EC) }
              finish
              assert_bytes(0x18, 0x00000088FE0773510000000000007FB67ADDF78400D80C8C, '_stages')
              finish
            end

            read_list('daily_rewards', 0x35F7601A).times do
              prepare_object
              read_reward('reward', 0x33287F60)
              assert_padding(0x04)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            read_array('boss_battle')
            6.times do
              prepare_object
              read_string('unit')
              read_string('beginner')
              read_string('intermediate')
              read_string('advanced')
              skip(0x04)
              read_byte('stage', 0x8E)
              skip(0x03)
              finish
            end
            finish
            assert_bytes(8, 0x2E410F8A_7D443EB7, '&boss_battle[8,16]')
            skip(4)
            read_mask('entries', 3, 0x25DDEF)
            assert_bytes(13, 0xAFEB1B0B_11BA3876_3CA19888_66, '&entries[3,16]')
            read_int('max_hero', 0xF0219C5D) # NOTE: Still inaccurate
            read_int('max_skill', 0xAFCE3F9A) # NOTE: Still inaccurate
            assert_bytes(4, 0x6CDBCD44, '25 - 35')
            finish
          end
          finish
        end
      end
    end
  end
end
