# Keishou's events as its profile names them (games/keishou/naming.rb), over events shaped as its maps' are: what the sheet
# shows rather than the editor's word, no Pokemon given away by what hides it, no bed or scene among the exits, and the
# donuts, the sand, the eye, the speed key, the weather of its map and the Tera Type on the fight menu's button. In a process of its own, since its overrides would
# reach every other test here.
class KeishouNamingGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    module GameData
      class Species
        NAMES = { :MUDBRAY => "Mudbray", :ZACIAN => "Zacian", :FLORGES => "Florges", :SANDSLASH => "Sandslash",
                  :PROBOPASS => "Probopass", :NIDORANfE => "Nidoran F", :BARBARACLE => "Barbaracle" }
        def self.try_get(id); NAMES[id] ? new(id) : nil; end
        def name; NAMES.fetch(@i, "Species#{@i}"); end
      end
    end
    { :KUSA_M => "Kusa Clan Member", :KURAI_M => "Kurai Clan Member", :YOUNGSTER => "Youngster",
      :BIRDKEEPER => "Bird Keeper", :POKEMONRANGER_F => "Pokémon Ranger" }.each do |id, name|
      GameData::TrainerType::NAMES[id] = name
    end

    module WeatherConfig
      WEATHER_IMAGE = { :Rain => "mapRain", :HeavyRain => "mapRain", :Sun => "mapSun" }
      WEATHER_NAMES = { :None => "None", :Rain => "Rain", :HeavyRain => "Heavy rain", :Sun => "Sun" }
    end
    class WeatherSystemData; end

    # The fight menu's step that turns the mechanic's button, which Essentials Deluxe adds.
    class Battle::Scene
      attr_accessor :registered

      def pbFightMenu_RefreshMechanic(_mechanic, _idx, menu); menu.mode = registered ? 2 : 1; end
    end

    # The game's donut maker, which opens the bag: the marks its berries' rows carry then.
    def CraftDonut
      [:CHERIBERRY, :POMEGBERRY, :POTION].map { |id| PokeAccess::Menus.bag_marks(nil, id) }
    end
  RUBY

  PLAY = <<-'RUBY'
    # An event of the game: its editor name, its sheet, the commands of its page ("text" a message, a number a transfer to
    # that map, "=script" a script call) and its trigger.
    def ks(name, sheet = "", commands = [], opts = {})
      list = commands.map do |c|
        if c.is_a?(Integer) then TestCmd.new(201, [0, c, 1, 1, 0, 0])
        elsif c[0, 1] == "=" then TestCmd.new(355, [c[1..-1]])
        else TestCmd.new(101, [c])
        end
      end
      page = TestPage.new(:trigger => opts[:trigger] || 0, :sprite => sheet, :list => list.push(TestCmd.new(0, [])))
      TestGameEvent.new({ :x => 5, :y => 5, :id => 9, :name => name, :pages => [page] }.merge(opts))
    end

    def said(*args); PokeAccess::Locator.target_name(ks(*args)); end
    def exit?(*args); PokeAccess::Locator.in_category?(ks(*args), :exits); end

    $game_map.map_id = 1
    $game_variables[12] = "Akai"
    $game_variables[27] = "Aoi"
    PokeAccess::Locator.define_singleton_method(:map_name) { |id| "Map #{id}" }
    PokeAccess::Data.define_singleton_method(:type_name) { |id| id == :STELLAR ? "Stellar" : id.to_s }

    probe(:pokemon) do
      [said("Tauros", "pkmn_MUDBRAY"), said("Doggo", "pkmn_ZACIAN_1"), said("StellarPokemon", "STELLAR_FLORGES"),
       said("AlolanSandslash", "pkmn_SANDSLASH_1"), said("NidoranfE", "NIDORANfE")]
    end
    probe(:disguised) do
      [said("Probopass", "", ["\\c[7]An old statue is blocking the way..."]), said("Dialga", "HyperspaceHole"),
       said("Barbaracle", "Object ball", ["=pbItemBall(:BARBARACITE)"]),
       said("EV028", "", ["A mysterious empty socket.", "Place Soul Dew"])]
    end
    probe(:clan) do
      [said("Counter", "trchar188", ["\\c[3]Head downstairs for Mei's challenge!"]), said("AkuiMember", "trchar182"),
       said("Mei", "trchar188"), said("Goro", "trchar182"), said("Trainer(4)", "trchar006", ["=pbTrainerBattle(:YOUNGSTER,\"Ben\")"]),
       said("Trainer(3)", "trchar188", ["=TrainerBattle.dx_start([:KUSA_M,\"Umeko\"], {:size => \"2v2\"}, :KUSA_UMEKO)"])]
    end
    probe(:rivals) { [said("Rival1", "trainer_RIVAL1"), said("PN2", "trainer_RIVAL2")] }
    probe(:mothers) do
      $game_map.map_id = 80
      red = said("Blue's Mum", "NPC 31")
      $game_map.map_id = 375
      [red, said("Blue's Mum", "NPC 24")]
    end
    $game_map.map_id = 1
    probe(:unknown) do
      $game_map.map_id = 155
      [said("Chiyoko", "trchar199", [], { :id => 2 }), said("Chiyoko", "trchar199", ["Hello again, young kid!"], { :id => 2 })]
    end
    probe(:introduced) do
      $game_map.map_id = 124
      $game_self_switches = {}
      masao = ks("Masao", "trchar190", ["You better move!"], { :id => 3 })
      before = PokeAccess::Locator.target_name(masao)
      $game_self_switches[[124, 5, "A"]] = true
      after = PokeAccess::Locator.target_name(masao)
      $game_map.map_id = 122
      farmer = ks("Minoru", "trchar132", ["Please, help us find the escaped animals again..."], { :id => 17 })
      [before, after, PokeAccess::Locator.target_name(farmer)]
    end
    $game_map.map_id = 1
    probe(:scene) do
      line = ["\\c[1]Oh, greetings! My name is Nami."]
      [255, 0].map do |opacity|
        ev = ks("Counter(5)", "trchar000", line, { :trigger => 2 })
        ev.define_singleton_method(:opacity) { opacity }
        PokeAccess::KeishouNaming.name(ev)
      end
    end
    probe(:own_words) do
      [said("Trade - Advanced", "NPC 63", ["\\rHey - I'm Aneko! I heard Zigzagoon is looking"]),
       said(" TMMaster", "trchar059_3", ["Welcome, I am the Water Type TM Master! Do you"]),
       said("Relic Stone", "", ["It's the Yuki Shrine."]), said("Masao/Akane", "trchar195"),
       said("EV002", "trchar059_4", ["\\rHey there, young kid! I am the Relic Copper Smith. I use Relic Copper"]),
       said("EV015", "trchar151", ["\\bMy name is Mr. Hyper! I can help you"])]
    end
    probe(:townsfolk) { ["NPC 01", "NPC 01_2", "NPC 32", "trchar132", "NPC 30"].map { |sheet| said("Counter(5)", sheet, ["\\bHi."]) } }
    probe(:spelled) do
      [said("Birdkeeper", "trchar130"), said("PokemonRangerF", "trchar126"), said("Washi", "trchar134"),
       said("EV051", "Object egg", ["You picked up the egg!"])]
    end
    probe(:tagged) do
      $game_map.map_id = 380
      sellers = [said("Gem Seller 4", "trchar058"), said("Gem Seller 2", "trchar058_2", [], { :id => 29 })]
      $game_map.map_id = 1
      sellers.push(said("Mei.", "trchar192"))
    end
    probe(:chests) do
      [said("EV018", "", ["The treasure chest is locked...", "=pbReceiveItem(:MEGASHARD)"]), said("EV018", "CHEST_opened"),
       PokeAccess::Locator.event_category(ks("EV018", "CHEST_opened"))]
    end
    probe(:things) do
      [said("Mushroom", "Object mushroom"), said("Mushroom", "Object mushroom_harvest"), said("Dirt", "Object smooth rock"),
       said("HoneyTree", "Object tree 2"), said("Attack meteor", "", ["Deoxys is reacting"]),
       said("Normal meteor", "", ["Rotom is reacting to the crystal..."])]
    end
    probe(:dens) do
      [2, 4, 6, 8].map do |row|
        den = ks("RaidDen size(2,2)", "Object raid den")
        den.direction = row
        PokeAccess::Locator.target_name(den)
      end
    end
    probe(:signs) { [said("Sign", "", ["Trainer Tips"]), said("Sign", "DoorsBushido2", ["The door is locked."])] }

    bed = ["Do you want to take a nap?", 274]
    probe(:bed) { [said("EV005", "", bed), exit?("EV005", "", bed)] }
    probe(:exits) do
      [exit?("EV016", "", ["???: Sakushi", 1], { :trigger => 2 }), exit?("Counter(1)", "DARKRAI_EYE", [80], { :trigger => 2 }),
       exit?("Exit", "", [5], { :trigger => 1 }), exit?("Warphole", "", [5], { :trigger => 2 })]
    end
    probe(:takes_to) { said("Counter(3)", "trchar188", ["Come with me!", 6], { :trigger => 2 }) }

    probe(:gone) do
      line = ["Notice that our events aren't created by comments."]
      [ks("Trainer(5)", "", line), ks("Trainer(5)", "trchar183", line), ks("Sign", "", line)].map { |e| PokeAccess::Locator.hidden?(e) }
    end

    probe(:locked) do
      list = [TestCmd.new(111, [12, "$bag.quantity(:TMCRAFTINGLENSGOLD)<1"], 0), TestCmd.new(101, ["The door is locked."], 1),
              TestCmd.new(0, [], 1), TestCmd.new(411, [], 0), TestCmd.new(201, [0, 167, 1, 1, 0, 0], 1), TestCmd.new(0, [], 1),
              TestCmd.new(412, [], 0), TestCmd.new(0, [], 0)]
      page = TestPage.new(:trigger => 1, :sprite => "DoorsBushido2", :list => list)
      ev = TestGameEvent.new(:id => 8, :x => 5, :y => 5, :name => "MarketDoor", :pages => [page])
      $bag = Object.new
      have = 0
      $bag.define_singleton_method(:quantity) { |_i| have }
      shut = PokeAccess::Locator.target_name(ev)
      have = 1
      PokeAccess::Locator.clear_verdicts
      [shut, PokeAccess::Locator.target_name(ev)]
    end

    probe(:fireplace) do
      $game_map.map_id = 195
      $game_self_switches = {}
      passage = ks("EV040", "", [278], { :trigger => 1, :id => 40 })
      shut = PokeAccess::Locator.hidden?(passage)
      $game_self_switches[[195, 38, "A"]] = true
      [shut, PokeAccess::Locator.hidden?(passage)]
    end
    $game_map.map_id = 1

    probe(:berries) { [CraftDonut(), PokeAccess::Menus.bag_marks(nil, :CHERIBERRY)] }

    probe(:sand) do
      $PokemonEncounters = Struct.new(:has_sand_encounters?).new(true)
      on = PokeAccess::KeishouSand.wild?(29)
      $PokemonEncounters = Struct.new(:has_sand_encounters?).new(false)
      [on, PokeAccess::KeishouSand.wild?(29), PokeAccess::KeishouSand.wild?(2)]
    end

    probe(:eye) { SpeakCapture.clear; PokeAccess::PictureCues.on_picture("The_Eye", []); SpeakCapture.lines }

    # What a press of the speed key says in a battle: the game steps $GameSpeed inside Input.update.
    probe(:speed) do
      $GameSpeed = 0
      inner = Input.method(:update__access_orig)
      Input.define_singleton_method(:update__access_orig) { |*_a| $GameSpeed += 1; :updated }
      begin
        PokeAccess::Battle.battle_started
        SpeakCapture.clear
        Input.update
        SpeakCapture.lines
      ensure
        PokeAccess::Battle.battle_ended
        Input.define_singleton_method(:update__access_orig, inner)
      end
    end

    probe(:weather) do
      map = Object.new
      def map.pbGetWeatherDetails(x, _y); "Graphics/Pictures/WeatherSystem/Weather/#{['mapRain', 'mapSun', ''][x]}"; end
      [0, 1, 2].map { |x| PokeAccess::RegionMap.square_marks(map, x, 0) }
    end

    # What the fight menu's button says as it is pressed, held and let go, then pressed in a menu opened anew, twice.
    probe(:tera_button) do
      menu = Struct.new(:mode, :battler).new(1, Struct.new(:tera_type).new(:STELLAR))
      scene = Battle::Scene.allocate
      [[2, true], [2, true], [2, false], [1, true], [1, true]].map do |mode, registered|
        menu.mode = mode unless mode == 2
        scene.registered = registered
        SpeakCapture.clear
        scene.pbFightMenu_RefreshMechanic(:tera, 0, menu)
        SpeakCapture.lines
      end
    end

    probe(:markers) { %w[questmain questsupp questopt quest question].map { |k| PokeAccess::KeishouQuestMarks.word(k) } }
  RUBY

  profile "keishou", WORLD, PLAY, "gamedata"

  test "a Pokemon is said by the species its sheet draws, whatever its editor name, a Stellar one with its type" do
    assert_equal ["Mudbray", "Zacian", "Florges, Stellar", "Alolan Sandslash", "Nidoran F"], played(:pokemon)
  end

  test "a statue, a hole in space and a ball on the floor do not say the Pokemon their editor name does, and a socket is one" do
    statue, hole, ball, socket = played(:disguised)
    assert_equal [t(:ks_old_statue), t(:ks_hyperspace_hole), t(:ks_empty_socket)], [statue, hole, socket]
    refute_includes ball, "Barbaracle"
  end

  test "a clan member is said by the class of its sheet, one of the numbered eight by name and a trainer as the core does" do
    assert_equal ["Kusa Clan Member", "Kurai Clan Member", "Kusa Clan Member", "Goro", "Youngster", "Kusa Clan Member"], played(:clan)
  end

  test "the rivals and their mothers go by the names the player gave" do
    assert_equal ["Akai", "Aoi"], played(:rivals)
    assert_equal [t(:ks_mother_of, :name => "Akai"), t(:ks_mother_of, :name => "Aoi")], played(:mothers)
  end

  test "someone seen before their scene is a person, and goes by their name once they have given it" do
    assert_equal [t(:loc_person), "Chiyoko"], played(:unknown)
  end

  test "Masao and the farmer, who speak before it, are nobody by name until the scene where they say theirs" do
    assert_equal [t(:loc_person), "Masao", t(:loc_person)], played(:introduced)
  end

  test "what starts a scene, which shows nobody, does not tell who is about to come" do
    assert_equal ["Nami", nil], played(:scene)
  end

  test "traders, masters, smiths and shrines are said as their own lines call them, and Akane by the sheet" do
    assert_equal ["Aneko", "Water Type TM Master", "Yuki Shrine", "Akane", "Relic Copper Smith", "Mr. Hyper"], played(:own_words)
  end

  test "someone nobody names goes by what their sheet of townsfolk draws, and stays a person where it leaves it in doubt" do
    assert_equal [t(:loc_look_guard), t(:loc_look_guard), t(:loc_look_woman), t(:loc_look_man), t(:loc_person)], played(:townsfolk)
  end

  test "a class the editor wrote in one word is said as the game writes it, and an egg on the ground as one" do
    assert_equal ["Bird Keeper", "Pokémon Ranger", "Washi", t(:pty_egg)], played(:spelled)
  end

  test "a gem seller goes without the editor's number, and the one who buys as what she says she is" do
    assert_equal ["Gem Seller", "Gem Buyer", "Mei"], played(:tagged)
  end

  test "a treasure chest is one, shut or open, and never says what it holds" do
    shut, open, kind = played(:chests)
    assert_equal ["#{t(:loc_chest)}, #{t(:loc_container_closed)}", "#{t(:loc_chest)}, #{t(:loc_container_open)}"], [shut, open]
    assert_equal :objects, kind
  end

  test "the things of the fields are said in the mod's language, a picked mushroom apart" do
    assert_equal [t(:ks_mushroom), t(:ks_mushroom_picked), t(:ks_sandy_rock), t(:ks_honey_tree), t(:ks_meteor),
                  t(:ks_crystal)], played(:things)
  end

  test "a raid den says the beam drawn over it, or that it is empty" do
    beams = [:ks_den_empty, :ks_den_red, :ks_den_blue, :ks_den_purple]
    assert_equal beams.map { |k| "#{t(:ks_raid_den)}, #{t(k)}" }, played(:dens)
  end

  test "a sign is a sign, and one drawn as a door that is locked a locked door" do
    assert_equal [t(:loc_sign), t(:loc_sign_locked)], played(:signs)
  end

  test "a bed is a bed and no exit to the dream a nap may bring" do
    assert_equal [t(:ks_bed), false], played(:bed)
  end

  test "a scene that moves the player on their own map and Darkrai's eyes are no exits; stairs and warp holes are" do
    assert_equal [false, false, true, true], played(:exits)
  end

  test "someone who takes the player elsewhere still says where" do
    assert_equal "Kusa Clan Member, #{t(:loc_takes_to, :map => 'Map 6')}", played(:takes_to)
  end

  test "a trainer who has left after the battle is not offered; one who stands there and a sign are" do
    assert_equal [true, false, false], played(:gone)
  end

  test "a market's door says it is shut until the player carries what opens it" do
    assert_equal t(:loc_locked_exit_to, :map => "Map 167"), played(:locked)[0]
    assert_equal t(:loc_exit_to, :map => "Map 167"), played(:locked)[1]
  end

  test "the passage behind Keisatsu Castle's fireplace is listed once the fire is out" do
    assert_equal [true, false], played(:fireplace)
  end

  test "a berry's row says its flavours while a donut is being made, and only then" do
    baking, after = played(:berries)
    cheri = [:ks_berry_flavors, { :main => t(:bdx_fl_spicy), :second => t(:ks_fl_salty) }]
    assert_equal [[cheri], [[:ks_berry_flavor, { :main => t(:ks_fl_fresh) }]], []], baking
    assert_equal [], after
  end

  test "the sand counts as grass where it has encounters" do
    assert_equal [true, false, false], played(:sand)
  end

  test "Darkrai's eye is said as it fills the screen" do
    assert_equal [t(:ks_pic_eye)], played(:eye)
  end

  test "the speed key says the new speed in a battle too" do
    assert_equal [t(:turbo_speed, :n => "2")], played(:speed)
  end

  test "the region map's square says the weather whose icon it draws, and nothing where it draws none" do
    assert_equal [[t(:lws_map_weather, :name => "Rain")], [t(:lws_map_weather, :name => "Sun")], []], played(:weather)
  end

  test "the Terastallize button pressed says the Tera Type its picture takes, once" do
    said = [t(:ss2_adv_tera, :t => "Stellar")]
    assert_equal [said, [], [], said, said], played(:tera_button)
  end

  test "each kind of quest marker is told apart, as their colours do" do
    assert_equal [t(:ks_quest_main), t(:ks_quest_supp), t(:ks_quest_opt), t(:evind_quest), nil], played(:markers)
  end
end
