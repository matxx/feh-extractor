# frozen_string_literal: true

RSpec.describe FehExtractor::Tool::KeyXref do
  def field(name, key, size, scope: 'a.rb:A')
    described_class::Field.new(file: scope.split(':').first, line: 1, scope:, name:, key:, size:)
  end

  describe '.parse_line' do
    it 'reads Ruby reader calls' do
      expect(described_class.parse_line("read_int('num_id', 0xC6A53A23)")).to eq([['num_id', 0xC6A53A23, 4]])
    end

    it 'reads Python reader calls' do
      expect(described_class.parse_line("self.readBool('savior', 0x3C)")).to eq([['savior', 0x3C, 1]])
    end

    it 'reads the field lists of the formats' do
      line = "[:u8, 'unknown6', 0x3C], [:skip, 0x01], [:u16, 'score', 0xA232],"
      expect(described_class.parse_line(line)).to eq([['unknown6', 0x3C, 1], ['score', 0xA232, 2]])
    end

    it 'reads C# keys as little-endian bytes' do
      line = 'Num_id = new UInt32Xor(0x23, 0x3A, 0xA5, 0xC6);'
      expect(described_class.parse_line(line)).to eq([['Num_id', 0xC6A53A23, 4]])
    end
  end

  describe '#matches' do
    it 'names an unknown field after the field with the same multi-byte key' do
      own = [field('unknown2', 0x3983F63D, 4)]
      other = [field('sort_id', 0x3983F63D, 4, scope: 'b.py:B'), field('_unknown', 0x3983F63D, 4, scope: 'c.cs:C')]
      matches = described_class.new(own, other).matches
      expect(matches.map { |m| [m.field.name, m.names.map(&:name)] }).to eq([['unknown2', ['sort_id']]])
    end

    it 'matches a 1-byte key only in a class sharing 2 multi-byte keys' do
      own = [field('num_id', 0x11111111, 4), field('icon_id', 0x22222222, 4), field('unknown6', 0x3C, 1)]
      anchored = [field('num_id', 0x11111111, 4, scope: 'b.py:B'), field('sort', 0x22222222, 4, scope: 'b.py:B'),
                  field('savior', 0x3C, 1, scope: 'b.py:B'),]
      other = [*anchored, field('flag', 0x3C, 1, scope: 'b.py:Other')]
      expect(described_class.new(own, other).matches.map { |m| m.names.map(&:name) }).to eq([['savior']])
    end
  end
end
