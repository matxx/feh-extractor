# frozen_string_literal: true

RSpec.describe FehExtractor::Exports::AssetsJson::CaptainSkill, :assets do
  subject(:skills) { described_class.new(File.binread("#{FehExtractor::Config.assets_dir}#{path}")).object }

  let(:path) { 'Common/SRPG/RealTimePvP/CaptainSkill/211201_embla.bin.lz' }

  # Rallying Cry: "At start of turns 2-5, grants Atk/Spd/Def/Res+6 to captain and allies within 2 spaces..."
  let(:rallying_cry) { skills.find { |skill| skill['id_tag'] == '叱咤激励' } }

  it 'reads the ids of a captain skill' do
    expect(rallying_cry).to include('id_num' => 11, 'icon_id' => 11)
  end

  it 'reads the 2 effects of a captain skill' do
    expect(rallying_cry['effects'].map { |effect| effect.values_at('effect_id', 'turns', 'range') })
      .to eq([[6, 0b111100, 2], [0, -1, 0]])
  end

  it 'reads the parameters of an effect' do
    expect(rallying_cry['effects'].first['skill_params'])
      .to eq('hp' => -1, 'atk' => 6, 'spd' => 6, 'def' => 6, 'res' => 6)
  end

  it 'reads every skill of the file' do
    expect(skills.map { |skill| skill['id_num'] }).to eq([0, *2..15])
  end
end
