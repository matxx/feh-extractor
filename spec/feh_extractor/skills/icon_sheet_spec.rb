# frozen_string_literal: true

RSpec.describe FehExtractor::Skills::IconSheet do
  describe '.position' do
    it 'places the first icon at the top left corner of the first sheet' do
      expect(described_class.position(0)).to eq(
        'sheet' => 'Skill_Passive1.png', 'x' => 0, 'y' => 0, 'width' => 76, 'height' => 76,
      )
    end

    it 'moves to the next row after 13 icons' do
      expect(described_class.position(27)).to include('sheet' => 'Skill_Passive1.png', 'x' => 76, 'y' => 152)
    end

    it 'moves to the next sheet after 169 icons' do
      expect(described_class.position(2857)).to include('sheet' => 'Skill_Passive17.png', 'x' => 760, 'y' => 836)
    end
  end
end
