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
          'those foes' => 'those_foes',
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
          [/\A(?<include>unit) and adjacent (?<who>allies)\z/, :adjacent],
        ].freeze

        module_function

        def parse(text)
          text = text.strip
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
