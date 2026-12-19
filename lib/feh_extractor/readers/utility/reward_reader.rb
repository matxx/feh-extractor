# frozen_string_literal: true

require 'openssl'

module FehExtractor
  module Readers
    module Utility
      # Reader of the (AES-CTR encrypted) reward payloads.
      class RewardReader < IReader
        ENCR_KEY = [0x4B, 0x0D, 0xB4, 0x88, 0x61, 0x7C, 0x60, 0xA1, 0x2B, 0x09, 0x40, 0xE9, 0xED, 0x92, 0xA6,
                    0x8F,].pack('C*').freeze
        MAGIC = 0x160707001B9AD871

        FB_RANK = %w[C B A S].freeze
        AA_ITEM = [
          'Elixir', 'Fortifying Horn', 'Special Blade', 'Infantry Boots', "Naga's Tear",
          "Dancer's Veil", 'Lightning Charm', 'Panic Charm', 'Fear Charm', 'Pressure Charm',
        ].freeze

        # kind => [has_count, has_string, others]
        REWARDS = {
          0x00 => [true,  false, []], # Orb
          0x01 => [false, true,  [->(r) { r.read_short('rarity') }]], # Hero
          0x02 => [true,  false, []], # Feather
          0x03 => [true,  false, []], # Stamina Potion
          0x04 => [true,  false, []], # Dueling Crest
          0x05 => [true,  false, []], # Light's Blessing
          0x06 => [true,  false, [->(r) { r.read_bool('great') }, lambda { |r|
            r.insert('color', Tool::Globals::COLOR[r.get_byte])
          },],], # Exp
          0x0C => [true, false, [->(r) { r.read_bool('great') }, lambda { |r|
            r.insert('color', Tool::Globals::COLOR[r.get_byte + 1])
          },],], # Badge
          0x0D => [true,  false, []], # VG Stamina
          0x0E => [false, true,  []], # Seal
          0x0F => [true,  false, [->(r) { r.insert('item', AA_ITEM[r.get_byte]) }]],
          0x10 => [true,  false, []], # Sacred Coin
          0x11 => [true,  false, []], # Refining Stone
          0x12 => [true,  false, []], # Divine Dew
          0x13 => [true,  false, []], # Arena Medal
          0x14 => [true,  false, [->(r) { r.insert('element', Tool::Globals::BLESSING[r.get_byte]) }]], # Blessing
          0x15 => [true,  false, []], # GC Stamina
          0x16 => [false, true,  []], # Accessory
          0x17 => [false, true,  []], # FB conv
          0x19 => [true,  false, []], # Arena Crown
          0x1A => [true,  false, []], # Heroic Grail
          0x1B => [true,  true,  []], # AR Item
          0x1C => [true,  false, [->(r) { r.read_byte('color') }]],
          0x1D => [true,  true,  []], # Ticket
          0x1E => [true,  false, [->(r) { r.insert('move', Tool::Globals::MOVE_TYPE[r.get_byte]) }]], # Dragonflower
          0x20 => [false, true,  [->(r) { r.read_byte('rarity') }]], # Combat Manual
          0x22 => [true,  false, []], # RS Stamina
          0x23 => [true,  true,  []], # Music
          0x24 => [true,  true,  []], # HoF Stamina
          0x25 => [true,  false, []], # Midgard Gem
          0x27 => [true,  true,  []], # Divine Code
          0x2B => [true,  false, []], # Forma Soul
          0x2C => [true,  false, []], # FP Stamina
          0x2D => [true,  false, []], # Trait Fruit
          0x2E => [true,  false, []], # Celestial Stone
          0x32 => [true,  true,  []], # BW Stamina
          0x34 => [true,  false, []], # Aide's Essence
          0x35 => [true,  true,  []], # YTS Stamina
        }.freeze
        def initialize(buff) # rubocop:disable Lint/MissingSuper
          @header = ("\0" * 0x20).b
          @buff = buff.is_a?(String) ? buff.b : buff.pack('C*')
          @str_tbl = {}
          @i = 0
          @obj = nil
          @stack = []
        end

        def valid?
          super && overview_long(-(@i + 0x18)) == MAGIC
        end

        def parse
          return unless valid?

          cipher = OpenSSL::Cipher.new('aes-128-ctr')
          cipher.decrypt
          cipher.key = ENCR_KEY
          cipher.iv = @buff.byteslice(-0x10, 0x10)
          encrypted = @buff.byteslice(0, @buff.bytesize - 0x18)
          @buff = (cipher.update(encrypted) + cipher.final + @buff.byteslice(-0x18, 0x18)).b

          prepare_array
          get_byte.times { parse_one(get_byte) }
          finish
        end

        def parse_one(kind)
          prepare_object

          has_count, has_string, others = REWARDS.fetch(kind, [false, false, []])
          if Tool::Globals::ITEM_KIND.key?(kind) || kind == 0x17
            insert('kind', Tool::Globals::ITEM_KIND[kind])
          else
            insert('kind', "Unknow (#{kind})")
            puts "#{Tool::Globals::TODO}Unknow reward: #{kind}"
          end
          read_short('count') if has_count
          insert('rank', FB_RANK[get_byte]) if kind == 0x17
          if has_string
            l = get_byte
            insert('id_tag', self.class.decode_string(@buff.byteslice(@i, l) || ''))
            skip(l)
          end
          others.each { |f| f.call(self) }

          finish
        end
      end
    end
  end
end
