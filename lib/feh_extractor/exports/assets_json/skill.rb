# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Skills (`skill_definition`). `distant_counter` is stored at the end of the struct (since v0810a) but dumped
      # after `target_either`, like HertzDevil's dumps.
      #
      # Since 7.9: `skill_params3` (before `skill_params`), `unknown2`...`unknown5` (4 uint32 bit fields after
      # `mov_adaptive`), and `refresher`, `unknown7`...`unknown10` (after `seers_snare_avail`). `refresher` is set on
      # the skills that grant another action (Sing, Dance, Play and the other refresh assists, Emblem Byleth...);
      # FehWikiBot names it `savior`.
      #
      # Layouts (struct size), each one adding fields to the previous one:
      # - before v0804a (0x160): `STATS_FIELDS_0700`, `CLASS_FIELDS_0700` and `EFFECT_FIELDS_0700` (`distant_counter`
      #   stored after `target_either`, XOR 0xDB; no `refresher`, `unknown7`...`unknown10`). Before v0710a,
      #   `unknown1` is XORed with 0x01 (as in HertzDevil's 7.8/7.9 dumps); since v0710a with 0x00
      #   (`EFFECT_FIELDS_0710`), as its stored value flipped then.
      # - v0804a...v0805c (0x168): `unknown2` and `unknown3` (`CLASS_FIELDS_0804`).
      # - v0806a...v0809c (0x180): `skill_params3`, `unknown4` and `unknown5`.
      # - since v0810a (0x188, latest): `distant_counter` moved to the end of the struct, `refresher`, `unknown7`...
      #   `unknown10`.
      class Skill < Base
        STATS_FIELDS = [
          [:stats, 'stats'], [:stats, 'class_params'], [:stats, 'combat_buffs'], [:stats, 'skill_params3'],
          [:stats, 'skill_params'], [:stats, 'skill_params2'], [:stats, 'refine_stats'],
        ].freeze
        STATS_FIELDS_0700 = STATS_FIELDS.reject { |_, key| key == 'skill_params3' }.freeze
        PROPERTY_FIELDS = [
          [:u32, 'id_num', 0xC6A53A23], [:u32, 'sort_id', 0x8DDBF8AC], [:u32, 'icon_id', 0xC6DF2173],
          [:u32, 'wep_equip', 0x35B99828], [:u32, 'mov_equip', 0xAB2818EB], [:u32, 'sp_cost', 0xC031F669],
          [:u8, 'category', 0xBC], [:u8, 'tome_class', 0xF1], [:bool, 'exclusive', 0xCC], [:bool, 'enemy_only', 0x4F],
          [:u8, 'range', 0x56], [:u8, 'might', 0xD2], [:i8, 'cooldown_count', 0x56], [:bool, 'assist_cd', 0xF2],
          [:bool, 'healing', 0x95], [:u8, 'skill_range', 0x09], [:u16, 'score', 0xA232],
          [:u8, 'promotion_tier', 0xE0], [:u8, 'promotion_rarity', 0x75], [:bool, 'refined', 0x02],
          [:u8, 'refine_sort_id', 0xFC],
        ].freeze
        CLASS_FIELDS = [
          [:u32, 'wep_effective', 0x23BE3D43], [:u32, 'mov_effective', 0x823FDAEB],
          [:u32, 'wep_shield', 0xAABAB743], [:u32, 'mov_shield', 0x0EBEF25B],
          [:u32, 'wep_eff_weakness', 0x005A02AF], [:u32, 'mov_eff_weakness', 0xB269B819],
          [:u32, 'wep_weakness', 0x647F9ECD], [:u32, 'mov_weakness', 0xB7064176],
          [:u32, 'wep_adaptive', 0x494E2629], [:u32, 'mov_adaptive', 0xEE6CEF2E],
          [:u32, 'unknown2', 0x68F6029C], [:u32, 'unknown3', 0xC49E0D1E], [:u32, 'unknown4', 0x3128991D],
          [:u32, 'unknown5', 0x63B8544C],
        ].freeze
        CLASS_FIELDS_0700 = CLASS_FIELDS.first(10).freeze
        CLASS_FIELDS_0804 = CLASS_FIELDS.first(12).freeze
        EFFECT_FIELDS = [
          [:u32, 'timing_id', 0x9C776648], [:u32, 'ability_id', 0x72B07325],
          [:u32, 'limit1_id', 0x0EBDB832], [:read_limit_params, 'limit1_params'],
          [:u32, 'limit2_id', 0x0EBDB832], [:read_limit_params, 'limit2_params'],
          [:u32, 'target_wep', 0x409FC9D7], [:u32, 'target_mov', 0x6C64D122], [:string, 'passive_next'],
          [:time, 'timestamp', 0xED3F39F93BFE9F51],
          [:u8, 'random_allowed', 0x10], [:u8, 'min_lv', 0x90], [:u8, 'max_lv', 0x24], [:bool, 'tt_inherit_base', 0x19],
          [:u8, 'random_mode', 0xBE], [:skip, 0x03],
          [:u32, 'limit3_id', 0x0EBDB832], [:read_limit_params, 'limit3_params'],
          [:u8, 'range_shape', 0x5C], [:bool, 'target_either', 0xA7], [:read_distant_counter, 'distant_counter'],
          [:i8, 'canto_range', 0x41], [:u8, 'pathfinder_range', 0xBE], [:bool, 'arcane_weapon', 0xAA],
          [:bool, 'unknown1', 0x00], [:bool, 'seers_snare_avail', 0x3D],
          [:bool, 'refresher', 0x3C], [:skip, 0x01], [:u8, 'unknown7', 0xD0], [:u8, 'unknown8', 0x9D],
          [:u8, 'unknown9', 0xCF], [:u32, 'unknown10', 0x6444DAF4],
        ].freeze
        EFFECT_FIELDS_0700 = [
          *EFFECT_FIELDS.take_while { |_, key| key != 'distant_counter' },
          [:u8, 'distant_counter', 0xDB], [:i8, 'canto_range', 0x41], [:u8, 'pathfinder_range', 0xBE],
          [:bool, 'arcane_weapon', 0xAA], [:bool, 'unknown1', 0x01], [:bool, 'seers_snare_avail', 0x3D],
        ].freeze
        EFFECT_FIELDS_0710 = EFFECT_FIELDS_0700.map do |field|
          field[1] == 'unknown1' ? [:bool, 'unknown1', 0x00] : field
        end
                                               .freeze
        FIELD_SIZES = { read_limit_params: 0x04, read_distant_counter: 0x00 }.freeze

        def self.base_path = 'Common/SRPG/Skill/'

        def parse
          read_root_list(0x7FECC7074ADEE9AD) { read_skill }
        end

        private

        def read_skill
          read_fields([[:string, 'id_tag'], [:string, 'refine_base'], [:string, 'name_id'], [:string, 'desc_id'],
                       [:string, 'refine_id'], [:string, 'beast_effect_id'],])
          read_strings('prerequisites', 2)
          read_string('next_skill')
          read_strings('sprites', 4, [0])
          read_fields(AssetsJson.before?('0806a') ? STATS_FIELDS_0700 : STATS_FIELDS)
          read_fields(PROPERTY_FIELDS)
          read_fields(class_fields)
          read_fields(effect_fields)
        end

        def class_fields
          return CLASS_FIELDS_0700 if AssetsJson.before?('0804a')

          AssetsJson.before?('0806a') ? CLASS_FIELDS_0804 : CLASS_FIELDS
        end

        def effect_fields
          return EFFECT_FIELDS unless AssetsJson.before?('0810a')

          AssetsJson.before?('0710a') ? EFFECT_FIELDS_0700 : EFFECT_FIELDS_0710
        end

        def read_strings(key, count, xor = Readers::Reader::DEFAULT_XOR)
          prepare_array(key)
          count.times { read_string(nil, xor) }
          finish
        end

        def read_limit_params(key)
          prepare_array(key)
          2.times { read_short(nil, 0xA590, signed: true) }
          finish
        end

        # Stored 6 bytes further, after `seers_snare_avail` and `refresher`.
        def read_distant_counter(key)
          insert(key, overview_byte(0x06, 0x27))
        end
      end
    end
  end
end
