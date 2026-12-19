# frozen_string_literal: true

module FehExtractor
  module Readers
    # Parent class for all Reader of FeH assets.
    #
    # Should *always* be used as a parent class, and using the `from_assets` constructor.
    # The name of the file, without extension, should be passed instead of the relative path.
    #
    # Any child needs to overload `base_path` (relative folder to the assets) and the `parse` method.
    # A child that reads only some files of its folder also overloads `file_pattern`.
    class IReader < Reader
      def self.base_path = ''

      # Glob of the file names, without extension, this reader can read in `base_path`.
      def self.file_pattern = '*'

      # Absolute paths of the asset files this reader can read.
      def self.files
        Dir.glob("#{Config.assets_dir}#{base_path}#{file_pattern}.bin.lz")
      end

      # Whether this reader can read the file at `relative_path` (relative to the assets folder).
      def self.reads?(relative_path)
        !base_path.empty? && File.fnmatch?("#{base_path}#{file_pattern}.bin.lz", relative_path, File::FNM_PATHNAME)
      end

      def self.from_assets(name)
        super("#{base_path}#{name}.bin.lz")
      end

      def object
        return nil unless valid?

        parse if @obj.nil?
        super
      end

      def parse
        raise IncompleteReaderError
      end
    end
  end
end
