# frozen_string_literal: true

module FehExtractor
  module Readers
    module Events
      # Also known as BWReader or ConnectBondsReader.
      class BindingWorldsReader < IReader
        def self.base_path = 'Common/SRPG/ConnectBonds/'

        def parse
          nb = overview_long(0x08, 0xA2233D21B59538BB)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_avail('avail')
            read_object('init_heroes')
            prepare_array('heroes')
            4.times { read_string }
            finish
            read_byte('lv', 0x7D)
            finish
            read_object('_unknow1') # TODO
            finish
            read_list('stages', 0x50C874CC).times do
              prepare_object
              read_string('id_tag')
              read_int('id_num', 0x476A7493)
              read_int('hp_factor', 0xEB36D398)
              read_int('min_hero_id', 0x74C67B3D) # 0,200,300,400,500
              read_int('max_hero_id', 0x33F7264A)
              read_byte('difficulty', 0x53)
              read_byte('rarity', 0x3B)
              read_byte('lv', 0x65)
              read_bool('generic_foes', 0x1E)
              read_bool('_unknow1', 0x30)
              read_bool('allow_refines', 0xDB)
              read_byte('_unknow2', 0x41) # CD 83
              read_byte('max_level', 0x10)
              read_reward('reward', 0xEB36D398)
              assert_padding(4)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
              finish
            end
            finish
            read_list('daily_rewards', 0x35F7601A).times do
              prepare_object
              read_reward('reward', 0x33287F60)
              assert_padding(4)
              prepare_array('reward_ids')
              3.times { read_string }
              finish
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
