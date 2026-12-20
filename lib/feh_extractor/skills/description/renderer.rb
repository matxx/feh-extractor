# frozen_string_literal: true

module FehExtractor
  module Skills
    module Description
      # Render a parsed description as a short bullet list, with `{icon}` placeholders
      # for a front end to replace: `{unit}`, `{ally}`, `{allies}`, `{foe}`, `{foes}`, `{initiates}`...
      #
      #   - if {unit}{initiates} or {foe} HP ≥ 75%:
      #     - {unit} A/S/D/R+14{*:number of foes within 3 rows or 3 columns centered on unit × 3, + 5 (max 14)}
      #     - [Potent Follow X%]
      #
      # A computed amount shows its cap (∞ when it has none), followed by `{*:<calculation>}`,
      # for the front end to show as an asterisk with the calculation on hover.
      module Renderer
        WHO = {
          'unit' => '{unit}', 'foe' => '{foe}', 'target' => '{target}', 'target_ally' => '{ally}', 'that_ally' => '{ally}',
          'ally' => '{ally}', 'allies' => '{allies}', 'foes' => '{foes}',
          'those_allies' => '{allies}', 'those_foes' => '{foes}', 'adjacent' => '{allies}',
        }.freeze
        TIMINGS = {
          'start_of_turn' => 'start of turn', 'start_of_turn_and_after_action' => 'start of turn and after action',
          'start_of_phase' => 'start of player/enemy phase', 'start_of_player_phase' => 'start of player phase',
          'start_of_enemy_phase' => 'start of enemy phase', 'start_of_combat' => 'start of combat',
          'after_combat' => 'after combat', 'combat' => nil, 'special_triggers' => 'when Special triggers',
          'start_of_odd_turn' => 'start of odd turns', 'start_of_even_turn' => 'start of even turns',
          'start_of_turn_1' => 'start of turn 1',
        }.freeze
        SCOPES = { 'combat' => nil, 'next_action' => 'until next action', 'turn' => 'for 1 turn',
                   'after_combat' => 'after combat', }.freeze
        ALL_STATS = %w[atk spd def res].freeze

        module_function

        def render(parsed)
          parsed['body'].flatten.flat_map { |sentence| sentence(sentence, 0) }.join("\n")
        end

        def sentence(node, depth)
          return [] if node['rule'] || (node['notes'] && !node.key?('effects'))
          return style(node, depth) if node.key?('style')

          header = [TIMINGS[node['timing']], node['if'] && "if #{condition(node['if'])}",
                    node['for'] && "for #{target(node['for'])}",].compact
          lines = effect_lines(node)
          return lines.map { |line| bullet(line, depth) } if header.empty?

          [bullet("#{header.join(', ')}:", depth), *lines.map { |line| bullet(line, depth + 1) },
           *Array(node['also']).flat_map { |also| sentence(also, depth + 1) },]
        end

        def effect_lines(node)
          outer = @variables
          @variables = (outer || {}).merge(variables(node).to_h { |definition| [definition[0], definition] })
          lines = Array(node['effects']).flat_map do |effect|
            effect.key?('effects') ? sentence(effect, 0) : [effect(effect)]
          end
          @variables = outer
          scope = SCOPES[node['scope']]
          lines[-1] = "#{lines[-1]} (#{scope})" if scope && lines.any?
          lines
        end

        def style(node, depth)
          [bullet("{style} #{node['style']}:", depth), *node['body'].flat_map { |child| sentence(child, depth + 1) }]
        end

        def bullet(text, depth)
          "#{'  ' * depth}- #{text}"
        end

        def variables(node)
          [*Array(node['notes']), *Array(node['effects']).flat_map { |effect| Array(effect['notes']) }]
            .select { |note| note['type'] == 'text' && note['text'].match?(/\A[XYZ] = /) }
            .map { |note| note['text'] }
        end

        def condition(node)
          return node['any'].map { |part| condition(part) }.join(' or ') if node['any']
          return node['all'].map { |part| condition(part) }.join(' and ') if node['all']

          who = WHO.fetch(node['who'], node['who'])
          case node['type']
          when 'initiates' then "#{who}{initiates}"
          when 'hp_percent' then "#{who} HP #{node['op']} #{node['value']}%"
          when 'hp_full' then "#{who} HP #{'not ' unless node['full']}full"
          when 'stat_compare' then stat_compare(node)
          when 'near_ally' then near_ally(node)
          when 'status_active' then "[#{node['status']}] on #{who}"
          when 'range' then "#{who} range #{node['range']}"
          when 'potent_check' then "Spd check -#{node['spd']} allows a follow-up"
          when 'stat_check' then "a skill compares #{stat_name(node['stat'])}"
          when 'variable' then "#{node['var']} #{node['op']} #{node['value']}"
          when 'assist_used' then "#{node['kinds'].join('/')} Assist used#{' by or on {unit}' if node['targets_unit']}"
          when 'weapon' then "#{who} #{'not ' if node['negated']}#{node['weapons'].join('/')}"
          when 'text' then node['text']
          else "#{who} #{node['type'].tr('_', ' ')}".strip
          end
        end

        def stat_compare(node)
          plus = node['plus'] ? signed(node['plus']) : ''
          "#{WHO[node['who']]} #{stat_name(node['stat'])} #{node['op']} #{WHO[node['other']]} #{stat_name(node['other_stat'])}#{plus}"
        end

        def near_ally(node)
          area = node['rows'] ? "#{node['rows']}×#{node['columns']}" : "≤#{node['within']}"
          "#{'no ' if node['negated']}{ally} #{area} of #{WHO[node['who']]}"
        end

        def effect(node)
          case node['type']
          when 'grant', 'inflict'
            "#{target(node['target'])} #{node['items'].map { |item| item(item, node['type']) }.join(', ')}"
          when 'stats' then "#{stats(node['stats'])}+#{node['value']}"
          when 'keyword' then "[#{node['keyword']}]#{" #{target(node['target'])}" if node['target']}"
          when 'special_cooldown' then format('Special cooldown %+d', node['value'])
          when 'cooldown_count' then "#{target(node['target'] || { 'who' => 'unit' })} cooldown #{signed(node['value'])}"
          when 'special_charge' then "#{target(node['target'])} Special charge #{signed(node['value'])}/attack"
          when 'damage' then "+#{value(node['value'])} damage"
          when 'special_damage' then "+#{node['value']} Special damage"
          when 'damage_reduction' then damage_reduction(node)
          when 'heal' then "#{target(node['target'])} heal #{node['value']}"
          when 'effective' then "effective vs #{node['against'].join('/')}"
          when 'phantom_stat' then "#{WHO[node['who']]} #{stat_name(node['stat'])} counts as +#{node['value']} when compared"
          when 'prevent_counter', 'prevent_follow_up', 'follow_up', 'attacks_twice', 'prevent_special'
            "#{WHO.fetch(node['who'].to_s, node['who'])} #{node['type'].tr('_', ' ')}".strip
          when 'extra_movement' then "#{target(node['target'])} +#{node['value']} movement"
          when 'warp' then "warp ≤#{node['within']}#{" of #{WHO.fetch(node['of'], node['of'])}" if node['of']}"
          when 'text' then node['text']
          else node['type'].tr('_', ' ') + (node['what'] ? " #{node['what'].tr('_', ' ')}" : '')
          end
        end

        def signed(amount)
          return format('%+d', amount) if amount.is_a?(Integer)

          amount.to_s.start_with?('-') ? amount.to_s : "+#{amount}"
        end

        def damage_reduction(node)
          amount = node['percent'] ? "#{value(node['percent'])}%" : value(node['value'])
          "-#{amount} damage from #{node['from'].sub("foe's ", '{foe} ')}"
        end

        def item(item, type = 'grant')
          return "[#{item['status']}]" if item['status']

          amount = item['value']
          sign = if amount.is_a?(Integer) && amount.negative? then ''
                 elsif type == 'inflict' then '-'
                 else '+'
                 end
          "#{stats(item['stats'])}#{sign}#{value(amount)}"
        end

        def stat_name(stat)
          stat == 'hp' ? 'HP' : stat.capitalize
        end

        def stats(list)
          list.sort == ALL_STATS.sort ? 'A/S/D/R' : list.map { |stat| stat_name(stat) }.join('/')
        end

        def value(amount)
          return variable(amount) if amount.is_a?(String)
          return amount.to_s unless amount.is_a?(Hash)
          return "#{amount['percent']}% of #{WHO[amount['of']]} #{stat_name(amount['stat'])}" if amount['stat']
          return "#{amount['percent']}% of stat difference" if amount['percent']

          detail = [amount['expr'], amount['max'] && "(max #{amount['max']})",
                    amount['min'] && "(min #{amount['min']})",].compact.join(' ')
          computed(amount['max'], detail)
        end

        # `X` defined by a note of the sentence (`X = ...; max 6`)
        def variable(name)
          definition = @variables&.[](name)
          return name unless definition

          computed(definition[/\bmax (\d+)/, 1], definition)
        end

        def computed(cap, detail)
          "#{cap || '∞'}{*:#{detail}}"
        end

        def target(node)
          return node['text'] if node['who'] == 'text'

          who = WHO.fetch(node['who'], node['who'])
          area = if node['rows'] then " #{node['rows']}×#{node['columns']}"
                 elsif node['within'] then " ≤#{node['within']}"
                 end
          include = node['include'] ? "#{WHO[node['include']]}+" : ''
          scope = SCOPES[node['scope']]
          of = node['of'] && " of #{WHO.fetch(node['of'], node['of'].tr('_', ' '))}"
          "#{include}#{who}#{area}#{of}#{" (#{scope})" if scope}"
        end
      end
    end
  end
end
