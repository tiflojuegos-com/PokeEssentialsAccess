require File.expand_path("../../support/profile_process", File.dirname(__FILE__))

# Rejuvenation's profile loaded whole in a process of its own: who and what its events are said as, over the editor's
# names and sheets the game's maps carry.
class RejuvenationNamingTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder")
  RUBY

  PLAY = <<-'RUBY'
    SPECIES = { :TAILLOW => "Taillow", :STARYU => "Staryu", :DELPHOX => "Delphox", :KECLEON => "Kecleon", :TOGEPI => "Togepi",
                :ZOROARK => "Zoroark" }
    PokeAccess::Locator.define_singleton_method(:species_key) { |n| SPECIES.key?(n.to_sym) ? n.to_sym : nil }
    PokeAccess::Data.define_singleton_method(:species_name) { |id| SPECIES[id] }
    PokeAccess::Data.define_singleton_method(:type_name) { |t| t.to_s.capitalize }
    TITLES = { :HIKER => "Hiker", :LASS => "Enthusiast", :SCIENTIST => "Scientist", :XENGRUNT_F => "Team Xen", :RENEGADEF => "Pyriah" }
    PokeAccess::Data.define_singleton_method(:trainer_type_name) { |id| TITLES[id] }

    PokeAccess::Config.language = :es

    def someone(name, sheet, opts = {})
      text = [opts[:says]].flatten.compact.map { |line| TestCmd.new(101, [line]) }
      page = TestPage.new(:trigger => opts[:trigger] || 0, :sprite => sheet, :direction => opts[:dir] || 2, :pattern => opts[:pattern] || 0,
                          :list => text.push(TestCmd.new(0, [])))
      ev = TestGameEvent.new(:id => 9, :x => 5, :y => 5, :name => name, :pages => [page], :active_page => page)
      ev.define_singleton_method(:direction) { opts[:dir] || 2 }
      ev.define_singleton_method(:pattern) { opts[:pattern] || 0 }
      $game_map.map_id = opts[:map] || 13
      $game_map.events.clear
      $game_map.events[9] = ev
      World.next_frame
      PokeAccess::Locator.clear_verdicts
      ev
    end

    def called(*args); PokeAccess::Locator.target_name(someone(*args)); end

    probe(:long_sheets) do
      [["Eri", "NPC_ErinChild_1"], ["EV004", "npc_erinalt"], ["EV082", "Storm9_Nym13"], ["EV083", "storm9_Nym_Queen_3_1"]].map { |name, sheet| called(name, sheet) }
    end

    # A chest of two pages, shut and then open by its self switch, the live one as opened says.
    def chest_called(opened)
      $game_map.map_id = 507
      gift = [TestCmd.new(355, ["Kernel.pbItemBall(:POTION)"]), TestCmd.new(0, [])]
      pages = [TestPage.new(:trigger => 0, :sprite => "object_chest", :pattern => 0, :list => gift),
               TestPage.new(:trigger => 0, :sprite => "object_chest", :pattern => 2, :list => [TestCmd.new(0, [])],
                            :condition => { :self_switch_valid => true, :self_switch_ch => "A" })]
      ev = TestGameEvent.new(:id => 9, :x => 5, :y => 5, :name => "Chest", :pages => pages, :active_page => pages[opened ? 1 : 0])
      $game_map.events.clear
      $game_map.events[9] = ev
      World.next_frame
      PokeAccess::Caches.reset_all
      PokeAccess::Locator.target_name(ev)
    end
    probe(:chests) { [chest_called(false), chest_called(true)] }

    probe(:cast) do
      [called("Melia Dupe", "NPC 30_1"), called("EV012", "trchar115_3"), called("Reina No Milf", "trchar100"),
       called("Aelita/Ren", "trchar002_1"), called("EV004", "trchar002 (2)")]
    end
    probe(:notes) do
      [called("Ven Passed Out", "DespairFriends_14"), called("Grunt L1", "trchar056"), called("Woman top left", "trchar048"),
       called("Karrina 2", "trchar009"), called("dead npc", "DespairFriends_11"), called("guy 2", "trchar013 (2)"),
       called("SEC", "SecSystem_3")]
    end
    probe(:strangers) do
      [called("Kieran", "trchar125", :says => "???: ..."), called("???", "trchar125"), called("Nim", "Nim", :map => 184),
       called("Nim", "Nim", :map => 285), called("Ren", "trchar002", :says => "REN: Hey!")]
    end
    probe(:pokemon) do
      [called("Clamperl", "pkmn_Staryu"), called("EV001", "pkmn_tailow"), called("Delpha 2", "pkmn_delphox"),
       called("Chest", "pkmn_kecleon"), called("Hapi", "pkmn_togepi", :says => "HAPI: Toge!")]
    end
    probe(:counterparts) do
      [called("M2", "VMeliaRed_10_2", :says => "M2: ...*Cough*!"), called("Erin", "VMeliaRed_6", :says => "M2: Hope you don't mind."),
       called("Melia", "VMeliaRed_6", :says => "MELIA: Hi!"), called("M2 last", "VMeliaRed_16_1"), called("EV021", "VMeliaRed_10_3"),
       called("m8 LAST", "NPC_M8_3"), called("M2 duel", "NPC_Final_M2_4"), called("Maria Up", "NPC_Final_M2")]
    end
    probe(:posing) { called("BM", "VMeliaRed_10_2", :says => ["REN: Melia.", "MELIA: Ohmigosh, Ren!"]) }
    probe(:developers) do
      [called("Cass", "trchar227", :map => 264, :says => "CASS: Okay, what broke today..."), called("Nym", "NPC_Dev_Nym", :map => 264),
       called("Cass", "trchar227", :map => 13)]
    end
    probe(:typed_with_caps) do
      [called("gUY", "trchar005"), called("aYUNA", "trchar261_2"), called("[a]Nastasia ", "trchar208_5"), called("sTUDENT JUMP", "trchar147_1")]
    end
    probe(:borrowed) do
      [called("Venam", "trchar055_3", :says => "RIMA: My name is Rima."), called("Venam", "trchar002_run", :says => "REN: Ah, freedom."),
       called("Venam", "trchar055_3", :says => "RIMA: Listen!", :trigger => 1), called("Venam", "trchar055_3", :says => "VENAM: Hey."),
       called("Venam", "trchar055_3")]
    end
    probe(:townsfolk) { [called("EV038", "trchar072Dark"), called("EV001", "NPC 11 Dark"), called("Grunty", "trchar270")] }
    probe(:machines) { [called("Superboss", "mchn_tailow"), called("Time Diamond Fake", "Object_TimeDiamond")] }
    probe(:given_away) { [called("Ghost", "trchar035", :says => "JED: My name is Jed."), called("Master Key Chest", "object_chest_1")] }
    probe(:removed_maps) do
      info = Struct.new(:name)
      PokeAccess::Locator.instance_variable_set(:@mapinfos, 548 => info.new("REMOVED"), 556 => info.new("G.C. Plaza"))
      [548, 556].map do |dest|
        ev = someone("EV026", "", :map => 553, :trigger => 1)
        PokeAccess.ivar(ev, :@list).unshift(TestCmd.new(201, [0, dest, 5, 5, 0, 0]))
        PokeAccess::Locator.clear_verdicts
        PokeAccess::Locator.target_name(ev)
      end
    end
    probe(:looker) do
      [called("Looker", "trchar264", :map => 494, :says => "\\sh\\c[7]LOOKER: Un disastro!"), called("Looker", "trchar264", :map => 494)]
    end
    probe(:hair) do
      knot = "The hair seems knotted here."
      [[called("hairbottom", "NPC_M13_1", :map => 675, :says => knot), PokeAccess::Locator.event_category($game_map.events[9])],
       [called("EV059", "", :map => 675, :says => knot), PokeAccess::Locator.event_category($game_map.events[9])]]
    end
    probe(:hiker) do
      [called("Zoroark", "trchar026", :says => "HIKER: Aw darn..."), called("Zoroark", "trchar026"), called("Zoroark", "pkmn_zoroark")]
    end
    probe(:crowd) do
      [["EV050", "trchar021"], ["EV019", "trchar235"], ["Trainer(3)", "trchar057"], ["EV028", "trchar021 (2)"], ["EV011", "NPC 11"],
       ["EV012", "NPC 22"], ["EV013", "trchar022"], ["Trainer(4)", "trchar270_2"]].map { |name, sheet| called(name, sheet) }
    end
    probe(:crowd_speaking) { [called("EV050", "trchar021", :says => "LUCA: Hi!"), called("EV051", "trchar014", :says => "???: Go away.")] }
    probe(:way_back) do
      had = $PokemonGlobal
      $PokemonGlobal = Struct.new(:pokecenterMapId).new(53)
      PokeAccess::Locator.script_transfer_dest("$game_temp.player_new_map_id=$PokemonGlobal.pokecenterMapId")
    ensure
      $PokemonGlobal = had
    end
    probe(:doors) do
      [called("EV014", "TimeGearDoor1", :trigger => 3, :says => "CRESCENT: Perfect."), called("EV014", "lightdoor", :trigger => 3, :says => "V: It's time."),
       called("EV064", "anim_whirlwindsmall")]
    end
    probe(:eight_bits) do
      [called("EV099", "@LiCe_5", :trigger => 3, :says => "NARRATOR: QUEEN ANGELICA is so"), called("Allen/Alice 1", "@LiCe"), called("EV002", "@LiCe_3"),
       PokeAccess::Locator.target_name(someone("EV100", "@LiCe", :map => 671, :says => "HOODED GIRL: Focus!").tap { |ev| $game_map.events[100] = ev; ev.id = 100 })]
    end
    probe(:armour) do
      [called("Aevis Armor", "Arc_Player_Full_5"), called("Starting Event", "Arc_Player_Full_16", :trigger => 3, :says => "CASSANDRA: Something"),
       called("Antasma", "Arc_Player_Full_5", :says => "???: My name is Antasma..."), called("Antasma", "Arc_Player_Full_5", :says => "ANTASMA: You have returned..."),
       called("Melia Sword", "Arc_Player_Full_19")]
    end
    probe(:doubles) { [called("arc dupe", "playerarc_animated_aevis"), called("Arc final", "Arc_Player_Full")] }
    probe(:things) do
      [called("smoke but it's for fucked up situations", "object_smoke"), called("EV119", "object_missingposter"),
       called("mimic cache", "object_chest_3"), called("cache", "object_chest_3"), called("Raikou", "object_encounters"),
       called("A-Exeggutor", "Object_FakeTree"), called("The Real Beth", "object_blackshardore")]
    end
    probe(:notes_on_things) do
      [called("final trash", ""), called("Time Diamond Real", "Object_TimeDiamond"), called("Bed dupe E", "object_sheridanbed")]
    end
    probe(:named_things) { [called("Bus Sign", "object_busstop"), called("Red Key", "Object ball"), called("EV085", "Object ball")] }
    probe(:locked) do
      [called("EV019", "", :says => "Locked."), called("EV014", "", :says => "Apartment 1A.")]
    end
    probe(:signs) do
      [called("Door 2", "object_typebeacons_5", :dir => 2, :pattern => 1), called("Door 3", "object_typebeacons_3", :dir => 8, :pattern => 3),
       called("Door 1", "object_typebeacons_4", :dir => 4, :pattern => 0), called("Boss insignia", "object_typebeacons_4", :dir => 4, :pattern => 3)]
    end
    probe(:kinds) do
      [PokeAccess::Locator.event_category(someone("light", "streetlights_1")),
       PokeAccess::Locator.event_category(someone("EV023", "object_riot")),
       PokeAccess::Locator.event_category(someone("Ren", "trchar002"))]
    end
  RUBY

  profile "rejuvenation", WORLD, PLAY

  test "the profile loads whole" do
    assert_equal [], played(:load_errors)
  end

  test "someone on a character's own sheet is said by that character, whatever the editor wrote" do
    assert_equal ["Melia", "Flora", "Reina", "Ren", t(:loc_person)], played(:cast)
  end

  test "an editor name is said less its notes, and one that names nobody not at all" do
    assert_equal ["Venam", "Grunt", "Woman", "Karrina", t(:loc_person), "Guy", "SEC"], played(:notes)
  end

  test "Melia's counterparts are said by the number the game labels them with, over the sheet they share with her" do
    assert_equal %w[M2 M2 Melia M2 M2 M8 M2 Maria], played(:counterparts)
  end

  test "M2 is not given away while she passes for Melia" do
    assert_equal "Melia", played(:posing)
  end

  test "the developers go by their own short names, which elsewhere are a character's" do
    assert_equal %w[Cass Nym Cassandra], played(:developers)
  end

  test "a name typed under caps lock or behind a tag is mended before its words are parted" do
    assert_equal %w[Guy Ayuna Nastasia Student], played(:typed_with_caps)
  end

  test "someone the editor calls after a Pokemon is said as their own lines call them, or by their sheet" do
    assert_equal %w[Hiker Hiker Zoroark], played(:hiker)
  end

  test "someone with no name goes by the class their sheet fights as or by what it draws, or as a person where it is in doubt" do
    assert_equal ["Enthusiast", "Scientist", "Team Xen", t(:loc_look_woman), t(:loc_look_old_woman), t(:loc_look_woman), t(:loc_person),
                  "Pyriah"], played(:crowd)
  end

  test "the name in their own line goes before the sheet, which is all there is of one who hides it" do
    assert_equal ["Luca", t(:loc_look_man)], played(:crowd_speaking)
  end

  test "the way back from the Edge of My World leads to the last Pokemon Centre" do
    assert_equal [53, nil, nil], played(:way_back)
  end

  test "the tufts of hair to cut are things, whether a sheet or the map's tiles draw them" do
    assert_equal [["Mechón de pelo", :objects]] * 2, played(:hair)
  end

  test "a door whose scene opens with somebody's line is a door, and a whirlwind no person" do
    assert_equal %w[Puerta Puerta Remolino], played(:doors)
  end

  test "the eight-bit sheets are said by who they draw" do
    assert_equal ["Angelica", "Alice", "Guard", "Hooded Girl"], played(:eight_bits)
  end

  test "the armoured figure is said as drawn, whoever wears it, unless it speaks under a name to the player" do
    armour = "Figura con armadura"
    assert_equal [armour, armour, armour, "Antasma", "Melia"], played(:armour)
  end

  test "whoever wears another's editor name and none of their sheets goes by the name they speak under when talked to" do
    assert_equal %w[Rima Ren Venam Venam Venam], played(:borrowed)
  end

  test "the townsfolk's darker sheets are people, not a word of their file name" do
    assert_equal [t(:loc_person), t(:loc_person), "Grunt"], played(:townsfolk)
  end

  test "a machine in a Pokemon's shape is said by it, and a copy never as a fake" do
    assert_equal ["Taillow", "Time Diamond"], played(:machines)
  end

  test "a grunt's spirit goes by the name it gives, and a chest does not give away what is inside" do
    assert_equal ["Jed", t(:loc_chest)], played(:given_away)
  end

  test "Erin and Storm-Nym go by the sheets that carry their name with a bar in it, whatever the pose" do
    assert_equal ["Erin", "Erin", "Storm-Nym", "Storm-Nym"], played(:long_sheets)
  end

  test "a chest that opens says whether it is closed or open" do
    assert_equal [:loc_container_closed, :loc_container_open].map { |k| "#{t(:loc_chest)}, #{t(k)}" }, played(:chests)
  end

  test "a door to a map taken out of the story is an exit, with no name for where it leads" do
    assert_equal [t(:loc_exit), t(:loc_exit_to, :map => "G.C. Plaza")], played(:removed_maps)
  end

  test "a stranger whose line opens with the name is called by it" do
    assert_equal ["Looker", t(:msg_speaker_unknown)], played(:looker)
  end

  test "whoever the game still calls ??? is unknown, by their own lines, the editor's name or the map" do
    assert_equal [t(:msg_speaker_unknown), t(:msg_speaker_unknown), t(:msg_speaker_unknown), "Nim", "Ren"], played(:strangers)
  end

  test "a Pokemon is said by the species drawn, or by the name it goes by" do
    assert_equal ["Staryu", "Taillow", "Delpha", "Kecleon", "Hapi"], played(:pokemon)
  end

  test "the player's doubles and the armoured figure are said as such" do
    assert_equal [t(:rjn_player_double), t(:rjn_armoured)], played(:doubles)
  end

  test "things are said by what they draw, with no note nor what they hide" do
    assert_equal [:rjn_smoke, :rjn_missing_poster, :loc_chest, :loc_chest, :rjn_encounter, :rjn_palm, :rjn_black_shard_ore].map { |k| t(k) },
                 played(:things)
    assert_equal ["Bus Sign", "Red Key", t(:rjn_poke_ball)], played(:named_things)
  end

  test "a thing's name loses the notes that tell it from its copies" do
    assert_equal ["trash", "Time Diamond", t(:rjn_bed)], played(:notes_on_things)
  end

  test "an unseen door that says it is shut is a locked door, and a plate beside it a sign" do
    assert_equal [t(:loc_sign_locked), t(:loc_sign)], played(:locked)
  end

  test "a tower's door sign tells the types or the reward its icons draw" do
    assert_equal [t(:rjn_sign, :what => "Poison, Fire, Dark"), t(:rjn_sign, :what => "Dragon"),
                  t(:rjn_sign, :what => t(:rjn_sign_tokens)), t(:rjn_sign, :what => t(:rjn_sign_boss))], played(:signs)
  end

  test "lights are filed as objects, and protesters and characters as people" do
    assert_equal [:objects, :people, :people], played(:kinds)
  end
end
