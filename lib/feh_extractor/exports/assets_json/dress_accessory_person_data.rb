# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Accessory placement per hero (`Common/DressAccessory/PersonData/`). Like his dumps, `_unknown1` is only present
      # when not 0. Since 7.9: `_unknown2` (a byte, also only present when not 0, set for the Fafnir enemies of
      # Hel's Aether Raids maps).
      #
      # Not dumped: the second list of the file header (per hero and accessory placement overrides, 0x20 bytes each:
      # hero id, accessory id, then 4 XORed 32-bit values whose keys are unknown).
      class DressAccessoryPersonData < Base
        OFFSETS = [
          [:i32, 'mask_dx', 0x66DD817B], [:i32, 'mask_dy', 0x763B2633], [:i32, 'hat_dx', 0x5E8DFE38],
          [:i32, 'hat_dy', 0x1632115E], [:i32, 'hair_dx', 0xE9016570], [:i32, 'hair_dy', 0x7C510244],
          [:i32, 'tiara_dx', 0x182AB12B], [:i32, 'tiara_dy', 0x8C58300C],
        ].freeze
        ALLOW = [
          [:string, 'person'], [:bool, 'allow_mask', 0xD2], [:bool, 'allow_hat', 0xCE], [:bool, 'allow_hair', 0xDA],
          [:bool, 'allow_tiara', 0x86],
        ].freeze
        # Since v0809a (0x40 bytes): 4 bytes after the `allow_*` flags (the first one is `_unknown2`) and 8 unknown
        # bytes before `scale`.
        FIELDS = [*ALLOW, [:skip, 0x04], *OFFSETS, [:skip, 0x08], [:i32, 'scale', 0x0C66040B], [:skip, 0x04]].freeze
        # Before v0809a (0x38 bytes).
        FIELDS_0700 = [*ALLOW, *OFFSETS, [:i32, 'scale', 0x0C66040B], [:skip, 0x08]].freeze

        def self.base_path = 'Common/DressAccessory/PersonData/'

        def parse
          read_root_list(0x11EB0EC610EC4C49) { AssetsJson.before?('0809a') ? read_old_person : read_person }
        end

        private

        def read_person
          read_fields(FIELDS)
          insert_unless_zero('_unknown1', overview_int(-0x04, 0xE2A22DB9, signed: true))
          insert_unless_zero('_unknown2', overview_byte(0x0C - 0x40, 0x3A))
        end

        def read_old_person
          read_fields(FIELDS_0700)
          insert_unless_zero('_unknown1', overview_int(-0x08, 0xE2A22DB9, signed: true))
        end

        def insert_unless_zero(key, value)
          insert(key, value) unless value.zero?
        end
      end
    end
  end
end
