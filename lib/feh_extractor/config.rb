# frozen_string_literal: true

module FehExtractor
  # Paths to the game files, read from environment variables (see `.env.example`).
  module Config
    module_function

    # Folder holding the downloaded `.bin.lz` assets, with a trailing slash.
    def assets_dir = File.join(ENV.fetch('FEH_ASSETS_ROOT'), 'files', 'assets', '')

    # Folder holding the assets shipped inside the APK, with a trailing slash.
    def apk_assets_dir = File.join(ENV.fetch('FEH_APK_ROOT'), 'base.apk', 'assets', '')
  end
end
