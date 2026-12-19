# frozen_string_literal: true

module FehExtractor
  module Skills
    module Description
      # Words and phrases shared by the condition, target and effect grammars.
      module Vocabulary
        STAT_NAMES = { 'HP' => 'hp', 'Atk' => 'atk', 'Spd' => 'spd', 'Def' => 'def', 'Res' => 'res' }.freeze
        STATS = '(?:HP|Atk|Spd|Def|Res)(?:/(?:HP|Atk|Spd|Def|Res))*'
        # an amount: a number or a variable defined in a note (X, Y...)
        AMOUNT = '(?:\d+|[XYZ])'
        # a keyword defined in the glossary, or a known unbracketed status
        KEYWORD = '【[^】]+】'

        # the text that starts each effect of a list
        EFFECT_START = Regexp.union(
          /grants\b/i, /inflicts\b/i, /restores\b/i, /reduces\b/i, /neutralizes\b/i,
          /accelerates\b/i, /enables\b/i, /triggers\b/i, /disables\b/i, /calculates\b/i,
          /boosts\b/i, /treats\b/i, /deals\b/i, /slows\b/i, /removes\b/i, /cancels\b/i, /re-enables\b/i,
          /foes with Range = \d cannot\b/i,
          /(?:unit|foe|target|target ally|the ally|that ally) (?:deals|makes|can|cannot|attacks|takes|suffers|recovers|moves|is granted|transforms|survives)\b/i,
          /(?:unit's|foe's) (?:attacks|Special|first attack)\b/i,
        ).freeze

        module_function

        def stats(text)
          text.split('/').map { |name| STAT_NAMES.fetch(name) }
        end

        def amount(text)
          text.match?(/\A\d+\z/) ? text.to_i : text
        end

        def keyword(text)
          text.delete_prefix('【').delete_suffix('】')
        end
      end
    end
  end
end
