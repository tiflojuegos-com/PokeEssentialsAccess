# Where an event that does nothing is filed by the rows of its sheet: tile-sized frames that repeat one picture in
# every direction's row are scenery (objects); a sheet that turns, faces one way, stands taller than a tile or is named
# after someone stays a person, as does any sheet where the engine has no Bitmap to read.
class ScenerySheetsTest < PokeAccessTest
  Loc = PokeAccess::Locator
  LAMP = "Leyline Crystals"

  test "files scenery that does nothing under objects, its hidden colours aside, and under people once it talks" do
    with_sheets(LAMP => [128, 128, SAME_ROWS], "Void_Bricks" => [128, 128, HIDDEN_COLOURS]) do
      lamp = scenery_case(1, LAMP, :none)
      bricks = scenery_case(2, "Void_Bricks", :none)
      talker = scenery_case(3, LAMP, :ask)
      assert_equal [:objects, :objects, :people], [lamp, bricks, talker].map { |ev| Loc.event_category(ev) }
    end
  end

  test "keeps under people a sheet that turns, one drawn facing one way, a blank one, and one taller than a tile" do
    with_sheets(LAMP => [128, 128, SAME_ROWS], "turning" => [128, 128, TURNING], "asleep" => [128, 128, FIRST_ROW],
                "blank" => [128, 128, BLANK], "tall" => [128, 192, TALL_SAME_ROWS]) do
      events = [LAMP, "turning", "asleep", "blank"].each_with_index.map { |sheet, i| scenery_case(i + 1, sheet, :none) }
      tall = scenery_case(5, "tall", :none)
      filed = events.map { |ev| Loc.event_category(ev) }
      before = Sheet.reads
      assert_equal [[:objects, :people, :people, :people], :people, 0],
                   [filed, Loc.event_category(tall), Sheet.reads - before]
    end
  end

  test "keeps under people a sheet named after a character, a species or a trainer, reading none of them" do
    sheets = ["NPC lamp", "pkmn_lamp", "025s", "trainer_HIKER"]
    with_sheets(sheets.inject(LAMP => [128, 128, SAME_ROWS]) { |h, s| h.merge(s => [128, 128, SAME_ROWS]) }) do
      lamp = scenery_case(1, LAMP, :none)
      events = sheets.each_with_index.map { |sheet, i| scenery_case(i + 2, sheet, :none) }
      before = Sheet.reads
      named = events.map { |ev| Loc.event_category(ev) }
      assert_equal [[:people] * 4, 0, :objects], [named, Sheet.reads - before, Loc.event_category(lamp)]
    end
  end

  test "reads a scenery sheet once for every event drawn with it" do
    with_sheets(LAMP => [128, 128, SAME_ROWS]) do
      one = scenery_case(1, LAMP, :none)
      two = scenery_case(2, LAMP, :none)
      first = Loc.event_category(one)
      reads = Sheet.reads
      again = [Loc.event_category(two), Loc.event_category(one)]
      assert_equal [:objects, [:objects, :objects], 1, reads], [first, again, Sheet.loads, Sheet.reads]
    end
  end

  test "keeps scenery under people where the engine has no Bitmap to read its rows" do
    seen = with_sheets(LAMP => [128, 128, SAME_ROWS]) { Loc.event_category(scenery_case(1, LAMP, :none)) }
    Loc.instance_variable_set(:@scenery_sheets, {})
    assert_equal [:objects, :people], [seen, Loc.event_category(scenery_case(1, LAMP, :none))]
  ensure
    Loc.instance_variable_set(:@scenery_sheets, {})
  end

  private

  # One picture in every frame of the sheet, a diagonal stroke on a see-through ground.
  SAME_ROWS = lambda { |x, y| x % 32 == y % 32 ? [250, 200, 40, 255] : [0, 0, 0, 0] }
  # One picture in every frame of a sheet whose frames stand 48 pixels tall.
  TALL_SAME_ROWS = lambda { |x, y| x % 32 == y % 48 ? [250, 200, 40, 255] : [0, 0, 0, 0] }
  # The same picture, its see-through ground hiding another colour in each row.
  HIDDEN_COLOURS = lambda { |x, y| x % 32 == y % 32 ? [250, 200, 40, 255] : [y / 32 * 60, 90, 0, 0] }
  # A character drawn anew for each direction's row.
  TURNING = lambda { |x, y| x % 32 == y % 32 ? [y / 32 * 60, 120, 40, 255] : [0, 0, 0, 0] }
  # A sheet drawn in its first row alone, as someone shown asleep facing one way.
  FIRST_ROW = lambda { |x, y| y < 32 && x % 32 == y ? [250, 200, 40, 255] : [0, 0, 0, 0] }
  # A sheet that draws nothing.
  BLANK = lambda { |_x, _y| [0, 0, 0, 0] }

  # A character sheet as the engine's Bitmap reads it, of the width, height and painting (x, y to red, green, blue
  # and alpha) its path is given; it counts the sheets loaded and the pixels read.
  class Sheet
    Pixel = Struct.new(:red, :green, :blue, :alpha)
    @specs = {}
    @reads = 0
    @loads = 0
    class << self; attr_accessor :specs, :reads, :loads; end
    def initialize(path)
      Sheet.loads += 1
      @width, @height, @paint = Sheet.specs.fetch(path)
    end
    attr_reader :width, :height
    def get_pixel(x, y)
      Sheet.reads += 1
      Pixel.new(*@paint.call(x, y))
    end
    def dispose; end
  end

  # Runs the block with Sheet as the engine's Bitmap, each path (under Graphics/Characters) as specs gives it, nothing
  # read yet; the real Bitmap, if any, is put back after, and the sheets read are forgotten. Returns the block's value.
  def with_sheets(specs)
    real = Object.const_defined?(:Bitmap) ? Object.send(:remove_const, :Bitmap) : nil
    Object.const_set(:Bitmap, Sheet)
    Sheet.specs = specs.inject({}) { |h, (name, spec)| h.merge("Graphics/Characters/#{name}" => spec) }
    Sheet.reads = 0
    Sheet.loads = 0
    forget_read_sheets
    yield
  ensure
    Object.send(:remove_const, :Bitmap)
    Object.const_set(:Bitmap, real) if real
    forget_read_sheets
  end

  # Clears the sheets, frames and scenery verdicts the locator keeps.
  def forget_read_sheets
    [:@frames_drawn, :@sheet_bitmaps, :@scenery_sheets].each { |iv| Loc.instance_variable_set(iv, {}) }
  end

  # A one-page action-button event, id, drawn with sheet, that does nothing (:none) or only talks (:ask), its
  # verdicts cleared.
  def scenery_case(id, sheet, commands)
    list = commands == :ask ? [TestCmd.new(101, ["Hello."])] : []
    page = TestPage.new(:trigger => 0, :sprite => sheet, :list => list)
    ev = TestGameEvent.new(:id => id, :x => 3 + id, :y => 6, :name => "EV00#{id}", :pages => [page],
                           :active_page => page)
    $game_map.events[id] = ev
    World.next_frame
    Loc.clear_verdicts
    ev
  end
end
