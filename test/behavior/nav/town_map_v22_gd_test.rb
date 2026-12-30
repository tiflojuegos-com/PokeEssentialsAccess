# The v22 town map (TownMapV22), said as the v21 map is: the square's line (place or coordinates, detail, fly mark,
# the player, marks) from the moment it fades in, the J/K/L/I jump through its fly points, the help painted on a switch
# of fly mode or zoom, the zoomed details panel and the markings panel. Its readers are bound over a stand-in of the
# game's screen.
module GameData
  # v22's town map data (010_Data/002_PBS data/002_TownMap.rb), cut down to what the screen reads; get answers DATA.
  class TownMap
    DATA = {}
    attr_reader :id, :margins, :point_size, :size, :points

    def self.get(id); DATA[id]; end

    def initialize(hash)
      @id         = hash[:id]
      @margins    = hash[:margins]    || [0, 0]
      @point_size = hash[:point_size] || [16, 16]
      @size       = hash[:size]       || [30, 20]
      @points     = hash[:points]     || []
    end
  end
end

module UI
  # v22's town map screen (016_UI/009_UI_TownMap.rb) without its drawing: the same build order, cursor, fly mode,
  # zoom, input helpers and markings panel, its methods under their own signatures. Input::C, B and A are v22's
  # Input::USE, BACK and ACTION. The player's head is drawn on player_at, or hidden when nil; navigate_markings runs
  # through marking_inputs, as its loop would read them, instead of the keyboard.
  class TownMapVisuals < BaseVisuals
    MARKINGS_COUNT = 4
    Spot = Struct.new(:x, :y)
    Head = Struct.new(:visible)
    Zoom = Struct.new(:zoom_x)
    Overlay = Struct.new(:bitmap)
    attr_reader :region
    attr_accessor :marking_inputs, :map_offset_updates

    class << self
      attr_accessor :player_at, :roaming
    end

    def initialize(region = 0, mode = :normal)
      @region        = region
      @mode          = mode
      @cursor_offset = { :x => 0, :y => 0 }
      @map_data      = GameData::TownMap.get(@region)
      @sub_mode      = :none
      @pins_pos      = {}
      @map_offset_updates = 0
      @sprites = { :map => Zoom.new(1), :player => Head.new(false), :cursor => Spot.new(0, 0) }
      @cursor_pos = { :x => 0, :y => 0 }
      initialize_pins
      generate_fly_icons if @mode == :fly
      refresh
      set_player_position
    end

    def refresh
      refresh_input_helpers
      refresh_on_cursor_move
    end

    def fade_in; end
    def dispose; end
    def set_sub_mode(sub_mode = :none); @sub_mode = sub_mode; end

    def each_fly_point
      @map_data.points.each do |point|
        yield point if point[:fly_spot]
      end
    end

    def get_point_data(this_x = -1, this_y = -1)
      this_x = @cursor_pos[:x] if this_x < 0
      this_y = @cursor_pos[:y] if this_y < 0
      @map_data.points.each do |point|
        next if point[:position][0] != this_x || point[:position][1] != this_y
        return nil if point[:switch] && (@mode == :wall_map || point[:switch] <= 0 || !$game_switches[point[:switch]])
        return point
      end
      nil
    end

    # v22's initialize_pins, for the roaming Pokemon: a pin for each one with a picture of its own on this region's map,
    # its square moved half its area's size when that is given.
    def initialize_pins
      @pins_pos.delete_if { |key, _pos| key.to_s.include?("roamer_") }
      (self.class.roaming || []).each do |i, region, x, y, wide|
        next if region != @region || !Settings::ROAMING_SPECIES[i][:icon]
        @pins_pos[:"roamer_#{i}"] = [x + (wide ? (wide.to_f - 1) / 2 : 0), y]
      end
    end

    def set_player_position
      at = self.class.player_at
      unless at
        set_cursor_pos((@map_data.size[0] - 1) / 2, (@map_data.size[1] - 1) / 2)
        return @sprites[:player].visible = false
      end
      @pins_pos[:player] = at.dup
      @sprites[:player].visible = true
      set_cursor_pos(*at)
    end

    # v22's: the new region's data, the player's head and the cursor there, then one repaint.
    def set_region(new_region)
      return if @region == new_region
      @region = new_region
      @map_data = GameData::TownMap.get(@region)
      initialize_pins
      set_player_position
      refresh
    end

    def set_cursor_pos(new_x, new_y)
      changed = (@cursor_pos[:x] != new_x) || (@cursor_pos[:y] != new_y)
      @cursor_pos[:x] = new_x
      @cursor_pos[:y] = new_y
      refresh_on_cursor_move if changed
    end

    def point_to_screen(point_x, point_y)
      return point_x * 16 * @sprites[:map].zoom_x, point_y * 16 * @sprites[:map].zoom_x
    end

    def update_map_offset; @map_offset_updates += 1; end
    def refresh_on_cursor_move; end
    def zoomed?; @sprites[:map].zoom_x > 1; end
    def can_zoom?; @mode == :normal && !zoomed?; end
    def can_mark?; @mode == :normal && !can_zoom?; end
    def can_access_screen_menu?; @mode == :normal && @sub_mode != :fly && !zoomed?; end

    def zoom_in
      @sprites[:map].zoom_x = 2
      refresh_input_helpers
    end

    def zoom_out
      @sprites[:map].zoom_x = 1
      refresh_input_helpers
    end

    def start_fly_mode
      return if @mode == :fly || @sub_mode == :fly
      set_sub_mode(:fly)
      generate_fly_icons
      refresh_input_helpers
    end

    def end_fly_mode
      set_sub_mode
      refresh_input_helpers
    end

    def generate_fly_icons
      @fly_coords = []
      each_fly_point do |point|
        next if point[:switch] && (point[:switch] <= 0 || !$game_switches[point[:switch]])
        next if !$PokemonGlobal.visitedMaps[point[:fly_spot][0]]
        @fly_coords.push(point[:position])
      end
    end

    def refresh_input_helpers
      draw_input = lambda do |input, text|
        draw_input_icon(4, 4, input, text, :theme => :white, :overlay => :input_helpers_overlay)
      end
      if @mode == :fly || @sub_mode == :fly
        draw_input.call(Input::C, "Fly")
        draw_input.call(Input::B, "Cancel") if @sub_mode == :fly
        return
      end
      draw_input.call(Input::C, "Mark") if can_mark?
      if can_zoom?
        draw_input.call(Input::C, "Zoom")
      elsif zoomed?
        draw_input.call(Input::B, "Zoom")
      end
      draw_input.call(Input::A, "Fly") if can_access_screen_menu?
    end

    def draw_input_icon(input_x, input_y, input, text = nil, text_spacing = 6,
                        align: :left, theme: :default, overlay: :overlay); end

    def markings_of_point(this_x, this_y)
      ret = [@cursor_pos[:x], @cursor_pos[:y], [0] * MARKINGS_COUNT]
      $PokemonGlobal.townMapMarkings[@region].each do |marking|
        next if !marking || marking[0] != @cursor_pos[:x] || marking[1] != @cursor_pos[:y]
        ret = marking
      end
      ret
    end

    def apply_new_markings(new_markings)
      list = $PokemonGlobal.townMapMarkings[@region]
      list.delete_if { |m| m[0] == new_markings[0] && m[1] == new_markings[1] }
      list.push(new_markings) unless new_markings[2].all? { |v| v == 0 }
    end

    def refresh_markings_cursor; end

    def update_input_marking(input)
      icons_count = 6
      case input
      when :left, :right
        step = input == :left ? -1 : 1
        if @marking_new_index >= 0
          @marking_new_index = (@marking_new_index + step) % icons_count
        else
          @marking_index = (@marking_index + step) % MARKINGS_COUNT
        end
      when :use
        if @marking_new_index >= 0
          @markings[2][@marking_index] = @marking_new_index
          @marking_new_index = -1
        else
          @marking_new_index = @markings[2][@marking_index]
        end
        refresh_markings_cursor
      when :back
        return true if @marking_new_index < 0
        @marking_new_index = -1
        refresh_markings_cursor
      end
      false
    end

    # A menu over the map, as v22's BaseVisuals runs one: here it runs on_menu, as the player's keys would meanwhile.
    def show_choice_message(_text, _options, index = 0)
      @on_menu.call if @on_menu
      index
    end

    def navigate_markings
      @markings = markings_of_point(@cursor_pos[:x], @cursor_pos[:y])
      @marking_index = 0
      @marking_new_index = -1
      refresh_markings_cursor
      (@marking_inputs || []).each do |input|
        old_marking_index = @marking_index
        old_marking_new_index = @marking_new_index
        break if update_input_marking(input)
        if @marking_index != old_marking_index ||
           (@marking_new_index != old_marking_new_index && (@marking_new_index == -1) == (old_marking_new_index == -1))
          refresh_markings_cursor
        end
      end
      apply_new_markings(@markings)
      @marking_index = nil
      @marking_new_index = nil
    end
  end
