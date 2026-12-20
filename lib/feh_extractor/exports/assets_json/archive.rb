# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # One game update, extracted in a folder named after it (e.g. `v0807a_summer/`): the `.bin.lz` files it added
      # or changed, with the paths of `files/assets/`, and its optional `CHANGELOG.TXT` (UTF-16, one line per file:
      # `+` added, space changed, `-` deleted, with Windows paths).
      class Archive
        NAME = /\Av(?<version>\d{4}[a-z])_\w+\z/

        attr_reader :dir, :name

        def initialize(dir)
          @dir = File.join(dir, '')
          @name = File.basename(dir)
          raise ArgumentError, "not an update archive: #{@name}" unless NAME.match?(@name)
        end

        # Version key of the update, e.g. `'0807a'`.
        def version = @name[NAME, :version]

        # Book number, e.g. 8.
        def book = version[0, 2].to_i

        # Paths (relative to `files/assets/`) of the `.bin.lz` files added or changed by the update.
        def files
          @files ||= Dir.glob("#{@dir}**/*.bin.lz").map { |path| path.delete_prefix(@dir) }.sort
        end

        def read(relative) = File.binread(@dir + relative)

        # Paths of the `.bin.lz` files deleted by the update (empty without a changelog).
        def deleted
          changelog.filter_map { |line| line[2..].tr('\\', '/') if line.start_with?('- ') && line.end_with?('.bin.lz') }
        end

        # Time of the newest file of the update.
        def time
          files.map { |relative| File.mtime(@dir + relative) }.max
        end

        private

        def changelog
          path = "#{@dir}CHANGELOG.TXT"
          return [] unless File.exist?(path)

          text = File.binread(path)
          # UTF-16LE with a byte order mark in most archives, plain ASCII in some (v0911a, v1000a...)
          text = text.byteslice(2..).force_encoding('UTF-16LE').encode('UTF-8') if text.start_with?("\xFF\xFE".b)
          text.force_encoding('UTF-8').split(/\r?\n/)
        end
      end
    end
  end
end
