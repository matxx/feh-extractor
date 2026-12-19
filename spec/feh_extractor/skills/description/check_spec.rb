# frozen_string_literal: true

RSpec.describe FehExtractor::Skills::Description::Check do
  let(:parsed) do
    FehExtractor::Skills::Description.parse("If foe's HP ≥ 75% at start of combat, grants Atk+6 to unit during combat.")
  end

  it 'finds the numbers in the stat fields and the limit parameters' do
    skill = { 'combat_buffs' => { 'atk' => 6 }, 'limit1_params' => [75, 100] }
    expect(described_class.call(parsed, skill)).to eq('checked' => 2, 'found' => 2, 'missing' => [])
  end

  it 'lists the numbers found nowhere' do
    expect(described_class.call(parsed, { 'combat_buffs' => { 'atk' => 5 } })['missing'])
      .to contain_exactly({ 'stats' => ['atk'], 'value' => 6 }, hash_including('type' => 'hp_percent'))
  end

  it 'looks in the base weapon of a refine' do
    base = { 'combat_buffs' => { 'atk' => 6 }, 'limit1_params' => [75, 100] }
    expect(described_class.call(parsed, {}, base)['found']).to eq(2)
  end
end