end

class TownMapV22GdTest < PokeAccessTest
  TM = PokeAccess::TownMap
  V22 = PokeAccess::TownMapV22
  Pixel = Struct.new(:alpha)
  NAMES = { "Pallet Town" => "Pueblo Paleta", "Viridian City" => "Ciudad Verde", "Home" => "Casa de \\PN",
            "Oak's lab" => "Laboratorio del Profesor Oak" }

  # The map extras' overlay, painted on the given pixels only.
  class ExtraPicture
    def initialize(*painted); @painted = painted; end
    def get_pixel(x, y); Pixel.new(@painted.include?([x, y]) ? 255 : 0); end
  end

  unless MessageTypes.const_defined?(:REGION_LOCATION_DESCRIPTIONS)
    MessageTypes.const_set(:REGION_LOCATION_DESCRIPTIONS, 14)
  end
  V22.bind

  def teardown
    TM.closed(nil)
    super
  end

  test "says nothing while the map is built, before it fades in" do
    town_map([0, 0, "Pallet Town"], [1, 1, "Viridian City"], :player => [1, 1])
    assert_nothing_spoken
  end

  test "fading in reads the square under the cursor with the player's mark where the head is drawn, then the help" do
    vis = town_map([1, 1, "Pallet Town"], :player => [1, 1])
    translated { vis.fade_in }
    assert_equal [["Pueblo Paleta, #{you}", false], [view_help, false]], SpeakCapture.log
  end

  test "a map opened off the player's region says no player's mark" do
    translated { town_map([14, 9, "Pallet Town"]).fade_in }
    assert_equal ["Pueblo Paleta", view_help], SpeakCapture.lines
  end

  test "fading in takes the jump keys until the map is disposed, which forgets the square and its detail" do
    vis = opened_map([1, 1, "Pallet Town", "Oak's lab"])
    open = TM.open_scene
    vis.dispose
    assert_equal [vis, nil, nil], [open, TM.open_scene, PokeAccess::Info.info_text]
  end

  test "a move to another square interrupts with its place in the game's words" do
    vis = opened_map([1, 1, "Pallet Town"], [2, 1, "Viridian City"])
    translated { vis.set_cursor_pos(2, 1) }
    assert_equal [["Ciudad Verde", true]], SpeakCapture.log
  end

  test "a redraw on the same square says nothing again" do
    vis = opened_map([1, 1, "Pallet Town"])
    translated { vis.refresh_on_cursor_move }
    assert_nothing_spoken
  end

  test "a square with no place is said by its coordinates, and the place again on the way back" do
    vis = opened_map([1, 1, "Pallet Town"])
    translated do
      vis.set_cursor_pos(2, 1)
      vis.set_cursor_pos(1, 1)
    end
    assert_equal [[t(:brm_square, :x => 2, :y => 1), true], ["Pueblo Paleta, #{you}", true]], SpeakCapture.log
  end

  test "a point unnamed, named to nothing or unreadable is said by its coordinates" do
    pallet = { :position => [1, 1], :real_name => "Pallet Town" }
    { "no name" => [{ :position => [1, 1], :real_name => nil }, nil],
      "a name that translates to nothing" => [{ :position => [1, 1], :real_name => "Nowhere" }, nil],
      "point data that is no Hash" => [pallet, [:real_name, "x"]],
      "point data that raises" => [pallet, :raise] }.each do |how, (point, data)|
      SpeakCapture.clear
      vis = bare_map([point], :size => [3, 3])
      vis.define_singleton_method(:get_point_data) { |*_a| data == :raise ? raise("no point data") : data } if data
      with_messages(lambda { |_type, id| id == "Nowhere" ? "" : id }) { vis.fade_in }
      assert_equal [t(:brm_square, :x => 1, :y => 1), view_help], SpeakCapture.lines, "for #{how}"
    end
  end

  test "says the player's name and a game variable's value where the place's name has them, as the screen paints it" do
    $game_variables[5] = 3
    vis = opened_map([1, 1, "Home"], [2, 1, "Route \\v[5]"])
    translated do
      vis.set_cursor_pos(2, 1)
      vis.set_cursor_pos(1, 1)
    end
    assert_equal ["Route 3", "Casa de #{$player.name}, #{you}"], SpeakCapture.lines
  ensure
    $game_variables.delete(5)
  end

  test "says a place's name as written where the game's messages cannot translate it" do
    vis = opened_map([2, 1, "Pallet Town"])
    with_messages(lambda { |_type, _id| raise NameError, "no region location names" }) { vis.set_cursor_pos(2, 1) }
    assert_equal ["Pallet Town"], SpeakCapture.lines
  end

  test "says the detail after the place only in full verbosity, and keeps it for the info key at every one" do
    said = vb_levels do
      SpeakCapture.clear
      translated { town_map([1, 1, "Pallet Town", "Oak's lab"], :player => [1, 1]).fade_in }
      [SpeakCapture.lines, PokeAccess::Info.info_text]
    end
    lab = "Laboratorio del Profesor Oak"
    plain = "Pueblo Paleta, #{you}"
    assert_equal [[[plain], lab], [[plain, view_help], lab], [["Pueblo Paleta, #{lab}, #{you}", view_help], lab]], said
  end

  test "a marked square says it is marked; one with only empty slots, nothing of it" do
    with_markings([[1, 1, [0, 2, 0, 0]], [2, 1, [0, 0, 0, 0]]]) do
      vis = town_map([1, 1, "Pallet Town"], :player => [1, 1])
      translated { vis.fade_in }
      assert_equal "Pueblo Paleta, #{you}, #{t(:tm22_marked)}", PokeAccess::Info.row_text
      vis.set_cursor_pos(2, 1)
      assert_equal t(:brm_square, :x => 2, :y => 1), PokeAccess::Info.row_text
      assert_equal ["Pueblo Paleta, #{you}, #{t(:tm22_marked)}", view_help, t(:brm_square, :x => 2, :y => 1)],
                   SpeakCapture.lines
    end
  end

  test "the whole row includes the detail even when focus omits it" do
    kept = vb_levels do
      translated { town_map([1, 1, "Pallet Town", "Oak's lab"], :player => [1, 1]).fade_in }
      PokeAccess::Info.row_text
    end
    assert_equal ["Pueblo Paleta, Laboratorio del Profesor Oak, #{you}"] * 3, kept
  end

  test "a square a map extra covers, even off its centre, says it is a revealed area" do
    vis = town_map([1, 1, "Pallet Town"], :player => [1, 1], :margins => [8, 4])
    picture = ExtraPicture.new([8 + 16 + 14, 4 + 16 + 2])
    vis.instance_variable_get(:@sprites)[:map_overlay] = UI::TownMapVisuals::Overlay.new(picture)
    translated { vis.fade_in }
    assert_equal ["Pueblo Paleta, #{you}, #{t(:rmap_extra)}", view_help], SpeakCapture.lines
  end

  test "switching to fly mode says the help it paints, cutting in, then the square with its fly mark, and back" do
    said = with_visited(7 => true) do
      vis = opened_map([1, 1, "Pallet Town", nil, [7, 1, 1]])
      [:start_fly_mode, :end_fly_mode].map do |switch|
        SpeakCapture.clear
        translated { vis.send(switch) }
        SpeakCapture.log.dup
      end
    end
    fly = ["#{t(:btn_accept)}: Fly, #{t(:btn_cancel)}: Cancel", true]
    view = ["#{t(:btn_accept)}: Zoom, #{t(:btn_a)}: Fly", true]
    assert_equal [[fly, ["Pueblo Paleta, #{t(:brm_fly)}, #{you}", false]], [view, ["Pueblo Paleta, #{you}", false]]],
                 said
  end

  test "a map opened for Fly says its help after the opening square, as a key hint brief leaves out" do
    said = vb_levels do
      SpeakCapture.clear
      with_visited(7 => true) do
        vis = town_map([1, 1, "Pallet Town", nil, [7, 1, 1]], :player => [1, 1], :mode => :fly)
        translated { vis.fade_in }
      end
      SpeakCapture.lines
    end
    line = "Pueblo Paleta, #{t(:brm_fly)}, #{you}"
    assert_equal [[line], [line, "#{t(:btn_accept)}: Fly"], [line, "#{t(:btn_accept)}: Fly"]], said
  end

  test "a repaint that switches nothing says nothing, and a wall map paints no help and says none" do
    vis = opened_map([1, 1, "Pallet Town"])
    vis.refresh
    wall = town_map([1, 1, "Pallet Town"], :player => [1, 1], :mode => :wall_map)
    translated { wall.fade_in }
    assert_equal ["Pueblo Paleta, #{you}"], SpeakCapture.lines
  end

  test "zooming in says the help, then the details panel: the detail and the marks one by one, at every verbosity" do
    with_markings([[1, 1, [1, 0, 3, 0]]]) do
      said = vb_levels do
        vis = opened_map([1, 1, "Pallet Town", "Oak's lab"])
        translated { vis.zoom_in }
        SpeakCapture.log.dup
      end
      marks = t(:tm22_marks, :list => "#{t(:tm22_mark_icon, :n => 1)}, #{t(:tm22_mark_icon, :n => 3)}")
      zoomed = [["#{t(:btn_accept)}: Mark, #{t(:btn_cancel)}: Zoom", true],
                ["Pueblo Paleta, Laboratorio del Profesor Oak, #{you}, #{marks}", false]]
      assert_equal [zoomed, zoomed, zoomed], said
    end
  end

  test "zooming back out says the help and the square as the map shows it" do
    vis = opened_map([1, 1, "Pallet Town", "Oak's lab"])
    vis.zoom_in
    SpeakCapture.clear
    PokeAccess::Config.verbosity = :medium
    translated { vis.zoom_out }
    assert_equal [[view_help, true], ["Pueblo Paleta, #{you}", false]], SpeakCapture.log
  ensure
    PokeAccess::Config.verbosity = :full
  end

  test "the jump is v22's on its screen only, and lists each point once" do
    vis = town_map([1, 1, "Pallet Town"], [1, 1, "Pallet Town"], [4, 2, "Viridian City"])
    older = Object.new
    older.instance_variable_set(:@map_x, 0)
    older_kind = (TM.provider_for(older) || [])[0]
    assert_equal [:v22, false, [[1, 1], [4, 2]]], [TM.provider_for(vis)[0], older_kind == :v22, TM.points(vis)]
  end

  test "offers the fly spots whose switch, if any, is on and whose map was visited" do
    vis = town_map([1, 1, "A", nil, [7, 1, 1]], [2, 1, "B", nil, [8, 1, 1]], [3, 1, "C", nil, [7, 1, 1], 5],
                   [4, 1, "D", nil, [7, 1, 1], 6], [5, 1, "E"])
    $game_switches[5] = true
    with_visited(7 => true) { assert_equal [[1, 1], [3, 1]], TM.fly_points(vis) }
  ensure
    $game_switches.delete(5)
  end

  test "while the map is open, a locator key jumps to the nearest fly spot that way through the screen's cursor" do
    vis = opened_map([1, 4, "Pallet Town"], [5, 4, "Viridian City", nil, [7, 1, 1]], [9, 4, "Home", nil, [7, 1, 1]])
    translated { pulse(:next) }
    cur = vis.instance_variable_get(:@sprites)[:cursor]
    assert_equal [[5, 4], [80, 64], 1, [["Ciudad Verde", true]]],
                 [TM.cursor(vis), [cur.x, cur.y], vis.map_offset_updates, SpeakCapture.log]
  end

  test "a jump with no fly spot that way says so and keeps the cursor" do
    vis = opened_map([1, 4, "Pallet Town"], [5, 4, "Viridian City", nil, [7, 1, 1]])
    pulse(:prev)
    assert_equal [[1, 1], [t(:tm_no_fly)]], [TM.cursor(vis), SpeakCapture.lines]
  end

  test "the markings panel names the place with its first slot, then each slot and mark the cursor reaches" do
    with_markings([[1, 1, [2, 0, 0, 0]]]) do
      vis = opened_map([1, 1, "Pallet Town"])
      vis.marking_inputs = [:right, :use, :right, :right, :use, :back]
      translated { vis.navigate_markings }
      assert_equal ["#{t(:tm22_marking_title, :place => "Pueblo Paleta")}, #{slot(1, 2)}", slot(2, 0),
                    t(:tm22_mark_none), t(:tm22_mark_icon, :n => 1), t(:tm22_mark_icon, :n => 2), slot(2, 2)],
                   SpeakCapture.lines
    end
  end

  test "closing the markings panel says the square again with its new marks" do
    with_markings([]) do
      vis = opened_map([1, 1, "Pallet Town"])
      vis.marking_inputs = [:use, :right, :use, :back]
      vis.navigate_markings
      SpeakCapture.clear
      translated { vis.refresh }
      assert_equal [["Pueblo Paleta, #{you}, #{t(:tm22_marked)}", true]], SpeakCapture.log
    end
  end

  test "a region switch says the new region's square once it is done, with no player's mark where the head is gone" do
    vis = opened_map([1, 1, "Pallet Town"])
    GameData::TownMap::DATA[1] = GameData::TownMap.new(:id => 1, :size => [3, 3],
                                                       :points => [{ :position => [1, 1], :real_name => "Viridian City" }])
    translated { vis.set_region(1) }
    assert_equal [["Ciudad Verde", true]], SpeakCapture.log
  ensure
    GameData::TownMap::DATA.delete(1)
  end

  test "the roaming Pokemon drawn are said with their places as the map opens, and on the square they stand on" do
    roaming([0, 0, 5, 4], [1, 0, 2, 1, 2], [2, 0, 8, 8]) do |latias, latios|
      vis = town_map([1, 1, "Pallet Town"], [2, 1, "Viridian City"], :player => [1, 1])
      translated { vis.fade_in }
      places = [[latias, t(:brm_square, :x => 5, :y => 4)], [latios, "Ciudad Verde"]]
      list = places.map { |name, place| t(:rmap_roamer, :name => name, :place => place) }.join(", ")
      assert_equal ["Pueblo Paleta, #{you}", t(:rmap_roamers, :list => list), view_help], SpeakCapture.lines
      SpeakCapture.clear
      translated { [[2, 1], [3, 1], [4, 1], [5, 4]].each { |x, y| vis.set_cursor_pos(x, y) } }
      square = lambda { |x, y| t(:brm_square, :x => x, :y => y) }
      assert_equal ["Ciudad Verde, #{latios}", "#{square.call(3, 1)}, #{latios}", square.call(4, 1), "#{square.call(5, 4)}, #{latias}"],
                   SpeakCapture.lines
    end
  end

  test "a region switch says the roaming Pokemon its map draws, and choosing the region shown says none again" do
    roaming([0, 1, 1, 1]) do |latias, _latios|
      vis = opened_map([1, 1, "Pallet Town"])
      GameData::TownMap::DATA[1] = GameData::TownMap.new(:id => 1, :size => [3, 3],
                                                         :points => [{ :position => [1, 1], :real_name => "Viridian City" }])
      2.times { translated { vis.set_region(1) } }
      roamer = t(:rmap_roamer, :name => latias, :place => "Ciudad Verde")
      assert_equal [["Ciudad Verde, #{latias}", true], [t(:rmap_roamers, :list => roamer), false]], SpeakCapture.log
    end
  ensure
    GameData::TownMap::DATA.delete(1)
  end

  test "a locator key does not jump the map while the markings panel is open over it" do
    with_markings([]) do
      vis = opened_map([1, 4, "Pallet Town"], [5, 4, "Viridian City", nil, [7, 1, 1]])
      jump = lambda { pulse(:next) }
      vis.define_singleton_method(:update_input_marking) { |input| input == :jump ? (jump.call; false) : super(input) }
      vis.marking_inputs = [:jump, :back]
      vis.navigate_markings
      assert_equal [1, 1], TM.cursor(vis)
      assert_equal false, SpeakCapture.lines.include?("Viridian City"), "nothing said of the fly spot"
    end
  end

  test "a locator key does not jump the map while one of its menus is open over it" do
    vis = opened_map([1, 4, "Pallet Town"], [5, 4, "Viridian City", nil, [7, 1, 1]])
    vis.instance_variable_set(:@on_menu, lambda { pulse(:next) })
    vis.show_choice_message("Which region's map do you want to view?", ["Kanto", "Johto"])
    vis.instance_variable_set(:@on_menu, nil)
    assert_equal [[1, 1], false], [TM.cursor(vis), SpeakCapture.lines.include?("Viridian City")]
    pulse(:next)
    assert_equal [5, 4], TM.cursor(vis), "and jumps again once it closes"
  end

  test "binding to a v22 screen lacking every hooked method files nothing missing" do
    real = UI::TownMapVisuals
    UI.send(:remove_const, :TownMapVisuals)
    UI.const_set(:TownMapVisuals, Class.new)
    missing = PokeAccess::Hooks.missing.dup
    V22.bind
    assert_equal missing, PokeAccess::Hooks.missing
  ensure
    UI.send(:remove_const, :TownMapVisuals)
    UI.const_set(:TownMapVisuals, real)
  end

  private

  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end

  # The player's mark on a square's line.
  def you
    t(:rmap_you)
  end

  # The help a map in view mode paints: zoom on the confirm button, the fly menu on the action button.
  def view_help
    "#{t(:btn_accept)}: Zoom, #{t(:btn_a)}: Fly"
  end

  # A markings panel slot's line, its mark numbered or 0 for none.
  def slot(n, mark)
    t(:tm22_mark_slot, :n => n, :mark => V22.mark_name(mark))
  end

  # A v22 town map screen as built, not yet faded in, over points [x, y, real name, description, fly spot, switch];
  # opts :player puts the player's head on a point, :mode opens it as :fly or :wall_map, :margins pads the picture.
  def town_map(*points)
    opts = points.last.is_a?(Hash) ? points.pop : {}
    rows = points.map do |x, y, name, desc, fly, sw|
      pt = { :position => [x, y], :real_name => name }
      pt[:real_description] = desc if desc
      pt[:fly_spot] = fly if fly
      pt[:switch] = sw if sw
      pt
    end
    bare_map(rows, opts)
  end

  # A v22 town map screen over the given point data, built with the player's head on opts[:player]; opts :size gives
  # the map's size in points, whose middle the cursor takes without the head.
  def bare_map(rows, opts = {})
    GameData::TownMap::DATA[0] = GameData::TownMap.new(:id => 0, :points => rows, :margins => opts[:margins],
                                                       :size => opts[:size])
    UI::TownMapVisuals.player_at = opts[:player]
    UI::TownMapVisuals.new(0, opts[:mode] || :normal)
  ensure
    UI::TownMapVisuals.player_at = nil
  end

  # A town map faded in with the player's head on (1, 1), its opening read and cleared.
  def opened_map(*points)
    vis = town_map(*(points + [{ :player => [1, 1] }]))
    translated { vis.fade_in }
    SpeakCapture.clear
    vis
  end

  # Runs the block with the game's region location names and descriptions translating NAMES, any other text left as
  # it is.
  def translated(&blk)
    with_messages(lambda { |_type, id| NAMES.key?(id) ? NAMES[id] : id }, &blk)
  end

  # Runs the block with pbGetMessageFromHash answering region location names and descriptions through answer (type,
  # id), and any other message type as the stub does; the stub's own function is put back after.
  def with_messages(answer)
    town_map_types = [MessageTypes::REGION_LOCATION_NAMES, MessageTypes::REGION_LOCATION_DESCRIPTIONS]
    Object.send(:alias_method, :town_map_v22_message, :pbGetMessageFromHash)
    Object.send(:define_method, :pbGetMessageFromHash) do |type, id|
      town_map_types.include?(type) ? answer.call(type, id) : town_map_v22_message(type, id)
    end
    Object.send(:private, :pbGetMessageFromHash)
    yield
  ensure
    Object.send(:alias_method, :pbGetMessageFromHash, :town_map_v22_message)
    Object.send(:remove_method, :town_map_v22_message)
  end

  # Runs the block with the game's roaming Pokemon, two with a picture and one without, each of list [index, region,
  # square x, square y, squares wide] loose on a map, yielding the names of the first two.
  def roaming(*list)
    species = [:PIKACHU, :BULBASAUR, :SQUIRTLE]
    icons = ["pin_a", "pin_b", nil]
    Settings.const_set(:ROAMING_SPECIES, species.zip(icons).map { |sp, icon| { :species => sp, :icon => icon } })
    UI::TownMapVisuals.roaming = list
    yield(*species.first(2).map { |sp| PokeAccess::Data.species_name(sp) })
  ensure
    UI::TownMapVisuals.roaming = nil
    Settings.send(:remove_const, :ROAMING_SPECIES)
  end

  # Runs the block with the region's map markings as list, [x, y, [mark per slot]] each.
  def with_markings(list)
    $PokemonGlobal.define_singleton_method(:townMapMarkings) { [list] }
    yield
  ensure
    $PokemonGlobal.singleton_class.send(:remove_method, :townMapMarkings)
  end

  # Runs the block with the game's record of visited maps answering visited.
  def with_visited(visited)
    $PokemonGlobal.define_singleton_method(:visitedMaps) { visited }
    yield
  ensure
    $PokemonGlobal.singleton_class.send(:remove_method, :visitedMaps)
  end

  # One pulse of the town map's poller with key the only mod key down.
  def pulse(key)
    pollers = PokeAccess::Frame.instance_variable_get(:@pollers)
    poller = pollers.find { |b| b.source_location[0].end_with?("nav/town_map.rb") }
    saved = PokeAccess::Keys.method(:key)
    PokeAccess::Keys.define_singleton_method(:key) { |name| name == key }
    poller.call
  ensure
    PokeAccess::Keys.define_singleton_method(:key, saved)
  end
end
