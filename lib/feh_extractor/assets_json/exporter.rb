# frozen_string_literal: true

module FehExtractor
  module AssetsJson
    # Writes the dumps of every supported file under `<root>/files/assets/`, with the paths of the assets and a
    # `.json` extension instead of `.bin.lz`, in the layout of HertzDevil/feh-assets-json.
    class Exporter
      MESSAGE_GLOB = '*/Message/**/*.bin.lz'

      attr_reader :errors

      # JSON.pretty_generate as in the json gem 1.x used by feh-assets-json: an empty array is written as `[`, an
      # empty line and `]`, an empty object as `{` and `}` on two lines.
      def self.pretty(object, indent = '')
        case object
        when Hash then pretty_object(object, indent)
        when Array then pretty_array(object, indent)
        else JSON.generate(object)
        end
      end

      def self.pretty_object(object, indent)
        return "{\n#{indent}}" if object.empty?

        inner = "#{indent}  "
        items = object.map { |key, value| "#{inner}#{JSON.generate(key.to_s)}: #{pretty(value, inner)}" }
        "{\n#{items.join(",\n")}\n#{indent}}"
      end

      def self.pretty_array(object, indent)
        return "[\n\n#{indent}]" if object.empty?

        inner = "#{indent}  "
        "[\n#{object.map { |value| inner + pretty(value, inner) }.join(",\n")}\n#{indent}]"
      end

      def initialize(root)
        @root = File.join(root, 'files', 'assets', '')
        @errors = []
      end

      # Write every file and return the number of files written.
      def run
        count = 0
        sources.each do |relative, (reader, path)|
          object = read(reader, path)
          next if object.nil?

          write(relative, object)
          count += 1
        end
        count
      end

      # { relative path => [reader class, absolute path] }, downloaded assets overriding those of the APK.
      def sources
        sources = message_sources
        Base.descendants.each do |format|
          format.files.each { |path| sources[path.delete_prefix(Config.assets_dir)] = [format, path] }
        end
        sources.sort.to_h
      end

      private

      def message_sources
        [apk_dir, Config.assets_dir].compact.each_with_object({}) do |dir, sources|
          Dir.glob("#{dir}#{MESSAGE_GLOB}").each do |path|
            sources[path.delete_prefix(dir)] = [Readers::Lang::MessageReader, path]
          end
        end
      end

      def apk_dir
        Config.apk_assets_dir if ENV.key?('FEH_APK_ROOT')
      end

      def read(reader, path)
        reader.new(File.binread(path)).object
      rescue StandardError => e
        @errors << "#{path}: #{e.class}: #{e.message}"
        nil
      end

      def write(relative, object)
        path = @root + relative.sub(/\.bin\.lz\z/, '.json')
        FileUtils.mkdir_p(File.dirname(path))
        File.write(path, self.class.pretty(object))
      end
    end
  end
end
