# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Heroes (`hero_definition`). Since 7.9: `legendary.ae_reinforcement` and a 15th skill slot per rarity (index 6).
      #
      # Layouts: before v0710a (7.0...7.9), 14 skill slots per rarity; from v0710a, 15. `ae_reinforcement` (bit 0x02
      # of the flags byte that holds `ae_extra`) marks the Aether Raids reinforcement heroes, introduced in book 9 with
      # Rune: it is dumped from v0900a (9.0), the first update where a hero has it set.
      class Person < Base
        FIELDS = [
          [:string, 'id_tag'], [:string, 'roman'], [:string, 'face_name'], [:string, 'face_name2'],
          [:read_legendary, 'legendary'], [:read_dragonflowers, 'dragonflowers'],
          [:time, 'timestamp', 0xBDC1E742E9B6489B],
          [:u32, 'id_num', 0x5F6E4E18], [:u32, 'version_num', 0x2E193A3C], [:u32, 'sort_value', 0x2A80349B],
          [:u32, 'origins', 0xE664B808],
          [:u8, 'weapon_type', 0x06], [:u8, 'tome_class', 0x35], [:u8, 'move_type', 0x2A], [:u8, 'series', 0x43],
          [:u8, 'random_pool', 0xA1], [:bool, 'permanent_hero', 0xC7], [:u8, 'base_vector_id', 0x3D],
          [:bool, 'refresher', 0xFF], [:skip, 0x08],
          [:stats, 'base_stats'], [:stats, 'growth_rates'], [:read_skills, 'skills'],
        ].freeze
        # Size in the struct of the fields read by methods (for the docs), with the latest layout (15 skill slots).
        FIELD_SIZES = { read_legendary: 0x08, read_dragonflowers: 0x08, read_skills: 0x08 * 15 * 5 }.freeze
        LEGENDARY_FIELDS = [
          [:string, 'duo_skill_id'], [:stats, 'bonus_effect'],
          [:u8, 'kind', 0x21], [:u8, 'element', 0x05], [:u8, 'bst', 0x0F], [:bool, 'pair_up', 0x80],
        ].freeze

        def self.base_path = 'Common/SRPG/Person/'

        def parse
          read_root_list(0xDE51AB793C3AB9E1) { read_fields(FIELDS) }
        end

        private

        def read_legendary(key)
          return unless read_object(key)

          read_fields(LEGENDARY_FIELDS)
          flags = get_byte(0x24)
          insert('ae_extra', flags.allbits?(0x01))
          insert('ae_reinforcement', flags.allbits?(0x02)) unless AssetsJson.before?('0900a')
          finish
        end

        # Pointer to { uint64 count; uint32 *costs }, `costs` null when its pointer is.
        def read_dragonflowers(key)
          read_object(key)
          count = get_long(0xA0013774)
          insert('max_count', count)
          read_costs(count)
          finish
        end

        def read_costs(count)
          return insert('costs', nil) if overview_long.zero?

          read_array('costs')
          count.times { read_int(nil, 0x715C6A7B) }
          finish
        end

        # 5 rarities of `skill_slots` skill ids.
        def read_skills(key)
          slots = skill_slots
          prepare_array(key)
          5.times do |rarity|
            prepare_array
            slots.times { |slot| insert(nil, overview_string(0x08 * ((slots * rarity) + slot))) }
            finish
          end
          finish
          skip(0x08 * slots * 5)
        end

        # 15 skill slots per rarity since v0710a, 14 before.
        def skill_slots = AssetsJson.before?('0710a') ? 14 : 15
      end
    end
  end
end
