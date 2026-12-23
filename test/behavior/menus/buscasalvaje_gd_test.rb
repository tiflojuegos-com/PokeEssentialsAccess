# BuscasalvajeV2's radar (plugins/buscasalvaje.rb), over stand-ins of its EncounterList_Screen and EncounterList_Scene
# bound under the game's names: update_legend draws each chunk twice with Bitmap#draw_text, its shadow first, and
# drawPresent repaints the legend inside it before the page reader says the page; the legend is read on the next frame,
# queued behind the page when the page was just drawn, cutting in on a cursor move.

# The legend sprite's bitmap: draw_text draws, as RGSS's does, and nothing records it.
class RadarLegendBitmap
  def draw_text(*_args); nil; end
end

# Another bitmap the repaint draws on, which the reader must not hear.
class RadarOtherBitmap < RadarLegendBitmap; end

# The plugin's scene cut down to the legend: @sels the selectable icons, @selidx the cursor, @index the encounter
# type's page; drawPresent repaints the legend and then does what encounter_list_ui's page reader does after it.
class RadarScene
  Legend = Struct.new(:bitmap)
  # The corner icon of the species pinned on the map: its tint a colour (alpha) and a tone (gray), as the plugin sets.
  FixedIcon = Struct.new(:visible, :species, :color, :tone)
  Tint = Struct.new(:alpha, :gray)
  attr_accessor :legend_lines, :page, :held, :fixed

  def initialize(sels, lines, page = "Hierba: Pidgey")
    @sels = sels
    @selidx = 0
    @index = 0
    @eLength = 2
    @sprites = { "legend" => Legend.new(RadarLegendBitmap.new) }
    @other = RadarOtherBitmap.new
    @legend_lines = lines
    @page = page
  end

  def drawPresent
    update_legend
    PokeAccess::Info.set_info(:text, @page)
    PokeAccess.speak(@page, true)
  end

  def move(i, lines)
    @selidx = i
    @legend_lines = lines
    update_legend
  end

  def turn(page, lines)
    @index += 1
    @selidx = 0
    @page = page
    @legend_lines = lines
    drawPresent
  end

  def update_legend
    bmp = @sprites["legend"].bitmap
    @other.draw_text(0, 0, 100, 20, "Ruta 1")
    @legend_lines.each_with_index do |chunks, i|
      x = 16
      chunks.each do |chunk|
        bmp.draw_text(x + 2, 8 + i * 22, 512, 22, chunk)
        bmp.draw_text(x, 6 + i * 22, 512, 22, chunk)
        x += chunk.length * 8
      end
    end
    GameData::Item.icon_filename(@held) if @held
    @sprites["fixed_icon"] = FixedIcon.new(!@fixed.nil?, @fixed && @fixed[0], Tint.new(@fixed && @fixed[1] == :shadow ? 255 : 0, 0),
                                           Tint.new(0, @fixed && @fixed[1] == :grey ? 255 : 0))
  end
end

# The plugin's screen: opening draws the page, then each step of a script runs with a frame after it, as the
# scene's loop pulls the keys.
class RadarScreen
  def initialize(scene, steps = [])
    @scene = scene
    @steps = steps
  end

  def pbStartScreen
    @scene.drawPresent
    PokeAccess::Frame.run_pollers
    @steps.each do |step|
      step.call(@scene)
      PokeAccess::Frame.run_pollers
    end
    :closed
  end
end

class BuscasalvajeGdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "plugins", "buscasalvaje.rb")

  # Evaluates the reader once per process with the stand-ins under the game's class names, so its hook binds to the
  # stand-in screen and stays there; the names are put back after.
  def self.bind_reader
    priors = [:EncounterList_Scene, :EncounterList_Screen].map do |c|
      [c, Object.const_defined?(c) ? Object.send(:remove_const, c) : nil]
    end
    Object.const_set(:EncounterList_Scene, RadarScene)
    Object.const_set(:EncounterList_Screen, RadarScreen)
    eval(Harness.source(PATH), TOPLEVEL_BINDING, PATH)
  ensure
    priors.each do |c, prior|
      Object.send(:remove_const, c) if Object.const_defined?(c)
      Object.const_set(c, prior) if prior
    end
  end
  bind_reader

  SEEN = [["C: Buscar | Z: Fijar"], ["Pidgey ", "Lv5 ", "♂", " | ", "Cadena Actual: 3"], ["D: Ver más info"]].freeze
  WHOLE = "C: Buscar. Z: Fijar. Pidgey Lv5 ♂. Cadena Actual: 3. D: Ver más info".freeze
  UNKNOWN = [["Pokémon Desconocido"], ["Captura o avista este Pokémon para descubrirlo."]].freeze

  test "opening says the page, then the legend drawn inside it, queued, though the cursor never moves" do
    scene = RadarScene.new([0], UNKNOWN)
    assert_equal :closed, RadarScreen.new(scene).pbStartScreen, "the screen keeps the game's own return"
    assert_equal [["Hierba: Pidgey", true],
                  [entry("Pokémon Desconocido. Captura o avista este Pokémon para descubrirlo.", 1, 1), false]],
                 SpeakCapture.log
  end

  test "the info key holds the page with the legend, on opening and after a move" do
    kept = []
    steps = [lambda { |_s| kept.push(PokeAccess::Info.info_text) }, lambda { |s| s.move(1, UNKNOWN) },
             lambda { |_s| kept.push(PokeAccess::Info.info_text) }]
    RadarScreen.new(RadarScene.new([0, 1], SEEN), steps).pbStartScreen
    assert_equal ["Hierba: Pidgey. #{WHOLE}",
                  "Hierba: Pidgey. Pokémon Desconocido. Captura o avista este Pokémon para descubrirlo."], kept
  end

  test "a chain's next encounter's held item, drawn as an icon, is said after the legend's text" do
    steps = [lambda { |s| s.held = :POTION; s.move(1, SEEN) }]
    RadarScreen.new(RadarScene.new([0, 1, 2], UNKNOWN), steps).pbStartScreen
    item = PokeAccess::I18n.t(:radar_item, :item => PokeAccess::Data.item_name(:POTION))
    assert_equal [entry("#{WHOLE}. #{item}", 2, 3), true], SpeakCapture.log.last
  end

  test "the species pinned on the map, drawn as an icon in the corner, is said last, greyed as not caught" do
    sp = PokeAccess::Data.species_name(:PIDGEY)
    { :owned => PokeAccess::I18n.t(:radar_fixed, :sp => sp),
      :grey => PokeAccess::I18n.t(:radar_fixed, :sp => "#{sp}, #{PokeAccess::I18n.t(:dex_not_caught)}"),
      :shadow => PokeAccess::I18n.t(:radar_fixed_shadow) }.each do |tint, line|
      SpeakCapture.clear
      steps = [lambda { |s| s.fixed = [:PIDGEY, tint]; s.move(1, SEEN) }]
      RadarScreen.new(RadarScene.new([0, 1, 2], UNKNOWN), steps).pbStartScreen
      assert_equal [entry("#{WHOLE}. #{line}", 2, 3), true], SpeakCapture.log.last, tint.inspect
    end
  end

  test "an item icon drawn outside the legend's repaint is not said" do
    GameData::Item.icon_filename(:POTION)
    RadarScreen.new(RadarScene.new([0, 1, 2], UNKNOWN), [lambda { |s| s.move(1, SEEN) }]).pbStartScreen
    assert_equal [entry(WHOLE, 2, 3), true], SpeakCapture.log.last
  end

  test "a move says the legend as painted, its bars as stops, with the cursor's place, cutting in" do
    RadarScreen.new(RadarScene.new([0, 1, 2], UNKNOWN), [lambda { |s| s.move(1, SEEN) }]).pbStartScreen
    assert_equal [entry(WHOLE, 2, 3), true], SpeakCapture.log.last
  end

  test "the stars that count the next encounter's perfect IVs are said as their number" do
    potential = [["Pidgey"], ["Potencial (IVs): ", "★★★"]]
    RadarScreen.new(RadarScene.new([0], potential)).pbStartScreen
    stars = PokeAccess::I18n.t(:stars_count, :n => 3)
    assert_equal [entry("Pidgey. Potencial (IVs): #{stars}", 1, 1), false], SpeakCapture.log.last
  end

  test "at brief verbosity a move onto another place that reads the same is said all the same" do
    vb_levels do
      SpeakCapture.clear
      RadarScreen.new(RadarScene.new([0, 1], UNKNOWN), [lambda { |s| s.move(1, UNKNOWN) }]).pbStartScreen
      assert_equal 3, SpeakCapture.log.length
      assert_equal true, SpeakCapture.log.last[1]
    end
  end

  test "a new page is said, then its legend queued behind it, even when the legend reads as before" do
    steps = [lambda { |s| s.turn("Agua: Magikarp", UNKNOWN) }]
    RadarScreen.new(RadarScene.new([0], UNKNOWN), steps).pbStartScreen
    legend = entry("Pokémon Desconocido. Captura o avista este Pokémon para descubrirlo.", 1, 1)
    assert_equal [["Agua: Magikarp", true], [legend, false]], SpeakCapture.log.last(2)
  end

  test "a repaint that says what was said last says nothing" do
    RadarScreen.new(RadarScene.new([0, 1], SEEN), [lambda { |s| s.move(0, SEEN) }]).pbStartScreen
    assert_equal 2, SpeakCapture.log.length
  end

  test "two repaints in one frame are read as the last" do
    steps = [lambda { |s| s.move(1, UNKNOWN); s.move(1, SEEN) }]
    RadarScreen.new(RadarScene.new([0, 1], UNKNOWN), steps).pbStartScreen
    assert_equal [entry(WHOLE, 2, 2), true], SpeakCapture.log.last
  end

  test "at brief verbosity the key lines and the place are left out; the info key keeps them at every verbosity" do
    said = vb_levels do
      RadarScreen.new(RadarScene.new([0, 1], SEEN), [lambda { |s| s.move(1, SEEN) }]).pbStartScreen
      SpeakCapture.last
    end
    assert_equal ["Pidgey Lv5 ♂. Cadena Actual: 3", entry(WHOLE, 2, 2), entry(WHOLE, 2, 2)], said
  end

  test "draw_text is the bitmap's own again once the screen closes, also when it raises" do
    RadarScreen.new(RadarScene.new([0], SEEN)).pbStartScreen
    refute RadarLegendBitmap.method_defined?(:draw_text__pa_radar)
    assert_raises(RuntimeError) do
      RadarScreen.new(RadarScene.new([0], SEEN), [lambda { |_s| raise "lost page" }]).pbStartScreen
    end
    refute RadarLegendBitmap.method_defined?(:draw_text__pa_radar)
  end

  private

  # A legend as said at the cursor's place n of tot.
  def entry(text, n, tot); PokeAccess::I18n.t(:list_entry, :name => text, :n => n, :tot => tot); end
end
