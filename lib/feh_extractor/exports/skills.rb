# frozen_string_literal: true

module FehExtractor
  module Exports
    # Export the skills of every `Common/SRPG/Skill/*.bin.lz` file.
    #
    # `id` is the internal id of the skill (`SID_...`), also used as id by feh-data.
    class Skills
      READER = FehExtractor::Readers::Skills::SkillReader
      FIELDS = {
        'id' => 'id_tag',
        'icon_id' => 'icon_id',
      }.freeze

      attr_reader :duplicates

      def initialize
        @duplicates = []
      end

      def data
        skills = {}
        raw_skills.each do |skill|
          id = skill['id_tag']
          @duplicates << id if skills.key?(id)
          skills[id] = FIELDS.transform_values { |key| skill[key] }
        end
        skills.values.sort_by { |skill| skill['id'] }
      end

      private

      def raw_skills
        READER.files.flat_map do |file|
          READER.new(File.binread(file)).object || []
        end
      end
    end
  end
end
