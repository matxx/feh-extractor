# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Structs shared by the stage formats (StageEvent, StagePuzzle, StageScenario, SequentialTrial*,
      # BlessingGarden...). To include in a format class.
      #
      # Adds the field types `:opt_u8`, `:opt_u16`, `:opt_u32` and the signed `:opt_i32`: integers that HertzDevil's
      # dumps leave out when they are 0.
      #
      # FehWikiBot reads `no_lights_blessing` as `lights_blessing` (XOR 0x3031 instead of 0x3030, so the opposite
      # value).
      module StageCommon
        include RewardPayload

        OPTIONAL_INTEGERS = {
          opt_u8: [:get_byte, false],
          opt_u16: [:get_short, false],
          opt_u32: [:get_int, false],
          opt_i32: [:get_int, true],
        }.freeze

        AVAIL_FIELDS = [
          [:time, 'start', 0xDC0DA236C537F660], [:time, 'finish', 0xC8AD692AFABD56E9],
          [:i64, 'avail_sec', 0x7311F0404108A6E0], [:i64, 'cycle_sec', 0x6B227EC9D51B5721], [:skip, 0x08],
        ].freeze
        # `stage_scenario` fields up to the stamina, then the fields after the difficulty.
        SCENARIO_HEAD = [
          [:string, 'id_tag'], [:string, 'base_id'], [:read_prerequisites, 'prerequisites'],
          [:u32, 'prereq_count', 0x092DFD01], [:skip, 0x04],
          [:string, 'honor_id'], [:string, 'name_id'], [:string, '_unknown1'],
          [:read_scenario_reward, 'reward'], [:u32, 'payload_size', 0x64645EE2], [:u32, 'origins', 0x67080B02],
          [:u16, 'stamina', 0xBB22],
        ].freeze
        SCENARIO_TAIL = [
          [:i16, 'survives', 0x4FCB], [:u16, 'no_lights_blessing', 0x3030], [:u16, 'turns_to_win', 0xA743],
          [:u16, 'turns_to_defend', 0x8091], [:u16, 'stars', 0xCBB6], [:u16, 'lv', 0x14BA], [:u16, 'true_lv', 0xD953],
          [:u16, 'reinforcements', 0x6399], [:u16, 'last_enemy_phase', 0x6C4A], [:i16, 'max_refreshers', 0x295B],
          [:i16, 'rd_level', 0x7C4E], [:skip, 0x04], [:read_enemy_weps, 'enemy_weps'],
        ].freeze
        SCENARIO_MIDDLE = [
          [:opt_u16, '_unknown2', 0x2335], [:u16, 'difficulty', 0xC074], [:opt_u16, '_unknown3', 0x9728],
          [:opt_u16, '_unknown4', 0x1429], [:opt_u16, '_unknown5', 0xD31E], [:opt_u16, '_unknown6', 0x51F8],
        ].freeze
        SCENARIO_FIELDS = (SCENARIO_HEAD + SCENARIO_MIDDLE + SCENARIO_TAIL).freeze

        def read_field(type, key, xor = nil)
          return super unless OPTIONAL_INTEGERS.key?(type)

          method, signed = OPTIONAL_INTEGERS[type]
          value = send(method, xor, signed:)
          insert(key, value) unless value.zero?
        end

        private

        # Pointer to a `stage_scenario`.
        def read_scenario(key)
          return unless read_object(key)

          read_fields(SCENARIO_FIELDS)
          finish
        end

        # Inline `avail_t` (start, finish, durations and 8 unknown bytes).
        def read_avail(key)
          prepare_object(key)
          read_fields(AVAIL_FIELDS)
          finish
        end

        # Pointer to `count` contiguous structs, each read with `fields`.
        def read_struct_array(key, count, fields)
          read_array(key)
          count.times do
            prepare_object
            read_fields(fields)
            finish
          end
          finish
        end

        # Pointer to `{ T *list; uint32 count XOR count_xor }`, dumped as `{ list, count }`.
        def read_list_header(key, count_xor, fields)
          read_object(key)
          read_struct_array('list', overview_int(0x08, count_xor), fields)
          read_fields([[:u32, 'count', count_xor], [:skip, 0x04]])
          finish
        end

        # Pointer to `count` ID strings.
        def read_string_array(key, count)
          read_array(key)
          count.times { read_string }
          finish
        end

        # `count` inline ID strings.
        def read_string_list(key, count)
          prepare_array(key)
          count.times { read_string }
          finish
        end

        def read_prerequisites(key) = read_string_array(key, overview_int(0x08, 0x092DFD01))
        def read_scenario_reward(key) = read_reward_payload(key, size_xor: 0x64645EE2)

        def read_enemy_weps(key)
          prepare_array(key)
          8.times { read_byte(nil, 0x97, signed: true) }
          finish
        end
      end
    end
  end
end
