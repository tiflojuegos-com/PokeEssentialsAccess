# Lin's Pokegear Themes (plugins/pokegear_themes.rb), over a stand-in of its PokemonPokegearTheme_Scene bound under the
# game's name: pbUpdate runs every frame, inside pbScene too, which returns the option picked (-1 when left); picking
# one applies it and opens the selector again with the focus on the first, the applied theme shown only in its look.
class PokegearThemeStandIn
  attr_accessor :index, :pick

  def initialize(commands)
    @commands = commands
    @index = 0
  end

  def pbUpdate; end

  def pbScene
    @index = @moves_to if @moves_to
    pbUpdate
    @pick
  end

  attr_accessor :moves_to
end

class PokegearThemesGdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "plugins", "pokegear_themes.rb")
  COMMANDS = [["blue", "Azul"], ["magenta", "Magenta"], ["yellow", "Amarillo"], ["rocket", "Rocket"]].freeze

  # Evaluates the reader once per process with the stand-in under the game's class name, so its hooks bind to it.
  def self.bind_reader
    prior = Object.const_defined?(:PokemonPokegearTheme_Scene) ? Object.send(:remove_const, :PokemonPokegearTheme_Scene) : nil
    Object.const_set(:PokemonPokegearTheme_Scene, PokegearThemeStandIn)
    eval(Harness.source(PATH), TOPLEVEL_BINDING, PATH)
  ensure
    Object.send(:remove_const, :PokemonPokegearTheme_Scene) if Object.const_defined?(:PokemonPokegearTheme_Scene)
    Object.const_set(:PokemonPokegearTheme_Scene, prior) if prior
  end
  bind_reader

  test "the selector opened again after a pick says the theme applied, then its focus, once" do
    first = PokegearThemeStandIn.new(COMMANDS)
    first.pbUpdate
    first.moves_to = 3
    first.pick = 3
    assert_equal 3, first.pbScene, "the loop keeps the game's own return"
    again = PokegearThemeStandIn.new(COMMANDS)
    again.pbUpdate
    again.pbUpdate
    applied = PokeAccess::I18n.t(:pgtheme_applied, :name => "Rocket")
    assert_equal [["Azul", true], ["Rocket", true], ["#{applied}. Azul", true]], SpeakCapture.log
  end

  test "leaving the selector applies nothing, so the next one opened says its focus alone" do
    left = PokegearThemeStandIn.new(COMMANDS)
    left.pick = -1
    left.pbScene
    PokegearThemeStandIn.new(COMMANDS).pbUpdate
    assert_equal [["Azul", true], ["Azul", true]], SpeakCapture.log, "the loop's own focus, then the next selector's"
  end
end
