# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Reader working on an already decompressed buffer, starting at a given position.
      class EmbeddedReader < IReader
        def initialize(buff, i) # rubocop:disable Lint/MissingSuper
          @header = ("\0" * 0x20).b
          @buff = buff
          @str_tbl = {}
          @i = i
          @obj = nil
          @stack = []
        end
      end
    end
  end
end
