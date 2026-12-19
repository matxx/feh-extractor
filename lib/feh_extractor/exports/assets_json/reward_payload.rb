# frozen_string_literal: true

require 'openssl'

module FehExtractor
  module Exports
    module AssetsJson
      # Reading of the encrypted reward payloads (`reward_payload` / `reward_definition`) into lists of `reward_info`
      # objects. To include in a format class.
      #
      # Kinds unknown to the 7.9 dumps are named after the item, in the same style.
      module RewardPayload
        FIELD_FORMATS = { u8: ['C', 1], bool: ['C', 1], u16: ['S<', 2] }.freeze
        COUNT = [[:u16, 'count']].freeze
        ID_TAG = [[:u8_string, 'id_tag']].freeze
        COUNT_ID_TAG = (COUNT + ID_TAG).freeze
        # kind => [_type, fields]; `:u8_string` is `len` then `id_tag` (UTF-8, `len` bytes).
        KINDS = {
          0x00 => ['orb', COUNT], 0x01 => ['hero', ID_TAG + [[:u16, 'rarity']]],
          0x02 => ['hero_feather', COUNT], 0x03 => ['stamina_potion', COUNT], 0x04 => ['dueling_crest', COUNT],
          0x05 => ['lights_blessing', COUNT],
          0x06 => ['exp_resource', COUNT + [[:bool, 'great'], [:u8, 'shard_color']]],
          0x0C => ['badge', COUNT + [[:bool, 'great'], [:u8, 'badge_color']]],
          0x0D => ['battle_flag', COUNT], 0x0E => ['sacred_seal', ID_TAG],
          0x0F => ['arena_assault_item', COUNT + [[:u8, 'aa_kind']]],
          0x10 => ['sacred_coin', COUNT], 0x11 => ['refining_stone', COUNT], 0x12 => ['divine_dew', COUNT],
          0x13 => ['arena_medal', COUNT], 0x14 => ['blessing', COUNT + [[:u8, 'element']]],
          0x15 => ['conquest_lance', COUNT], 0x16 => ['accessory', ID_TAG],
          0x17 => ['fb_conversation', [[:u8, 'support_rank']] + ID_TAG],
          0x19 => ['arena_crown', COUNT], 0x1A => ['heroic_grail', COUNT], 0x1B => ['aether_stone', COUNT_ID_TAG],
          0x1C => ['throne', COUNT + [[:u8, 'throne_type']]], 0x1D => ['summoning_ticket', COUNT_ID_TAG],
          0x1E => ['dragonflower', COUNT + [[:u8, 'move_type']]],
          0x20 => ['combat_manual', ID_TAG + [[:u8, 'rarity']]], 0x21 => ['rr_affinity', COUNT],
          0x22 => ['havoc_axe', COUNT], 0x23 => ['background_music', ID_TAG], 0x24 => ['forma_torch', COUNT_ID_TAG],
          0x25 => ['midgard_gem', COUNT], 0x27 => ['divine_code', COUNT_ID_TAG], 0x2B => ['forma_soul', COUNT],
          0x2C => ['guardian_shield', COUNT], 0x2D => ['trait_fruit', COUNT], 0x2E => ['celestial_stone', COUNT],
          0x2F => ['ascendant_floret', COUNT], 0x32 => ['binding_torch', COUNT_ID_TAG],
          0x34 => ['aides_essence', COUNT], 0x35 => ['hero_stamina', COUNT_ID_TAG],
        }.freeze

        # Read a pointer to a reward payload, whose byte size is `overview_int(size_off, size_xor)` (relative to the
        # pointer), as a list of rewards (nil when the pointer is 0).
        def read_reward_payload(key, size_off: 0x08, size_xor: 0)
          size = overview_int(size_off, size_xor)
          off = get_long
          insert(key, off.zero? ? nil : RewardPayload.decode(@buff.byteslice(off, size)))
        end

        def self.decode(payload)
          return nil if payload.nil? || payload.bytesize < 0x18

          cipher = OpenSSL::Cipher.new('aes-128-ctr')
          cipher.decrypt
          cipher.key = Readers::Utility::RewardReader::ENCR_KEY
          cipher.iv = payload.byteslice(-0x10, 0x10)
          parse((cipher.update(payload.byteslice(0, payload.bytesize - 0x18)) + cipher.final).b).first
        end

        # Rewards of a decrypted `reward_definition`, and the byte size they use.
        def self.parse(data)
          pos = 1
          list = Array.new(data.getbyte(0)) do
            reward, pos = decode_one(data, pos)
            reward
          end
          [list, pos]
        end

        def self.decode_one(data, pos)
          kind = data.getbyte(pos)
          type, fields = KINDS.fetch(kind) { [nil, []] }
          reward = { 'kind' => kind, '_type' => type }
          pos += 1
          fields.each { |field, key| pos = decode_field(data, pos, reward, field, key) }
          [reward, pos]
        end

        # Read one field at `pos` into `reward`, returning the position after it.
        def self.decode_field(data, pos, reward, field, key)
          if field == :u8_string
            len = reward['len'] = data.getbyte(pos)
            reward[key] = data.byteslice(pos + 1, len).force_encoding(Encoding::UTF_8)
            return pos + 1 + len
          end

          format, size = FIELD_FORMATS.fetch(field)
          value = data.byteslice(pos, size).unpack1(format)
          reward[key] = field == :bool ? value != 0 : value
          pos + size
        end
      end
    end
  end
end
