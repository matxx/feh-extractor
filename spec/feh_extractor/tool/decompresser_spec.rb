# frozen_string_literal: true

RSpec.describe FehExtractor::Tool::Decompresser do
  describe '.decompress' do
    let(:data) { 'Fire Emblem Heroes'.b * 20 }

    it 'returns an empty string for an empty buffer' do
      expect(described_class.decompress('')).to eq(''.b)
    end

    it 'reads LZ11 compressed files' do
      expect(described_class.decompress(Feh::Bin.compress(data))).to eq(data)
    end

    it 'reads encrypted only files' do
      expect(described_class.decompress(Feh::Bin.compress(data, true))).to eq(data)
    end

    it 'rejects invalid files' do
      expect { described_class.decompress("\x01\x02\x03\x04".b) }.to raise_error(described_class::InvalidFormatError)
    end
  end
end
