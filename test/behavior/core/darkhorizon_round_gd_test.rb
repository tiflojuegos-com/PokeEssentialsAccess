# Dark Horizon's readings of what its pictures alone say (games/darkhorizon/shadow.rb, world_map.rb and naming.rb), gamedata
# pass: a Shadow Pokemon's tint and heart gauge in the party, the boxes, battle and the summary; the world map's icon on every
# place it lets the player go to and the question mark over one not reached; and the events' names as the maps show them.
class DarkhorizonRoundGdTest < PokeAccessTest
  # Defines a file's module alone, without what it declares to the profile.
  def self.define_module(name)
    path = File.join(Harness::ROOT, "games", "darkhorizon", "#{name}.rb")
    eval(Harness.source(path).split("PokeAccess::Game.define").first, TOPLEVEL_BINDING, path)
  end
  define_module("naming")

  # Runs the block with the profile's files evaluated.
  def with_profile(&blk)
    with_files(*%w[shadow world_map tip_images load].map { |name| "games/darkhorizon/#{name}.rb" }, &blk)
  end

  NAMING = PokeAccess::DarkHorizonNaming

  # A Pokemon as the game keeps a Shadow one: its gauge full at 4000.
  def pokemon(shadow, gauge = 1000)
    pk = Poke.build(:name => "Shuppet", :level => 18)
    pk.define_singleton_method(:shadowPokemon?) { shadow }
    pk.define_singleton_method(:heart_gauge) { gauge }
    pk.define_singleton_method(:max_gauge_size) { 4000 }
    pk
  end

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end
  def tint; t(:perseida_mark_shadow); end

  test "the party panel, the box and the info key say a Shadow Pokemon by its tint, and no other" do
    said = lambda do |pk|
      [PokeAccess::Party.member_line(pk), PokeAccess::Party.member_line(pk, :panel_marks => false, :marks => ["rus"]),
       PokeAccess::Party.pc_line(pk), PokeAccess::Info.pokemon_info(pk)]
    end
    dark, plain = with_profile { [said.call(pokemon(true)), said.call(pokemon(false))] }
    assert dark.all? { |line| line.include?(tint) }, dark.inspect
    assert dark[1].include?("rus")
    refute plain.any? { |line| line.include?(tint) }, plain.inspect
  end

  test "the pause menu's party panel says the tint after the species" do
    menu = PokeAccess::VoltseonMenu
    plain = menu.member(pokemon(true))
    species, rest = plain.split(", ", 2)
    assert_equal [species, tint, rest].join(", "), with_profile { menu.member(pokemon(true)) }
    assert_equal plain, with_profile { menu.member(pokemon(false)) }
  end

  test "the load screen's team says the tint its icons are drawn in" do
    said = with_profile { PokeAccess::LoadPanel.team_line([pokemon(true), pokemon(false)], true) }
    name = PokeAccess::Data.species_name(pokemon(false).species)
    assert_equal t(:load_party, :list => "#{name} #{tint}, #{name}"), said
  end

  # The load screen's corner as the game paints it, after what else the screen painted.
  def paint_load
    PokeAccess::PaintCapture.arm(:dh_load)
    pbDrawTextPositions(nil, [["New Game", 32, 14, :left]])
    pbDrawTextPositions(nil, [["Version: 1.0.18", 380, 8, :left]])
  end

  test "the load screen says its painted version after the save, or alone with none, and nothing where none is painted" do
    save = [["Continue"], true, Struct.new(:name, :party).new("Michael", []), 0, 5]
    none = [["New Game"], false, nil, 0, 5]
    with_profile do
      plain = PokeAccess::LoadPanel.summary(save)
      assert_includes plain, "Michael"
      paint_load
      assert_equal "#{plain}. Version: 1.0.18", PokeAccess::LoadPanel.summary(save)
      paint_load
      assert_equal "Version: 1.0.18", PokeAccess::LoadPanel.summary(none)
      assert_nil PokeAccess::LoadPanel.summary(none)
    end
  end

  # A battler with its own box, which paints the Exp bar.
  def battler(pk, hyper = false)
    b = Struct.new(:pokemon, :hyper) do
      def displayPokemon; pokemon; end
      def inHyperMode?; hyper; end
    end.new(pk, hyper)
    b.instance_variable_set(:@pa_exp_bar, true)
    b.instance_variable_set(:@pa_marks, ["caught"])
    b
  end

  test "in battle a Shadow Pokemon says its tint, Hyper Mode's red and the heart gauge its bar shows, not experience" do
    with_profile do
      assert_equal [tint, "caught"], PokeAccess::Battle.shown_marks(battler(pokemon(true)))
      assert_equal [tint, t(:dbk_mark_hyper), "caught"], PokeAccess::Battle.shown_marks(battler(pokemon(true), true))
      assert_equal ["caught"], PokeAccess::Battle.shown_marks(battler(pokemon(false)))
      assert_equal t(:dh_heart_bar, :n => 25), PokeAccess::Battle.shown_exp(battler(pokemon(true)))
      foe = battler(pokemon(true))
      foe.instance_variable_set(:@pa_exp_bar, false)
      assert_nil PokeAccess::Battle.shown_exp(foe)
    end
  end

  test "the summary's first page says how full the heart gauge's bar is before its sentence" do
    memo = ["The door to its heart is opening wider."]
    with_profile do
      assert_equal "#{t(:dh_heart_bar, :n => 25)}. #{memo[0]}", PokeAccess::Summary.heart_of(pokemon(true), memo)
      assert_nil PokeAccess::Summary.heart_of(pokemon(false), memo)
    end
  end

  TIPS = { :GOOD => { :Title => "Purify Chamber", :Text => "A good setup:", :Image => "tip_PurifyFlowGood" },
           :PLAIN => { :Title => "Traveling", :Text => "By boat." } }

  test "a tutorial card says what its picture shows after its text, and a card with none only its text" do
    own = Settings.const_defined?(:TIP_CARDS_CONFIGURATION) ? Settings::TIP_CARDS_CONFIGURATION : nil
    Settings.send(:remove_const, :TIP_CARDS_CONFIGURATION) if own
    Settings.const_set(:TIP_CARDS_CONFIGURATION, TIPS)
    scene = Object.new
    scene.instance_variable_set(:@tips, [:GOOD, :PLAIN])
    said = with_profile do
      [0, 1].map do |i|
        scene.instance_variable_set(:@index, i)
        PokeAccess.tip_card_text(scene)
      end
    end
    assert said[0].include?(t(:dh_tip_flow_good)), said[0]
    assert_equal PokeAccess.tip_card_text(scene), said[1]
  ensure
    Settings.send(:remove_const, :TIP_CARDS_CONFIGURATION)
    Settings.const_set(:TIP_CARDS_CONFIGURATION, own) if own
  end

  # The town map's scene: the S.S. Columba at (21, 9) under its question mark, whose picture starts two rows above.
  class MapScene
    def initialize; @map = Struct.new(:point).new([[21, 9, "S.S. Columba"], [20, 12, "Light House"]]); end
    def location_shown?(extra); extra[1] == 253; end
  end
  EXTRAS = [[0, 252, 20, 11, "Location_LightHouse", false], [0, 253, 21, 7, "Location_Unclear", false]]

  test "the world map marks as flyable a place never visited, as its icon stands there too" do
    was = $PokemonGlobal
    $PokemonGlobal = Struct.new(:visitedMaps).new([])
    refute PokeAccess::TownMap.visited?([14, 16, 14])
    assert with_profile { PokeAccess::TownMap.visited?([14, 16, 14]) }
  ensure
    $PokemonGlobal = was
  end

  test "a place not reached is said by its question mark, and the picture of a named one adds nothing" do
    scene = MapScene.new
    with_profile do
      map = PokeAccess::DarkHorizonMap
      find = PokeAccess.method(:const_at)
      PokeAccess.define_singleton_method(:const_at) { |path| path == "Settings::REGION_MAP_EXTRAS" ? EXTRAS : find.call(path) }
      assert_equal [t(:dh_map_unreached)], map.marks(scene, 21, 9, ["area"])
      assert_equal [], map.marks(scene, 20, 12, ["area"])
      assert_equal ["area"], map.marks(scene, 20, 11, ["area"])
      assert_equal ["area"], map.marks(scene, 21, 10, ["area"])
    end
  end

  def named(opts)
    page = TestPage.new(:sprite => opts[:sprite].to_s, :direction => opts[:dir] || 2, :pattern => opts[:pattern] || 0,
                        :list => opts[:list] || [])
    TestGameEvent.new(:id => opts[:id] || 5, :name => opts[:name] || "EV005", :pages => [page], :active_page => page)
  end

  def event_name(opts); NAMING.event_name(named(opts)); end
  def call(script); [TestCmd.new(355, [script])]; end
  def common(id); [TestCmd.new(117, [id])]; end

  test "an editor name loses its notes, and one that names nobody leaves the sheet to say who it is" do
    { "Fiona_PostGame" => "Fiona", "Rival_2" => "Rival", "Zac_Repair" => "Zac", "Vending machine 2" => "Vending machine",
      "MirorB" => "Miror B.", "Willi" => "Willie", "DoorWLamp4" => "Door", "Door_Sauerstoffanzeige" => "Door",
      "npcForscher" => "", "Wissenschaftler2" => "", "CipherGrunt3" => "", "NPC_R4" => "", "Guard" => "Guard",
      "Hank" => "Hank", "Ophelia" => "Ophelia" }.each do |name, said|
      assert_equal said, NAMING.own_name(name, "npcBoy1"), name
    end
  end

  test "someone drawn in a prison guard's uniform is not given away" do
    assert_equal "", NAMING.own_name("Patches", "npcPrisonGuard2")
    assert_equal "Patches", NAMING.own_name("Patches", "trcharPatches")
  end

  test "a door whose arrow does not show yet is a locked door among the exits, and one read as a sign stays a sign" do
    shut = lambda do |trigger, sprite|
      page = TestPage.new(:trigger => trigger, :sprite => sprite, :list => [TestCmd.new(101, ["The door is locked."])])
      ev = TestGameEvent.new(:id => 15, :name => "ExitArrow", :pages => [page])
      NAMING.shut_arrow?(ev)
    end
    assert_equal [true, false, false], [shut.call(1, ""), shut.call(0, ""), shut.call(1, "Exitarrow")]
    assert_equal "", NAMING.own_name("ExitArrow", "")
    assert_equal "ExitArrow", NAMING.own_name("ExitArrow", "Exitarrow")
  end

  test "what the tiles draw is named by what it does: healing machine, piers, motorbike, submarine and feeding station" do
    { "pbHealingMachine" => :loc_healing_machine, 'pbPokemonSpot("ReefSpot")' => :dh_ev_pokespot,
      "submarineGallop(true)" => :dh_ev_submarine }.each do |script, key|
      assert_equal t(key), event_name(:list => call(script)), script
    end
    assert_equal t(:dh_ev_pier), event_name(:list => common(71))
    assert_equal t(:dh_ev_motorbike_map), event_name(:list => common(125))
    assert_equal t(:loc_sign_bin), event_name(:list => common(15))
    assert_nil event_name(:list => common(22))
  end

  test "an item on the floor is named by what it gives, not by the name copied on all of them" do
    kings = event_name(:sprite => "SupportChar3", :name => "HeartScale.noshadow", :dir => 6, :pattern => 1,
                       :list => call("pbReceiveItem(:KINGSROCK)"))
    assert_equal t(:loc_object_named, :name => PokeAccess::Data.item_name(:KINGSROCK)), kings
  end

  test "a door's lamp says its colour, a chest whether it is open and a bin that something is in it" do
    lamp = lambda { |pattern| event_name(:sprite => "SupportChar2", :dir => 8, :pattern => pattern, :name => "doorlight1") }
    assert_equal [t(:dh_ev_lamp_red), t(:dh_ev_lamp_green)], [lamp.call(0), lamp.call(1)]
    chest = lambda { |pattern| event_name(:sprite => "ObjectChest", :pattern => pattern, :name => "ItemChest") }
    assert_equal ["#{t(:loc_chest)}, #{t(:loc_container_closed)}", "#{t(:loc_chest)}, #{t(:loc_container_open)}"],
                 [chest.call(0), chest.call(3)]
    full = named(:sprite => "SupportChar2", :pattern => 1, :name => "Bin.noShadow")
    empty = named(:name => "Bin.noShadow")
    assert_equal [t(:loc_sign_bin)] * 2, [NAMING.event_name(full), NAMING.event_name(empty)]
    assert_equal [t(:dh_ev_bin_full), nil], [NAMING.bin_mark(full), NAMING.bin_mark(empty)]
  end

  test "the rival is called by the name the player gave them, and \"Rival\" before that" do
    $game_variables[32] = "Alex"
    assert_equal "Alex", event_name(:sprite => "playerMale", :name => "Rival")
    $game_variables[32] = 0
    assert_equal "Rival", event_name(:sprite => "playerFemale", :name => "EV058")
  end

  test "things and posed Pokemon are no people" do
    %w[SupportChar2 SupportChar13 WindMillSmall Smoke 278_sitting VisualsVehicles].each do |sheet|
      assert_match NAMING::THING_SHEET, sheet
    end
    %w[SupportChar5 npcFiona 278 trcharWes].each { |sheet| refute_match NAMING::THING_SHEET, sheet }
  end
end
