# frozen_string_literal: true

RSpec.describe FehExtractor::Exports::Skills, :assets do
  subject(:skills) do
    $stdout = StringIO.new
    described_class.new.data
  ensure
    $stdout = STDOUT
  end

  it 'exports the id and the icon of every skill' do
    expect(skills).to include({ 'id' => 'SID_鬼神の一撃3', 'icon_id' => 27 })
  end

  it 'exports each skill once' do
    expect(skills.map { |skill| skill['id'] }).to eq(skills.map { |skill| skill['id'] }.uniq)
  end
end
