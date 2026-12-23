# frozen_string_literal: true

RSpec.describe FehExtractor::Readers::Units::HeroReader, :assets do
  subject(:heroes) { described_class.from_assets('v1009a_color').object }

  it 'reads the heroes of an update' do
    expect(heroes).to include(a_hash_including('id_tag' => 'PID_つながりカイ', 'face_folder' => 'ch20_14_Kai_M_Normal'))
  end
end
