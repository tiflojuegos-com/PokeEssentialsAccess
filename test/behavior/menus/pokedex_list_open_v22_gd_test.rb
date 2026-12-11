# The v22 Pokedex list as it opens: UI::PokedexVisuals is built on its start index and only refreshed, never through
# the cursor callback, so the list loop's first navigate says the focused row once; the callback that follows on that
# row stays silent, a move to another row is said, and the loop entered again after an action says nothing. The
# navigate block of core/battle/v22/pokedex_v22.rb is evaluated over the stand-in below so its hook binds.

# The list loop (UI::PokedexVisuals#navigate): on_navigate (an invented name) stands for what the player does inside
# it before it returns its action.
class UI::PokedexVisuals
  attr_accessor :on_navigate

  def navigate
    @on_navigate.call(self) if @on_navigate
    :quit
  end
end

list_open_v22 = File.join(Harness::ROOT, "core", "battle", "v22", "pokedex_v22.rb")
list_open_v22_src = Harness.source(list_open_v22)
navigate_block = list_open_v22_src.match(/^if PokeAccess::Engine\.has\?\("UI::PokedexVisuals#navigate"\).*?^end\r?\n/m)
eval(navigate_block[0], TOPLEVEL_BINDING, list_open_v22, list_open_v22_src[0, navigate_block.begin(0)].count("\n") + 1)

class PokedexListOpenV22GdTest < PokeAccessTest
  LIST = [:BULBASAUR, :CHARMANDER].freeze

  test "opening the list says the species it opens on" do
    opened(1) { |vis| assert_equal :quit, vis.navigate, "the loop keeps its return" }
    assert_equal [["SpeciesCHARMANDER, #{t(:dex_seen)}", true]], SpeakCapture.log
  end

  test "the cursor callback on the opening row stays silent, a move to another row is said" do
    opened(1) do |vis|
      vis.on_navigate = lambda do |v|
        v.refresh_on_index_changed(nil)
        v.set_index(0)
      end
      vis.navigate
    end
    assert_equal ["SpeciesCHARMANDER, #{t(:dex_seen)}", "SpeciesBULBASAUR, #{t(:dex_caught)}"], SpeakCapture.lines
  end

  test "the loop entered again after an action says nothing" do
    opened(0) { |vis| 2.times { vis.navigate } }
    assert_equal ["SpeciesBULBASAUR, #{t(:dex_caught)}"], SpeakCapture.lines
  end

  test "a list whose cursor already said a row says nothing more when its loop starts" do
    opened(0) do |vis|
      vis.set_index(1)
      vis.navigate
    end
    assert_equal ["SpeciesCHARMANDER, #{t(:dex_seen)}"], SpeakCapture.lines
  end

  private

  # A list built on index, with the player having caught Bulbasaur and seen Charmander, handed to the block.
  def opened(index)
    previous = $player.pokedex
    $player.instance_variable_set(:@dex, fake_dex([:BULBASAUR], LIST))
    yield UI::PokedexVisuals.new(LIST, index)
  ensure
    $player.instance_variable_set(:@dex, previous)
  end

  # A pokedex owning and seeing the given species.
  def fake_dex(owned, seen)
    dex = Object.new
    dex.define_singleton_method(:owned?) { |species| owned.include?(species) }
    dex.define_singleton_method(:seen?) { |species| seen.include?(species) }
    dex
  end

  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end
end
