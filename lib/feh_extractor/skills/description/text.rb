# frozen_string_literal: true

module FehExtractor
  module Skills
    module Description
      # Clean-up and segmentation of an in-game skill description (`MSID_H_*` message).
      #
      # The game text carries a `$a` style prefix, full-width digits, and line breaks
      # that only wrap the text to the width of the skill window. Paragraphs are separated
      # by an empty line; the closing paragraphs that start with `【Term】` define the
      # keywords used above them.
      module Text
        FULL_WIDTH_DIGITS = '０１２３４５６７８９'
        OPENING = '(【'
        CLOSING = ')】'

        module_function

        def normalize(text)
          text.delete_prefix('$a').tr(FULL_WIDTH_DIGITS, '0123456789').tr('’“”', %('"")).delete("\r")
        end

        # => { body: [paragraph, ...], glossary: { term => definition } }
        def segment(text)
          result = { body: [], glossary: {} }
          normalize(text).split(/\n{2,}/).each do |paragraph|
            if paragraph =~ /\A【([^】]+)】\n(.*)\z/m
              result[:glossary][::Regexp.last_match(1)] = unwrap(::Regexp.last_match(2))
            else
              result[:body] << unwrap(paragraph)
            end
          end
          result
        end

        # Join the wrapped lines of a paragraph, keeping the lines of a Style frame.
        def unwrap(paragraph)
          lines = paragraph.split("\n").map(&:strip).reject(&:empty?)
          lines.inject do |text, line|
            separator = line.start_with?('―') || text.end_with?('―', ':') ? "\n" : ' '
            "#{text}#{separator}#{line}"
          end.to_s
        end

        # Split a paragraph into sentences, on the periods outside parentheses and brackets.
        def sentences(paragraph)
          split_top_level(paragraph, /\.(?=\s|\z)/, keep: true)
        end

        # Split `text` on `separator` where it is not inside parentheses or brackets.
        # `keep` leaves the separator at the end of each part.
        def split_top_level(text, separator, keep: false)
          parts = []
          start = 0
          each_top_level_match(text, separator) do |match|
            parts << text[start...(keep ? match.end(0) : match.begin(0))]
            start = match.end(0)
          end
          parts << text[start..]
          parts.map(&:strip).reject(&:empty?)
        end

        def each_top_level_match(text, separator)
          depths = depth_map(text)
          position = 0
          while (match = separator.match(text, position))
            break if match.end(0) == match.begin(0) && match.begin(0) >= text.size

            yield match if depths[match.begin(0)].zero?
            position = [match.end(0), match.begin(0) + 1].max
          end
        end

        # Bracket depth before each character of `text`.
        def depth_map(text)
          depth = 0
          text.each_char.map do |char|
            depth -= 1 if CLOSING.include?(char)
            current = depth
            depth += 1 if OPENING.include?(char)
            current.clamp(0..)
          end << depth
        end

        # Remove the parenthesized groups that end `text`: => [text, [group, ...]]
        def strip_trailing_groups(text)
          groups = []
          text = text.strip
          while text.end_with?(')')
            open = matching_open(text)
            break unless open&.positive?

            groups.unshift(text[(open + 1)...-1])
            text = text[0...open].rstrip
          end
          [text, groups]
        end

        # index of the parenthesis that closes the one opening `text`
        def closing_paren(text)
          depth = 0
          text.each_char.with_index do |char, index|
            depth += 1 if char == '('
            depth -= 1 if char == ')'
            return index if depth.zero?
          end
          nil
        end

        def matching_open(text)
          depth = 0
          (text.size - 1).downto(0) do |index|
            depth += 1 if text[index] == ')'
            depth -= 1 if text[index] == '('
            return index if depth.zero?
          end
          nil
        end
      end
    end
  end
end
