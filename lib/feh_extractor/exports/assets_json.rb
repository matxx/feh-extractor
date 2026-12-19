# frozen_string_literal: true

module FehExtractor
  module Exports
    # Dumps in the layout of HertzDevil/feh-assets-json (see `AssetsJson::Base`).
    module AssetsJson
      class << self
        # Version of the game files being read, as in the names of the update archives (e.g. `'0807a'` for
        # `v0807a_summer`), so formats can read the struct layouts of older versions; nil for the latest version.
        attr_accessor :version

        # Whether the files being read come from a version older than `version` (e.g. `'0800a'`).
        def before?(version) = !self.version.nil? && self.version < version
      end
    end
  end
end
