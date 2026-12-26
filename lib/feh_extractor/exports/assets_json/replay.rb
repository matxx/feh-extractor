# frozen_string_literal: true

require 'open3'

module FehExtractor
  module Exports
    module AssetsJson
      # Applies update archives to a feh-assets-json repository: for each archive, in order, writes its files, removes
      # the deleted ones and commits, dated with the newest file of the archive. The first archive of a new book
      # starts a `book<N>` branch, or `book<N>-ongoing` for the book still running (`ongoing_book`); the branch of the
      # previous book, if it is a `book<N>-ongoing` one, is then renamed `book<N>`. The book of the first archive is
      # compared with the one of the current branch.
      #
      # The formats only read the latest layouts of the game files, so the archives must be recent. The history of
      # books 7 to 10, from the archives of older versions, is rebuilt by the code of the `rebuild-books-7-10` tag.
      class Replay
        COMMIT_TRAILER = 'Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>'

        def initialize(repo, archives, commit: true, ongoing_book: nil)
          @repo = repo
          @archives = archives
          @commit = commit
          @ongoing_book = ongoing_book
          @exporter = Exporter.new(repo)
        end

        def errors = @exporter.errors

        # Apply every archive, yielding [archive, files written, files removed] after each one.
        def run
          book = @commit ? branch_book : nil
          @archives.each do |archive|
            written, removed = @exporter.apply(archive)
            if @commit
              start_book(archive.book) if book && archive.book > book
              commit(archive)
            end
            book = archive.book
            yield archive, written, removed if block_given?
          end
        end

        private

        def current_branch = git('branch', '--show-current').first.strip

        # Book of the current branch (`book11`, `book11-ongoing`...), or nil.
        def branch_book = current_branch[/\Abook(\d+)/, 1]&.to_i

        def start_book(book)
          branch = current_branch
          git('branch', '-m', branch.delete_suffix('-ongoing')) if branch.end_with?('-ongoing')
          git('switch', '-c', book == @ongoing_book ? "book#{book}-ongoing" : "book#{book}")
        end

        def commit(archive)
          git('add', '-A', 'files')
          return if git('diff', '--cached', '--quiet', check: false).last.success?

          date = archive.time.utc.iso8601
          env = { 'GIT_AUTHOR_DATE' => date, 'GIT_COMMITTER_DATE' => date }
          git('commit', '-q', '-m', "chore: #{archive.name} data update", '-m', COMMIT_TRAILER, env:)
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
