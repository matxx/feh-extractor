# frozen_string_literal: true

RSpec.describe FehExtractor::Exports::AssetsJson::FieldRenamer do
  describe '#rename' do
    it 'renames a field in place' do
      chamber = { 'allow_refines' => true, 'passive_count' => 2, 'passive_min_sp' => 240 }
      renamed = described_class.new(FehExtractor::Exports::AssetsJson::IdolTower).rename([{ 'list' => [chamber] }])
      expect(renamed).to eq([{ 'list' => [{ 'allow_refines' => true, 'passive_filter_mode' => 2,
                                            'passive_min_sp' => 240, }] }])
    end

    context 'with a field whose XOR key changes' do
      let(:renamer) { described_class.new(FehExtractor::Exports::AssetsJson::SequentialTrialMainStory) }

      it 'XORs the value again' do
        scenario = { 'payload_size' => 64, '_unknown1' => 1, 'stamina' => 10 }
        expect(renamer.rename(scenario)).to eq({ 'payload_size' => 64, 'keep_team' => false, 'stamina' => 10 })
      end

      it 'reads a missing optional field as 0, where the struct is' do
        scenario = { 'payload_size' => 64, 'stamina' => 10 }
        expect(renamer.rename(scenario)).to eq({ 'payload_size' => 64, 'keep_team' => true, 'stamina' => 10 })
      end

      it 'leaves the other structs as they are' do
        expect(renamer.rename({ 'payload_size' => 64 })).to eq({ 'payload_size' => 64 })
      end
    end
  end
end
