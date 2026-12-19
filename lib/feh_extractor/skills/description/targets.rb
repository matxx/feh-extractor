# frozen_string_literal: true

module FehExtractor
  module Skills
    module Description
      # Who an effect applies to: `unit`, `foe`, `allies within 2 spaces of unit`...
      #
      # => { 'who' => 'unit' | 'foe' | 'target' | 'allies' | 'foes' | ..., 'within' => 2, ... }
      module Targets
        SINGLE = {
          'unit' => 'unit', 'foe' => 'foe', 'target' => 'target', 'target ally' => 'target_ally',
          'target foe' => 'foe', 'that ally' => 'that_ally', 'the ally' => 'that_ally', 'ally' => 'ally',
          'that foe' => 'foe', 'all allies' => 'allies', 'all foes' => 'foes', 'those allies' => 'those_allies',
          'those foes' => 'those_foes', 'those units' => 'those_units', 'unit or ally' => 'unit_or_ally',
          'unit and target ally or unit and targeting ally' => 'unit_and_target', 'unit and target ally' => 'unit_and_target',
          'target ally or targeting ally' => 'target_ally', 'unit and those allies' => 'unit_and_those_allies',
          'unit and all allies' => 'unit_and_allies', 'nearest ally' => 'nearest_ally', 'closest foes' => 'nearest_foes', 'foes' => 'foes', 'allies' => 'allies', 'nearest foes' => 'nearest_foes',
        }.freeze

        AREA = '(?:within (?<spaces>\d+) spaces? of (?<of>unit|foe|target|that foe|target ally)|' \
               'within (?<rows>\d+) rows or (?<columns>\d+) columns centered on (?<of>unit|foe|target)|' \
               '(?<adjacent>adjacent to (?<of>unit|foe|target)))'

        GRAMMAR = [
          [/\A(?<include>unit|foe|target) and (?<who>allies|foes) #{AREA}\z/o, :area],
          [/\A(?<who>allies|foes|ally|foe) #{AREA}\z/o, :area],
          [/\A(?<who>foes) that are within (?<spaces>\d+) spaces of another foe\z/, lambda { |m|
            area(m).merge('of' => 'another_foe')
          },],
          [/\A(?:(?<include>unit) and )?(?<who>allies|foes) within (?<spaces>\d+) spaces\z/, :area],
          [/\A(?<who>adjacent) (?<group>allies|foes)\z/, :adjacent],
          [/\A(?<include>unit) and allies from the same titles as unit\z/, ->(_m) { { 'who' => 'allies', 'include' => 'unit', 'same_title' => true } }],
          [/\A(?<who>allies|foes) within (?<rows>\d+) (?:rows or \d+ columns|columns or \d+ rows) centered on unit\z/,
           ->(m) { { 'who' => m[:who], 'rows' => m[:rows].to_i, 'columns' => m[:rows].to_i } },],
          [/\A(?<who>target|target ally) and (?<group>allies|foes) within (?<spaces>\d+) spaces? of target\z/,
           ->(m) { { 'who' => m[:group], 'include' => 'target', 'within' => m[:spaces].to_i, 'of' => 'target' } },],
          [/\A(?:(?<include>unit) and )?Pair Up cohort\z/, ->(m) { { 'who' => 'pair_up_cohort', 'include' => m[:include] }.compact }],
          [/\A(?<who>ally|foe)(?: on the enemy team)? with the highest (?<stats>(?:HP|Atk|Spd|Def|Res)(?:\+(?:Atk|Spd|Def|Res))*)(?: total)?\z/,
           ->(m) { { 'who' => m[:who], 'highest' => m[:stats].split('+').map { |stat| Vocabulary::STAT_NAMES.fetch(stat) } } },],
          [/\A(?<who>allies|foes) in cardinal directions of unit\z/, ->(m) { { 'who' => m[:who], 'cardinal' => true } }],
          [/\A(?<who>foes) in cardinal directions with (?<stat>Atk|Spd|Def|Res) (?<op>[<>≤≥]) unit's (?:Atk|Spd|Def|Res)\z/,
           ->(m) { { 'who' => m[:who], 'cardinal' => true, 'filter' => { 'stat' => Vocabulary.stats(m[:stat]).first, 'op' => m[:op] } } },],
          [/\Anearest foes within (?<spaces>\d+) spaces(?: of (?<of>unit|both unit and target))?\z/,
           ->(m) { { 'who' => 'nearest_foes', 'within' => m[:spaces].to_i, 'of' => m[:of] }.compact.reject { |_, v| v == 'unit' } },],
          [/\A(?<include>unit) and adjacent (?<who>allies)\z/, :adjacent],
        ].freeze

        module_function

        def parse(text)
          text = text.strip
          if (scope = /\A(?<target>.+?) after their combat\z/.match(text))
            return parse(scope[:target]).merge('scope' => 'after_their_combat')
          end
          if (condition = /\A(?<target>.+?) (?:when|if) (?<when>.+)\z/.match(text))
            return parse(condition[:target]).merge('when' => Conditions.parse(condition[:when]))
          end
          if (scope = Description::SCOPE.match(text))
            return parse(scope.pre_match).merge('scope' => Description::SCOPES.fetch(scope[:scope]))
          end
          return { 'who' => SINGLE[text] } if SINGLE.key?(text)

          GRAMMAR.each do |pattern, builder|
            match = pattern.match(text)
            return builder.is_a?(Symbol) ? send(builder, match) : builder.call(match) if match
          end
          { 'who' => 'text', 'text' => text }
        end

        def area(match)
          target = { 'who' => plural(match[:who]) }
          target['include'] = match[:include] if match.names.include?('include') && match[:include]
          if match[:spaces]
            target['within'] = match[:spaces].to_i
          elsif match[:rows]
            target['rows'] = match[:rows].to_i
            target['columns'] = match[:columns].to_i
          else
            target['within'] = 1
          end
          of = match.names.include?('of') && match[:of]
          target['of'] = of if of && of != 'unit'
          target
        end

        def adjacent(match)
          target = { 'who' => match.names.include?('group') ? match[:group] : match[:who], 'within' => 1 }
          target['include'] = match[:include] if match.names.include?('include')
          target
        end

        def plural(who)
          { 'ally' => 'allies', 'foe' => 'foes' }.fetch(who, who)
        end
      end
    end
  end
end
