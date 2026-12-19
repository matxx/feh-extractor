# frozen_string_literal: true

module FehExtractor
  module Skills
    module Description
      # The conditions of an `If ...,` clause.
      #
      # Conditions joined by `or` / `and` become `{ 'any' => [...] }` / `{ 'all' => [...] }`
      # when every part is understood; otherwise the whole clause stays text.
      module Conditions
        include Vocabulary

        WHO = '(?<who>unit|foe|target|target ally)'
        COMPARE = '(?<op>≥|≤|=|>|<)'
        # the subject an elided condition borrows: `unit initiates combat or is within 2 spaces of an ally`
        SUBJECT = /\A(?:target ally|unit|foe|target)\b/
        GRAMMAR = [
          [/\A#{WHO} initiates combat\z/o, ->(m) { { 'type' => 'initiates', 'who' => m[:who] } }],
          [/\A#{WHO}'s HP #{COMPARE} (?<value>\d+)%(?<start> at start of combat)?\z/o,
           ->(m) { compare('hp_percent', m) },],
          [/\A#{WHO}'s HP is (?<full>not )?full\z/o,
           ->(m) { { 'type' => 'hp_full', 'who' => m[:who], 'full' => m[:full].nil? } },],
          [/\A#{WHO}'s (?<stat>HP|Atk|Spd|Def|Res) #{COMPARE} (?<other>unit|foe)'s (?<stat2>HP|Atk|Spd|Def|Res)(?:(?<sign>[+-])(?<plus>\d+))?\z/o,
           ->(m) { stat_compare(m) },],
          [/\A#{WHO}'s Range = (?<range>\d)\z/o, lambda { |m|
            { 'type' => 'range', 'who' => m[:who], 'range' => m[:range].to_i }
          },],
          [/\A#{WHO} is within (?<spaces>\d+) spaces of an ally\z/o,
           ->(m) { { 'type' => 'near_ally', 'who' => m[:who], 'within' => m[:spaces].to_i } },],
          [/\A#{WHO} is not within (?<spaces>\d+) spaces of an ally\z/o,
           ->(m) { { 'type' => 'near_ally', 'who' => m[:who], 'within' => m[:spaces].to_i, 'negated' => true } },],
          [/\A#{WHO} is adjacent to an ally\z/o, ->(m) { { 'type' => 'near_ally', 'who' => m[:who], 'within' => 1 } }],
          [/\A#{WHO} is not adjacent to an ally\z/o,
           ->(m) { { 'type' => 'near_ally', 'who' => m[:who], 'within' => 1, 'negated' => true } },],
          [/\A(?<keyword>#{KEYWORD}) ?is active on #{WHO}\z/o,
           ->(m) { { 'type' => 'status_active', 'who' => m[:who], 'status' => Vocabulary.keyword(m[:keyword]) } },],
          [/\A#{WHO} transforms\z/o, ->(m) { { 'type' => 'transforms', 'who' => m[:who] } }],
          [/\A#{WHO} is transformed\z/o, ->(m) { { 'type' => 'transforms', 'who' => m[:who] } }],
          [/\A#{WHO} uses (?<weapons>[a-z ,]+?)(?: weapons?| attacks?)?\z/o,
           ->(m) { { 'type' => 'weapon', 'who' => m[:who], 'weapons' => list(m[:weapons]) } },],
          [/\A#{WHO} is (?<move>infantry|armored|cavalry|flying)\z/o,
           ->(m) { { 'type' => 'move', 'who' => m[:who], 'move' => m[:move] } },],
          [/\A#{WHO} is adjacent to only beast or dragon allies\z/o, lambda { |m|
            { 'type' => 'only_beast_dragon_adjacent', 'who' => m[:who] }
          },],
          [/\A#{WHO} is not adjacent to any ally\z/o,
           ->(m) { { 'type' => 'near_ally', 'who' => m[:who], 'within' => 1, 'negated' => true } },],
          [/\A#{WHO} is within (?<spaces>\d+) spaces of a foe\z/o,
           ->(m) { { 'type' => 'near_foe', 'who' => m[:who], 'within' => m[:spaces].to_i } },],
          [/\Athere is an ally within (?<rows>\d+) rows or (?<columns>\d+) columns centered on unit\z/,
           lambda { |m|
             { 'type' => 'near_ally', 'who' => 'unit', 'rows' => m[:rows].to_i, 'columns' => m[:columns].to_i }
           },],
          [/\A(?:the )?number of allies adjacent to unit #{COMPARE} (?<value>\d+)\z/o,
           ->(m) { { 'type' => 'adjacent_allies', 'op' => m[:op], 'value' => m[:value].to_i } },],
          [/\A#{WHO} has (?<what>bonuses|penalties)\z/o, ->(m) { { 'type' => "has_#{m[:what]}", 'who' => m[:who] } }],
          [/\A#{WHO} can make a follow-up attack\z/o, ->(m) { { 'type' => 'can_follow_up', 'who' => m[:who] } }],
          [/\A#{WHO} has weapon-triangle (?<what>advantage|disadvantage)\z/o, lambda { |m|
            { 'type' => "triangle_#{m[:what]}", 'who' => m[:who] }
          },],
          [/\A(?<who>unit|foe|unit or foe) initiates combat after moving to a different space\z/,
           ->(m) { { 'type' => 'initiates_after_moving', 'who' => m[:who] } },],
          [/\A#{WHO}'s HP > 1 and foe would reduce unit's HP to 0(?: during combat)?\z/o, lambda { |m|
            { 'type' => 'would_die', 'who' => m[:who] }
          },],
          [/\A#{WHO} is defeated in combat\z/o, ->(m) { { 'type' => 'defeated', 'who' => m[:who] } }],
          [/\AAn? Assist skill is used\z/i, ->(_) { { 'type' => 'assist_used', 'kinds' => ['any'] } }],
          [/\Aa skill compares unit's (?<stat>Atk|Spd|Def|Res) to a foe's or ally's (?:Atk|Spd|Def|Res)\z/,
           ->(m) { { 'type' => 'stat_check', 'stat' => Vocabulary.stats(m[:stat]).first } },],
          [/\A(?<who>unit|unit's or foe|foe)'s Special is ready or (?:unit's Special )?triggered before or during this combat\z/,
           ->(m) { { 'type' => 'special_ready_or_triggered', 'who' => m[:who].sub("unit's or foe", 'unit_or_foe') } },],
          [/\A(?:(?<who>unit|foe)'s )?Special triggers before or during combat\z/,
           ->(m) { { 'type' => 'special_ready_or_triggered', 'who' => m[:who] || 'unit' } },],
          [/\Aa foe uses (?<weapons>[a-z ,]+?)(?: damage)? and initiates combat against an ally (?:within (?<spaces>\d+) spaces of|(?<adjacent>adjacent to)) unit\z/,
           ->(m) { { 'type' => 'foe_attacks_ally', 'weapons' => list(m[:weapons]), 'within' => m[:adjacent] ? 1 : m[:spaces].to_i } },],
          [/\Afoe with Range = (?<range>\d) initiates combat against an ally (?:within (?<spaces>\d+) spaces of|(?<adjacent>adjacent to)) unit\z/,
           ->(m) { { 'type' => 'foe_attacks_ally', 'range' => m[:range].to_i, 'within' => m[:adjacent] ? 1 : m[:spaces].to_i } },],
          [/\Aally within (?<spaces>\d+) spaces of unit initiates combat\z/, ->(m) { { 'type' => 'ally_initiates', 'within' => m[:spaces].to_i } }],
          [/\Aunit is within (?<spaces>\d+) spaces of (?:a |unit's )?support partner\z/, ->(m) { { 'type' => 'near_support', 'within' => m[:spaces].to_i } }],
          [/\ADuo Skill has already been used\z/, ->(_) { { 'type' => 'duo_used' } }],
          [/\A#{WHO} is (?<n>\d) spaces from (?:unit|foe)\z/o, ->(m) { { 'type' => 'distance', 'who' => m[:who], 'spaces' => m[:n].to_i } }],
          [/\A#{WHO} does not use (?<weapons>[a-z ,]+?)\z/o, ->(m) { { 'type' => 'weapon', 'who' => m[:who], 'weapons' => list(m[:weapons]), 'negated' => true } }],
          [/\A#{WHO} deals damage to (?:foe|unit) using a Special\z/o, ->(m) { { 'type' => 'special_damage_dealt', 'who' => m[:who] } }],
          [/\A#{WHO}'s attack can trigger (?:unit|foe|ally)'s Special\z/o, ->(m) { { 'type' => 'can_trigger_special', 'who' => m[:who] } }],
          [/\A(?<who>ally|unit's or foe)'s attack can trigger (?:unit|ally)'s Special\z/,
           ->(m) { { 'type' => 'can_trigger_special', 'who' => m[:who].sub("unit's or foe", 'unit_or_foe') } },],
          [/\A#{WHO}'s max Special cooldown count value #{COMPARE} (?<value>\d+)\z/o,
           ->(m) { { 'type' => 'max_cooldown', 'who' => m[:who], 'op' => m[:op], 'value' => m[:value].to_i } },],
          [/\Ait is unit's first combat initiated by (?:foe|unit) or first combat initiated by (?:unit|foe) that turn\z/,
           ->(_) { { 'type' => 'first_combat_of_turn' } },],
          [/\Aunit has not used or been the target of an Assist skill during the current turn\z/, ->(_) { { 'type' => 'no_assist_this_turn' } }],
          [/\Adefending in Aether Raids, at the start of enemy turn 1, if conditions for transforming are met\z/,
           ->(_) { { 'type' => 'aether_raids_defense_transform' } },],
          [/\A#{WHO} is within (?<spaces>\d+) spaces of an ally with HP #{COMPARE} (?<value>\d+)%\z/o,
           ->(m) { { 'type' => 'near_ally', 'who' => m[:who], 'within' => m[:spaces].to_i, 'ally_hp' => { 'op' => m[:op], 'value' => m[:value].to_i } } },],
          [/\ACanto has already been triggered(?: by (?<who>target ally|unit))?\z/, ->(m) { { 'type' => 'canto_triggered', 'who' => m[:who] || 'unit' } }],
          [/\A#{WHO} triggers the "attacks twice" effect\z/o, ->(m) { { 'type' => 'attacks_twice', 'who' => m[:who] } }],
          [/\Ain combat against an? (?<what>[a-z]+) foe(?: or (?<what2>[a-z]+) foe)?\z/, ->(m) { { 'type' => 'foe_kind', 'kinds' => [m[:what], m[:what2]].compact } }],
          [/\Ait is an (?<parity>odd|even)-numbered turn\z/, ->(m) { { 'type' => "#{m[:parity]}_turn" } }],
          [/\A#{WHO} uses an Assist skill on the current turn\z/o, ->(m) { { 'type' => 'assist_used_this_turn', 'who' => m[:who] } }],
          [/\Athis Special is triggered\z/, ->(_) { { 'type' => 'special_triggers', 'who' => 'unit' } }],
          [/\A(?:unit's )?conditions for transforming are met\z/, ->(_) { { 'type' => 'can_transform' } }],
          [/\Aany foe is within (?<rows>\d+) (?:rows or \d+ columns|columns or \d+ rows) centered on unit\z/,
           ->(m) { { 'type' => 'near_foe', 'who' => 'unit', 'rows' => m[:rows].to_i, 'columns' => m[:rows].to_i } },],
          [/\A(?<who>unit's or ally's|ally's) (?<stat>Atk|Spd|Def|Res) #{COMPARE} foe's (?:Atk|Spd|Def|Res)\z/o,
           ->(m) { { 'type' => 'stat_compare', 'who' => m[:who].delete("'s").sub(' or ally', '_or_ally'), 'stat' => Vocabulary.stats(m[:stat]).first, 'op' => m[:op], 'other' => 'foe', 'other_stat' => Vocabulary.stats(m[:stat]).first } },],
          [/\Aany foes? within (?<rows>\d+) rows or \d+ columns centered on unit ha(?:ve|s) (?<stat>Atk|Spd|Def|Res|HP) #{COMPARE} unit's (?:Atk|Spd|Def|Res|HP)(?:(?<sign>[+-])(?<n>\d+))?\z/o,
           ->(m) { { 'type' => 'foe_in_area_stat', 'rows' => m[:rows].to_i, 'stat' => Vocabulary.stats(m[:stat]).first, 'op' => m[:op], 'plus' => (m[:n].to_i * (m[:sign] == '-' ? -1 : 1)) } },],
          [/\Aany foe's (?<stat>Atk|Spd|Def|Res|HP) #{COMPARE} unit's (?:Atk|Spd|Def|Res|HP)(?:(?<sign>[+-])(?<n>\d+))? and that foe is adjacent to another foe\z/o,
           ->(m) { { 'type' => 'foe_stat_adjacent_foe', 'stat' => Vocabulary.stats(m[:stat]).first, 'op' => m[:op], 'plus' => (m[:n].to_i * (m[:sign] == '-' ? -1 : 1)) } },],
          [/\Aa bonus granted by a skill like Rally or Hone is active on unit\z/, ->(_) { { 'type' => 'rally_bonus_active', 'who' => 'unit' } }],
          [/\A(?:unit's )?Special cooldown count is at its maximum value after combat\z/, ->(_) { { 'type' => 'special_cooldown_max', 'who' => 'unit', 'at' => 'after_combat' } }],
          [/\Aunit receives consecutive attacks(?: and foe uses (?:an? )?(?<weapons>[a-z ,]+))?\z/,
           ->(m) { { 'type' => 'consecutive_attacks', 'weapons' => m[:weapons] && list(m[:weapons]) }.compact },],
          [/\A#{WHO} can (?:perform|make) a follow-up attack\z/o, ->(m) { { 'type' => 'can_follow_up', 'who' => m[:who] } }],
          [/\Aunit initiates combat after an ally has already acted\z/, ->(_) { { 'type' => 'initiates_after_ally_acted' } }],
          [/\A(?<weapons>[a-z ,]+?) foe initiates combat against an ally within (?<spaces>\d+) spaces of unit\z/,
           ->(m) { { 'type' => 'foe_attacks_ally', 'weapons' => list(m[:weapons]), 'within' => m[:spaces].to_i } },],
          [/\Aattacking in Aether Raids\z/, ->(_) { { 'type' => 'aether_raids_attack' } }],
          [/\A#{WHO} attacked\z/o, ->(m) { { 'type' => 'attacked', 'who' => m[:who] } }],
          [/\A#{WHO} deals damage to (?:foe|unit)(?: during combat)?\z/o, lambda { |m|
            { 'type' => 'deals_damage', 'who' => m[:who] }
          },],
          [/\A(?:(?<who>unit|foe)'s )?Special triggers\z/, lambda { |m|
            { 'type' => 'special_triggers', 'who' => m[:who] || 'unit' }
          },],
          [/\A(?:(?<who>unit|foe)'s )?Special triggered\z/, lambda { |m|
            { 'type' => 'special_triggered', 'who' => m[:who] || 'unit' }
          },],
          [/\A#{WHO} triggers Savior\z/o, ->(m) { { 'type' => 'savior', 'who' => m[:who] } }],
          [/\ACanto triggers\z/, ->(_) { { 'type' => 'canto_triggers' } }],
          [/\ASing or Dance is used\z/, ->(_) { { 'type' => 'refresh_used' } }],
          [/\Adefending in Aether Raids\z/, ->(_) { { 'type' => 'aether_raids_defense' } }],
          [/\Ahealing an ally with a staff\z/, ->(_) { { 'type' => 'staff_heal' } }],
          [/\A(?<var>[XYZ]) (?<op>≥|≤|=|>|<) (?<value>\d+)\z/, lambda { |m|
            { 'type' => 'variable', 'var' => m[:var], 'op' => m[:op], 'value' => m[:value].to_i }
          },],
          [/\A(?:(?<who>unit)'s )?Special cooldown count is at its maximum value\z/,
           ->(m) { { 'type' => 'special_cooldown_max', 'who' => m[:who] || 'unit' } },],
          [/\A#{WHO}'s attack can trigger (?:unit|foe)'s Special\z/o, lambda { |m|
            { 'type' => 'can_trigger_special', 'who' => m[:who] }
          },],
          [/\A#{WHO}'s attack triggers (?:unit|foe)'s Special\z/o, lambda { |m|
            { 'type' => 'special_triggers', 'who' => m[:who] }
          },],
          [/\A#{WHO}'s Special is ready\z/o, ->(m) { { 'type' => 'special_ready', 'who' => m[:who] } }],
          [/\Adecreasing the Spd difference necessary to make a follow-up attack by (?<n>\d+) would allow unit to trigger a follow-up attack(?: \(excluding guaranteed or prevented follow-ups\))?\z/,
           ->(m) { { 'type' => 'potent_check', 'spd' => m[:n].to_i } },],
          [/\Aa (?<kinds>Rally|movement|Rally or movement) Assist skill(?: \([^)]*\))? is used by unit(?<or> or targets unit)?\z/,
           ->(m) { { 'type' => 'assist_used', 'kinds' => m[:kinds].split(' or '), 'targets_unit' => !m[:or].nil? } },],
        ].freeze

        module_function

        def parse(text)
          text = text.strip.sub(/(?<! or) during combat\z/, '')
          text, notes = Text.strip_trailing_groups(text)
          node = parse_text(text)
          notes.any? ? node.merge('notes' => notes) : node
        end

        def parse_text(text)
          atom(text) || join(text, ' or ', 'any') || join(text, ' and ', 'all') ||
            { 'type' => 'text', 'text' => text }
        end

        def atom(text)
          GRAMMAR.each do |pattern, builder|
            match = pattern.match(text)
            return builder.call(match) if match
          end
          nil
        end

        # Find the split of `text` on `word` where every part is a known condition.
        def join(text, word, key)
          pieces = Text.split_top_level(text, /,? #{word.strip}(?=[ 【])|, (?=if )/)
          return if pieces.size < 2

          nodes = partition(pieces, word, nil)
          { key => nodes } if nodes && nodes.size > 1
        end

        # => [node, ...] for the first grouping of `pieces` into known conditions, or nil
        def partition(pieces, word, subject)
          return [] if pieces.empty?

          pieces.size.downto(1) do |count|
            part = pieces.first(count).join(" #{word.strip} ").sub(/\Aif ?/, '').strip
            node = atom(part) || (subject && atom("#{subject} #{part}"))
            next unless node

            rest = partition(pieces.drop(count), word, part[SUBJECT] || subject)
            return [node, *rest] if rest
          end
          nil
        end

        def compare(type, match)
          node = { 'type' => type, 'who' => match[:who], 'op' => match[:op], 'value' => match[:value].to_i }
          node['at'] = 'start_of_combat' if match[:start]
          node
        end

        def stat_compare(match)
          node = { 'type' => 'stat_compare', 'who' => match[:who], 'stat' => Vocabulary.stats(match[:stat]).first,
                   'op' => match[:op], 'other' => match[:other], 'other_stat' => Vocabulary.stats(match[:stat2]).first, }
          node['plus'] = match[:plus].to_i * (match[:sign] == '-' ? -1 : 1) if match[:plus]
          node
        end

        def list(text)
          text.split(/, (?:or |and )?| or | and /).map(&:strip).reject(&:empty?)
        end
      end
    end
  end
end
