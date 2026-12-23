# The Sevii profile loaded whole: the names of its events, which the editor calls "tree", "pokeball" or by who is in
# disguise; the colours of its quest log; and its Safari Zone's HUD. In a process of its own, since its overrides would
# reach every other test here.
class SeviiProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    module PBTrainers
      NAMES = { 5 => "Hiker", 20 => "Lady", 56 => "Team Rocket", 87 => "Arceus", 24 => "Ninja Boy" }
      { :LADY => 20, :TEAMROCKET_M => 56, :ACOLYTE => 87, :NINJABOY => 24 }.each { |k, v| const_set(k, v) }
      def self.getName(id); NAMES[id]; end
    end

    # 0252_Safari Zone HUD.rb, built as the game starts (0157_PBattle_Safari.rb).
    class SafariHUD; def initialize(balls, steps); @balls = balls; @steps = steps; end; end
    SafariGame = Struct.new(:ballcount, :steps) { def inProgress?; true; end }
    def pbSafariState; $sv_safari; end
  RUBY

  PLAY = <<-'RUBY'
    SCRIPT = 355
    BRANCH = 111

    # The locator's name and category for an event of the given editor name and sheet running the commands given.
    def locate(name, sheet, list = [], opts = {})
      frame = opts[:frame] || [2, 0]
      page = TestPage.new(:sprite => sheet, :direction => frame[0], :pattern => frame[1], :trigger => opts[:trigger] || 0,
                          :list => list.map { |c, *a| TestCmd.new(c, a) })
      ev = TestGameEvent.new(:id => opts[:id] || 7, :name => name, :x => 3, :y => 3, :pages => [page])
      ev.direction = frame[0]
      ev.define_singleton_method(:pattern) { frame[1] }
      $game_map.map_id = opts[:map] || 29
      $game_map.events.clear
      $game_map.events[ev.id] = ev
      PokeAccess::Locator.clear_verdicts
      World.next_frame
      cat = [:people, :objects, :signs, :extras].find { |c| PokeAccess::Locator.in_category?(ev, c) }
      [PokeAccess::Locator.target_name(ev), cat, PokeAccess::Locator.hidden?(ev)]
    end

    def gift(item); [BRANCH, 12, "Kernel.pbReceiveItem(:#{item})"]; end
    def talk(line); [101, line]; end

    probe(:trees) do
      [locate("tree", "Steam"), locate("tree", "torch2"), locate("tree", "Elite4"),
       locate("tree", "", [talk("It's full of Pokémon books!")]), locate("tree", "", [[SCRIPT, "pbPokeCenterPC"]]),
       locate("tree", "", [[SCRIPT, "pbShowMap"]]), locate("tree", "HGSS_093", [[BRANCH, 12, "Kernel.pbCut"]])]
    end
    probe(:tree_gates) do
      ["Steam", "HGSS_093"].map do |sheet|
        page = TestPage.new(:sprite => sheet, :list => sheet == "Steam" ? [] : [TestCmd.new(BRANCH, [12, "Kernel.pbCut"])])
        PokeAccess::Locator.fieldmove_label(TestGameEvent.new(:name => "tree", :pages => [page]))
      end
    end
    probe(:pickups) do
      [locate("pokeball", "HGSS_094", [gift(:REPEL)]), locate("tree", "Mega Stone", [gift(:REPEL)]),
       locate("pokeball", "HGSS_094", [talk("It's empty.")])]
    end
    # Map 99: EV4 hands over an item and EV3 is an Electrode, gone from sight once fought.
    probe(:trap_balls) do
      trap = [[SCRIPT, "$PokemonGlobal.nextBattleBack=\"CaveDark\""], [SCRIPT, "pbWildBattle(:ELECTRODE,55)"]]
      both = lambda do
        [locate("pokeball", "HGSS_094", [gift(:REPEL)], :map => 99, :id => 4)[0],
         locate("pokeball", "HGSS_094", trap, :map => 99, :id => 3)[0]]
      end
      heard = [both.call]
      PokeAccess::Config.name_items = false
      heard.push(both.call)
      PokeAccess::Config.name_items = true
      PokeAccess::Config.puzzle_assist = true
      heard.push(both.call)
      locate("pokeball", "", trap, :map => 99, :id => 3)
      heard.push(PokeAccess::Puzzles.category_targets.map { |target| target.name })
      PokeAccess::Config.puzzle_assist = false
      heard
    end
    # The sheet's first column is the ramp, by the maps' own events or on any other; the third of its second row, a hole.
    probe(:ramps) do
      [locate("tree", "bike_slide", [], :map => 409, :id => 1), locate("tree", "bike_slide", [], :map => 409, :id => 2),
       locate("tree", "bike_slide"), locate("tree", "bike_slide", [], :frame => [4, 2])]
    end
    probe(:ramp_hint) do
      locate("tree", "bike_slide", [], :map => 409, :id => 1)
      $game_player.x = 3
      $game_player.y = 4
      PokeAccess::Config.puzzle_assist = true
      hint = PokeAccess::Info.map_text
      PokeAccess::Config.puzzle_assist = false
      hint
    end
    probe(:doors) do
      key = talk("You need a Card Key to open the door.")
      rows = [locate("tree", "doors12", [key]), locate("tree", "doors5"), locate("door", "doors_dotted_hole"),
              locate("EV023", "door_unown", [[SCRIPT, "pbTilePuzzle(2,\"Unown\")"]]),
              locate("tree", "doors12", [talk("The door is locked.")])]
      shut = locate("tree", "doors12", [key]) && PokeAccess::Locator.in_category?($game_map.events[7], :exits)
      [rows, shut, locate("tree", "doors12", [key, [201, 0, 99, 3, 3, 8, 0]])[0]]
    end
    probe(:disguises) do
      [locate("Petrel", "HGSS_187"), locate("Petrel", "HGSS_244"), locate("Petrel", "HGSS_028"),
       locate("Looker", "HGSS_159"), locate("Mr. Briney", "278"), locate("Peeko", "Mr. Briney"),
       locate("Trainer(4)", "Ninja Boy_Tree Disguise", [[BRANCH, 12, "pbTrainerBattle(PBTrainers::NINJABOY,\"Jaiden\")"]],
              :trigger => 2)]
    end
    probe(:watching) do
      ["Ninja Boy_Tree Disguise", "Ninja Boy"].map do |sheet|
        locate("Trainer(4)", sheet, [[BRANCH, 12, "pbTrainerBattle(PBTrainers::NINJABOY,\"Jaiden\")"]], :trigger => 2)
        PokeAccess::Locator.sight_role($game_map.events[7])
      end
    end
    probe(:casts) do
      [locate("Crobat/Archie", "Team Aqua Boss Archie"), locate("Lyra/Gold", "trchar000"),
       locate("Villain", "Team Skull Boss Guzma"), locate("Statue/noShadow/", "Steven STONE")]
    end
    probe(:clothes) do
      [locate("EV005", "HGSS_035"), locate("grunt8", "HGSS_174"), locate("EV011", "HGSS_174", [talk("Grunt: You!")]),
       locate("EV007", "HGSS_035", [talk("Rydel: Hello.")]), locate("RB 1", "HGSS_174"), locate("officer", "HGSS_037"),
       locate("Trainer(2)", "Arceus Acolyte", [[BRANCH, 12, "pbTrainerBattle(PBTrainers::ACOLYTE,\"Acolyte\")"]])]
    end
    probe(:placed) do
      [locate("tree", "", [talk("Here lies Mr. Fuji...")], :map => 150, :id => 10)[0],
       locate("EV004", "", [talk("The stone is engraved.")], :map => 357, :id => 4)[0],
       locate("EV012", "HGSS_160", [], :map => 524, :id => 12)[0], locate("EV001", "triangle5")[0]]
    end
    probe(:named_trainer) do
      locate("Trainer(3)", "Elite Four Drake", [[BRANCH, 12, "pbTrainerBattle(PBTrainers::LADY,\"Selphy\")"]], :trigger => 2)[0]
    end
    probe(:balls) do
      ["HGSS_094", "Mega Stone", "Steam"].map do |sheet|
        locate("tree", sheet, [gift(:REPEL)])
        PokeAccess::Locator.item_ball?($game_map.events[7])
      end
    end
    probe(:shared_sheets) do
      [locate("EV020", "Pokemon 03", [talk("It's a Jigglypuff doll.")], :frame => [2, 1]),
       locate("EV017", "Pokemon_Torchic"), locate("EV044", "Pokemon_Various3", [], :map => 409, :id => 44),
       locate("Red Orb", "Orbs", [], :frame => [2, 2]), locate("Red Orb", "Orbs")]
    end
    probe(:spots) do
      [locate("EV003", "", [[117, 21]]), locate("EV014", "", [[SCRIPT, "Wheel(0,100,0,true,true)"]]),
       locate("Slot Machine 9", "", [[SCRIPT, "pbSlotMachine"]]), locate("EV009", "", [[SCRIPT, "pbBrailleMessage(\"ICE\")"]])]
    end
    probe(:lines) do
      ["It's where you insert the password to unlock the door.", "This vase looks expensive...",
       "It's a machine to heal Pokémon.", "It's an Ultra Ball.\\nInside is a stolen Pokémon.",
       "There are lots and lots of stolen Pokémon.", "(It's a painting of the world map.)", "Somebody's notes."].map do |line|
        locate("tree", "", [talk(line)])[0]
      end + [locate("Mining Wall", "", [[SCRIPT, "pbMiningGame"]])[0]]
    end
    probe(:named_lines) do
      ["It's a Fearow doll.", "It's Samurai Sei-Une's trusty sidekick and best friend, a radio.",
       "It's a beautiful green scenery.", "There's a book titled \"The Path of the Safari Zone\".\\nRead it?",
       "The secret switch on this wall has already been pressed.", "The passage is sealed off.\\nIt's impossible to go through.",
       "A squeaky-clean sink!\\nMom loves having it clean.", "The warp tile has already been activated."].map do |line|
        locate("tree", "", [talk(line)])[0]
      end + [locate("EV037", "", [talk("???: So, you found us...")], :id => 37, :map => 422)[0],
             locate("EV031", "", [[SCRIPT, "pbDrakeBook"]])[0], locate("EV002", "", [[SCRIPT, "pbDrawer(0)"]])[0]]
    end
    probe(:nothing) { locate("HiddenItem", "", [talk("There's nothing here...")])[2] }

    probe(:quest_colours) do
      quest = Struct.new(:color)
      shade = Struct.new(:red, :green, :blue)
      [[255, 255, 255], [255, 160, 50], [226, 104, 250], [35, 203, 255], [18, 235, 170], [197, 252, 70]].map do |rgb|
        PokeAccess::Quests.color_mark(quest.new(shade.new(*rgb)))
      end
    end
    probe(:safari) do
      $sv_safari = SafariGame.new(30, 500)
      said { SafariHUD.new(30, 500) }
    end
  RUBY

  profile "sevii", WORLD, PLAY

  test "an event named tree is what its sheet or its script shows, and a tree only when it is cut down" do
    assert_equal [[t(:sv_ev_steam), :objects, false], [t(:rea_ev_torch), :objects, false],
                  [t(:loc_sign_locked), :objects, false], [t(:loc_sign_shelf), :signs, false], [t(:loc_pc), nil],
                  [t(:rea_ev_town_map), :extras, false], [t(:loc_cut_tree), :objects, false]],
                 played(:trees).map { |row| row[0] == t(:loc_pc) ? [row[0], nil] : row }
    assert_equal [nil, :loc_cut_tree], played(:tree_gates)
  end

  test "a ball or a sparkle on the ground is the item its script hands over, one with no item a Poke Ball" do
    assert_equal [["Objeto, Repel", :objects, false], ["Objeto, Repel", :objects, false], [t(:rel_item_ball), :objects, false]],
                 played(:pickups)
  end

  test "a ball that is an Electrode sounds as one whose item is not told, and is told apart by the assist alone" do
    told, untold, assisted, gone = played(:trap_balls)
    assert_equal ["Objeto, Repel", "objeto"], told
    assert_equal %w[objeto objeto], untold
    assert_equal ["Objeto, Repel", "Electrode disfrazado de objeto"], assisted
    assert_equal [], gone
  end

  test "the sheet of the bicycle ramps says a ramp or a hole by the frame it shows, and Route 119 tells how a ramp works" do
    ramp = "Rampa para bici"
    assert_equal [ramp, ramp, ramp, "Agujero"], played(:ramps).map { |row| row[0] }
    assert_includes played(:ramp_hint), "La rampa solo se sube en bici"
  end

  test "a door that leads nowhere is a door, and a locked one where its line says it is shut or asks for its key" do
    rows, exit, leading = played(:doors)
    assert_equal ["Puerta cerrada", "Puerta", "Puerta", "Puerta", "Puerta cerrada"], rows.map { |row| row[0] }
    assert exit, "listed with the exits, as any locked door"
    refute_includes leading, "cerrada", "one that takes the player on is an exit whatever it says"
  end

  test "someone in disguise is said by who they look like" do
    assert_equal ["Eusine", "Petrel", "Lady", "Mom", "Peeko", "Mr. Briney", t(:loc_cut_tree)],
                 played(:disguises).map { |row| row[0] }
    assert_equal :objects, played(:disguises).last[1]
    assert_equal [:plain, :trainer], played(:watching), "what a disguised trainer sees is not told either"
  end

  test "an event several share is said by the one its live sheet draws" do
    assert_equal ["Archie", "Gold", "Guzma", t(:arm_origen_statue)], played(:casts).map { |row| row[0] }
  end

  test "people with no name of their own are said by their clothes, unless their line names them" do
    assert_equal ["Hiker", "Team Rocket", "Team Rocket", "Rydel", t(:sv_ev_rocket_brother), "Officer", "Arceus Acolyte"],
                 played(:clothes).map { |row| row[0] }
  end

  test "a grave, an engraved stone, Mr. Stone and the stone over Birth Island are said by their place or their sheet" do
    assert_equal [t(:deso_depths_grave), t(:loc_sign), "Mr. Stone", t(:sv_ev_triangle)], played(:placed)
  end

  test "an event the editor calls a trainer keeps the trainer's name, whoever its sheet is of" do
    assert_equal "Lady", played(:named_trainer)
  end

  test "an item lying on the ground is a ball to the sonar and the routes, whatever the editor calls it" do
    assert_equal [true, true, false], played(:balls)
  end

  test "a shared sheet is said by the frame it shows" do
    assert_equal [t(:sv_ev_doll, :name => "Especie39"), t(:sv_ev_doll, :name => "Torchic"), "Especie129", "Red Orb",
                  t(:awk_orb_pedestal)], played(:shared_sheets).map { |row| row[0] }
  end

  test "a spot with no sprite is said by what it runs, and an emptied one is left out" do
    assert_equal [t(:afd_center_vending), t(:sv_ev_prize_wheel), "Slot Machine", t(:ifp_braille)],
                 played(:spots).map { |row| row[0] }
    assert played(:nothing)
  end

  test "a spot with no sprite is said by what the line it answers with calls it, any other as a sign" do
    assert_equal [t(:op_code_panel), t(:sv_ev_vase), t(:sv_ev_healer), t(:rel_item_ball), t(:sv_ev_balls),
                  t(:rea_painting), t(:loc_sign), t(:edas_corr_crack)], played(:lines)
    assert_equal [t(:sv_ev_doll, :name => "Fearow"), t(:sv_ev_radio), t(:rea_painting), t(:rea_ev_book), t(:zlair_t_switch),
                  t(:sv_ev_sealed_passage), t(:sv_ev_sink), t(:sevii_box_warp_switch), "Hallowed Tower", t(:rea_ev_book),
                  t(:edas_mansion_drawer)], played(:named_lines)
  end

  test "a quest is marked by the colour of its group, the story's white by none" do
    assert_equal [nil, t(:sv_quest_gold), t(:quest_in_pink), t(:quest_in_blue), t(:edas_quest_blue), t(:edas_quest_green)],
                 played(:quest_colours)
  end

  test "the Safari Zone's HUD says the balls, the steps and the bicycle's key as it opens" do
    counts = "#{t(:safari_balls, :n => 30)}, #{t(:safari_steps, :n => 500)}"
    assert_equal [["#{counts}. #{t(:sv_safari_bike, :key => 'F')}", false]], played(:safari)
  end
end
