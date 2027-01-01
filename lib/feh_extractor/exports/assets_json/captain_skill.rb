# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Captain skills of Summoner Duels. This format is not in HertzDevil's dumps: the field names are ours, checked
      # against the English descriptions of the 28 skills of 11.0 (the entry 無し is the empty one).
      #
      # - The name and the description are the messages `MID_REALTIME_PVP_SKILL_<id_tag>` and
      #   `MID_REALTIME_PVP_SKILL_H_<id_tag>`.
      # - `icon_id`: position on the `Common/UI/RealTimePvP/Skill_Captain<n>.png` sheets, which have the same grid as
      #   the `Skill_Passive<n>.png` ones.
      # - `effects`: always 2, the unused ones have an `effect_id` of 0.
      #   - `skill_params`: their meaning depends on `effect_id`, e.g. stats for 10 (stats during combat), the id of
      #     the status in `hp` for 6 (bonus granted).
      #   - `turns`: bit field of the turns when the effect happens, the bit `n` for the turn `n` (60: turns 2 to 5,
      #     20: turns 2 and 4), -1 when it does not depend on the turn.
      #   - `effect_id`: kind of effect, numbered apart from the `ability_id` of the skills.
      #   - `target`: 0: captain or not set, 1: captain and allies, 2: allies, 3: foes, 4: foes around the captain and
      #     the other unit of an Assist skill. Rallying Cry has 0 with a `range` of 2, but also reaches the allies.
      #   - `range_shape`: 2: cardinal directions, 0: otherwise.
      #   - `range`: distance from the captain, in spaces.
      #   - `unknown1`: 2 or 3 on some effects aimed at several units, 0 on those aimed at none, 1 on the others.
      #   - `unknown2`: set on the Pathfinder of Eminence and the scoring of Turmoil.
      #   - `unknown3`: set on Heavy Burden only.
      # - `unknown1`: 2 on Erosion and Effulgence, 0 on the others.
      class CaptainSkill < Base
        FIELDS = [
          [:string, 'id_tag'], [:read_effects, 'effects'], [:u32, 'id_num', 0x54DC7C40],
          [:u32, 'unknown1', 0xC3D1B4BF], [:u32, 'icon_id', 0x7B344922], [:skip, 0x04],
        ].freeze
        EFFECT_FIELDS = [
          [:stats, 'skill_params'], [:i32, 'turns', 0xD5B40BF1], [:u16, 'effect_id', 0xCC79], [:u8, 'unknown1', 0xE0],
          [:u8, 'target', 0xA6], [:u8, 'range_shape', 0x2B], [:u8, 'range', 0x66], [:u8, 'unknown2', 0x27],
          [:u8, 'unknown3', 0xCB], [:skip, 0x04],
        ].freeze
        FIELD_SIZES = { read_effects: 0x40 }.freeze

        def self.base_path = 'Common/SRPG/RealTimePvP/CaptainSkill/'

        def parse
          read_root_list(0xB77037ED6EBCEC56) { read_fields(FIELDS) }
        end

        private

        def read_effects(key)
          prepare_array(key)
          2.times do
            prepare_object
            read_fields(EFFECT_FIELDS)
            finish
          end
          finish
        end
      end
    end
  end
end
