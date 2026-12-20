# frozen_string_literal: true

RSpec.describe FehExtractor::Skills::Description do
  def sentence(text)
    described_class.parse(text)['body'].first.first
  end

  describe 'segmentation' do
    subject(:parsed) do
      described_class.parse("$aIf unit initiates combat,\ngrants Atk+6 to unit during combat.\n\n" \
                            "【Discord】\nInflicts Atk-2 on unit.")
    end

    it('joins the wrapped lines') { expect(parsed['body'].flatten.size).to eq(1) }
    it('splits the glossary') { expect(parsed['glossary'].keys).to eq(['Discord']) }
  end

  describe 'a conditional stat bonus' do
    subject(:node) { sentence('If unit initiates combat, grants Atk+6 to unit during combat.') }

    it('reads the condition') { expect(node['if']).to eq('type' => 'initiates', 'who' => 'unit') }
    it('reads the scope') { expect(node['scope']).to eq('combat') }

    it 'reads the bonus' do
      expect(node['effects']).to eq([{ 'type' => 'grant', 'items' => [{ 'stats' => ['atk'], 'value' => 6 }],
                                       'target' => { 'who' => 'unit' }, }])
    end
  end

  it 'lends the subject of the first condition to the next ones' do
    node = sentence('If unit initiates combat or is within 2 spaces of an ally, grants Atk+5 to unit during combat.')
    expect(node['if']).to eq('any' => [{ 'type' => 'initiates', 'who' => 'unit' },
                                       { 'type' => 'near_ally', 'who' => 'unit', 'within' => 2 },])
  end

  it 'keeps the words of a condition that holds "or"' do
    node = sentence('If unit is adjacent to only beast or dragon allies or if unit is not adjacent to any ally, ' \
                    'unit transforms.')
    expect(node['if']['any'].map { |part| part['type'] }).to eq(%w[only_beast_dragon_adjacent near_ally])
  end

  describe 'a list of statuses on an area' do
    subject(:node) do
      sentence('At start of player phase or enemy phase, inflicts Spd/Def-7,【Discord】, and Deep Wounds on ' \
               'foes that are within 2 spaces of another foe through their next actions.')
    end

    it('reads the timing') { expect(node['timing']).to eq('start_of_phase') }
    it('reads the scope') { expect(node['scope']).to eq('next_action') }

    it 'reads the items' do
      expect(node['effects'].first['items']).to eq([{ 'stats' => %w[spd def], 'value' => -7 },
                                                    { 'status' => 'Discord' }, { 'status' => 'Deep Wounds' },])
    end

    it 'reads the target' do
      expect(node['effects'].first['target']).to eq('who' => 'foes', 'within' => 2, 'of' => 'another_foe')
    end
  end

  it 'keeps the cooldown of "Accelerates Special trigger"' do
    expect(sentence('Accelerates Special trigger (cooldown count-1).')['effects'])
      .to eq([{ 'type' => 'special_cooldown', 'value' => -1 }])
  end

  it 'keeps the maximum of a formula' do
    node = sentence("If foe's HP ≥ 75% at start of combat, grants bonus to unit's Atk/Spd = " \
                    'number of foes within 2 spaces of unit × 3, + 5 (max 14) during combat.')
    expect(node['effects'].first['items'].first['value'])
      .to eq('expr' => 'number of foes within 2 spaces of unit × 3, + 5', 'max' => 14)
  end

  it 'leaves what it does not understand as text' do
    expect(sentence('Unit sings a song.')['effects']).to eq([{ 'type' => 'text', 'text' => 'Unit sings a song' }])
  end

  describe FehExtractor::Skills::Description::Renderer do
    def render(text)
      described_class.render(FehExtractor::Skills::Description.parse(text))
    end

    it 'shows the cap of a computed amount and its calculation' do
      expect(render("If unit initiates combat, grants bonus to unit's Atk/Spd = number of foes within 2 spaces " \
                    'of unit × 3 (max 9) during combat.'))
        .to eq("- if {unit}{initiates}:\n  - {unit} Atk/Spd+9{*:number of foes within 2 spaces of unit × 3 (max 9)}")
    end

    it 'shows a computed penalty with a minus sign' do
      expect(render("At start of combat, inflicts penalty on foe's Atk = 20% of unit's Def during combat."))
        .to eq("- start of combat:\n  - {foe} Atk-∞{*:20% of unit's Def}")
    end

    it 'shows ∞ for a variable without a cap' do
      expect(render('If unit initiates combat, unit deals +X damage during combat (X = number of allies × 2).'))
        .to eq("- if {unit}{initiates}:\n  - +∞{*:X = number of allies × 2} damage")
    end

    it 'renders a short bullet list with icon placeholders' do
      text = "If unit initiates combat or if foe's HP ≥ 75% at start of combat, grants Atk/Spd/Def/Res+5 to unit " \
             'and inflicts Atk-5 on foe during combat.'
      expect(described_class.render(FehExtractor::Skills::Description.parse(text)))
        .to eq("- if {unit}{initiates} or {foe} HP ≥ 75%:\n  - {unit} A/S/D/R+5\n  - {foe} Atk-5")
    end
  end
end
