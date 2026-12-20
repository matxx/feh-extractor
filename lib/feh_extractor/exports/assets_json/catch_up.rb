# frozen_string_literal: true

module FehExtractor
  module Exports
    module AssetsJson
      # The end of HertzDevil's rules in a replay (see `Replay`). Book 7 goes on like his commits: his field names
      # (`AssetsJson.hertzdevil_names?`) and no file ever deleted. The deletions of the updates of book 7 are held
      # here, then the replay catches up before the first update of book 8: it removes the held files, then renames
      # the fields of `HERTZDEVIL_FIELDS` in the dumps. The renaming works on the JSON files, as the game files of
      # every dump are not all in the archives (and some changed outside of them).
      class CatchUp
        # `history`: every archive available, in order. `first`: the first archive replayed.
        def initialize(exporter, history, first)
          @exporter = exporter
          @held = Set.new
          earlier = history.select { |archive| archive.book == first.book && archive.version < first.version }
          earlier.each { |archive| hold(archive) }
        end

        # Whether `archive` is still replayed with HertzDevil's rules.
        def self.hertzdevil?(archive) = archive.version < OUR_NAMES_SINCE

        # Note the deletions of an archive replayed without them.
        def hold(archive)
          @held.merge(archive.deleted)
          @held.subtract(archive.files)
        end

        # Remove the held files; return their number.
        def remove_held = @held.sort.count { |relative| @exporter.remove(relative) }

        # Rename the fields of the formats with `HERTZDEVIL_FIELDS` in every dump; return the number of files changed.
        def rename_fields
          Dir.glob(File.join(@exporter.root, '**', '*.json')).count do |path|
            reader = Exporter.reader_for(path.delete_prefix(@exporter.root).sub(/\.json\z/, '.bin.lz'))
            reader && reader < Base && !reader::HERTZDEVIL_FIELDS.empty? && renamed?(path, reader)
          end
        end

        private

        # Rename the fields in the dump at `path`; return whether that changed it.
        def renamed?(path, format)
          text = File.read(path)
          renamed = Exporter.pretty(FieldRenamer.new(format).rename(JSON.parse(text)))
          File.write(path, renamed) if renamed != text
          renamed != text
        end
      end
    end
  end
end
