# frozen_string_literal: true

require 'open3'

module FehExtractor
  module Exports
    module AssetsJson
      # Rebuilds the history of a feh-assets-json repository from update archives: for each archive, in order, writes
      # its files, removes the deleted ones and commits, dated with the newest file of the archive. The first archive
      # of a new book starts a `book<N>` branch, or `book<N>-ongoing` for the book still running (`ongoing_book`): that
      # branch is renamed `book<N>` when the next book starts.
      #
      # The archives of book 7 are replayed like HertzDevil's commits, then caught up with two commits before the
      # first archive of book 8 (see `CatchUp`).
      class Replay
        COMMIT_TRAILER = 'Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>'
        REMOVAL_MESSAGE = <<~MSG
          The game deleted these files during book %<book>d, but they were kept
          like in HertzDevil's commits, which never delete a file. From book
          %<next>d, files are deleted with the update that deletes them.
        MSG
        RENAMING_MESSAGE = <<~MSG
          Same data, with the names of feh-extractor instead of HertzDevil's
          for the fields that the AssetsJson formats list in HERTZDEVIL_FIELDS.
        MSG

        # `history`: every archive available, `archives` included, in order.
        def initialize(repo, archives, commit: true, ongoing_book: nil, history: archives)
          @repo = repo
          @archives = archives
          @commit = commit
          @ongoing_book = ongoing_book
          @exporter = Exporter.new(repo)
          @catch_up = CatchUp.new(@exporter, history, archives.first) if CatchUp.hertzdevil?(archives.first)
        end

        def errors = @exporter.errors

        # Apply every archive, yielding [archive, files written, files removed] after each one, and [name of the step,
        # files written or removed] after each commit of the catch-up.
        def run(&)
          [nil, *@archives].each_cons(2) do |previous, archive|
            if previous && archive.book > previous.book
              start_book(archive.book)
              catch_up(archive, previous, &) if @catch_up && !CatchUp.hertzdevil?(archive)
            end
            apply(archive, &)
          end
        end

        private

        def apply(archive)
          written, removed = @exporter.apply(archive, delete: @catch_up.nil?)
          @catch_up&.hold(archive)
          commit(archive.time, "#{archive.name} data update")
          yield archive, written, removed if block_given?
        end

        def catch_up(archive, last)
          removed = @catch_up.remove_held
          commit(archive.time, "Remove the files deleted during book #{last.book}",
                 format(REMOVAL_MESSAGE, book: last.book, next: archive.book),)
          yield "removal of the files deleted during book #{last.book}", removed if block_given?
          renamed = @catch_up.rename_fields
          commit(archive.time, "Rename the fields from book #{archive.book}", RENAMING_MESSAGE)
          yield 'renaming of the fields', renamed if block_given?
          @catch_up = nil
        end

        def start_book(book)
          return unless @commit

          git('switch', '-c', book == @ongoing_book ? "book#{book}-ongoing" : "book#{book}")
        end

        def commit(time, subject, body = nil)
          return unless @commit

          git('add', '-A', 'files')
          return if git('diff', '--cached', '--quiet', check: false).last.success?

          date = time.utc.iso8601
          env = { 'GIT_AUTHOR_DATE' => date, 'GIT_COMMITTER_DATE' => date }
          messages = [subject, body&.strip, COMMIT_TRAILER].compact.flat_map { |m| ['-m', m] }
          git('commit', '-q', *messages, env:)
        end

        def git(*args, env: {}, check: true)
          out, status = Open3.capture2e(env, 'git', '-C', @repo, *args)
          raise "git #{args.join(' ')} failed: #{out}" if check && !status.success?

          [out, status]
        end
      end
    end
  end
end
