# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # Writes the dumps of every supported file under `<root>/files/assets/`, with the paths of the assets and a
      # `.json` extension instead of `.bin.lz`, in the layout of HertzDevil/feh-assets-json.
      class Exporter
        MESSAGE_GLOB = '*/Message/**/*.bin.lz'

        # `files/assets/` of the repository, with a trailing slash.
        attr_reader :root, :errors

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
            object = parse(reader, relative, File.binread(path))
            next if object.nil?

            write(relative, object)
            count += 1
          end
          count
        end

        # Write the files added or changed by an update archive and remove those it deleted (unless `delete` is
        # false), reading them with the layouts of its version. Return [files written, files removed].
        def apply(archive, delete: true)
          AssetsJson.version = archive.version
          written = archive.files.count { |relative| export(relative) { archive.read(relative) } }
          removed = delete ? archive.deleted.count { |relative| remove(relative) } : 0
          [written, removed]
        ensure
          AssetsJson.version = nil
        end

        # Delete the dump of `relative`; return its JSON path, nil when there was none.
        def remove(relative)
          path = json_path(relative)
          return unless File.exist?(path)

          File.delete(path)
          path
        end

        # Absolute path of the dump of `relative` (path relative to `files/assets/`).
        def json_path(relative) = @root + relative.sub(/\.bin\.lz\z/, '.json')

        # Reader of the file at `relative` (path relative to `files/assets/`), nil when it is not dumped.
        def self.reader_for(relative)
          return Readers::Lang::MessageReader if relative.match?(%r{\A[A-Z]{4}/Message/})

          Base.descendants.find { |format| format.reads?(relative) }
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

        # Write the dump of `relative` (whose data the block returns); return its JSON path, nil when not dumped.
        def export(relative)
          reader = self.class.reader_for(relative)
          return if reader.nil?

          object = parse(reader, relative, yield)
          return if object.nil?

          write(relative, object)
        end

        def parse(reader, relative, data)
          reader.new(data).object
        rescue StandardError => e
          @errors << "#{relative}: #{e.class}: #{e.message}"
          nil
        end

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

        def write(relative, object)
          path = json_path(relative)
          FileUtils.mkdir_p(File.dirname(path))
          File.write(path, self.class.pretty(object))
          path
        end
      end
    end
  end
end
