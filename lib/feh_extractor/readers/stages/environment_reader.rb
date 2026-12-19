# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      # Also known as FieldReader.
      class EnvironmentReader < IReader
        def self.base_path = 'Common/SRPG/Field/'

        def read_layer(key)
          return unless read_object(key)

          if overview_long(0x08).zero?
            finish
            current[key] = nil
          else
            read_string('id')
            read_string('file', [0])
            finish
          end
        end

        def parse
          nb = overview_long(0x08, 0x1D90083CCADFBC58)
          read_array
          nb.times do
            prepare_object
            read_string('id_tag')
            %w[walls underlay overlay overlay2].each { |k| read_layer(k) }
            read_string('cell_env_id', [0])
            finish
          end
          finish
        end
      end
    end
  end
end
