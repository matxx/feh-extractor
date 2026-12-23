# frozen_string_literal: true

RSpec.describe FehExtractor::Exports::AssetsJson::Person, :assets do
  subject(:hero) { heroes.find { |h| h['id_tag'] == 'PID_つながりカイ' } }

  let(:heroes) { described_class.new(File.binread("#{FehExtractor::Config.assets_dir}#{path}")).object }
  let(:path) { 'Common/SRPG/Person/v1009a_color.bin.lz' }

  it 'keeps the keys of feh-assets-json, in order' do
    expect(hero.keys).to eq(%w[
                              id_tag roman face_folder unit_folder legendary dragonflowers timestamp id_num version_num
                              sort_value origins weapon_type tome_class move_type series random_pool permanent_hero
                              base_vector_id refresher base_stats growth_rates skills
                            ])
  end

  it 'reads 5 rarities of 15 skill slots' do
    expect(hero['skills'].map(&:size)).to eq([15] * 5)
  end
end
