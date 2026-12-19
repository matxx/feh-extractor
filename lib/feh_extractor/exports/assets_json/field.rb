# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Field graphics (`field_gfx_definition`).
      class Field < Base
        FIELDS = [
          [:string, 'map_id'], [:read_gfx_resource, 'wall'], [:read_gfx_resource, 'backdrop'],
          [:read_overlays, 'overlay'], [:string, 'anim', [0]],
        ].freeze

        def self.base_path = 'Common/SRPG/Field/'

        def parse
          read_root_list(0x1D90083CCADFBC58) { read_fields(FIELDS) }
        end

        private

        # Pointer to a `gfx_resource`.
        def read_gfx_resource(key)
          return unless read_object(key)

          read_fields([[:string, 'kind'], [:string, 'filename', [0]]])
          finish
        end

        def read_overlays(key)
          prepare_array(key)
          2.times { read_gfx_resource(nil) }
          finish
        end
      end
    end
  end
end
