# frozen_string_literal: true

module FehExtractor
  module Skills
    module Description
      # A computed amount: `number of foes within 2 spaces of unit × 3, + 5 (max 14)`.
      #
      # => { 'expr' => 'number of foes within 2 spaces of unit × 3, + 5', 'max' => 14 }
      module Values
        module_function

        def parse(text)
          expr, groups = Text.strip_trailing_groups(text.strip)
          node = { 'expr' => expr.delete_suffix(',') }
          groups.each do |group|
            if group =~ /\A(max|min) (\d+)\z/
              node[::Regexp.last_match(1)] = ::Regexp.last_match(2).to_i
            else
              (node['notes'] ||= []) << group
            end
          end
          node
        end
      end
    end
  end
end
