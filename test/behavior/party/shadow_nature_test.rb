# A Shadow Pokemon's nature on the gen-6 stats page; the cases are in shadow_nature_cases.rb.
require File.expand_path("shadow_nature_cases", File.dirname(__FILE__))

class ShadowNatureTest < PokeAccessTest
  include ShadowNatureCases
  ShadowNatureCases.define(self)

  test "the first page's sheet leaves a Shadow Pokemon's nature to the memo page" do
    nature = PokeAccess::I18n.t(:sum_nature, :n => "Naturaleza3")
    assert_includes PokeAccess::Info.summary_text(natured(false, 0)), nature
    [2, 5].each { |stage| refute_includes PokeAccess::Info.summary_text(natured(true, stage)), nature, "stage #{stage}" }
  end

  test "the stats page goes by a v18 mint's nature, as calcNature gives it" do
    minted = natured(false, 0)
    def minted.calcNature; 13; end
    said = stats(minted, nil)
    assert_includes said, PokeAccess::I18n.t(:sm_nature_effect, :up => "Estadistica3", :down => "Estadistica4")
    refute_includes said, effect
  end

  private

  # What the stats page of pk says once it painted painted.
  def stats(pk, painted)
    scene = PokemonSummaryScene.new(pk)
    scene.stats_paint = painted
    SpeakCapture.clear
    scene.drawPageThree
    SpeakCapture.lines.join
  end

  # A Pokemon of nature 3, a Shadow one at that heart stage when shadow.
  def natured(shadow, stage)
    pk = Poke.build(:name => "Nox", :nature => 3)
    pk.define_singleton_method(:isShadow?) { shadow }
    pk.define_singleton_method(:heartStage) { stage }
    pk
  end

  # What nature 3 changes.
  def effect
    PokeAccess::I18n.t(:sm_nature_effect, :up => "Estadistica1", :down => "Estadistica4")
  end
end
