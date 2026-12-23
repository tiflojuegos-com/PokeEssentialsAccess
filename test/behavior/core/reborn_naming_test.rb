# Who and what Reborn's maps draw, as the locator says it (games/reborn/people.rb and things.rb), with the profile whole:
# what a sighted player sees without the assist, and who hides behind it with it.
class RebornNamingTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.expand_path("test/support/world_builder")

    class Game_Player; attr_accessor :character_name; end

    # The game's change of who is played.
    def pbChangePlayer(sheet)
      $game_player.character_name = sheet
      :changed
    end
  RUBY

  PLAY = <<-'RUBY'
    PokeAccess::Config.language = :en

    # An event drawn by a sheet, alone on the map.
    def drawn(name, sheet, says = nil)
      World.clear_events
      set(900, name, sheet, 3, 3, says)
    end

    # An event drawn by a sheet or a tile, facing down in its first frame unless told, as a mixed sheet's drawings are
    # told apart; it says one line or several, or runs the commands given.
    def set(id, name, sheet, x, y, says = nil, opts = {})
      list = opts[:list] || [says || "Hello."].flatten.map { |t| TestCmd.new(101, [t]) }
      page = TestPage.new(:trigger => 0, :list => list + [TestCmd.new(0, [])], :sprite => sheet)
      ev = TestGameEvent.new(:id => id, :name => name, :x => x, :y => y, :pages => [page], :active_page => page,
                             :tile_id => opts[:tile].to_i)
      $game_map.events[id] = ev
      ev.define_singleton_method(:direction) { opts[:facing] || 2 }
      ev.define_singleton_method(:pattern) { 0 }
      World.next_frame
      PokeAccess::Caches.reset_all
      ev
    end

    def called(*args); PokeAccess::Locator.target_name(drawn(*args)); end

    def assisted(on)
      was = PokeAccess::Config.puzzle_assist
      PokeAccess::Config.puzzle_assist = on
      yield
    ensure
      PokeAccess::Config.puzzle_assist = was
    end

    def both; [assisted(false) { yield }, assisted(true) { yield }]; end

    def hidden_on(map, name, sheet = "")
      $game_map.map_id = map
      both { PokeAccess::Locator.hidden?(drawn(name, sheet)) }
    end

    probe(:julia) { called("EV001", "trchar015", "Hey!") }
    probe(:masked) { called("EV001", "trchar015", "???: Hey!") }
    probe(:foongus) { both { called("Foongus", "pkmn_foongus") } }
    probe(:palm) { both { called("Exeggutor", "totallyapalmtree") } }
    probe(:tree) { called("EV045", "berrytreeCHOPLEBERRY") }
    probe(:filed) { PokeAccess::Locator.event_category(drawn("EV001", "pkmn_foongus")) }
    probe(:taillow) { [hidden_on(150, "Taillow"), hidden_on(151, "Taillow")] }
    probe(:kecleon) do
      $game_map.map_id = 525
      felt = "Something unseeable is in the way."
      both do
        World.clear_events
        events = [set(27, "EV027", "", 6, 22, felt, :tile => 385), set(28, "EV028", "invisible", 8, 22, felt),
                  set(29, "EV029", "", 10, 22, "A faded street sign.", :tile => 385), set(30, "EV030", "pkmn_kecleon", 12, 22, felt)]
        events.map { |ev| PokeAccess::Locator.hidden?(ev) ? nil : PokeAccess::Locator.target_name(ev) }
      end
    end
    probe(:proxies) do
      $game_map.map_id = 862
      gem = [TestCmd.new(355, ["Kernel.pbItemBall(:POTION)"])]
      both { World.clear_events; PokeAccess::Locator.target_name(set(133, "Proxy", "", 10, 87, nil, :list => gem)) }
    end
    probe(:unnamed) do
      World.clear_events
      $game_map.map_id = 807
      ::PBSpecies.const_set(:VENUSAUR, 3)
      item = set(31, "Item", "", 5, 5, nil, :list => [TestCmd.new(355, ["Kernel.pbItemBall(:POTION)"])])
      pokemon = set(32, "Yum", "pkmn_venusaur", 7, 7)
      names = lambda { [item, pokemon].map { |ev| PokeAccess::Locator.target_name(ev) } }
      named = assisted(true) { names.call }
      PokeAccess::Config.name_items = PokeAccess::Config.name_species = false
      off = assisted(true) { names.call }
      PokeAccess::Config.name_items = PokeAccess::Config.name_species = true
      ::PBSpecies.send(:remove_const, :VENUSAUR)
      [named, off]
    end
    probe(:simon) { called("EV010", "trchar024", "SIMON: We meet again.") }
    probe(:cast_to_grunt) { called("EV010", "trchar024", "JULIA: We meet again.") }
    probe(:kanaya) { called("KanayaThing", "trchar175", "Who're... Oh.") }
    probe(:heather) { [called("Heather", "trchar103", "HEATHER: Hello again."), called("EV019", "trchar103", "ELENA: Hm.")] }
    probe(:elias) { [called("El", "trchar097", "EL: You--"), called("Taka or El", "trchar097", "ELIAS: We should go.")] }
    probe(:ein) { called("EV063", "trchar185b") }
    probe(:later) { called("EV078", "trchar083", ["KID: Someone said I should come here.", "???: Did they?"]) }
    probe(:titled) { called("EV147", "trchar083", ["DR. SIGMUND: Hrm.", "???: Oh?"]) }
    probe(:tutor) { called("Move Tutor", "trchar116", "I AM DEFINITELY SAMSON!") }
    probe(:shop) do
      list = [TestCmd.new(101, ["???: Need something?"]), TestCmd.new(355, ["pbPokemonMart([:POTION])"])]
      World.clear_events
      PokeAccess::Locator.target_name(set(900, "EV004", "trchar071", 3, 3, nil, :list => list))
    end
    probe(:lottery) { called("Lottery", "NPC 23") }
    probe(:tangled) { [called("EV1", "vine2"), called("Amaria2", "vine3")] }
    probe(:block) { PokeAccess::Locator.target_name(set(900, "Lu1", "mirageblock", 3, 3, nil, :facing => 6)) }
    probe(:climb) { called("RockClimb B", "climb9") }
    probe(:column) { called("ColumnIndi-bottom2", "columnindi") }
    probe(:wall_ends) do
      World.clear_events
      [[TestCmd.new(111, [12, "Kernel.pbRockClimb"])], []].map do |list|
        PokeAccess::Locator.hidden?(set(900, "RockClimb", "climb2", 3, 3, nil, :list => list))
      end
    end
    probe(:wall) do
      $game_map.map_id = 382
      [910, 911, 0].map do |tile|
        World.clear_events
        page = tile == 910 ? [TestCmd.new(111, [12, "Kernel.pbRockSmash"])] : nil
        PokeAccess::Locator.target_name(set(83, "Rock", "", 3, 3, "...", :tile => tile, :list => page))
      end
    end
    probe(:balls) do
      World.clear_events
      $game_map.map_id = 206
      ball = set(33, "Item", "itemball", 5, 5, nil, :list => [TestCmd.new(355, ["Kernel.pbItemBall(:POTION)"])])
      fake = set(38, "Item", "pkmn_foongus", 7, 7)
      among = both { [ball, fake].map { |ev| PokeAccess::Locator.target_name(ev) } }
      $game_map.events.delete(38)
      PokeAccess::Caches.reset_all
      [among, assisted(false) { PokeAccess::Locator.target_name(ball) }]
    end
    probe(:marks) do
      was = $cache
      square = Struct.new(:name, :poi)
      $cache = Struct.new(:town_map).new({ [9, 1] => square.new("Ametrine Mountain", "Ametrine Peak"),
                                           [11, 1] => square.new("Victory Road", "") })
      MessageTypes.const_set(:PlaceDescriptions, 99) unless MessageTypes.const_defined?(:PlaceDescriptions)
      def pbGetMessageFromHash(_type, text); "<#{text}>"; end
      World.clear_events
      $game_map.map_id = 827
      names = [42, 89, 200].map { |id| PokeAccess::Locator.target_name(set(id, "EV", "sparkle2", 3, 3)) }
      $cache = was
      names
    end
    probe(:target) do
      World.clear_events
      $game_map.map_id = 898
      $game_variables[739] = 11
      set(284, "Arrow Target-bottom", "hit_targetA", 0, 2)
      line = assisted(true) { PokeAccess::World::Mechanics.forget; World.next_frame; PokeAccess::Info.map_text.to_s }
      $game_variables[739] = 0
      line
    end
    probe(:cells) do
      World.clear_events
      $game_map.map_id = 897
      door = set(3, "Cell 1B", "asylum1", 36, 64)
      inside = set(256, "EV256", "trchar015", 36, 62)
      outside = set(300, "EV300", "trchar015", 36, 68)
      both do
        PokeAccess::World::Mechanics.forget
        World.next_frame
        [PokeAccess::Locator.target_name(door), PokeAccess::Locator.hidden?(inside), PokeAccess::Locator.hidden?(outside),
         PokeAccess::Info.map_text.to_s.include?("Julia")]
      end
    end
    probe(:swap) do
      $game_player.character_name = "trchar089"
      said { probe(:kept) { pbChangePlayer("trchar081") } }
    end
    probe(:same) { said { pbChangePlayer("trchar081") } }
  RUBY

  profile "reborn", WORLD, PLAY

  def setup
    super
    PokeAccess::Config.language = :en
  end

  test "a character is called by name, unless their first line hides who speaks" do
    assert_equal "Julia", played(:julia)
    refute_equal "Julia", played(:masked)
    refute_empty played(:masked).to_s
  end

  test "someone dressed as an item or a tree is said as what it looks like, and by species with the assist" do
    { :foongus => "FOONGUS", :palm => "EXEGGUTOR" }.each do |probe, species|
      without, with = played(probe)
      refute_match(/#{species}/i, without)
      assert_match(/#{species}/i, with)
      assert_includes with, without
    end
    assert_equal :objects, played(:filed)
  end

  test "the cast goes by the name their own line gives, by their role too, and by nobody else's" do
    assert_equal "Simon", played(:simon)
    refute_equal "Julia", played(:cast_to_grunt)
    assert_equal "Kanaya", played(:kanaya)
    assert_equal %w[Heather Elena], played(:heather)
    assert_equal %w[El Elias], played(:elias)
    refute_equal "Breslin", played(:ein)
    assert_equal "Samson, Move Tutor", played(:tutor)
    assert_equal t(:rbn_woman), played(:lottery)
    assert_equal %w[Florinia Amaria], played(:tangled)
  end

  test "someone who has not said their name stays unnamed past another's first line, and is a shopkeeper if they sell" do
    assert_equal t(:loc_person), played(:later)
    assert_equal "Sigmund", played(:titled)
    assert_equal t(:loc_shopkeeper), played(:shop)
  end

  test "a drawing goes by its own frame or tile, and a climbing spot by the project's words" do
    assert_equal t(:rbn_ladder), played(:block)
    assert_equal t(:loc_rock_climb), played(:climb)
    assert_equal t(:rbn_light_column), played(:column)
    assert_equal [false, true], played(:wall_ends), "the middle of the wall does nothing"
    assert_equal [t(:loc_rock_smash), t(:rbn_frozen_wall), t(:rbn_wall_hole)], played(:wall)
  end

  test "no ball tells its item while a Pokemon poses as one beside it, but for the assist" do
    (without, with), alone = played(:balls)
    assert_equal [t(:loc_object)] * 2, without
    assert_match(/Pocion/, with[0])
    assert_match(/FOONGUS/i, with[1])
    assert_match(/Pocion/, alone)
  end

  test "a mark on the Nightclub's floor map says the place it stands on" do
    peak, road, other = played(:marks)
    assert_equal t(:rbn_sparkle_at, :place => "<Ametrine Mountain>, <Ametrine Peak>"), peak
    assert_equal t(:rbn_sparkle_at, :place => "<Victory Road>"), road
    assert_equal t(:rbn_sparkle), other
  end

  test "a target on the way to the chapel is nobody holding a key" do
    assert_equal t(:rbn_as_hint_doors, :key => "ItemEBONYKEY"), played(:target)
  end

  test "a berry tree that is only drawn goes by its berry" do
    assert_equal "ItemCHOPLEBERRY", played(:tree)
  end

  test "what nobody sees before touching it is listed with the assist alone, on its own map" do
    assert_equal [[true, false], [false, false]], played(:taillow)
  end

  test "a Kecleon standing unseen on any map is listed with the assist alone, and by its species once it shows" do
    without, with = played(:kecleon)
    assert_equal [nil, nil, t(:loc_sign)], without[0, 3]
    assert_equal [t(:rbj_ur_kecleon_wall), t(:rbj_ur_kecleon_wall), t(:loc_sign)], with[0, 3]
    assert_match(/KECLEON/i, without[3])
    assert_equal without[3], with[3]
  end

  test "an item nothing draws is an object, named with the assist" do
    plain, told = played(:proxies)
    assert_equal t(:loc_object), plain
    assert_match(/Pocion/, told)
  end

  test "an item with no sheet, told by the assist, and a Pokemon go unnamed where the player has their names off" do
    named, off = played(:unnamed)
    assert_match(/Pocion/, named[0])
    assert_equal "Especie3", named[1]
    assert_equal [t(:loc_object), "Yum"], off
  end

  test "a prisoner stays out of the lists while their cell is dark, but for the assist, which tells who holds a key" do
    without, with = played(:cells)
    assert_equal [true, false, false], without[1, 3]
    assert_equal [false, false, true], with[1, 3]
    assert_equal t(:rbn_as_padlock), without[0]
    refute_equal without[0], with[0]
  end

  test "a change of who is played says who it is now, once, and passes on what the game answers" do
    assert_equal 1, played(:swap).length
    assert_match(/Anna/, played(:swap)[0][0])
    assert_equal :changed, played(:kept)
    assert_equal [], played(:same)
  end
end
