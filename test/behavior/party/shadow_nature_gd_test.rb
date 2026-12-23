# A Shadow Pokemon's nature on the modern stats page; the cases are in shadow_nature_cases.rb.
require File.expand_path("shadow_nature_cases", File.dirname(__FILE__))

class ShadowNatureGdTest < PokeAccessTest
  include ShadowNatureCases
  Nature = Struct.new(:name, :stat_changes)
  ShadowNatureCases.define(self)

  private

  # What the stats page of pk says once it painted painted.
  def stats(pk, painted)
    scene = PokemonSummary_Scene.new(pk)
    scene.on_draw = lambda { |_page| pbDrawTextPositions(nil, painted) if painted }
    SpeakCapture.clear
    scene.drawPage(3)
    SpeakCapture.lines.join
  end

  # A Pokemon whose nature raises Attack and lowers Sp. Atk, a Shadow one at that heart stage when shadow.
  def natured(shadow, stage)
    pk = Poke.build(:name => "Nox", :nature => Nature.new("Firme", [[:ATTACK, 10], [:SPECIAL_ATTACK, -10]]))
    pk.define_singleton_method(:shadowPokemon?) { shadow }
    pk.define_singleton_method(:heartStage) { stage }
    pk
  end

  # What that nature changes.
  def effect
    PokeAccess::I18n.t(:sm_nature_effect, :up => "StatATTACK", :down => "StatSPECIAL_ATTACK")
  end
end
