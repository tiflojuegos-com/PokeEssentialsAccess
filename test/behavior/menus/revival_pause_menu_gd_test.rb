# Revival's pause menu (games/revival/pause_menu.rb), its edited copy of Luka's Modular Menu, gamedata pass: the lit
# button as the menu's loop moves it, queued as it opens, and again on the way back from what an entry opened.

# The Modular Menu's scene as Revival's copy keeps it: the entries shown (@entries, by key) and the lit one (@index);
# pbStartScene builds them and ends on an update, as refresh and update draw the buttons.
class RevivalModularSceneStandIn
  attr_accessor :index, :entries

  def initialize(entries, index = 0)
    @shown = entries
    @start = index
  end

  def pbStartScene
    @index = @start
    @entries = @shown
    update
  end

  def update; @index; end
end

# The menu's loop (PokemonPauseMenu#pbStartPokemonMenu): an update each frame, then the press handed for that frame
# moves the lit button, runs its entry (the block given) or, with none left, closes the menu.
class RevivalModularMenuStandIn
  def initialize(scene, presses, &entry)
    @scene = scene
    @presses = presses
    @entry = entry
  end

  def pbStartPokemonMenu
    @scene.pbStartScene
    loop do
      @scene.update
      case @presses.shift
      when :down then @scene.index = (@scene.index + 1) % @scene.entries.length
      when :up then @scene.index = (@scene.index - 1) % @scene.entries.length
      when :use then @entry.call if @entry
      else break
      end
    end
    :closed
  end
end

# The entries Revival's Config registers, by key, with the names their buttons paint.
module RevivalModularEntriesStandIn
  NAMES = { :POKEMON => "Pokémon", :BAG => "Mochila", :PHS => "PHS", :Mapa => "Mapa regional", :SAVE => "Guardar" }

  def self.name(ref); NAMES[ref]; end
end

class RevivalPauseMenuGdTest < PokeAccessTest
  # The game classes pause_menu.rb hooks, and the module whose names it reads.
  SCENES = { :PokemonPauseMenu_Scene => RevivalModularSceneStandIn, :PokemonPauseMenu => RevivalModularMenuStandIn,
             :ModularMenu => RevivalModularEntriesStandIn }
  ENTRIES = [:POKEMON, :BAG, :PHS, :Mapa, :SAVE]

  test "the pause menu says its lit button with its place, queued, as it opens, and each move at once" do
    with_menu { assert_equal :closed, run_menu([:down, :down, :up]) }
    want = [[button("Pokémon", 1), false], [button("Mochila", 2), true], [button("PHS", 3), true],
            [button("Mochila", 2), true]]
    assert_equal want, SpeakCapture.log
  end

  test "the pause menu opens on the button chosen last, as the game keeps it" do
    with_menu { run_menu([], 3) }
    assert_equal [[button("Mapa regional", 4), false]], SpeakCapture.log
  end

  test "back from what an entry opened the lit button is said again" do
    with_menu do
      run_menu([:down, :use]) do
        PokeAccess::MenuReturn.enter!
        PokeAccess::MenuReturn.leave!
      end
    end
    assert_equal [[button("Pokémon", 1), false], [button("Mochila", 2), true], [button("Mochila", 2), false]],
                 SpeakCapture.log
  end

  test "a return once the menu is closed says nothing" do
    with_menu do
      run_menu([])
      SpeakCapture.clear
      PokeAccess::MenuReturn.enter!
      PokeAccess::MenuReturn.leave!
    end
    assert_nothing_spoken
  end

  private

  # Runs the menu over the presses, opening on the button at index; an entry the presses use runs the block.
  def run_menu(presses, index = 0, &entry)
    PokemonPauseMenu.new(PokemonPauseMenu_Scene.new(ENTRIES, index), presses, &entry).pbStartPokemonMenu
  end

  # Runs the block with pause_menu.rb bound to the stand-ins under their game names, ModularMenu naming the entries.
  def with_menu
    Harness.named(SCENES) do
      with_files("games/revival/pause_menu.rb") do
        PokeAccess::MenuReturn.reset_nesting
        yield
      end
    end
  end

  # A button as the menu says it: its words with its place among the five shown.
  def button(name, n)
    PokeAccess::I18n.t(:list_entry, :name => name, :n => n, :tot => ENTRIES.length)
  end
end
