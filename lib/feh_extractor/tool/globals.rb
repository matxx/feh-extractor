# frozen_string_literal: true

module FehExtractor
  module Tool
    module Globals
      GREEN_TEXT = "\e[1;92m"
      YELLOW_TEXT = "\e[1;93m"
      GREY_TEXT = "\e[1;30m"
      YELLOW_BG = "\e[1;30;103m"
      RED_BG = "\e[1;37;101m"
      RESET_TEXT = "\e[0m"
      TODO = "#{YELLOW_BG}! TODO#{RESET_TEXT}: ".freeze
      WARNING = "#{YELLOW_BG}! WARNING#{RESET_TEXT}: ".freeze
      ERROR = "#{RED_BG}! ERROR#{RESET_TEXT}: ".freeze

      TIME_FORMAT = '%Y-%m-%dT%H:%M:%SZ'
      MIN_TIME = Time.at(0).utc.strftime(TIME_FORMAT).freeze
      MAX_TIME = Time.at(0x7FFFFFFF).utc.strftime(TIME_FORMAT).freeze

      DIFFICULTIES = %w[Normal Hard Lunatic Infernal Abyssal Celestial].freeze
      ROMAN = ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII', 'XIII', 'XIV', 'XV'].freeze

      MOVE_TYPE = %w[Infantry Armored Cavalry Flying].freeze
      WEAPON_TYPE = [
        'Red Sword',  'Blue Lance',  'Green Axe',
        'Red Bow',    'Blue Bow',    'Green Bow',    'Colorless Bow',
        'Red Dagger', 'Blue Dagger', 'Green Dagger', 'Colorless Dagger',
        'Red Tome',   'Blue Tome',   'Green Tome',   'Colorless Tome',
        'Colorless Staff',
        'Red Breath', 'Blue Breath', 'Green Breath', 'Colorless Breath',
        'Red Beast',  'Blue Beast',  'Green Beast',  'Colorless Beast',
      ].freeze

      WEAPON_CATEGORY = {
        0b111111111111111111111111 => 'All',
        0b000000000000000000000000 => 'None',

        0b111111110000000000000111 => 'Close',
        0b000000001111111111111000 => 'Ranged',

        0b111100000000011111111111 => 'Physical',
        0b000011111111100000000000 => 'Magical',

        0b000000000000011111111000 => 'Missile',

        0b000100010000100010001001 => 'Red',
        0b001000100001000100010010 => 'Blue',
        0b010001000010001000100100 => 'Green',
        0b100010001100010001000000 => 'Colorless',

        0b000000000000000000000111 => 'Melee',
        0b000000000000000001111000 => 'Bow',
        0b000000000000011110000000 => 'Dagger',
        0b000000000111100000000000 => 'Magic',
        0b000011110000000000000000 => 'Dragonstone',
        0b111100000000000000000000 => 'Beast',

        0b000000000000000000000001 => 'Sword',
        0b000000000000000000000010 => 'Lance',
        0b000000000000000000000100 => 'Axe',
        0b000000000000000000001000 => 'Red Bow',
        0b000000000000000000010000 => 'Blue Bow',
        0b000000000000000000100000 => 'Green Bow',
        0b000000000000000001000000 => 'Colorless Bow',
        0b000000000000000010000000 => 'Red Dagger',
        0b000000000000000100000000 => 'Blue Dagger',
        0b000000000000001000000000 => 'Green Dagger',
        0b000000000000010000000000 => 'Colorless Dagger',
        0b000000000000100000000000 => 'Red Tome',
        0b000000000001000000000000 => 'Blue Tome',
        0b000000000010000000000000 => 'Green Tome',
        0b000000000100000000000000 => 'Colorless Tome',
        0b000000001000000000000000 => 'Colorless Staff',
        0b000000010000000000000000 => 'Red Dragonstone',
        0b000000100000000000000000 => 'Blue Dragonstone',
        0b000001000000000000000000 => 'Green Dragonstone',
        0b000010000000000000000000 => 'Colorless Dragonstone',
        0b000100000000000000000000 => 'Red Beast',
        0b001000000000000000000000 => 'Blue Beast',
        0b010000000000000000000000 => 'Green Beast',
        0b100000000000000000000000 => 'Colorless Beast',
      }.freeze
      WEAPON_MASK = WEAPON_CATEGORY.invert.freeze

      ITEM_KIND = {
        0 => 'Orb', 1 => 'Hero', 2 => 'Hero Feather', 3 => 'Stamina Potion',
        4 => 'Dueling Crest', 5 => "Light's Blessing", 6 => 'Shard', 12 => 'Badge',
        13 => 'Battle Flag', 14 => 'Sacred Seal', 15 => 'AA Item', 16 => 'Sacred Coin',
        17 => 'Refining Stone', 18 => 'Divine Dew', 19 => 'Arena Medal',
        20 => 'Blessing', 21 => 'Conquest Lance', 22 => 'Accessory',
        23 => 'FB Conversation', 25 => 'Arena Crown', 26 => 'Heroic Grail',
        27 => 'AR Item', 28 => 'Throne', 29 => 'Summoning Ticket',
        30 => 'Dragonflower', 32 => 'Combat Manual', 33 => 'R&R Affinity', 34 => 'Havoc Axe', 35 => 'Music',
        36 => 'Forma Torch', 37 => 'Midgard Gem', 39 => 'Divine Code', 43 => 'Forma Soul',
        44 => 'Guardian Shield', 45 => 'Trait Fruit', 46 => 'Celestial Stone', 47 => 'Ascendant Floret',
        50 => 'Binding Torch', 52 => "Aide's Essence", 53 => 'Hero Stamina',
        'Lost Lore Team' => 'Lost Lore Team', 'Memento Points' => 'Memento Point',
      }.freeze

      COLOR = %w[Universal Scarlet Azure Verdant Transparent].freeze

      BLESSING = ['', 'Fire', 'Water', 'Wind', 'Earth', 'Light', 'Dark', 'Astra', 'Anima'].freeze
    end
  end
end
