# frozen_string_literal: true

module FehExtractor
  module Skills
    module Description
      # One effect of a list: `grants Atk/Spd+5 to unit`, `unit deals +5 damage`...
      module Effects
        include Vocabulary

        # fixed phrases, compared after lowercasing their first letter
        PHRASES = {
          "neutralizes effects that guarantee foe's follow-up attacks and effects that prevent unit's follow-up attacks" =>
            { 'type' => 'neutralize', 'what' => 'follow_up_blockers' },
          "neutralizes effects that prevent unit's follow-up attacks" => { 'type' => 'neutralize',
                                                                           'what' => 'unit_follow_up_prevention', },
          "neutralizes effects that guarantee foe's follow-up attacks" => { 'type' => 'neutralize',
                                                                            'what' => 'foe_follow_up_guarantee', },
          'neutralizes effects that inflict "Special cooldown charge -X" on unit' =>
            { 'type' => 'neutralize', 'what' => 'unit_special_charge_penalty' },
          'neutralizes effects that grant "Special cooldown charge +X" to foe or inflict "Special cooldown charge -X" on unit' =>
            { 'type' => 'neutralize', 'what' => 'special_charge_effects' },
          "calculates damage using the lower of foe's Def or Res" => { 'type' => 'lower_def_res' },
          'unit attacks twice' => { 'type' => 'attacks_twice', 'who' => 'unit' },
          'unit can counterattack regardless of foe\'s range' => { 'type' => 'counter_any_range' },
          'unit makes a guaranteed follow-up attack' => { 'type' => 'follow_up', 'who' => 'unit' },
          'foe cannot make a follow-up attack' => { 'type' => 'prevent_follow_up', 'who' => 'foe' },
          'unit cannot make a follow-up attack' => { 'type' => 'prevent_follow_up', 'who' => 'unit' },
          'foe cannot counterattack' => { 'type' => 'prevent_counter', 'who' => 'foe' },
          'unit cannot counterattack' => { 'type' => 'prevent_counter', 'who' => 'unit' },
          'unit transforms' => { 'type' => 'transform' },
          'removes the condition to transform' => { 'type' => 'always_transform' },
          'foe cannot recover HP during or after combat' => { 'type' => 'prevent_heal', 'who' => 'foe' },
          "neutralizes foe's \"reduces damage by X%\" effects from non-Special skills" =>
            { 'type' => 'neutralize', 'what' => 'foe_non_special_damage_reduction' },
          'disables foe\'s skills that "calculate damage using the lower of foe\'s Def or Res"' => { 'type' => 'disable_lower_def_res' },
          "foe can counterattack before unit's first attack" => { 'type' => 'foe_vantage' },
          "calculates damage using foe's Res" => { 'type' => 'target_res' },
          'unit can move to a space adjacent to that ally' => { 'type' => 'warp', 'within' => 1, 'of' => 'that_ally' },
          'inflicts status on those foes preventing counterattacks' => { 'type' => 'prevent_counter', 'who' => 'those_foes' },
          'calculates each stat penalty independently' => { 'type' => 'stat_penalty_independent' },
          "skill effect's Range is determined by unit's weapon's Range" => { 'type' => 'range_from_weapon' },
          "reduces damage from foe's first attack to a maximum of 1" => { 'type' => 'first_attack_damage_cap', 'value' => 1 },
          'neutralizes effects that grant "Special cooldown charge +X" to foe' => { 'type' => 'neutralize', 'what' => 'foe_special_charge_bonus' },
          'neutralizes effects that grant "Special cooldown charge +X" to foe or inflict "Special cooldown charge -X" on unit or ally' =>
            { 'type' => 'neutralize', 'what' => 'special_charge_effects' },
          'disables foe\'s effects that "calculate damage using the lower of foe\'s Def or Res"' => { 'type' => 'disable_lower_def_res' },
          'grants "effective against all weapon types" to unit' => { 'type' => 'effective', 'against' => ['all weapons'] },
          'foe cannot trigger Specials' => { 'type' => 'prevent_special', 'who' => 'foe' },
          'unit and target ally swap spaces' => { 'type' => 'swap' },
          'unit can move to a space within 2 spaces of any ally within 2 spaces of unit' => { 'type' => 'warp', 'within' => 2, 'ally_within' => 2 },
          "unit's Special cooldown count does not go down" => { 'type' => 'cooldown_frozen', 'who' => 'unit' },
          'neutralizes any Bonus effects active on that foe' => { 'type' => 'neutralize', 'what' => 'bonus_effects', 'who' => 'foe' },
          'unit moves 1 space away' => { 'type' => 'move_away', 'value' => 1 },
          'unit can use Harmonized Skill again' => { 'type' => 'harmonized_reset' },
          'unit can use Duo Skill again' => { 'type' => 'duo_reset' },
          'enables Canto' => { 'type' => 'keyword', 'keyword' => 'Canto' },
          're-enables Canto' => { 'type' => 're_enable_canto' },
          'neutralizes penalties' => { 'type' => 'neutralize', 'what' => 'penalties', 'who' => 'unit' },
          'neutralizes "reduces damage by X%" effects from non-Special skills' =>
            { 'type' => 'neutralize', 'what' => 'foe_non_special_damage_reduction' },
          'neutralizes "reduces damage by X%" effects from foe\'s non-Special skills' =>
            { 'type' => 'neutralize', 'what' => 'foe_non_special_damage_reduction' },
          "neutralizes effects that guarantee foe's follow-up attacks and effects that prevent unit's or ally's follow-up attacks" =>
            { 'type' => 'neutralize', 'what' => 'follow_up_blockers' },
          'unit can move to a space within 2 spaces of any ally within 2 spaces' => { 'type' => 'warp', 'within' => 2, 'ally_within' => 2 },
          'allies within 2 spaces of unit can move to any space within 2 spaces of unit' => { 'type' => 'guidance', 'within' => 2 },
          'unit survives with 1 HP' => { 'type' => 'survive' },
          'disables skills of all foes, excluding foe in combat' => { 'type' => 'disable_foe_skills_outside_combat' },
          'disables skills of all foes excluding foe in combat' => { 'type' => 'disable_foe_skills_outside_combat' },
          "disables unit's and foe's skills that change attack priority" => { 'type' => 'disable_priority_change' },
          'grants "unit can move 1 extra space" to unit' => { 'type' => 'extra_movement', 'value' => 1,
                                                              'target' => { 'who' => 'unit' }, },
          'if Canto has already been triggered, re-enables Canto' => { 'type' => 're_enable_canto' },
          'unit can make a follow-up attack before foe can counterattack' => { 'type' => 'desperation' },
          'foe\'s attack triggers unit\'s Special' => { 'type' => 'special_on_defense' },
          "neutralizes foe's \"reduces damage by X%\" effects from foe's non-Special skills" =>
            { 'type' => 'neutralize', 'what' => 'foe_non_special_damage_reduction' },
          'unit can counterattack before foe\'s first attack' => { 'type' => 'vantage' },
          'unit can make a follow-up attack before foe\'s next attack' => { 'type' => 'desperation' },
          "neutralizes effects that prevent unit's counterattacks" => { 'type' => 'neutralize',
                                                                        'what' => 'unit_counter_prevention', },
          'unit can move through foes\' spaces' => { 'type' => 'pass' },
          'skill effect\'s Range is treated as 1' => { 'type' => 'range_treated_as', 'range' => 1 },
          'calculates each stat bonus independently' => { 'type' => 'stat_bonus_independent' },
          "if unit's HP > 1 and foe would reduce unit's HP to 0, unit survives with 1 HP" => { 'type' => 'miracle' },
          "foe can counterattack regardless of unit's range, or foe's Range is the same as the distance between unit and foe" =>
            { 'type' => 'foe_can_counter' },
        }.transform_keys { |key| key.sub(/\A./, &:downcase) }.freeze

        STAT_CHANGE = /\A(?<stats>#{STATS})(?<sign>[+-])(?<amount>#{AMOUNT})\z/o
        GRAMMAR = [
          [/\AAccelerates Special trigger \(cooldown count-(?<n>\d+)\)\z/i,
           ->(m) { { 'type' => 'special_cooldown', 'value' => -m[:n].to_i } },],
          [/\ASlows Special trigger \(cooldown count\+(?<n>\d+)\)\z/i,
           ->(m) { { 'type' => 'special_cooldown', 'value' => m[:n].to_i } },],
          [/\A(?:grants )?Special cooldown charge \+(?<n>#{AMOUNT}) to (?<target>.+?) per attack\z/io,
           lambda { |m|
             { 'type' => 'special_charge', 'value' => Vocabulary.amount(m[:n]), 'target' => Targets.parse(m[:target]) }
           },],
          [/\Ainflicts Special cooldown charge -(?<n>#{AMOUNT}) on (?<target>.+?) per attack\z/io,
           lambda { |m|
             { 'type' => 'special_charge', 'value' => -Vocabulary.amount(m[:n]), 'target' => Targets.parse(m[:target]) }
           },],
          [/\AEffective against (?<classes>.+?) foes\z/i,
           ->(m) { { 'type' => 'effective', 'against' => Conditions.list(m[:classes]) } },],
          [/\AGrants (?<stats>#{STATS})\+(?<n>\d+)\z/o,
           ->(m) { { 'type' => 'stats', 'stats' => Vocabulary.stats(m[:stats]), 'value' => m[:n].to_i } },],
          [/\A(?<verb>grants|inflicts) (?<kind>bonus|penalty) (?:to|on) (?:(?<target>.+?)'s )?(?<stats>#{STATS})(?<during> during combat)? = (?<expr>.+)\z/io,
           ->(m) { formula_change(m) },],
          [/\A(?<who>unit )?deals \+(?<n>#{AMOUNT}) damage(?<per> per attack)?\z/io,
           ->(m) { { 'type' => 'damage', 'value' => Vocabulary.amount(m[:n]) } },],
          [/\A(?<who>unit )?deals \+(?<n>.+?) damage\z/io, lambda { |m|
            { 'type' => 'damage', 'value' => Values.parse(m[:n]) }
          },],
          [/\A(?:unit )?deals damage = (?<n>\d+)% of (?<who>unit|foe)'s (?<stat>Atk|Spd|Def|Res)\z/io,
           lambda { |m|
             { 'type' => 'damage',
               'value' => { 'percent' => m[:n].to_i, 'of' => m[:who], 'stat' => Vocabulary.stats(m[:stat]).first }, }
           },],
          [/\Areduces damage from (?<source>.+?) by an additional (?<n>\d+)\z/i,
           lambda { |m|
             { 'type' => 'damage_reduction', 'value' => m[:n].to_i, 'from' => m[:source], 'additional' => true }
           },],
          [/\Agrants another action to (?<target>.+)\z/i, lambda { |m|
            { 'type' => 'another_action', 'target' => Targets.parse(m[:target]) }
          },],
          [/\A(?<who>unit|target ally|target) can move (?<n>\d+) extra spaces?\z/i,
           ->(m) { { 'type' => 'extra_movement', 'value' => m[:n].to_i, 'target' => Targets.parse(m[:who]) } },],
          [/\Aneutralizes (?<who>unit|foe)'s bonuses(?: \((?<stats>#{STATS})\))?\z/io,
           ->(m) { { 'type' => 'neutralize', 'what' => 'bonuses', 'who' => m[:who] } },],
          [/\Aneutralizes (?<who>unit|foe)'s bonuses to (?<stats>#{STATS})\z/io,
           lambda { |m|
             { 'type' => 'neutralize', 'what' => 'bonuses', 'who' => m[:who], 'stats' => Vocabulary.stats(m[:stats]) }
           },],
          [/\Aneutralizes penalties on (?<who>unit|foe)\z/i, lambda { |m|
            { 'type' => 'neutralize', 'what' => 'penalties', 'who' => m[:who] }
          },],
          [/\Aneutralizes penalties to (?<who>unit|foe)'s (?<stats>#{STATS})\z/io,
           lambda { |m|
             { 'type' => 'neutralize', 'what' => 'penalties', 'who' => m[:who], 'stats' => Vocabulary.stats(m[:stats]) }
           },],
          [/\Areduces damage from (?<source>.+?) by (?<n>#{AMOUNT})%\z/io,
           ->(m) { { 'type' => 'damage_reduction', 'percent' => Vocabulary.amount(m[:n]), 'from' => m[:source] } },],
          [/\Areduces damage from (?<source>.+?) by (?<n>#{AMOUNT})\z/io,
           ->(m) { { 'type' => 'damage_reduction', 'value' => Vocabulary.amount(m[:n]), 'from' => m[:source] } },],
          [/\Areduces damage from (?<source>.+?) by (?<n>\d+)% of (?<who>unit|foe)'s (?<stat>Atk|Spd|Def|Res)\z/io,
           ->(m) { { 'type' => 'damage_reduction', 'value' => stat_percent(m), 'from' => m[:source] } },],
          [/\Areduces damage from (?<source>foe's (?:first )?attacks?) by (?<n>.+)\z/io,
           ->(m) { { 'type' => 'damage_reduction', 'value' => Values.parse(m[:n]), 'from' => m[:source] } },],
          [/\A(?:unit )?deals \+(?<n>#{AMOUNT}) damage when Special triggers\z/io,
           ->(m) { { 'type' => 'special_damage', 'value' => Vocabulary.amount(m[:n]) } },],
          [/\Atreats (?<who>unit|foe)'s (?<stat>Atk|Spd|Def|Res) as if granted \+(?<n>\d+)\z/i,
           lambda { |m|
             { 'type' => 'phantom_stat', 'who' => m[:who], 'stat' => Vocabulary.stats(m[:stat]).first,
               'value' => m[:n].to_i, }
           },],
          [/\Aneutralizes (?<who>unit|foe)'s penalties(?: to (?<stats>#{STATS}))?\z/io,
           lambda { |m|
             { 'type' => 'neutralize', 'what' => 'penalties', 'who' => m[:who],
               'stats' => m[:stats] && Vocabulary.stats(m[:stats]), }.compact
           },],
          [/\Atriggers ?(?<keyword>#{KEYWORD}) ?on (?<target>.+)\z/io,
           lambda { |m|
             { 'type' => 'keyword', 'keyword' => Vocabulary.keyword(m[:keyword]),
               'target' => Targets.parse(m[:target]), }
           },],
          [/\A(?:grants )?Special cooldown charge \+(?<n>#{AMOUNT}) per (?<who>unit|foe)'s attack\z/io,
           lambda { |m|
             { 'type' => 'special_charge', 'value' => Vocabulary.amount(m[:n]), 'target' => { 'who' => m[:who] } }
           },],
          [/\ANeutralizes "effective against (?<what>[a-z]+)" bonuses\z/i,
           ->(m) { { 'type' => 'neutralize', 'what' => 'effective', 'against' => [m[:what]] } },],
          [/\A(?<who>Foes|Allies) with Range = (?<range>\d) cannot move through spaces within (?<spaces>\d+) spaces of unit\z/i,
           lambda { |m|
             { 'type' => 'obstruct', 'who' => m[:who].downcase, 'range' => m[:range].to_i, 'within' => m[:spaces].to_i }
           },],
          [/\Areduces the percentage of foe's non-Special "reduce damage by X%" skills by (?<n>\d+)%\z/i,
           ->(m) { { 'type' => 'pierce_damage_reduction', 'percent' => m[:n].to_i } },],
          [/\A(?<verb>grants|inflicts) Special cooldown count(?<sign>[+-])(?<n>#{AMOUNT})(?: (?:to|on) (?<target>.+?))?(?: before (?<before>.+?'s first attack|.+?'s first follow-up attack))?\z/io,
           ->(m) { cooldown_count(m) },],
          [/\A(?:grants )?Special cooldown charge \+(?<n>#{AMOUNT}) per attack\z/io,
           lambda { |m|
             { 'type' => 'special_charge', 'value' => Vocabulary.amount(m[:n]), 'target' => { 'who' => 'unit' } }
           },],
          [/\AUnit can attack foes (?<n>\d) spaces away\z/i, lambda { |m|
            { 'type' => 'attack_range', 'range' => m[:n].to_i }
          },],
          [/\Ainflicts weapon-triangle disadvantage on (?<color>[a-z]+) foes\z/i,
           ->(m) { { 'type' => 'triangle_disadvantage', 'color' => m[:color] } },],
          [/\A(?:unit )?deals damage = (?<n>\d+)% of difference between stats\z/i,
           ->(m) { { 'type' => 'damage', 'value' => { 'percent' => m[:n].to_i, 'of' => 'stat_difference' } } },],
          [/\Areduces damage from attacks during combat and from area-of-effect Specials \(excluding Røkkr area-of-effect Specials\) by percentage = difference between stats × (?<n>\d+)\z/i,
           ->(m) { { 'type' => 'dodge', 'multiplier' => m[:n].to_i } },],
          [/\A(?<who>foe|unit) suffers \+(?<n>#{AMOUNT}) damage\z/io, ->(m) { { 'type' => 'damage_taken', 'who' => m[:who], 'value' => Vocabulary.amount(m[:n]) } }],
          [/\AGrants weapon-triangle advantage against (?<color>[a-z]+) foes\z/i, ->(m) { { 'type' => 'triangle_advantage', 'color' => m[:color] } }],
          [/\Adeals (?<n>\d+) damage to (?<target>unit|foe)(?<begins> as combat begins)?\z/i,
           ->(m) { { 'type' => m[:begins] ? 'precombat_damage' : 'fixed_damage', 'value' => m[:n].to_i, 'target' => Targets.parse(m[:target]) } },],
          [/\ASkill effect's Range is treated as (?<n>\d)\z/i, ->(m) { { 'type' => 'range_treated_as', 'range' => m[:n].to_i } }],
          [/\Arestores (?<n>#{AMOUNT}) HP\z/io, ->(m) { { 'type' => 'heal', 'value' => Vocabulary.amount(m[:n]), 'target' => { 'who' => 'unit' } } }],
          [/\Aboosts damage by (?<expr>.+)\z/i, ->(m) { { 'type' => 'damage', 'value' => Values.parse(m[:expr]) } }],
          [/\Areduces the percentage of foe's non-Special "reduces? damage by X%" skills by (?<n>\d+)%\z/i,
           ->(m) { { 'type' => 'pierce_damage_reduction', 'percent' => m[:n].to_i } },],
          [/\Areduces the effect of ?(?<keyword>#{KEYWORD}) ?by (?<n>\d+)%\z/io,
           ->(m) { { 'type' => 'reduce_status_effect', 'status' => Vocabulary.keyword(m[:keyword]), 'percent' => m[:n].to_i } },],
          [/\A(?<who>foes) with Range = (?<range>\d) cannot move through spaces adjacent to unit\z/i,
           ->(m) { { 'type' => 'obstruct', 'who' => 'foes', 'range' => m[:range].to_i, 'within' => 1 } },],
          [/\Ainflicts "restricts movement to 1 space" on (?<target>.+)\z/i, ->(m) { { 'type' => 'gravity', 'target' => Targets.parse(m[:target]) } }],
          [/\ADecreases Spd difference necessary for unit to make a follow-up attack by (?<n>\d+)\z/i, ->(m) { { 'type' => 'follow_up_threshold', 'value' => -m[:n].to_i } }],
          [/\Agrants an additional \+(?<n>\d+) to each corresponding stat for (?<target>.+)\z/i,
           ->(m) { { 'type' => 'additional_bonus', 'value' => m[:n].to_i, 'target' => Targets.parse(m[:target]) } },],
          [/\A(?:unit )?deals (?<n>\d+) damage to (?<target>.+)\z/i, ->(m) { { 'type' => 'fixed_damage', 'value' => m[:n].to_i, 'target' => Targets.parse(m[:target]) } }],
          [/\A(?:grants )?Special cooldown charge \+(?<n>#{AMOUNT}) to (?<target>unit|foe)\z/io,
           ->(m) { { 'type' => 'special_charge', 'value' => Vocabulary.amount(m[:n]), 'target' => Targets.parse(m[:target]) } },],
          [/\AEnables ?(?<keyword>#{KEYWORD}) ?during turns (?<from>\d+) through (?<to>\d+)\z/io,
           ->(m) { { 'type' => 'keyword', 'keyword' => Vocabulary.keyword(m[:keyword]), 'turns' => [m[:from].to_i, m[:to].to_i] } },],
          [/\Aenables unit to use ?(?<keyword>#{KEYWORD}) ?on ally\z/io, ->(m) { { 'type' => 'keyword', 'keyword' => Vocabulary.keyword(m[:keyword]) } }],
          [/\Arestores (?<n>\d+)% of (?<who>unit|target)'s maximum HP\z/i, ->(m) { { 'type' => 'heal', 'value' => { 'percent' => m[:n].to_i, 'of' => m[:who], 'stat' => 'hp' }, 'target' => Targets.parse(m[:who]) } }],
          [/\A(?:unit )?deals damage = (?<expr>.+?)(?<special> when Special triggers)?\z/i,
           ->(m) { { 'type' => m[:special] ? 'special_damage' : 'damage', 'value' => Values.parse(m[:expr]) } },],
          [/\Areduces damage from (?<source>.+?) by (?<additional>an additional )?(?<expr>.+)\z/i,
           ->(m) { { 'type' => 'damage_reduction', 'value' => Values.parse(m[:expr]), 'from' => m[:source], 'additional' => !m[:additional].nil? } },],
          [/\AEffect: ?(?<keyword>#{KEYWORD})\z/io, lambda { |m|
            { 'type' => 'keyword', 'keyword' => Vocabulary.keyword(m[:keyword]) }
          },],
          [/\A(?<verb>grants|inflicts) (?<items>.+?)(?: |(?<=】))(?:to|on) (?<target>.+)\z/io, ->(m) { grant(m) }],
          [/\A(?<verb>grants|inflicts) (?<items>.+?)\z/io, ->(m) { grant(m, implicit: true) }],
          [/\Aunit makes a guaranteed follow-up attack\z/i, ->(_) { { 'type' => 'follow_up', 'who' => 'unit' } }],
          [/\Afoe cannot make a follow-up attack\z/i, ->(_) { { 'type' => 'prevent_follow_up', 'who' => 'foe' } }],
          [/\Aunit cannot make a follow-up attack\z/i, ->(_) { { 'type' => 'prevent_follow_up', 'who' => 'unit' } }],
          [/\A(?:enables|triggers|grants|unit can use) ?(?<keyword>#{KEYWORD})\z/io,
           ->(m) { { 'type' => 'keyword', 'keyword' => Vocabulary.keyword(m[:keyword]) } },],
          [/\Arestores (?<n>#{AMOUNT}) HP to (?<target>.+)\z/io,
           ->(m) { { 'type' => 'heal', 'value' => Vocabulary.amount(m[:n]), 'target' => Targets.parse(m[:target]) } },],
          [/\Aunit can counterattack regardless of foe's range\z/i, ->(_) { { 'type' => 'counter_any_range' } }],
        ].freeze

        module_function

        def parse(text)
          text = text.strip
          phrase = PHRASES[text.sub(/\A./, &:downcase)]
          return phrase.dup if phrase

          GRAMMAR.each do |pattern, builder|
            match = pattern.match(text)
            node = builder.call(match) if match
            return node if node
          end
          { 'type' => 'text', 'text' => text }
        end

        # `grants Atk+5,【Null Follow-Up】, and Deep Wounds to unit`
        def grant(match, implicit: false)
          items = Text.split_top_level(match[:items], /,? and(?= |【) ?|, ?/).map { |item| item(item) }
          return if items.any?(&:nil?)

          verb = match[:verb].downcase
          node = { 'type' => verb == 'grants' ? 'grant' : 'inflict', 'items' => items }
          node['target'] = if implicit
                             { 'who' => verb == 'grants' ? 'unit' : 'foe' }
                           else
                             Targets.parse(match[:target])
                           end
          node
        end

        def cooldown_count(match)
          value = Vocabulary.amount(match[:n])
          value = -value if match[:sign] == '-' && value.is_a?(Integer)
          node = { 'type' => 'cooldown_count', 'value' => value }
          node['target'] = Targets.parse(match[:target]) if match[:target]
          node['before'] = match[:before] if match[:before]
          node
        end

        def item(text)
          if (change = STAT_CHANGE.match(text))
            value = Vocabulary.amount(change[:amount])
            value = -value if change[:sign] == '-' && value.is_a?(Integer)
            { 'stats' => Vocabulary.stats(change[:stats]), 'value' => value }
          elsif text.match?(/\A#{KEYWORD}\z/o)
            { 'status' => Vocabulary.keyword(text) }
          elsif text.match?(/\A[A-Z][a-z]+(?: [A-Z][a-z]+)*\z/)
            { 'status' => text }
          end
        end

        def stat_percent(match)
          { 'percent' => match[:n].to_i, 'of' => match[:who], 'stat' => Vocabulary.stats(match[:stat]).first }
        end

        def formula_change(match)
          bonus = match[:kind].downcase == 'bonus'
          node = { 'type' => bonus ? 'grant' : 'inflict',
                   'items' => [{ 'stats' => Vocabulary.stats(match[:stats]), 'value' => Values.parse(match[:expr]) }],
                   'target' => if match[:target]
                                 Targets.parse(match[:target])
                               else
                                 { 'who' => bonus ? 'unit' : 'foe' }
                               end, }
          match[:during] ? node.merge('scope' => 'combat') : node
        end
      end
    end
  end
end
