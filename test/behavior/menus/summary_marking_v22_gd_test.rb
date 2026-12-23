# v22's marking panel in the summary and the PC (navigate_markings of their visuals, core/menus/marking.rb): its title
# and first slot on opening, each slot the cursor reaches, and a mark's new state as a press changes it, all read off
# the screen's own @marking_index and @markings. Its hooks are evaluated again over a stand-in of the game's panel.
module UI
  # v22's marking panel: navigate_markings, refresh_markings_cursor and update_input_marking as the game's, with the
  # loop's input given as a list of keys (:up, :down, :left, :right, :use, :back, :action) instead of Input.
  module MarkingPanel
    MARKING_HEIGHT = 16
    attr_accessor :marking_keys

    def navigate_markings
      @markings = pokemon.markings.clone
      @marking_index = 0
      refresh_markings_panel
      refresh_markings_cursor
      loop do
        old_marking_index = @marking_index
        break if update_input_marking
        if @marking_index != old_marking_index
          refresh_markings_panel
          refresh_markings_cursor
        end
      end
      pokemon.markings = @markings if @marking_index >= 0
      @marking_index = nil
    end

    def refresh_markings_panel; end
    def refresh_markings_cursor; end

    def update_input_marking
      key = (@marking_keys || []).shift || :back
      case key
      when :up
        if @marking_index == 7 then @marking_index = 6
        elsif @marking_index == 6 then @marking_index = 4
        elsif @marking_index < 3 then @marking_index = 7
        else @marking_index -= 3
        end
      when :down
        if @marking_index == 7 then @marking_index = 1
        elsif @marking_index == 6 then @marking_index = 7
        elsif @marking_index >= 3 then @marking_index = 6
        else @marking_index += 3
        end
      when :left
        if @marking_index < 6
          @marking_index -= 1
          @marking_index += 3 if (@marking_index % 3) == 2
        end
      when :right
        if @marking_index < 6
          @marking_index += 1
          @marking_index -= 3 if (@marking_index % 3) == 0
        end
      end
      case key
      when :use
        return true if @marking_index == 6
        if @marking_index == 7
          @marking_index = -1
          return true
        end
        mark_variants = @bitmaps[:markings].bitmap.height / MARKING_HEIGHT
        @markings[@marking_index] = ((@markings[@marking_index] || 0) + 1) % mark_variants
        refresh_markings_panel
      when :back
        @marking_index = -1
        return true
      when :action
        if @marking_index < 6 && @markings[@marking_index] > 0
          @markings[@marking_index] = 0
          refresh_markings_panel
        end
      end
      false
    end
  end

  class PokemonSummaryVisuals; include MarkingPanel; end
  class PokemonStorageVisuals; include MarkingPanel; end
end

class SummaryMarkingV22GdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "core", "menus", "marking.rb")
  Marked = Struct.new(:name, :markings)

  # Evaluates the file's v22 registrations at their own lines, binding them to the panel as it stands.
  def self.register_hooks
    src = Harness.source(PATH)
    found = src.match(/^\["UI::PokemonSummaryVisuals", .*?^end\r?\n/m)
    eval(found[0], TOPLEVEL_BINDING, PATH, src[0, found.begin(0)].count("\n") + 1)
  end
  private_class_method :register_hooks
  register_hooks

  test "opening says the panel's title, then its first mark, both queued" do
    mark([], [0, 0, 0, 0, 0, 0])
    assert_equal [["Mark Pika", false], [slot(:mk_circle, :mk_off), false]], SpeakCapture.log
  end

  test "each slot the cursor reaches is said with its mark's state, cutting in" do
    lines = mark([:right, :down, :down, :down], [0, 0, 0, 0, 1, 0])
    assert_equal [[slot(:mk_triangle, :mk_off), true], [slot(:mk_star, :mk_on), true], ["OK", true], ["Cancel", true]],
                 lines.drop(2)
  end

  test "a press says the focused mark's new state, and a second press its old one" do
    pk = Marked.new("Pika", [0, 0, 0, 0, 0, 0])
    lines = mark([:right, :use, :use, :right, :use, :down, :down, :use], pk)
    assert_equal [[slot(:mk_triangle, :mk_off), true], [t(:mk_on), true], [t(:mk_off), true],
                  [slot(:mk_square, :mk_off), true], [t(:mk_on), true], [slot(:mk_diamond, :mk_off), true],
                  ["OK", true]], lines.drop(2)
    assert_equal [0, 0, 1, 0, 0, 0], pk.markings, "OK keeps the panel's marks"
  end

  test "a mark of several colours says which, and clearing it says it is off" do
    lines = mark([:use, :use, :action], [0, 0, 0, 0, 0, 0], 48)
    assert_equal [[t(:mk_color, :n => 1), true], [t(:mk_color, :n => 2), true], [t(:mk_off), true]], lines.drop(2)
  end

  test "the panel says its title and buttons in the game's translation" do
    with_intl("Mark {1}" => "Marcar a {1}", "OK" => "Aceptar", "Cancel" => "Cancelar") do
      lines = mark([:down, :down, :down], [0, 0, 0, 0, 0, 0])
      assert_equal ["Marcar a Pika", "Aceptar", "Cancelar"], [lines[0][0], lines[-2][0], lines[-1][0]]
    end
  end

  test "the PC's panel asks to mark, then says its marks, of the Pokemon under the cursor" do
    pk = Poke.build(:name => "Bulba")
    marks = [0, 1, 0, 0, 0, 0]
    pk.define_singleton_method(:markings) { marks }
    pk.define_singleton_method(:markings=) { |v| marks = v }
    vis = UI::PokemonStorageVisuals.new(TestStorage.new([TestBox.new("Alpha", [pk])]))
    vis.instance_variable_set(:@bitmaps, { :markings => Struct.new(:bitmap).new(Struct.new(:height).new(32)) })
    vis.marking_keys = [:right, :use, :down, :down, :use]
    vis.navigate_markings
    assert_equal ["Mark your Pokémon.", slot(:mk_circle, :mk_off), slot(:mk_triangle, :mk_on), t(:mk_off),
                  slot(:mk_star, :mk_off), "OK"], SpeakCapture.lines
    assert_equal [0, 0, 0, 0, 0, 0], marks
  end

  test "once the panel closes, presses on the map say nothing of it" do
    mark([:back], [0, 0, 0, 0, 0, 0])
    SpeakCapture.clear
    PokeAccess::Marking.poll
    PokeAccess::Marking.focus(3)
    assert_nothing_spoken
  end

  private

  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end

  # A mark slot as it is read: the mark's name and its state's word.
  def slot(name, state)
    "#{t(name)}, #{t(state)}"
  end

  # What the panel says marking a Pokemon (a Marked, or its marks) with the keys given, then Back; the picture of
  # marks is height pixels tall, two states of a mark at 32.
  def mark(keys, pokemon, height = 32)
    pk = pokemon.is_a?(Marked) ? pokemon : Marked.new("Pika", pokemon)
    vis = UI::PokemonSummaryVisuals.new([pk])
    vis.instance_variable_set(:@bitmaps, { :markings => Struct.new(:bitmap).new(Struct.new(:height).new(height)) })
    vis.marking_keys = keys.dup
    vis.navigate_markings
    SpeakCapture.log
  end
end
