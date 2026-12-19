# frozen_string_literal: true

module FehExtractor
  # Paths to the game files, read from environment variables (see `.env.example`).
  module Config
    module_function

    # Folder holding the downloaded `.bin.lz` assets, with a trailing slash.
    def assets_dir = File.join(ENV.fetch('FEH_ASSETS_ROOT'), 'files', 'assets', '')

    # Folder holding the assets shipped inside the APK, with a trailing slash: `base.apk/assets/` of an
    # extracted APK bundle, or `assets/` of an extracted APK.
    def apk_assets_dir
      root = ENV.fetch('FEH_APK_ROOT')
      bundle = File.join(root, 'base.apk', 'assets', '')
      File.directory?(bundle) ? bundle : File.join(root, 'assets', '')
    end
  end
end
