# Neo PauseMenu (core/menus/neo_pausemenu.rb), a pause menu of sprites with no command window: the focused entry by its
# menu handler's name as it opens and on each move, and again once back from what it opened; the info key answers with
# the trainer meanwhile.

# The plugin's own names for its entries (MenuHandlers, which only it defines).
module NeoMenuHandlers
  NAMES = { :pokedex => "Pokédex", :party => "Equipo", :bag => "Mochila" }
  def self.getName(entry); NAMES.fetch(entry); end
end

# The plugin's scene, as far as its cursor over the entries.
class PokemonMenu_Scene
  attr_accessor :index
  def neo_open(entries); @entries = entries; @index = 0; self; end
  def update; end
end

neo_pausemenu_path = File.join(Harness::ROOT, "core", "menus", "neo_pausemenu.rb")
eval(Harness.source(neo_pausemenu_path)[/^PokeAccess::Hooks\.after_hook\("PokemonMenu_Scene".*?^end\n/m],
     TOPLEVEL_BINDING, neo_pausemenu_path)

class NeoPausemenuTest < PokeAccessTest
  test "says the focused entry by its handler's name as the menu opens and on each move, and once while it stays" do
    with_handlers do
      menu = PokemonMenu_Scene.new.neo_open([:pokedex, :party, :bag])
      [0, 0, 1, 2, 2].each { |i| menu.index = i; menu.update }
      assert_equal %w[Pokédex Equipo Mochila], SpeakCapture.lines
    end
  end

  test "says the entry again once back from the screen it opened, and only once" do
    with_handlers do
      menu = PokemonMenu_Scene.new.neo_open([:pokedex, :party])
      menu.update
      PokeAccess::MenuReturn.fire
      2.times { menu.update }
      assert_equal %w[Pokédex Pokédex], SpeakCapture.lines
    end
  end

  test "an entry with no handler of its own is said by its key" do
    with_handlers do
      PokemonMenu_Scene.new.neo_open([:retire]).update
      assert_equal ["retire"], SpeakCapture.lines
    end
  end

  test "the info key answers with the trainer while the menu is up" do
    with_handlers do
      PokeAccess::Info.set_info(:text, "Cuidadora Pokémon")
      PokemonMenu_Scene.new.neo_open([:pokedex]).update
      assert_equal PokeAccess::Info.trainer_info, PokeAccess::Info.info_text
    end
  end

  test "a menu of the stock names, with no handlers, is left alone" do
    PokemonMenu_Scene.new.neo_open([:pokedex]).update
    assert_nothing_spoken
  end

  private

  # Runs the block with the plugin's handlers defined.
  def with_handlers
    flunk "MenuHandlers is already defined" if Object.const_defined?(:MenuHandlers)
    Object.const_set(:MenuHandlers, NeoMenuHandlers)
    PokeAccess::NeoMenu.consume_return?
    yield
  ensure
    Object.send(:remove_const, :MenuHandlers) if Object.const_defined?(:MenuHandlers)
  end
end
