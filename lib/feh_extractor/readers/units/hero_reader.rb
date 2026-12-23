# frozen_string_literal: true

module FehExtractor
  module Readers
    module Units
      class HeroReader < IReader
        KIND = ['', 'LegendMythic', 'Duo', 'Harmonized', 'Ascended', 'Rearmed', 'Attuned', 'Emblem', 'Aided',
                'Entwined', 'Chosen', 'Vista',].freeze
        SKILL_SLOTS = %w[
          summon_weapon summon_assist summon_special summon_a summon_b summon_c summon_attuned
          weapon assist special a b c extra1 extra2
        ].freeze

        def self.base_path = 'Common/SRPG/Person/'

        def parse
          blessing = Tool::Globals::BLESSING
          nb = overview_long(0x08, 0xde51ab793c3ab9e1)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            read_string('character_file')
            read_string('face_folder')
            read_string('unit_folder')
            if read_object('extra')
              read_string('duo_skill')
              read_stat('bonus_effect')
              kind = KIND[get_byte(0x21)]
              elem = blessing[get_byte(0x05)]
              insert('kind', if kind == 'LegendMythic'
                               blessing[-4..].include?(elem) ? 'Mythic' : 'Legend'
                             else
                               kind
                             end,)
              insert('element', elem)
              read_byte('bst', 0x0F)
              read_bool('pair_up', 0x80)
              mask = get_byte(0x24)
              insert('extra_slot', mask.allbits?(1))
              insert('reinforcement_slot', (mask >> 1).allbits?(1))
              if (mask >> 2) != 0
                puts "#{Tool::Globals::WARNING}#{self.class.name.demodulize}: " \
                     "data['extra']['extras'] unsupported values"
              end
              finish
            end
            count = read_list('dragonflower_costs', 0xA0013774, inverse: true)
            count.times { read_int(nil, 0x715C6A7B) }
            finish
            read_time('timestamp', 0xBDC1E742E9B6489B)
            read_int('num_id', 0x5F6E4E18)
            read_int('version_num', 0x2E193A3C)
            read_int('sort_id', 0x2A80349B)
            read_mask('series', 4, 0xe664b808)
            read_byte('weapon', 0x06)
            read_byte('magic', 0x35)
            read_byte('move', 0x2A)
            read_byte('origin', 0x43)
            read_byte('random_pool', 0xA1) # 0: None, 1: Regular, 2: Special
            read_bool('permanent_hero', 0xC7)
            read_byte('bvid', 0x3D)
            read_bool('refresher', 0xFF)
            skip(0x08)
            read_stat('base_stats')
            read_stat('growth_rates')

            prepare_object('skills')
            SKILL_SLOTS.each do |key|
              prepare_array(key)
              5.times { |i| insert(nil, overview_string(0x08 * 15 * i)) }
              finish
              skip(0x08)
            end
            finish
            skip(0x08 * 15 * 4) # Skip skills previously read (1 iteration is already skipped)
            finish
          end
          finish
        end
      end

      PersonReader = HeroReader
      UnitReader = HeroReader
    end
  end
end
