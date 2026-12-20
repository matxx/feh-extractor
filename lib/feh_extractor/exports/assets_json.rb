# frozen_string_literal: true

module FehExtractor
  module Exports
    # Dumps in the layout of HertzDevil/feh-assets-json (see `AssetsJson::Base`).
    module AssetsJson
      # First version dumped with our field names.
      OUR_NAMES_SINCE = '0800a'

      class << self
        # Version of the game files being read, as in the names of the update archives (e.g. `'0807a'` for
        # `v0807a_summer`), so formats can read the struct layouts of older versions; nil for the latest version.
        attr_accessor :version

        # `:hertzdevil` or `:ours` to force the field names, nil to choose them from the version.
        attr_accessor :naming

        # Whether the files being read come from a version older than `version` (e.g. `'0800a'`).
        def before?(version) = !self.version.nil? && self.version < version

        # Whether the fields are named as in HertzDevil's dumps (see `Base::HERTZDEVIL_FIELDS`): for the versions of
        # book 7, the last book he dumped, so that the history of feh-assets-json goes on from his commits. Our names
        # are used from book 8.
        def hertzdevil_names? = naming.nil? ? before?(OUR_NAMES_SINCE) : naming == :hertzdevil
      end
    end
  end
end
