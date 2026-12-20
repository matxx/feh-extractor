# frozen_string_literal: true

RSpec.describe FehExtractor::Exports::AssetsJson do
  after do
    described_class.version = nil
    described_class.naming = nil
  end

  describe '.hertzdevil_names?' do
    it 'uses HertzDevil names for book 7' do
      described_class.version = '0711c'
      expect(described_class.hertzdevil_names?).to be(true)
    end

    it 'uses our names from book 8 and for the latest version' do
      described_class.version = '0800a'
      expect([described_class.hertzdevil_names?, described_class.tap { |m| m.version = nil }.hertzdevil_names?])
        .to eq([false, false])
    end

    it 'follows the forced naming' do
      described_class.naming = :hertzdevil
      expect(described_class.hertzdevil_names?).to be(true)
    end
  end
end
