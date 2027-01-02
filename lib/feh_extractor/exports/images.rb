# frozen_string_literal: true

require 'digest'

module FehExtractor
  module Exports
    # Upload the game images feh-peeler shows to S3, under `assets/<quality>/`, in the folders of the app:
    # `Common/Face/ch17_41_Cornelia_F_Normal/BtlFace_D.png` of the high quality becomes
    # `assets/high/Common/Face/ch17_41_Cornelia_F_Normal/BtlFace_D.png`.
    #
    # Uploaded:
    # - for each hero (a `face_folder` of `Common/SRPG/Person/`) and its resplendent outfit (the same
    #   folder followed by `EX01`): the thumbnail and the 4 arts;
    # - the `Common/UI/Skill_Passive<n>.png` sheets of the skill icons, and the
    #   `Common/UI/RealTimePvP/Skill_Captain<n>.png` ones of the captain skills;
    # - the sheets of `SHEETS`.
    #
    # These sheets have no `.plist`. The ones with a `.plist` (mythic, legendary and chosen icons...) are bundled
    # in feh-peeler.
    #
    # A file whose MD5 matches the ETag of the object already uploaded is skipped, unless all of them are asked for.
    #
    # The content type is read from the content of the file: the game names `.png` its WebP images.
    class Images
      QUALITIES = %w[high low].freeze
      FACE_FILES = %w[Face_FC.png Face.png BtlFace.png BtlFace_C.png BtlFace_D.png].freeze
      RESPLENDENT_SUFFIX = 'EX01'
      # the icons of the weapon types of any color, and the stars of the rarities
      SHEETS = %w[
        Common/UI/BoardGame/Icon_Weapon_Bonus.png
        Common/UI_Animation/Summon/Rarity/Summon_Rarity.png
      ].freeze
      # the sheets numbered from 1: the game adds one when the last is full
      NUMBERED_SHEETS = %w[Common/UI/Skill_Passive Common/UI/RealTimePvP/Skill_Captain].freeze
      # the same path gets a new image when the game updates it
      CACHE_CONTROL = 'max-age=86400'
      # the content types, by the first bytes of the files
      CONTENT_TYPES = {
        /\ARIFF.{4}WEBP/mn => 'image/webp',
        /\A\x89PNG\r\n\x1A\n/n => 'image/png',
        /\A\xFF\xD8\xFF/n => 'image/jpeg',
      }.freeze

      attr_reader :missing, :prefix

      # `quality`: the quality of the images, `high` or `low`.
      # `assets_json_dir`: a feh-assets-json folder, to read the face folders of the heroes.
      # `assets_dir`: the folder holding the game files (`Common/`, ...).
      # `apk_assets_dir`: the `assets/` folder of the APK, searched when a file is not in `assets_dir` (a few
      # arts ship only in the APK).
      def initialize(quality, assets_json_dir, assets_dir: Config.assets_dir, apk_assets_dir: nil)
        raise ArgumentError, "unknown quality: #{quality}" unless QUALITIES.include?(quality)

        @prefix = "assets/#{quality}/"
        @assets_json_dir = assets_json_dir
        @assets_dir = assets_dir
        @apk_assets_dir = apk_assets_dir
        @missing = []
      end

      # Paths of the images to upload, relative to the assets folder.
      def paths
        @paths ||= begin
          found, @missing = (face_paths + skill_icon_paths + SHEETS)
                            .partition { |path| source(path) }
          found
        end
      end

      # Paths of the images not on S3 yet, or changed since they were uploaded.
      def changed(bucket:, client:)
        etags = remote_etags(bucket, client)
        paths.reject { |path| etags[prefix + path] == Digest::MD5.file(source(path)).hexdigest }
      end

      # Upload the images not already on S3; return the paths uploaded. `dry_run`: upload nothing.
      # `to_upload`: the result of `changed`, when already known, or `paths` to upload them all again.
      # Yield each path once uploaded, with its position and the number of paths to upload.
      def upload(bucket:, client:, dry_run: false, to_upload: changed(bucket:, client:))
        to_upload.each.with_index(1) do |path, index|
          unless dry_run
            File.open(source(path), 'rb') do |file|
              client.put_object(
                bucket:, key: prefix + path, body: file, content_type: content_type(path), cache_control: CACHE_CONTROL,
              )
            end
          end
          yield path, index, to_upload.size if block_given?
        end
      end

      private

      # The file of a path: in the data folder, else in the APK; nil when in neither.
      def source(path)
        [@assets_dir, @apk_assets_dir].compact.map { |dir| File.join(dir, path) }.find { |file| File.file?(file) }
      end

      def content_type(path)
        header = File.binread(source(path), 12)
        CONTENT_TYPES.find { |signature, _| signature.match?(header) }&.last || raise("unknown image format: #{path}")
      end

      def face_folders
        folders = Dir[File.join(@assets_json_dir, 'files', 'assets', 'Common', 'SRPG', 'Person', '*.json')]
                  .flat_map { |file| JSON.parse(File.read(file)).filter_map { |person| person['face_folder'] } }
                  .uniq
        # a hero without resplendent outfit has no `EX01` folder: kept only when it exists
        resplendent = folders.map { |folder| folder + RESPLENDENT_SUFFIX }
                             .select { |folder| File.directory?(File.join(@assets_dir, 'Common', 'Face', folder)) }
        (folders + resplendent).sort
      end

      def face_paths
        face_folders.product(FACE_FILES).map { |folder, file| "Common/Face/#{folder}/#{file}" }
      end

      def skill_icon_paths
        dirs = [@assets_dir, @apk_assets_dir].compact
        NUMBERED_SHEETS.flat_map do |sheet|
          dirs.flat_map { |dir| Dir[File.join(dir, "#{sheet}*.png")] }
              .map { |file| "#{File.dirname(sheet)}/#{File.basename(file)}" }
              .uniq
              .sort_by { |path| path[/\d+/].to_i }
        end
      end

      # ETags of the objects under the prefix, by key (the MD5 of the file for a single-part upload).
      def remote_etags(bucket, client)
        client.list_objects_v2(bucket:, prefix:).each_page.with_object({}) do |page, etags|
          page.contents.each { |object| etags[object.key] = object.etag.delete('"') }
        end
      end
    end
  end
end
