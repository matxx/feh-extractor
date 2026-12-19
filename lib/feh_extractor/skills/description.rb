# frozen_string_literal: true

module FehExtractor
  module Skills
    # Structured reading of the in-game English skill descriptions (`MSID_H_*`).
    #
    # Each sentence becomes a node with its timing, its conditions and its effects:
    #
    #   If unit initiates combat, grants Atk+6 to unit during combat.
    #   => { 'if' => { 'type' => 'initiates', 'who' => 'unit' },
    #        'effects' => [{ 'type' => 'grant', 'items' => [{ 'stats' => ['atk'], 'value' => 6 }],
    #                        'target' => { 'who' => 'unit' } }],
    #        'scope' => 'combat' }
    #
    # Whatever is not understood stays as `{ 'type' => 'text', 'text' => ... }`, so nothing is lost.
    module Description
      TIMINGS = {
        'At start of turn, and after unit acts (if Canto triggers, after Canto)' => 'start_of_turn_and_after_action',
        'At start of turn and after unit acts (if Canto triggers, after Canto)' => 'start_of_turn_and_after_action',
        'At start of turn and after unit acts' => 'start_of_turn_and_after_action',
        'At start of turn, and after unit acts' => 'start_of_turn_and_after_action',
        'At start of odd-numbered turns' => 'start_of_odd_turn',
        'At start of even-numbered turns' => 'start_of_even_turn',
        'At the start of turn 1' => 'start_of_turn_1',
        'At start of turn 1' => 'start_of_turn_1',
        'At start of turn' => 'start_of_turn',
        'At the start of turn' => 'start_of_turn',
        'At start of player phase or enemy phase' => 'start_of_phase',
        'At start of player phase' => 'start_of_player_phase',
        'At start of enemy phase' => 'start_of_enemy_phase',
        'At start of combat' => 'start_of_combat',
        'After combat' => 'after_combat',
        'During combat' => 'combat',
        'When Special triggers' => 'special_triggers',
      }.freeze
      TIMING = /\A(?<timing>#{Regexp.union(TIMINGS.keys).source}), /i
      # a timing that follows the conditions: `If unit's HP = 100%, when Canto triggers, ...`
      LATE_TIMINGS = {
        'after combat' => 'after_combat', 'when Canto triggers' => 'canto_triggers',
        'when Special triggers' => 'special_triggers', 'at start of combat' => 'start_of_combat',
        'during combat' => 'combat',
      }.freeze
      LATE_TIMING = /, (?<timing>#{Regexp.union(LATE_TIMINGS.keys)})\z/
      # `For unit and allies within 2 spaces of unit, <effects>`
      FOR_TARGET = /\AFor (?<target>[^,]+), /
      SCOPES = {
        'during combat' => 'combat',
        'through its next action' => 'next_action',
        'through their next actions' => 'next_action',
        'through their next action' => 'next_action',
        'before their first attack' => 'before_first_attack',
        'for 1 turn' => 'turn',
        'after combat' => 'after_combat',
      }.freeze
      SCOPE = /(?: |(?<=】))(?<!during or )(?<scope>#{Regexp.union(SCOPES.keys)})\z/
      NOTES = {
        'Only highest value applied. Does not stack.' => 'no_stack',
        'only highest value applied; does not stack' => 'no_stack',
        'That turn only.' => 'that_turn',
        'Excludes unit.' => 'excludes_unit',
      }.freeze

      # explanation sentences repeated by many skills: { sentence => code }
      RULES = {
        "A unit's Style is only active when that unit is taking an action" => 'style_active_on_action',
        'Style use is disabled when unit is deployed using Pair Up or when unit is equipped with multiple skills ' \
        'that have a Style' => 'style_disabled_with_pair_up',
        'This Style can be used only once per turn' => 'style_once_per_turn',
        'Savior will not trigger if ally is on terrain that unit cannot move to or if multiple units are able to use ' \
        'Savior during the same combat' => 'savior_restrictions',
        'If Savior triggers, after-combat movement effects do not occur' => 'savior_no_movement_effects',
        'After-combat movement effects do not occur' => 'no_movement_effects',
        'The distance of the movement is the remaining movement the unit had before the actions listed above+1' =>
          'canto_remaining_plus_1',
        'Calculates damage from staff like other weapons' => 'staff_full_damage',
        'Unit can use the following【Style】:' => 'style_intro',
        'Only highest value applied; does not stack' => 'no_stack',
        'Resets at end of combat' => 'resets_after_combat',
        'Once used, Duo Skill cannot be activated again right away' => 'duo_cooldown',
        'Once used, this Style cannot be used for two turns' => 'style_cooldown_2_turns',
        'Does not trigger in Pawns of Loki' => 'not_in_pawns_of_loki',
        'Does not trigger when affected by effects of Foresight Snare or traps in Aether Raids' => 'not_with_traps',
        'Cadenza can be used only once per turn for player team in Summoner Duels' => 'cadenza_once_per_turn',
        'Granted only if number of that ally\'s movement type on current team ≤ 2' => 'movement_type_limit',
      }.freeze
      # sentences that explain the rules of a status or a mode, kept as is
      RULE = /\A#{Regexp.union(
        'Cannot move through spaces within', 'Unit suffers a counterattack if any', "Unit's negative effects that last",
        'Unit cannot move or attack structures', 'If unit can transform, transformation effects gain', 'Once used, ',
        'Does not trigger', 'Effect cannot be triggered', 'If unit uses Cadenza', "Unit's space before movement",
        'Unit cannot move, ', 'When a foe triggers both', 'Using this skill has no effect', 'While unit lives',
      )}/

      module_function

      # => { 'body' => [[sentence, ...], ...], 'glossary' => { term => [sentence, ...] } }
      def parse(text)
        segments = Text.segment(text)
        {
          'body' => segments[:body].map { |paragraph| paragraph(paragraph) },
          'glossary' => segments[:glossary].transform_values { |definition| paragraph(definition) },
        }
      end

      STYLE_FRAME = /^―{3,}(?: (?<name>.+?) ―{3,})?$/

      # A paragraph; a Style frame (`――― Astra Storm Style ―――` ... `――――――`) becomes one node.
      def paragraph(text)
        return Text.sentences(text).map { |sentence| sentence(sentence) } unless text.match?(STYLE_FRAME)

        before, name, inside, after = text.split(STYLE_FRAME, 3).then { |head, _rest| [head, *rest_frame(text)] }
        [*paragraph(before.to_s.strip), { 'style' => name, 'body' => paragraph(inside.to_s.strip) },
         *paragraph(after.to_s.strip),]
      end

      def rest_frame(text)
        open = STYLE_FRAME.match(text)
        close = STYLE_FRAME.match(text, open.end(0))
        return [open[:name], open.post_match, ''] unless close

        [open[:name], text[open.end(0)...close.begin(0)], close.post_match]
      end

      def sentence(text)
        body = text.delete_suffix('.')
        return { 'notes' => [note(body[1...-1])] } if body.start_with?('(') && Text.matching_open(body)&.zero?
        return { 'rule' => 'text', 'text' => body } if body.match?(RULE)
        if body.start_with?('(') && (close = Text.closing_paren(body))
          return { 'notes' => [note(body[1...close])], **sentence(body[(close + 1)..].strip) }
        end

        body, notes = split_notes(body)
        node = RULES.key?(body.sub(' + 1', '+1')) ? { 'rule' => RULES[body.sub(' + 1', '+1')] } : clause(body)
        node['notes'] = notes.map { |group| note(group) } if notes.any?
        node
      end

      # `[At start of combat, ][if <conditions>, ]<effects>[, and also, <clause>]`
      def clause(text)
        node = {}
        if (match = TIMING.match(text))
          node['timing'] = TIMINGS.fetch(TIMINGS.keys.find { |key| key.casecmp?(match[:timing]) })
          text = match.post_match
        end
        if (match = FOR_TARGET.match(text))
          node['for'] = Targets.parse(match[:target])
          text = match.post_match
        end
        condition, text = split_condition(text)
        node['if'] = condition(condition, node) if condition
        text, *also = Text.split_top_level(text, /, and also, |,? and (?=if |after combat, |at start of combat, )/)
        node['effects'] = effects(text, node)
        node['also'] = also.map { |part| clause(part) } if also.any?
        node
      end

      # `unit's HP ≥ 25% at start of combat, after combat, if unit attacked`: a timing between two conditions
      def condition(text, node)
        if (late = LATE_TIMING.match(text))
          node['timing'] ||= LATE_TIMINGS.fetch(late[:timing])
          return Conditions.parse(late.pre_match)
        end
        if (middle = /, (?<timing>#{Regexp.union(LATE_TIMINGS.keys).source}), if (?<rest>.+)\z/.match(text))
          node['timing'] ||= LATE_TIMINGS.fetch(middle[:timing])
          return { 'all' => [Conditions.parse(middle.pre_match), Conditions.parse(middle[:rest])] }
        end
        Conditions.parse(text)
      end

      def split_condition(text)
        return [nil, text] unless text.match?(/\A(?:If|if|When|when)(?: |(?=【))/)

        Text.each_top_level_match(text, /, /) do |match|
          rest = match.post_match
          return [text[text[/\A\w+ ?/].size...match.begin(0)], rest] if rest.match?(/\A#{Vocabulary::EFFECT_START}/o)
        end
        [nil, text]
      end

      def effects(text, node)
        parts = Text.split_top_level(text, /,? and (?=#{Vocabulary::EFFECT_START})|, (?=#{Vocabulary::EFFECT_START})/o)
        parts.map.with_index do |part, index|
          scope = SCOPE.match(part)
          part = scope.pre_match if scope
          part, notes = split_notes(part)
          scope ||= SCOPE.match(part)
          part = scope.pre_match if scope && SCOPE.match?(part)
          effect = split_condition(part).first ? clause(part) : Effects.parse(part)
          effect['notes'] = notes.map { |group| note(group) } if notes.any?
          if scope && index == parts.size - 1
            node['scope'] = SCOPES.fetch(scope[:scope])
          elsif scope
            effect['scope'] = SCOPES.fetch(scope[:scope])
          end
          effect
        end
      end

      # Trailing parenthesized notes, except the one of `Accelerates Special trigger (cooldown count-1)`.
      def split_notes(text)
        body, notes = Text.strip_trailing_groups(text)
        body = "#{body} (#{notes.shift[/\Acooldown count[+-]\d+/]})" if body.end_with?('Special trigger') && notes.any?
        # `(max 14)` belongs to the formula it ends
        body = "#{body} (#{notes.shift})" while notes.first&.match?(/\A(?:max|min) \d+\z/)
        [body, notes]
      end

      def note(text)
        return { 'type' => NOTES[text] } if NOTES.key?(text)

        { 'type' => 'text', 'text' => text }
      end
    end
  end
end
