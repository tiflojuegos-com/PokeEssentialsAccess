# Uranium's world as its profile says it (games/uranium/naming.rb, region_map.rb, constants.rb, autosave.rb,
# pokeradar.rb, pictures.rb and the puzzles that name or hide tiles), with the profile loaded whole in a process of its own.
class UraniumWorldTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    require File.join(Harness::ROOT, "test", "support", "side_world")
    $game_self_switches ||= {}
    module PBSpecies
      ARBOK = 1; TANSCURE = 2; MINYAN = 3; LINKITE = 4
      NAMES = { 1 => "Arbok", 2 => "Tanscure", 3 => "Minyan", 4 => "Linkite" }
      def self.getName(id); NAMES[id].to_s; end
    end

    module PBItems
      ORANBERRY = 61; BABIRIBERRY = 62
      class << self
        alias ura_item_name getName
        def getName(id); raise TypeError, id.to_s if id.is_a?(Symbol); { 61 => "Oran Berry", 62 => "Babiri Berry" }[id] || ura_item_name(id); end
      end
    end

    class AutosaveIndicator; def initialize; @frames = 0; end; end

    # The radar's counter: a window whose text is the chain's length, Max from 40 on.
    class PokemonTemp; attr_accessor :pokeradar; end
    UraCounter = Struct.new(:text)
    class Sprite_PokeRadar
      def update
        d = $PokemonTemp.pokeradar
        @chaincounter = UraCounter.new(d[2] >= 40 ? "<ar><c=FF0000>Max" : "<ar>#{d[2]}") if d && d[2] > 0
      end
    end

    REGIONMAPRELATIVEPOSITIONS = { 0 => [[1, 6]], 1 => [[0, 4]] }
    MessageTypes::RegionNames = 12 unless MessageTypes.const_defined?(:RegionNames)
    alias ura_get_message pbGetMessage if defined?(pbGetMessage)
    def pbGetMessage(type, id); type == MessageTypes::RegionNames ? ["West Tandor", "East Tandor"][id] : ""; end

    UraSprite = Struct.new(:x, :y, :bitmap)
    UraBitmap = Struct.new(:width, :height)

    # Two maps of 480 by 320 side by side: Moki at (5, 5) of the west, where the player is, and Venesi at (9, 7) of the
    # east, whose map draws no head.
    class PokemonRegionMapScene
      LEFT = 1; TOP = 2; RIGHT = 30; BOTTOM = 20
      HEAD = [5, 5]
      MAPS = [{ [5, 5] => ["Moki", 10], [20, 5] => ["Burole", 11] },
              { [5, 5] => ["Venesi", 12], [9, 7] => ["Rochfale", 13] }]

      def initialize(canscroll = true); @canscroll = canscroll; @region = 0; @mapX, @mapY = HEAD; end
      def pbStartScene; pbShowMap; true; end

      def pbShowMap(newregion = nil, direction = nil)
        @region = newregion if newregion
        @mapX = direction == 6 ? LEFT : RIGHT if newregion
        @map = ["", "", MAPS[@region].map { |xy, place| [xy[0], xy[1], place[0]] }]
        @sprites = { "map" => UraSprite.new(0, 0, UraBitmap.new(480, 320)) }
        pbGetMapLocation(@mapX, @mapY)
        left = (Graphics.width - 480) / 2
        top = (Graphics.height - 320) / 2
        @sprites["player"] = UraSprite.new(HEAD[0] * 16 - 8 + left, HEAD[1] * 16 - 8 + top) if @region == 0
        @sprites["cursor"] = UraSprite.new(0, 0)
      end

      def go(x, y); @mapX = x; @mapY = y; frame; end
      def frame; pbGetMapLocation(@mapX, @mapY); end
      def at; [@region, @mapX, @mapY]; end
      def pbGetMapLocation(x, y); (MAPS[@region][[x, y]] || [""])[0]; end
      def pbGetMapDetails(_x, _y); ""; end
      def pbGetHealingSpot(x, y); p = MAPS[@region][[x, y]]; p && [p[1], 1, 1]; end
    end
  RUBY

  PLAY = <<-'RUBY'
    L = PokeAccess::Locator
    PokeAccess::Config.puzzle_assist = false

    # An event of a map: its editor name, its sheet as [name, direction, pattern], its commands, its opacity and how it
    # starts.
    def place(name, sheet, list = [], opacity = 255, id = 7, map = 500, trigger = 0)
      $game_map.map_id = map
      World.clear_events
      file, dir, pattern = sheet
      page = TestPage.new(:trigger => trigger, :sprite => file.to_s, :direction => dir || 2, :pattern => pattern || 0,
                          :list => list + [TestCmd.new(0, [])])
      ev = TestGameEvent.new(:id => id, :name => name, :pages => [page], :active_page => page)
      ev.direction = dir || 2
      ev.define_singleton_method(:pattern) { pattern || 0 }
      ev.define_singleton_method(:opacity) { opacity }
      $game_map.events[id] = ev
      World.next_frame
      ev
    end

    # What the locator says of it: its name and whether it is filed as a person or an object.
    def called(*a)
      ev = place(*a)
      [L.target_name(ev), [:people, :objects].select { |c| L.in_category?(ev, c) }]
    end

    TALK = [TestCmd.new(101, ["Hello."])]
    FIGHT = [TestCmd.new(355, ["pbTrainerBattle(PBTrainers::PIRATEmA,\"Arnaut\",\"\")"])]

    probe(:falls) do
      extend TileWorldHelpers
      with_tile_world(['#####', '#@~.#', '#.W.#', '#.W.#', '#.~.#', '#####'], OpenFallsWorld) { pressed(2, 1, 2, true) }
    end

    probe(:shores) do
      extend TileWorldHelpers
      with_tile_world(["######", '#@i~n#', "######"], SideWorld) do
        [2, 1, 4].map { |x| PokeAccess::World::Probe.surfs_from?(x, 1, 6) }
      end
    end

    probe(:species) do
      [["EV001", "PU-Tanscure"], ["EV001", "PU-NucArbok"], ["Owten", "PU-Minyan"],
       ["Trainer(4)", "PU-Tanscure"]].map do |name, file|
        called(name, [file], TALK)
      end
    end
    probe(:things) do
      [["Fire", ["PU-fire gym5"]], ["Antarki Master", ["forestchars", 4, 1]], ["Trainer(4)", ["forestchars", 4, 2]],
       ["EV002", ["PU-MegaStone"]], ["Quantum Leap", ["PU-QuantumLeap"]],
       ["AlwaysRender", ["PU-PirateShip"]], ["EV005", ["PU-helmetCurie"]]].map { |name, sheet| called(name, sheet) }
    end
    probe(:frames) do
      [[2, 0], [2, 1], [2, 2], [2, 3], [4, 0]].map { |d, p| called("Room Wire Check 32A", ["urayne_lights", d, p])[0] } +
        [[2, 0], [4, 0], [6, 0], [8, 0]].map { |d, p| called("Currents", ["currents", d, p])[0] }
    end
    probe(:disguises) do
      [["Linkite", ["PU-POKEBALL"]], ["EVO59", ["itemball"]], ["Dreamball3 trigger", ["PU-POKEBALL"]]].map do |name, sheet|
        called(name, sheet, TALK)[0]
      end
    end
    probe(:dream_item) do
      ball = [TestCmd.new(355, ["Kernel.pbItemBall(:POTION)"])]
      ["DreamBall1", "Item"].map { |name| called(name, ["itemball"], ball)[0] }
    end
    probe(:desks) do
      [["Receptionist TRADE", 4], ["Receptionist PVP", 5], ["Receptionist TRADE", 6], ["Receptionist", 9]].map do |name, id|
        called(name, ["HGSS_134"], [TestCmd.new(117, [id])])[0]
      end
    end
    probe(:trades) do
      [:en, :es].map do |code|
        PokeAccess::Config.language = code
        [["EV001", "PU-PirateASurf"], ["EV001", "PU-ActorFemale"], ["EV001", "PU-Diver_u"], ["EV001", "PU-Crowd2"],
         ["EV001", "clown"], ["EV001", "HERO-SURF"], ["EV001", "HEROINE"], ["Doctor47", "HGSS_136"], ["poacher 3", "HGSS_047"],
         ["Final Acolyte", "PU-Acolyte"], ["EV001", "PU-Acolyte"], ["Ninja Hayate", "PU-NinjaLand"]].map do |name, file|
          called(name, [file], TALK)[0]
        end
      end
    end
    probe(:notes) do
      ["TheoQuest", "RANGER48", "Receptionist TRADE", "Bambo", "Cam", "Contestant 2", "Fan#1", "Sailor (Lavent)",
       "Nikki's dad", "poacher 3"].map { |name| called(name, ["HGSS_999"], TALK)[0] }
    end
    probe(:nobody) { [called("blah", ["HGSS_999"], TALK)[0], called("RangerMission", ["PU-PirateC"], FIGHT)[0]] }
    probe(:sheets) do
      [["EV001", "Rivaltheo2"], ["Professor", "ZP- Professor"], ["EV001", "PU-NinjaLand"], ["EV004", "dramsama3"],
       ["EV028", "berrytreeBABIRIBERRY"], ["Overworld fish", ""]].map { |n, f| called(n, [f], TALK)[0] }
    end
    probe(:berries) do
      [["EV028", "berrytreeORANBERRY"], ["Oran Berry", "PU-Guara Berry"]].map { |name, file| called(name, [file], TALK) }
    end
    probe(:signs) { [called("EV034", ["antarki"], TALK, 0)[0], called("Stage 2 Master", [""], TALK)[0]] }
    probe(:ambience) do
      [["Luz", ["light"], []], ["left balls", ["pokeballs on left"], []],
       ["EV001", ["light"], TALK]].map do |name, sheet, list|
        L.hidden?(place(name, sheet, list))
      end
    end
    probe(:gone) { [36, 37].map { |id| L.hidden?(place("Ninja2", [""], TALK, 255, id, 142)) } }
    probe(:not_seen) do
      [[75, 34, "PU-Larkspur", 0], [75, 34, "PU-Larkspur", 255], [131, 6, "", 255], [143, 42, "", 255],
       [143, 42, "PU-Guara Berry", 255], [223, 94, "", 255], [226, 1, "bingo", 255],
       [257, 30, "bingo", 255]].map do |map, id, file, op|
        L.hidden?(place("EV%03d" % id, [file], TALK, op, id, map))
      end
    end
    probe(:buried) do
      shown = [false, true].map do |assist|
        PokeAccess::Config.puzzle_assist = assist
        L.hidden?(place("Sableau", ["sableau"], TALK, 0, 178, 223))
      end
      PokeAccess::Config.puzzle_assist = false
      shown
    end
    probe(:unseen_fight) do
      PokeAccess::Locator.define_singleton_method(:trainer_class_name) { |_key| "APOCALYPSE" }
      list = FIGHT + [TestCmd.new(201, [0, 5, 1, 1])]
      [0, 255].map { |op| L.ruled_name(place("Trainer(3)", ["HGSS_014"], list, op, 14, 193, 2)) }
    end
    probe(:steam) { ev = place("Steam", ["steam"], TALK); [L.hazard?(ev), L.target_name(ev)] }

    probe(:tides) do
      [false, true].map do |on|
        $game_switches[326] = on
        pages = [TestPage.new(:trigger => 1, :sprite => "tides"),
                 TestPage.new(:trigger => 1, :sprite => "tides",
                              :condition => { :switch1_valid => true, :switch1_id => 326 })]
        $game_map.map_id = 63
        World.clear_events
        ev = TestGameEvent.new(:id => 25, :name => "Tide", :pages => pages, :active_page => pages[on ? 1 : 0])
        ev.direction = on ? 6 : 4
        $game_map.events[25] = ev
        World.next_frame
        L.target_name(ev)
      end
    end
    probe(:mutios) do
      shown = [false, true].map do |assist|
        PokeAccess::Config.puzzle_assist = assist
        [L.hidden?(place("Correct", [""], TALK, 255, 124, 257)), L.hidden?(place("inCorrect", [""], TALK, 255, 125, 257))]
      end
      PokeAccess::Config.puzzle_assist = false
      shown
    end

    probe(:battle_weather) { (5..10).map { |w| PokeAccess::Battle.weather_name(w) } }
    probe(:field_weather) { PokeAccess::Config.field_weather_names[8] }
    probe(:pictures) do
      %w[king_intro krakanao_intro lucille_intro zephy_intro NE2-bg lev1 lev2 am1 [229-20]taoCutscene].map do |file|
        said { PokeAccess::PictureCues.on_picture(file, [file]) }.map { |l| l[0] }
      end
    end
    probe(:radar) do
      $PokemonTemp = PokemonTemp.new
      hud = Sprite_PokeRadar.new
      [nil, [0, 0, 0, []], [3, 5, 1, []], [3, 5, 1, []], [3, 5, 40, []], nil, nil].map do |state|
        $PokemonTemp.pokeradar = state
        [said { hud.update }, PokeAccess::UraniumRadar.text]
      end
    end
    probe(:autosave) { said { AutosaveIndicator.new } }

    $PokemonGlobal.define_singleton_method(:visitedMaps) { { 10 => true, 11 => true, 12 => true, 13 => true } }
    # A map scene opened, its opening lines dropped.
    def open_map(canscroll = true)
      s = PokemonRegionMapScene.new(canscroll)
      s.pbStartScene
      SpeakCapture.clear
      s
    end
    probe(:opening) { said { PokemonRegionMapScene.new.pbStartScene }.map { |l| l[0] } }
    probe(:closed_opening) { said { PokemonRegionMapScene.new(false).pbStartScene }.map { |l| l[0] } }
    probe(:edge) { s = open_map; said { s.go(30, 6) } }
    probe(:other_region) do
      s = open_map
      first = said { s.pbShowMap(1, 6) }.map { |l| l[0] }
      [first, said { s.go(5, 5) }, said { s.pbShowMap(0, 4); s.go(5, 5) }.last]
    end
    probe(:jumps) do
      s = open_map
      right = (0...2).map { PokeAccess::TownMap.jump(s, :right); s.at }
      s.pbShowMap(1, 6)
      s.go(1, 5)
      right + (0...2).map { PokeAccess::TownMap.jump(s, :right); s.at }
    end
    probe(:no_jump) { s = open_map; s.go(30, 5); said { PokeAccess::TownMap.jump(s, :right) } + [s.at] }
  RUBY

  profile("uranium", WORLD, PLAY)

  test "loads with no error" do
    assert_equal [], played(:load_errors)
  end

  test "a fall with no crest carries a surfer down" do
    assert_equal [2, 4], played(:falls)
  end

  test "Surf starts from ice as from ground, never from a neutral tile" do
    assert_equal [true, true, false], played(:shores)
  end

  test "a Pokemon is said by its species, nuclear by its sheet, whatever the editor calls it" do
    assert_equal ["Tanscure", t(:ura_n_nuclear, :name => "Arbok"), "Minyan", "Tanscure"], played(:species).map { |r| r[0] }
  end

  test "a thing is said by what its sheet shows and filed as an object" do
    keys = [:ura_pp_aotius_wall, :zo_flower, :zo_flower, :ura_n_sparkle, :ura_n_leap, :ura_n_ship, :ura_n_helmet]
    assert_equal keys.map { |k| [t(k), [:objects]] }, played(:things)
  end

  test "a sheet of several things is said by the frame it shows" do
    lights = [:ura_n_light_off, :ura_n_light_green, :ura_n_light_blue, :ura_n_light_red, :ura_n_light_yellow]
    currents = [:ura_n_current_down, :ura_r3_tide_left, :ura_r3_tide_right, :ura_n_current_up]
    assert_equal (lights + currents).map { |k| t(k) }, played(:frames)
  end

  test "a ball that hides a Pokemon or a dream is an object like any other, and one with an item says it" do
    assert_equal [t(:loc_object)] * 3, played(:disguises)
    dream, plain = played(:dream_item)
    assert_equal plain, dream
    refute_equal t(:loc_object), dream
  end

  test "each receptionist of a Pokemon Center's upper floor is said by what she is for" do
    assert_equal [:ura_n_desk_gts, :ura_n_desk_vt, :ura_n_desk_lobby, :if_receptionist].map { |k| t(k) }, played(:desks)
  end

  test "what someone is goes in the player's language, and a character keeps the name" do
    keys = [:zn_pirate, :arm_n_actor, :rea_ev_diver, :zn_crowd, :z_spa_clown, :ura_n_hero, :ura_n_heroine, :ura_n_doctor,
            :ura_n_poacher, :ss2_pz_acad_acolyte, :ss2_pz_acad_acolyte]
    assert_equal [:en, :es].map { |code| keys.map { |k| PokeAccess::I18n.entry(code, k.to_s, nil) } + ["Ninja Hayate"] },
                 played(:trades)
  end

  test "an editor name is said without the mapper's note" do
    assert_equal ["Theo", t(:zn_ranger), t(:if_receptionist), "Bamb'o", "Cameron", t(:ura_n_contestant), "Fan", "Sailor",
                  "Nikki's dad", t(:ura_n_poacher)], played(:notes)
  end

  test "someone with only a note for a name is a person, or the trainer they fight as" do
    assert_equal t(:loc_person), played(:nobody)[0]
    refute_match(/mission/i, played(:nobody)[1])
  end

  test "the game's people, a berry plant and a fish are said by what shows them" do
    assert_equal ["Theo", "Bamb'o", t(:ura_n_ninja), "King of Dreams",
                  "#{t(:loc_berry_plant)}, Babiri Berry", t(:ura_n_fish)], played(:sheets)
  end

  test "a berry plant and a bush say the berry they bear, and a bush is an object" do
    plant = "#{t(:loc_berry_plant)}, Oran Berry"
    assert_equal [[plant, [:objects]], [plant, [:objects]]], played(:berries)
  end

  test "a transparent sheet with words is a sign, whatever the mapper's note says" do
    assert_equal [t(:loc_sign), t(:loc_sign)], played(:signs)
  end

  test "ambient light and the healing machine's balls are not listed, unless something is done with them" do
    assert_equal [true, true, false], played(:ambience)
  end

  test "a page left behind by a ninja already gone is not listed" do
    assert_equal [true, false], played(:gone)
  end

  test "who waits transparent for their scene is not listed until they show, nor an empty page or the bingo card" do
    assert_equal [true, false, true, true, false, true, true, false], played(:not_seen)
  end

  test "a Pokemon hidden in the ground is listed with the assist alone" do
    assert_equal [true, false], played(:buried)
  end

  test "an unseen mark that fights and moves the player does not say who the battle is against" do
    assert_equal [t(:loc_scene_trigger), nil], played(:unseen_fight)
  end

  test "steam is a hazard" do
    assert_equal [true, t(:ura_n_steam)], played(:steam)
  end

  test "the tides off Tsukinami are said by the way they run" do
    assert_equal [t(:ura_r3_tide_left), t(:ura_r3_tide_right)], played(:tides)
  end

  test "the right tiles of the Temple of Mutios are listed with the assist alone, the wrong ones never" do
    assert_equal [[true, true], [false, true]], played(:mutios)
  end

  test "each battle weather is said by Uranium's own number" do
    keys = [:w_shadow_sky, :w_strong_winds, :w_heavy_rain, :w_harsh_sun, :w_storm, :ura_w_fallout]
    assert_equal keys.map { |k| t(k) }, played(:battle_weather)
    assert_equal :ura_w_fallout, played(:field_weather)
  end

  test "the autosave's ball is said, queued" do
    assert_equal [[t(:ura_autosave), false]], played(:autosave)
  end

  test "a scene told in a picture alone is described as it comes up, once for a run of pictures" do
    keys = [:ura_pic_king, :ura_pic_krakanao, :ura_pic_bedside, :ura_pic_island, :ura_pic_smoke, :ura_pic_eyes, nil,
            :ura_pic_places, :ura_pic_dragons]
    assert_equal keys.map { |k| k ? [t(k)] : [] }, played(:pictures)
  end

  test "the radar's counter is said as its chain grows and ends, and is on the info key while it lasts" do
    first = "Minyan, #{t(:radar_chain, :n => 1)}"
    assert_equal [[[], nil], [[], nil], [[[first, false]], first], [[], first], [[["Minyan, Max", false]], "Minyan, Max"],
                  [[[t(:ura_radar_over), false]], nil], [[], nil]], played(:radar)
  end

  test "the region map says as it opens that it goes on into the other region" do
    east = t(:ura_map_on_right, :region => "East Tandor")
    assert_includes played(:opening), east
    refute_includes played(:closed_opening), east
  end

  test "the square at the edge says the map goes on" do
    assert_equal 1, played(:edge).length
    assert_includes played(:edge)[0][0], t(:ura_map_on_right, :region => "East Tandor")
  end

  test "the other region says its own way back once and never the player's square" do
    first, same, home = played(:other_region)
    west = t(:ura_map_on_left, :region => "West Tandor")
    assert_equal 1, first.count { |l| l.include?(west) }
    refute_includes same[0][0], t(:rmap_you)
    assert_includes home[0], t(:rmap_you)
  end

  test "a jump goes to the edge past the last place to fly to, and in the other region to its own places" do
    assert_equal [[0, 20, 5], [0, 30, 5], [1, 5, 5], [1, 9, 7]], played(:jumps)
  end

  test "a jump at the edge says there is no place to fly to that way" do
    assert_equal [[t(:tm_no_fly), true], [0, 30, 5]], played(:no_jump)
  end
end
