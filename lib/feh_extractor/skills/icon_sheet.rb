# frozen_string_literal: true

module FehExtractor
  module Skills
    # Position of a skill icon on the `Common/UI/Skill_Passive<n>.png` sprite sheets.
    #
    # The sheets have no `.plist`: each one is a 1024x1024 image holding a 13x13 grid
    # of 76x76 icons, starting at the top left corner (the last 36 pixels are empty).
    # Icons are numbered from left to right, then top to bottom, sheet after sheet.
    module IconSheet
      SHEET_SIZE = 1024
      ICON_SIZE = 76
      ICONS_PER_ROW = 13
      ICONS_PER_SHEET = ICONS_PER_ROW * ICONS_PER_ROW

      module_function

      # Return the sheet file name and the icon rectangle for the `icon_id` of a skill.
      def position(icon_id)
        sheet, index = icon_id.divmod(ICONS_PER_SHEET)
        row, column = index.divmod(ICONS_PER_ROW)
        {
          'sheet' => "Skill_Passive#{sheet + 1}.png",
          'x' => column * ICON_SIZE,
          'y' => row * ICON_SIZE,
          'width' => ICON_SIZE,
          'height' => ICON_SIZE,
        }
      end
    end
  end
end
