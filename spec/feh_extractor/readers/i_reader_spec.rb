# frozen_string_literal: true

RSpec.describe FehExtractor::Readers::IReader do
  describe '.reads?' do
    it 'matches every file of the folder by default' do
      expect(FehExtractor::Readers::Skills::SkillReader.reads?('Common/SRPG/Skill/00_first.bin.lz')).to be(true)
    end

    it 'does not match the files of a subfolder' do
      expect(FehExtractor::Readers::Stages::MapReader.reads?('Common/SRPGMap/Sub/S0001.bin.lz')).to be(false)
    end

    it 'matches only the files of its pattern' do
      paths = %w[Common/SRPG/Terrain.bin.lz Common/SRPG/Move.bin.lz]
      expect(paths.map { |path| FehExtractor::Readers::Stages::TerrainReader.reads?(path) }).to eq([true, false])
    end
  end
end
