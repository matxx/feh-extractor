# frozen_string_literal: true

module FehExtractor
  module Exports
    # Export the structured reading of the English skill descriptions (see `Skills::Description`).
    #
    # One entry per skill that has a description:
    # - `id`: the internal id of the skill (`SID_...`);
    # - `description`: the in-game text (`USEN/Message/Data`, key `MSID_H_...`);
    # - `effects`: the parsed sentences, with `text` nodes where the text is not understood yet;
    # - `simplified`: the effects rendered as a short bullet list with `{icon}` placeholders.
    class SkillDescriptions
      SKILL_READER = FehExtractor::Readers::Skills::SkillReader
      MESSAGE_READER = FehExtractor::Readers::Lang::MessageReader
      MESSAGES = 'USEN/Message/Data/*.bin.lz'

      def data
        messages = english_messages
        skills.filter_map do |skill|
          text = messages[skill['desc_id']]
          next unless text

          parsed = FehExtractor::Skills::Description.parse(text)
          { 'id' => skill['id_tag'], 'description' => text, 'effects' => parsed,
            'simplified' => FehExtractor::Skills::Description::Renderer.render(parsed), }
        end
      end

      private

      def english_messages
        Dir.glob("#{Config.assets_dir}#{MESSAGES}").each_with_object({}) do |file, messages|
          (MESSAGE_READER.new(File.binread(file)).object || []).each { |entry| messages[entry['key']] = entry['value'] }
        end
      end

      # the last definition of each skill, sorted by id
      def skills
        SKILL_READER.files.flat_map { |file| SKILL_READER.new(File.binread(file)).object || [] }
                    .to_h { |skill| [skill['id_tag'], skill] }.values.sort_by { |skill| skill['id_tag'] }
      end
    end
  end
end
