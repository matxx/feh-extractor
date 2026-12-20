# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Turns a dump with the names of HertzDevil's dumps into a dump with our names, for the fields that a format
      # lists in `HERTZDEVIL_FIELDS`: the field takes its place in the struct, and its value is XORed again when the
      # XOR keys differ (a missing optional field being 0). The structs are recognized by the fields around it.
      class FieldRenamer
        OPTIONAL = %i[opt_u8 opt_u16 opt_u32].freeze

        def initialize(format)
          @fields = format::HERTZDEVIL_FIELDS.map do |ours, theirs|
            list = field_lists(format).find { |fields| fields.any? { |_, key| key == ours } }
            raise ArgumentError, "#{format}: no field list with #{ours}" if list.nil?

            Rename.new(list, ours, theirs)
          end
        end

        # A copy of `object` (parsed JSON) with the fields renamed.
        def rename(object)
          case object
          when Hash then @fields.reduce(object.transform_values { |value| rename(value) }) { |hash, f| f.apply(hash) }
          when Array then object.map { |value| rename(value) }
          else object
          end
        end

        private

        def field_lists(format)
          modules = format.ancestors.take_while { |mod| mod != Base }
          modules.flat_map do |mod|
            mod.constants(false).grep(/FIELDS/).map { |name| mod.const_get(name) }.grep(Array)
          end
        end

        # One field: `ours`, `[type, key, xor]` in HertzDevil's dumps, and the struct it belongs to.
        class Rename
          def initialize(list, ours, theirs)
            index = list.index { |_, key| key == ours }
            @type, @key, @xor = list[index]
            @their_type, @their_key, @their_xor = theirs
            @before = neighbour(list[...index].reverse)
            @after = neighbour(list[(index + 1)..])
          end

          # `hash` with the field renamed, when it is the struct of the field.
          def apply(hash)
            return hash unless struct?(hash)

            value = convert(hash.fetch(@their_key, 0))
            hash.each_with_object({}) do |(key, old), renamed|
              next if key == @their_key

              renamed[key] = old
              renamed[@key] = value if key == @before
            end
          end

          private

          # Whether `hash` is the struct of the field, not renamed yet.
          def struct?(hash)
            !hash.key?(@key) && (hash.key?(@their_key) || (hash.key?(@before) && hash.key?(@after)))
          end

          # Name of the nearest field always dumped (not optional nor skipped).
          def neighbour(fields)
            fields.find { |type, _| !OPTIONAL.include?(type) && type != :skip }&.at(1)
          end

          def convert(value)
            raw = value == true ? 1 : value.to_i
            raw ^= @their_xor.to_i ^ @xor.to_i
            @type == :bool ? raw != 0 : raw
          end
        end
      end
    end
  end
end
