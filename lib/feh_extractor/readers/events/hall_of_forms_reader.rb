# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as HoFReader or IdolTowerReader.
      class HallOfFormsReader < IReader
        def self.base_path = 'Common/SRPG/IdolTower/'

        def parse
          nb = overview_long(0x08, 0x037CFEE6C5195437)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_avail('avail')
            read_avail('forma_avail')
            if read_object('formas')
              prepare_array('units')
              4.times { read_string }
              finish
              read_byte('rarity', 0x9E)
              read_byte('lv', 0x2A)
              finish
            end
            read_list('chambers', 0x6AC1C456).times do |i|
              prepare_object
              read_string('id_tag')
              assert_bytes(0x08, 0x4E8E152E24BAEA69, "&chambers[#{i}][0x08]")
              read_int('num_id', 0xAC3AB736)
              read_byte('difficulty', 0xCB)
              read_byte('rarity', 0x69)
              read_short('lv', 0x6E)
              read_short('hp_factor', 0x1618)
              assert_bytes(0x06, 0x36D1A8ED4B80, "&chambers[#{i}][0x1A]")
              read_bool('generic', 0xd3)
              read_bool('fixed_classes', 0x3B)
              read_bool('refines', 0x7F)
              read_byte('passive', 0x42)
              read_int('passive_min_sp', 0x4B722738)
              read_int('min_skill_id', 0x00138A93, signed: true)
              assert_padding(4)
              read_reward('reward', 0xAE4D663F)
              skip(0x04)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            read_list('daily_rewards', 0x35F7601A).times do
              prepare_object
              read_reward('reward', 0x33287F60)
              skip(0x04)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            read_int('max_skill', 0x8c641adc)
            read_byte('_unknow1', 0x56)
            read_bool('revival', 0x04)
            assert_padding(0x02)
            finish
          end
          finish
        end
      end
    end
  end
end
