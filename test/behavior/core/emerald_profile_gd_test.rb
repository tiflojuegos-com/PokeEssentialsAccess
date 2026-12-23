# The Pokemon Emerald profile loaded whole, over doubles with the shape of its scripts: what its event pictures say, the
# events its maps misname, disguise or give away, and Team Sky's machines. In a process of its own, since its overrides
# would reach every other test here.
class EmeraldProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The species the maps' sprites and the balls' battles stand for, under the names the game's data gives them.
    module GameData
      class Species
        NAMES = { :DRILBUR => "Drilbur", :RAYQUAZA => "Rayquaza", :STARMIE => "Starmie", :VOLTORB => "Voltorb" }
        def self.try_get(id); NAMES[id] ? new(id) : nil; end
        def name; NAMES.fetch(@i, "Species#{@i}"); end
      end

      class Item
        NAMES = { :IRON => "Iron", :TM91 => "TM91" }
        def self.try_get(id); NAMES[id] ? new(id) : nil; end
        def name; NAMES.fetch(@i, "Item#{@i}"); end
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    # An event of map wearing sprite (or tile, when a number) on its one action page, whose commands are list.
    def em_event(map, id, name, sprite, list = [TestCmd.new(101, ["..."]), TestCmd.new(0, [])])
      tile = sprite.is_a?(Integer) ? sprite : 0
      page = TestPage.new(:trigger => 0, :sprite => tile > 0 ? "" : sprite, :list => list)
      event = TestGameEvent.new(:id => id, :x => 5, :y => 5, :name => name, :pages => [page], :tile_id => tile)
      event.instance_variable_set(:@map_id, map)
      event
    end

    def em_said(*lines); lines.map { |line| TestCmd.new(101, [line]) }.push(TestCmd.new(0, [])); end

    def em_script(code); [TestCmd.new(355, [code]), TestCmd.new(0, [])]; end

    # What the block answers in English, with the puzzles' assist on or off.
    def in_english(assist = false)
      PokeAccess::Config.language = :en
      PokeAccess::Config.puzzle_assist = assist
      yield
    ensure
      PokeAccess::Config.puzzle_assist = false
      PokeAccess::Config.language = :es
    end

    def em_names(rows, assist = false)
      in_english(assist) { rows.map { |row| PokeAccess::Locator.target_name(em_event(*row)) } }
    end

    def em_hidden(rows, assist = false)
      in_english(assist) { rows.map { |row| !!PokeAccess::Locator.hidden?(em_event(*row)) } }
    end

    # The names and hidden state of the machines on map 551, by id, and the info key's line there.
    def em_machines(assist, found)
      $game_map.map_id = 551
      $game_map.events.clear
      [5, 27, 28].each do |id|
        event = em_event(551, id, "Diglett", "", em_script("TrainerBattle.start(:BIRD, \"Pokemon\")"))
        $game_map.events[id] = event
      end
      $game_switches[331] = found
      $game_player.x = 19
      $game_player.y = 14
      PokeAccess::Config.puzzle_assist = assist
      World.next_frame
      names = [5, 27, 28].map { |id| PokeAccess::Locator.target_name($game_map.events[id]) }
      [names, PokeAccess::EmSkyHideout.hint]
    ensure
      PokeAccess::Config.puzzle_assist = false
    end

    probe(:profile_name) { PokeAccess::Game.profile_name }

    probe(:card) do
      lines = said { PokeAccess::PictureCues.on_picture("Mission 2", []) }
      [lines, PokeAccess::Info.info_text]
    end
    probe(:erased) do
      Game_Picture.new.erase
      PokeAccess::Info.info_text
    end
    probe(:icon_reward) { said { PokeAccess::PictureCues.on_picture("Mission 25", []) }.last }
    probe(:left_up) do
      PokeAccess::PictureCues.on_picture("Mission 25", [])
      PokeAccess::Caches.reset_all
      told = said { PokeAccess::PictureCues.on_picture("Mission 25", []) }
      [told.last, PokeAccess::Info.info_text.to_s.include?(told.last[0])]
    end
    probe(:scene) do
      %w[1 2 3].map { |n| said { PokeAccess::PictureCues.on_picture("Kyogre and Groudon fight_#{n}", []) } }
    end
    probe(:every_request) { PokeAccess::EmeraldPictures.texts.keys.grep(/\AMission \d+/).map { |n| n[/\d+/].to_i }.sort }

    probe(:headings) { [12, 13, 2].map { |n| PokeAccess::EmeraldPictures.texts["Mission #{n}"] } }

    probe(:copies) do
      em_names([[94, 2, "Phantump", "DRILBUR"], [704, 14, "Mew", "RAYQUAZA"], [5, 1, "Mega Starmie", "STARMIE_1"],
                [595, 9, "Sidney", "trainer_ELITEFOUR_Phoebe"], [553, 6, "roxanne", "trainer_LEADER_Brawly"],
                [557, 13, "Aiden Pre", "Npc-Landon"]])
    end

    probe(:crowd) do
      em_names([[115, 11, "EV011", "NPC 01"], [100, 9, "EV009", "NPC 25 (2)"], [50, 3, "EV003", "NPC 10"], [246, 3, "EV003", "NPC 35"]])
    end

    probe(:notes) do
      em_names([[13, 28, "Prize vendor left", "NPC 07"], [226, 10, "Grunt 1 Aqua", "trainer_AQUAGRUNT_M"],
                [785, 23, "Trainer 1", "NPC 07"], [55, 4, "Double battles NPC", "NPC 23"], [534, 1, "Baobad", "NPC 17 (2)"]])
    end

    probe(:guarded) do
      em_names([[526, 5, "Tempest", "Npc-Sky Leader_masked"], [105, 22, "zinnia", "trainer_AQUAGRUNT_F-Zinnia"],
                [508, 3, "Arceus", "Npc-Hoopa Rings"]])
    end

    probe(:rival) do
      girl, boy = "trainer_POKEMONTRAINER_Leaf", "trainer_POKEMONTRAINER_Brendan"
      em_names([[42, 23, "May", girl, em_said("May: Hi!")], [42, 23, "May", boy, em_said("Brendan: Hi!")], [209, 17, "EV017", boy],
                [231, 23, "Alice", girl], [33, 18, "Alice", "trainer_POKEMONTRAINER_May"]])
    end
    probe(:truck) do
      %w[Leaf Red].map do |who|
        truck = em_event(33, 3, "truck", "trainer_POKEMONTRAINER_#{who}_5")
        [PokeAccess::Locator.target_name(truck), PokeAccess::Locator.event_category(truck)]
      end
    end

    probe(:aiden) do
      em_names([[551, 3, "EV003", "Npc-Landon", em_said("Landon: The Key must be in one of these machines.")],
                [420, 2, "Landon", "Npc-Landon", em_said("Aiden: Could I have the key?", "Handed Landon the key.")],
                [546, 3, "Landon", "Npc-Landon"]])
    end

    probe(:unmet) do
      em_names([[209, 39, "Landon", "Npc-Landon"], [735, 2, "Marley", "Npc-Marley"], [736, 2, "Marley", "Npc-Marley"],
                [121, 12, "Roxanne", "trainer_LEADER_Roxanne", em_said("???: Hello.", "Roxanne: I'm Roxanne.")],
                [759, 2, "Mr. Fuji", "NPC 18", em_said("???: Spirit... Please leave.")],
                [604, 4, "Rocket Scientist", "trainer_AQUAGRUNT_M", em_said("???: Hmph.")],
                [825, 17, "Gift Pokemon - Basic", "Npc - Az", em_said("Do you want to hear it again?", "???: A long time ago...")],
                [100, 3, "Norman", "trainer_LEADER_Norman", em_said("Dad: Come in.", "???: Um... Excuse me.")]])
    end

    probe(:gifts) do
      rows = [[278, 6, "Item", "Object ball", em_script("pbReceiveItem(:IRON)")],
              [848, 1, "Flash Cannon", "Object ball", em_script("pbReceiveItem(:TM91)")],
              [900, 1, "Item", "Object ball", em_said("A note.") + em_script("pbReceiveItem(:IRON)")]]
      named = em_names(rows)
      PokeAccess::Config.name_items = false
      [named, em_names(rows)]
    ensure
      PokeAccess::Config.name_items = true
    end

    probe(:named_balls) do
      rows = [[388, 22, "MASTER BALL", "Object ball", em_script("pbItemBall(:IRON)")],
              [388, 35, "MASTER BALL", "Object ball", em_script("pbItemBall(:TM91)")],
              [105, 4, "Grass ball", "Object ball"], [105, 6, "Water ball", "Object ball"]]
      named = em_names(rows)
      PokeAccess::Config.name_items = false
      [named, em_names(rows)]
    ensure
      PokeAccess::Config.name_items = true
    end

    probe(:traps) do
      [false, true].map do |assist|
        in_english(assist) do
          $game_map.map_id = 263
          $game_map.events.clear
          trap = em_event(263, 15, "Voltorb", "Object ball", em_script("WildBattle.start(:VOLTORB, 25)"))
          $game_map.events[15] = trap
          World.next_frame
          PokeAccess::Locator.target_name(trap)
        end
      end
    end

    probe(:kecleon) do
      wall = [[319, 50, "EV050", 2395]]
      [em_hidden(wall), em_hidden(wall, true), em_names(wall, true)]
    end

    probe(:leftovers) { em_hidden([[43, 16, "Item S.S. Ticket", ""], [43, 17, "Item S.S. Ticket", ""], [624, 9, "LobbyTrainer", ""]]) }

    probe(:scenery) do
      done = [TestCmd.new(0, [])]
      em_hidden([[207, 1, "EV001", "Fiery Path Animated Tile", done], [404, 3, "Wall left", "elevatorwall", done],
                 [404, 3, "Wall left", "elevatorwall"], [905, 12, "Southern Island Sparkle", "Object Small Sparkle", done]])
    end

    probe(:unvisited) do
      page = lambda { |list| em_names([[905, 31, "Auralis Port", "", list]])[0] }
      page.call([TestCmd.new(101, ["You cannot land at a place you haven't been too."]), TestCmd.new(0, [])])
    end

    probe(:beds) do
      heal = [TestCmd.new(355, ["pbSetPokemonCenter"]), TestCmd.new(314, [0]), TestCmd.new(0, [])]
      em_names([[324, 9, "EV009", "", heal], [326, 6, "EV006", "", heal], [325, 9, "EV009", "", heal]])
    end

    probe(:things) do
      rows = [[104, 17, "Ship", "NPC 37"], [183, 7, "EV007", "Mauville Gym Lightning"], [508, 3, "Arceus", "Npc-Hoopa Rings"]]
      rows.map { |row| PokeAccess::Locator.event_category(em_event(*row)) }
    end

    probe(:machines) { em_machines(false, false)[0] }
    probe(:machines_assist) { em_machines(true, false) }
    probe(:machines_done) { em_machines(true, true)[0] }
  RUBY

  profile "emerald", WORLD, PLAY, "gamedata"

  test "loads whole and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
    assert_equal "emerald", played(:profile_name)
  end

  test "a Ranger Guild request is said as its card is written and stays on the info key until erased" do
    lines, kept = played(:card)
    assert_equal 1, lines.length
    assert_match(/\AFind my Skitty! I lost my Skitty in Petalburg woods .* Rewards: 6000\$\. Mission Difficulty: 1\/5\z/, lines[0][0])
    assert_equal lines[0][0], kept
    assert_nil played(:erased)
  end

  test "every request of the guild has its text" do
    assert_equal((1..35).to_a, played(:every_request))
  end

  test "a request says the heading of its rewards only where its card has one" do
    twelve, thirteen, two = played(:headings)
    assert_match(/patches\. 1x Sitrus Berry, 1X Eject Pack\. Mission Difficulty: 1\/5\z/, twelve)
    assert_match(/Ranger! 1x Rocky Helmet, 1x Power Belt\. Mission Difficulty: 2\/5\. Recommended Level: 20-25\z/, thirteen)
    assert_match(/Rewards: 6000\$\./, two)
  end

  test "a reward shown by its icon alone is said in the mod's words, after the card" do
    assert_equal [t(:em_pic_reward, :what => t(:em_pic_dark_shape)), false], played(:icon_reward)
  end

  test "a request left up as the map changes is told whole again when it is shown anew" do
    assert_equal [played(:icon_reward), true], played(:left_up)
  end

  test "the clash of the weather trio is told once, not on each of its frames" do
    assert_equal [[[t(:em_pic_clash), false]], [], []], played(:scene)
  end

  test "an event copied with another's name is said by the sheet it wears, a mega by its own" do
    assert_equal ["Drilbur", "Rayquaza", "Mega Starmie", "Phoebe", "Brawly", "Aiden"], played(:copies)
  end

  test "the rival is said by the one their sheet draws, whatever the editor calls them, and the truck as one" do
    assert_equal %w[May Brendan Brendan May May], played(:rival)
    assert_equal [["Camión de mudanzas", :objects]] * 2, played(:truck)
  end

  test "Aiden is said Landon where the live page names him so first" do
    assert_equal %w[Landon Aiden Aiden], played(:aiden)
  end

  test "someone the game has not named yet is unknown, or what their sheet shows" do
    assert_equal ["Unknown", "Unknown", "Marley", "Unknown", "Old man", "Recluta Aqua", "Unknown", "Norman"], played(:unmet)
  end

  test "an item ball that hands its item over with pbReceiveItem says it while items are named" do
    assert_equal [["Item, Iron", "Item, TM91", "object"], ["object"] * 3], played(:gifts)
  end

  test "an item ball the editor names for another item says its own, and the starters' keep the name on their sign" do
    starters = ["Grass ball", "Water ball"]
    assert_equal [["Item, Iron", "Item, TM91"].concat(starters), %w[object object].concat(starters)], played(:named_balls)
  end

  test "the townsfolk go by what their sheets draw, the game's own too" do
    assert_equal ["Little boy", "Man", "Old man", "Police officer"], played(:crowd)
  end

  test "the mapper's notes, numbers and misspelt names are not said" do
    assert_equal ["Prize vendor", "Recluta Aqua", "Man", "Double battles", "Baobab"], played(:notes)
  end

  test "someone masked, someone in disguise and Hoopa's rings are said as what is seen" do
    assert_equal ["Masked person", "Aqua Grunt", "Ring"], played(:guarded)
  end

  test "an item ball that hides a wild Pokemon is an object, and the Pokemon with the assist alone" do
    object = played(:traps)[0]
    assert_equal ["object", "object, really Voltorb"], [object, played(:traps)[1]]
  end

  test "an invisible Kecleon is listed with the assist alone" do
    assert_equal [[true], [false], ["Invisible Kecleon"]], played(:kecleon)
  end

  test "leftover events in the void are left out, another of the same name is not" do
    assert_equal [true, false, true], played(:leftovers)
  end

  test "the lava's moving floor, a lift's walls and the World Map's sparkles are left out, a wall that does something is not" do
    assert_equal [true, true, false, true], played(:scenery)
  end

  test "a landing place of the World Map not visited yet is said so, not by its name" do
    assert_equal "Place not visited yet", played(:unvisited)
  end

  test "the beds of the Weather Institute, which the map draws under an event with no name, are said" do
    assert_equal ["bed", "bed", "object"], played(:beds)
  end

  test "ships, barriers and rings are objects, not people" do
    assert_equal [:objects, :objects, :objects], played(:things)
  end

  test "Team Sky's machines are all alike without the assist, which marks the one with the key until it is found" do
    machine = t(:em_machine)
    assert_equal [machine] * 3, played(:machines)
    names, hint = played(:machines_assist)
    assert_equal [machine, machine, t(:puzzle_right_way)], names
    assert_equal :em_machine_hint, hint[0]
    assert_equal [machine] * 3, played(:machines_done)
  end
end
