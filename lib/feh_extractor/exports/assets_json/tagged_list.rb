# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Files holding `[pointer, uint64 count]` then `count` pointers to the objects, each object labelled in the string
      # table of the file. To include in a format class.
      module TaggedList
        # Read the objects with `fields`, each one starting with its label as `_tag`.
        def read_tagged_list(fields)
          count = overview_long(0x08)
          prepare_array
          skip(0x10)
          count.times { read_tagged_object(fields) }
          finish
        end

        private

        def read_tagged_object(fields)
          prepare_object
          insert('_tag', @str_tbl[overview_long])
          read_pointer
          read_fields(fields)
          finish
          finish
        end
      end
    end
  end
end
