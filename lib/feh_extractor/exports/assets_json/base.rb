# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Parent class of the formats written in the layout of HertzDevil/feh-assets-json: field names, field order and
      # raw (undecoded) enum values of its JSON dumps. Fields added to the game since its last dump (version 7.9) are
      # appended with new names.
      #
      # Any child overloads `base_path` (and `file_pattern` if needed) and `parse`, like the readers. Structs are best
      # described as field lists read by `read_fields`.
      class Base < Readers::IReader
        INTEGERS = {
          u8: [:read_byte, false], u16: [:read_short, false], u32: [:read_int, false], u64: [:read_long, false],
          i8: [:read_byte, true], i16: [:read_short, true], i32: [:read_int, true], i64: [:read_long, true],
        }.freeze
        # The fields that HertzDevil's dumps read otherwise, used for the versions dumped with his names
        # (`AssetsJson.hertzdevil_names?`): { our name => his `[type, key, xor]` field }.
        HERTZDEVIL_FIELDS = {}.freeze
        FIELD_READERS = {
          bool: :read_bool_field, string: :read_string_field, time: :read_time_field, stats: :read_stats,
          skip: :skip_field,
        }.freeze

        # Read a struct described as `[type, key, xor]` fields, in binary order. Types:
        # - `:u8`, `:u16`, `:u32`, `:u64` and the signed `:i8`... `:i64`: integers, XORed with `xor`
        # - `:bool`: byte, XORed with `xor`
        # - `:string`: pointer to an ID string (`xor` optional, defaults to the ID cipher)
        # - `:time`: 8-byte timestamp XORed with `xor`, as an ISO 8601 string (nil when unset)
        # - `:stats`: `stats_tuple`
        # - `:skip`: `key` bytes of padding or unknown data, not dumped
        # - any other symbol: name of a method of the class, called with `key`
        def read_fields(fields)
          renames = AssetsJson.hertzdevil_names? ? self.class::HERTZDEVIL_FIELDS : {}
          fields.each { |type, key, xor| read_field(*renames.fetch(key, [type, key, xor])) }
        end

        def read_field(type, key, xor = nil)
          if INTEGERS.key?(type)
            method, signed = INTEGERS[type]
            send(method, key, xor || 0, signed:)
          elsif FIELD_READERS.key?(type)
            send(FIELD_READERS[type], key, xor)
          else
            send(type, key)
          end
        end

        # Read a `stats_tuple` (5 signed shorts and 6 bytes of padding).
        def read_stats(key, _xor = nil)
          prepare_object(key)
          read_fields([[:i16, 'hp', 0xD632], [:i16, 'atk', 0x14A0], [:i16, 'spd', 0xA55E], [:i16, 'def', 0x8566],
                       [:i16, 'res', 0xAEE5], [:skip, 0x06],])
          finish
        end

        def read_bool_field(key, xor) = read_bool(key, xor || 0)
        def read_string_field(key, xor) = xor ? read_string(key, xor) : read_string(key)
        def read_time_field(key, xor) = read_time(key, xor || 0)
        def skip_field(count, _xor) = skip(count)

        # Read the list of a `[uint64 count XOR count_xor, pointer]` header at the start of a file, yielding for each
        # object.
        def read_root_list(count_xor)
          count = overview_long(0x08, count_xor)
          read_array
          count.times do
            prepare_object
            yield
            finish
          end
          finish
        end
      end
    end
  end
end
