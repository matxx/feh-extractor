# frozen_string_literal: true

require 'date'

module FehExtractor
  module Tool
    # Time helpers used by the readers.
    module Misc
      module_function

      # Parse an ISO8601 (TIME_FORMAT) string, returning nil when invalid.
      def parse_time(time)
        return nil unless time.is_a?(String)

        # DateTime parses the time as UTC (Time.strptime would use the local zone)
        DateTime.strptime(time, Globals::TIME_FORMAT).to_time.utc
      rescue ArgumentError
        nil
      end

      # Return the ISO8601 format of `time` with `diff` seconds subtracted.
      def time_diff(time, diff = 1)
        t = parse_time(time)
        t ? (t - diff).strftime(Globals::TIME_FORMAT) : ''
      end

      # Convert a timestamp into TIME_FORMAT, or nil when out of range.
      def timestamp_to_s(timestamp)
        return nil if timestamp.negative? || timestamp > 253_402_300_799 # datetime.max

        Time.at(timestamp).utc.strftime(Globals::TIME_FORMAT)
      end
    end
  end
end
