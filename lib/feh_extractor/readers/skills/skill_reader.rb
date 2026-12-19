# frozen_string_literal: true

module FehExtractor
  module Readers
    module Skills
      class SkillReader < IReader
        SKILL_TYPE = %w[Weapon Assist Special A B C Attuned Seal Refine Duo Engage].freeze
        REFINE_TYPE = {
          0 => nil, 1 => 'Skill1', 2 => 'Skill2',
          11 => 'Skill1Atk', 12 => 'Skill1Spd', 13 => 'Skill1Def', 14 => 'Skill1Res',
          21 => 'Skill2Atk', 22 => 'Skill2Spd', 23 => 'Skill2Def', 24 => 'Skill2Res',
          101 => 'Atk', 102 => 'Spd', 103 => 'Def', 104 => 'Res',
        }.freeze

        def self.base_path = 'Common/SRPG/Skill/'

        def read_weapon_list(key, xor)
          mask = Tool::Globals::WEAPON_MASK
          n = get_int(xor)
          s = if n == mask['All'] ^ mask['Colorless Staff'] then ',exclude=Staff'
              elsif n == mask['Ranged'] ^ mask['Colorless Staff'] then ',Ranged|exclude=Staff'
              elsif n == mask['Magical'] ^ mask['Colorless Staff'] then ',Magical|exclude=Staff'
              else
                str = +''
                Tool::Globals::WEAPON_CATEGORY.each do |m, name|
                  next unless m != 0 && n.allbits?(m)

                  n ^= m
                  str << ",#{name}"
                end
                str
              end
          insert(key, s == '' ? nil : s[1..])
        end

        def read_move_list(key, xor)
          s = get_mask(4, xor).map { |v| Tool::Globals::MOVE_TYPE[v] }.join(',')
          insert(key, s == '' ? nil : s)
        end

        def parse
          nb = overview_long(0x08, 0x7fecc7074adee9ad)
          read_array
          nb.times do
            prepare_object # 0x160
            read_string('id_tag')
            read_string('pre_refine')
            read_string('name_id')
            read_string('desc_id')
            read_string('refine_id')
            read_string('beast_id')
            prepare_array('prev_id')
            2.times { read_string }
            finish
            read_string('next_id')
            read_string('sprite_wepL', [0])
            read_string('sprite_wepR', [0])
            read_string('sprite_effect1', [0])
            read_string('sprite_effect2', [0])
            read_stat('stats')
            read_stat('class_param')
            read_stat('combat_buff')
            read_stat('skill_param')
            read_stat('skill_param2')
            read_stat('skill_param3')
            read_stat('refine_stats')
            read_int('num_id', 0xc6a53a23)
            read_int('sort_id', 0x8DDBF8AC)
            read_int('icon_id', 0xC6DF2173)
            read_weapon_list('wep_equip', 0x35B99828)
            read_move_list('mov_equip', 0xAB2818EB)
            read_int('sp_cost', 0xC031F669)
            insert('type', SKILL_TYPE[get_byte(0xBC)])
            read_byte('tome_class', 0xF1)
            read_bool('exclusive', 0xCC)
            read_bool('enemy_only', 0x4F)
            read_byte('range', 0x56)
            read_byte('might', 0xD2)
            read_byte('cooldown_count', 0x56, signed: true)
            read_bool('assist_cd', 0xF2)
            read_bool('healing', 0x95)
            read_byte('skill_range', 0x09)
            read_short('score', 0xA232)
            read_byte('promotion_tier', 0xE0)
            read_byte('promotion_rarity', 0x75)
            read_bool('refined', 0x02)
            insert('refine_type', REFINE_TYPE[get_byte(0xFC)])
            # Effective against this type
            read_weapon_list('wep_effective', 0x23BE3D43)
            read_move_list('mov_effective', 0x823FDAEB)
            # Remove this weakness
            read_weapon_list('wep_shield', 0xAABAB743)
            read_move_list('mov_shield', 0x0EBEF25B)
            # Weak against skills effective against this type
            read_weapon_list('wep_phantom_weakness', 0x005A02AF)
            read_weapon_list('mov_phantom_weakness', 0xB269B819)
            # Weak against this type
            read_weapon_list('wep_weakness', 0x647F9ECD)
            read_weapon_list('mov_weakness', 0xB7064176)
            # Calculate damage using lower Def/Res
            read_weapon_list('wep_adaptive', 0x494E2629)
            read_move_list('mov_adaptive', 0xEE6CEF2E)
            skip(0x04 * 4)
            read_int('timing_id', 0x9C776648)
            read_int('ability_id', 0x72B07325)
            prepare_array('limits')
            2.times do
              prepare_object
              read_int('id', 0x0EBDB832)
              read_short('param1', 0xA590, signed: true)
              read_short('param2', 0xA590, signed: true)
              finish
            end
            finish
            read_int('target_wep', 0x409FC9D7)
            read_int('target_mov', 0x6C64D122)
            read_string('next_passive')
            skip(0x04)
            read_int('_unknow1', 0x12C0C606, signed: true)
            read_byte('random_allowed', 0x10)
            read_byte('min_lv', 0x90)
            read_byte('max_lv', 0x24)
            read_bool('tt_inherit_base', 0x19)
            read_byte('random_mode', 0xBE)
            assert_padding(0x03)
            read_int('limit3_id', 0x0EBDB832)
            read_short('limit3_params1', 0xA590, signed: true)
            read_short('limit3_params2', 0xA590, signed: true)
            read_byte('range_shape', 0x5C)
            read_bool('target_either', 0xA7) # Use either target_mov or target_wep
            read_byte('canto_range', 0x41)
            read_byte('pathfinder_range', 0xBE)
            read_bool('arcane_weapon', 0xAA)
            skip(0x01)
            read_bool('refresher', 0x3C) # Grants another action (Sing, Dance...)
            skip(0x09)
            finish
          end
          finish
        end
      end
    end
  end
end
