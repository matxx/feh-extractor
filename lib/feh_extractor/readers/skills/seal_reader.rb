# frozen_string_literal: true

module FehExtractor
  module Readers
    module Skills
      # Also known as SkillAccessoryReader.
      class SealReader < IReader
        def self.base_path = 'Common/SRPG/SkillAccessory/'

        def parse
          nb = overview_long(0x08, 0x166B3E4746A9D6D6)
          read_array
          nb.times do
            prepare_object # 0x20
            read_string('id_tag')
            read_string('next_id')
            read_string('prev_id')
            prepare_object('required')
            read_short('sacred_coin', 0xC540)
            insert('badge_type', Tool::Globals::COLOR[get_short(0xD50F) + 1])
            read_short('badge', 0x8CEC)
            read_short('great_badge', 0xCCFF)
            finish
            finish
          end
          finish
        end
      end
    end
  end
end
