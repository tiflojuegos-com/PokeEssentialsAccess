# The names Ashen Frost's events are said by, with the profile loaded whole over events shaped like the game's: people by the
# name boxes of their own lines, a Pokemon by its species or the name the game gives it, the boxes by what they hold, and the
# editor's own words and notes left out. In a process of its own, since its overrides would reach every other test here.
class AshenfrostNamingGdTest < ProfileProcessTest
  T = PokeAccess::I18n

  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The species table as the game loads it, in national order by its own ids, those the maps' sheets wear by their name.
    module GameData
      class Species
        NAMES = { 22 => "Fearow", 25 => "Pikachu", 145 => "Zapdos", 201 => "Unown", 220 => "Swinub", 221 => "Piloswine", 473 => "Mamoswine",
                  556 => "Maractus", 744 => "Rockruff", 745 => "Lycanroc", 769 => "Sandygast", 805 => "Stakataka" }
        attr_reader :id
        def self.each_species; DATA.each_value { |s| yield s }; end
        def name; NAMES.fetch(NUMBERS.fetch(@i, 0), "Species#{@i}"); end
        def id; @i; end
      end
    end

    # The game's sheets: none for Rockruff's or Sandygast's own number, nor one for Maractus but in its other shape.
    def pbResolveBitmap(path); path =~ %r{/(?:744|769|556)\z} ? nil : path; end
  RUBY

  PLAY = <<-'RUBY'
    GameData::Species::NUMBERS = {}
    (1..810).each do |n|
      id = PokeAccess::DataV21::NATIONAL_ANCHORS[n] || GameData::Species::NAMES.fetch(n, "Mon#{n}").upcase.to_sym
      GameData::Species::NUMBERS[id] = n
      GameData::Species::DATA[id] = GameData::Species.new(id)
    end

    # An event wearing sprites on its pages, each running its own lines; the live page is the one at live.
    def af_event(name, pages, opts = {})
      made = pages.map do |sprite, *lines|
        list = lines.map { |l| l =~ /\Apb/ ? TestCmd.new(355, [l]) : TestCmd.new(101, [l]) }
        TestPage.new(:trigger => opts[:trigger] || 0, :sprite => sprite, :list => list.push(TestCmd.new(0, [])))
      end
      live = made[opts[:live] || 0]
      event = TestGameEvent.new(:id => opts[:id] || 5, :x => 5, :y => 5, :name => name, :pages => made, :active_page => live)
      event.instance_variable_set(:@map_id, 33)
      event.instance_variable_set(:@direction, opts[:direction]) if opts[:direction]
      event
    end

    def af_names(rows)
      PokeAccess::Config.language = :en
      rows.map { |row| PokeAccess::Locator.clear_verdicts; PokeAccess::Locator.target_name(af_event(*row)) }
    ensure
      PokeAccess::Config.language = :es
    end

    probe(:cast) do
      af_names([["Twociano", [["Character_Luciano_Young", "\\xn[Luciano]Hey."]]],
                ["Pascal", [["Character_Bodyguard", "\\xn[\\PN]Hi.", "\\xn[The Python]\\b..."]]],
                ["Allan", [["Character_Serenity", "\\xn[Mordecai]Who?", "\\xn[Lab Manager]Me."]]],
                ["Lue", [["Character_Luenerino_Twonerino"]]], ["Scottsb", [["Character_Bird Lady"]]],
                ["Kalvin (Necklace)", [["Kiddo_Kalvin", "\\xn[Henry]No!"]]],
                ["Meeting Lucy", [["Character_Luciano_Normal", "\\xn[Violet]So.", "\\xn[Lucy]Yes."]]]])
    end
    # The cast's names on events that draw nobody: a shelf, someone under a truck and then no one, and a window.
    probe(:cast_unseen) do
      af_names([["Allan", [["", "\\xn[\\PN](The shelf is filled with books.)"]]],
                ["Lue", [["", "\\xn[Mordecai]Mew?", "\\xn[Rosewell]Yeah."]]], ["Lue", [["", "\\xn[Mordecai](Guess not.)"]]],
                ["Eloise", [["", "\\xn[Eloise]Hm.", "\\xn[Hipster]Ah."]]], ["Kalvin Window", [["", "\\xn[\\PN]Locked."]]],
                ["Lue", [["Gangster_5", "\\xn[Criminal]Your money!"]]]])
    end
    probe(:cast_talked_over) do
      af_names([["Luciano", [["Character_Luciano_Young", "\\xn[Gangster]\\bYou think you're worthy?"]]],
                ["Monty", [["Character_Bodyguard", "\\xn[Python's Girlfriend]\\rThis is...", "\\xn[The Python]\\bMonty..."]]],
                ["Argon", [["Serenity_Argon", "\\xn[Krypton]\\bHey."]]],
                ["Juno/Guest", [["Character_Juno"], ["NPC_72", "\\xn[Lafayette]\\rA party!"]]],
                ["Get Tea", [["Character_Francis_Chef", "\\xn[Caterer]\\bTea?"]]],
                ["Sylvester", [["Syl_walk", "\\xn[Trainer Smell]Truffles!"]]]])
    end
    probe(:disguised) do
      af_names([["Luciano", [["Character_Hawkestone_Fake", "\\xn[Luciano]\\c[16]Lucile must've taken my hat."]]],
                ["Hawkestone", [["Character_Hawkestone_Fake", "\\xn[Felicia]\\rWell?", "\\xn[Hawkestone]\\bHm."]]],
                ["Totally Not Patterson", [["Character_Patterson", "\\xn[Gentleman]\\bWelcome.", "\\xn[Apprentice]\\rHi!"]]]])
    end
    probe(:hidden) do
      af_names([["Eclipse", [["Character_Eclipse", "\\xn[???]You came!", "\\xn[Eclipse]I am Eclipse."]]],
                ["Nova", [["Character_Nova"]]], ["Boss", [["Character_Boss_Silhouette"]]],
                ["Random Relative", [["NPC_76", "\\xn[???]You there!"]]],
                ["Ivy", [["Character_Ghostlady_Dying", "\\xn[Lue]They say she died here."]]],
                ["Trainer(5)", [["Character_Nova", "\\xn[???]You!", "pbTrainerBattle(:NOVA, \"Nova\")"]], { :trigger => 2 }]])
    end
    probe(:extras) do
      af_names([["Fake ID Lady", [["NPC_116", "\\xn[Lady]Need an ID?"]]], ["Block", [["NPC_19", "\\xn[Mordecai]Oh.", "\\xn[Nurse]No."]]],
                ["EV017", [["NPC_101"]]], ["Karl's Desk", [["NPC_25", "\\xn[Karl]Hm."]]],
                ["Gangster B", [["Gangster_2", "\\xn[Gangster A]Hey.", "\\xn[Gangster B]What."]]],
                ["Mart (Balls)", [["NPC_8", "pbPokemonMart([:POKEBALL])"]]],
                ["Drinks", [["NPC_46", "\\xn[Bartender]A drink?", "pbPokemonMart([:LEMONADE])"]]],
                ["TM", [["NPC_90", "\\xn[Vendor]Buy!", "pbPokemonMart([:POTION])"]]]])
    end
    probe(:other_speaker) do
      af_names([["Dog Thief", [["Gangster_1", "\\xn[Beauty]\\rMurder!", "\\xn[Gangster]\\bJust give me your Lycanroc!"]]],
                ["Parent", [["NPC_44", "\\xn[Student]\\bI'm right there!", "\\xn[Lady]\\rI see your name!"]]],
                ["EV046", [["NPC_45", "\\xn[Gentleman]\\bI feel uneasy.", "\\xn[Lady]\\rYes, yes."]]],
                ["Campaign Slogan B", [["NPC_137", "\\xn[Woman]\\rNo, no!", "\\xn[Man]\\bYes!"]]],
                ["Ninja Boy Mom", [["NPC_24", "\\xn[Waitress]\\rSit.", "\\xn[Ninja Boy]\\bMom!"]]],
                ["Officer", [["NPC_25", "\\xn[Carmen]\\r(I'll leave him to the fight.)"]]],
                ["Passed Out", [["Gangster_C_Sleeping", "\\xn[Kiddo]\\bIs he dead?", "\\xn[Lustrous]No."]]]])
    end
    probe(:undecided) do
      af_names([["Mason", [["NPC_41", "\\xn[\"Cool\" Trainer]\\bWhat's your business?", "\\xn[Man]\\bOle Mason doesn't talk."],
                           ["NPC_40", "\\xn[Mason]\\bAlright."]]],
                ["EV032", [["Gangster_4", "\\xn[Gangster A]\\bHey.", "\\xn[Gangster B]\\bWhat."]]],
                ["Gangster B.noshadow", [["Gangster_2", "\\xn[Gangster A]\\bHey.", "\\xn[Gangster B]\\bWhat."]]],
                ["Elevator NPCs", [["Ghost_3"]]]])
    end
    probe(:other_pages) do
      first = ["NPC_43", "\\xn[Mr. Ito]Good day."]
      fries = ["NPC_117", "\\xn[\"Food\" Salesman]\\bRamen!"]
      af_names([["Temp Ito", [first, ["NPC_43"]], { :live => 1 }], ["Temp Ito", [["NPC_43"], first], { :live => 0 }],
                ["Dude", [fries, fries.dup.push("\\xn[Man]\\bFries!")], { :live => 1 }]])
    end
    probe(:other_wearers) do
      af_names([["Block/Lady", [["NPC_47", "\\xn[Waiter]\\bThe gum!"], ["NPC_44"]], { :live => 1 }],
                ["Gulliver 2/Kiddo C", [["NPC_102", "\\xn[Gulliver]\\bProtest!"], ["Kiddo_M_2"]], { :live => 1 }],
                ["Gangster 1", [["Gangster_1"], ["NPC_32", "\\xn[Kiddo]\\bHa!"]]],
                ["Lady", [["NPC_45", "\\xn[Marco]\\bHey.", "\\xn[Lady]\\rHi."], ["NPC_45", "\\xn[Marco]\\bBye."]], { :live => 1 }]])
    end
    probe(:played) do
      was = $game_map.map_id
      fight = "TrainerBattle.start(:GANGSTER_Flores_1, \"Flores\", 1)"
      on = lambda { |map, rows| $game_map.map_id = map; af_names(rows) }
      [on.call(741, [["Trainer(5)", [["Gangster_I", "\\xn[Flores]\\bAlmost to the exit-!", "\\xn[Carmen]\\rIn cuffs.", fight]], { :trigger => 2 }],
                     ["Trainer(1)", [["Gangster_III", "\\xn[Carmen]\\r(He needs help.)", fight, "\\xn[Useless]\\bThanks, Chief."]], { :trigger => 2 }],
                     ["Gangster", [["Gangster_I", "\\xn[Carmen]\\r(Under control.)"]]]]),
       on.call(617, [["Old Man", [["NPC 29", "\\xn[Marco]\\b(Should I steal from him?)"]]]]),
       on.call(441, [["EV034", [["NPC_25", "\\xn[Marco]\\bMove along."]]]]),
       on.call(42, [["EV018", [["doors6", "\\xn[Mordecai]\\c[49](That's where they keep the prisoners.)"]]]]),
       on.call(166, [["Clefairy", [["Fainted Pokemon_B", "\\xn[Moredcai]\\c[49](It is out cold.)"]]]]),
       on.call(644, [["Return", [["HiddenItem_Sparkle", "\\xn[Mordecai]\\c[49]Back."]]]])]
    ensure
      $game_map.map_id = was
    end
    probe(:trainers) do
      fight = "pbTrainerBattle(:GANGSTER_1, \"Gangster\")"
      af_names([["Trainer(4)", [["Gangster_A", "\\xn[Gangster]You!", fight]], { :trigger => 2 }],
                ["Trainer(4)", [["NPC_61", fight]], { :trigger => 2 }]])
    end
    probe(:pokemon) do
      af_names([["Block Size(2,1)", [["025"]]], ["Fearow (Bed)", [["145"]]], ["C", [["201_2"]]], ["Door Block", [["745"]]],
                ["Swinub (Hit)", [["Truffles_walk"]]], ["Truffles Temp", [["Truffles_walk_3"]]], ["Mamoswine", [["Truffles_walk_3"]]],
                ["Calisson and Praline", [["473_Baby"]]], ["Brick", [["805_Brick"]]], ["Block", [["770"]]], ["Block", [["556_2"]]],
                ["Friend", [["142_1_Shadow", "\\xn[Gangster]\\bGah!"]]]])
    end
    probe(:boxes) do
      af_names([["Item TM", [["Objectball_Gift_TM", "pbTutorNetAdd(:BULLDOZE)"]]], ["Kiddo", [["Objectball_Gift_TM"]], { :direction => 6 }],
                ["Gastly", [["Objectball_Ghost"]]]])
    end
    probe(:things) do
      af_names([["HiddenItem", [["HiddenItem_Smell_Red", "Smells."]]], ["HiddenItem", [["HiddenItem_Sparkle", "A sparkle."]]],
                ["HiddenItem", [["", "Blood here."]]], ["Trashmon", [["Garbage", "\\xn[Mordecai]Trash."]]],
                ["Yamask", [["Ghost_Eyes_B", "\\xn[Eyes]..."]]], ["Hart", [["Object_Key"]]], ["Mordecai", [["doors6", "..."]]],
                ["Test - Dinos", [["", "(The radar says I can dig here! Should"]]], ["Steal", [["", "Just a dresser."]]],
                ["Talk to Adamant", [["", "\\xn[\\PN]A tree."], ["", "\\xn[Totally a Tree]..."]]],
                ["Fainted.noshadow", [["Fainted Pokemon"]]], ["Eloise (Rook)", [["Ghost_Chess_Black"]]],
                ["Alex", [["", "\\xn[Leo]An ancestor.", "\\w[Tombstone]\\c[28]<ac>Alessandro Lonardo"]]],
                ["Throw Sprite", [["Object_Orb", "\\xn[Sprite]\\c[5]Goodbye!"]]], ["Smoke.noshadow", [["HiddenItem_Smell"]]]])
    end
    probe(:left_behind) do
      doctor = ["doctorino_2", "\\xn[Doctor]\\bThis is ridiculous!"]
      af_names([["Doctor", [doctor, ["Object ball", "\\xn[Luciano]\\c[16](Neat.)"]], { :live => 1 }],
                ["Doctor", [doctor, ["Object_Emblem", "\\xn[Luciano]\\c[16](Heh.)"]], { :live => 1 }],
                ["Ramira Talk", [["", "\\xn[Ramira]\\rWell."], [""]], { :live => 1 }]])
    end
    probe(:filed) do
      %w[Smoke_1 Garbage Notes_2 Machine_A HiddenItem_Smell_Red NPC_19 Truffles_walk].map do |sheet|
        PokeAccess::Locator.event_category(af_event("Thing", [[sheet, "Hm."]]))
      end
    end
    probe(:caves) do
      was = $game_map.map_id
      $game_map.map_id = 667
      PokeAccess::Config.language = :es
      page = TestPage.new(:trigger => 1, :sprite => "", :list => [TestCmd.new(117, [142]), TestCmd.new(0, [])])
      [["Random Cave", 26], ["EV031", 31]].map do |name, id|
        ev = TestGameEvent.new(:id => id, :x => 5, :y => 5, :name => name, :pages => [page], :active_page => page)
        PokeAccess::Locator.clear_verdicts
        [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.in_category?(ev, :exits)]
      end
    ensure
      $game_map.map_id = was
    end
    probe(:walls) { [["elevatorwall"], ["Smoke_1"]].map { |pg| PokeAccess::Locator.hidden?(af_event("Wall left", [pg])) } }
  RUBY

  profile "ashenfrost", WORLD, PLAY, "gamedata"

  test "a cave mouth that leads out of another at random is a way out, said as a passage" do
    assert_equal [T.t(:loc_passage), true], played(:caves)[0]
    assert_equal false, played(:caves)[1][1]
  end

  test "one of the cast is said by the box of their own lines, else by who their sheet draws, never by another's box" do
    assert_equal ["Luciano", "The Python", "Lab Manager", "Rosewell", "Mrs. Scottsborough", "Kalvin", "Lucy"], played(:cast)
    assert_equal ["Luciano", "The Python", "Argon", "Juno", "Caterer", "Trainer Smell"], played(:cast_talked_over)
  end

  test "with nobody drawn, the one of the cast an event is called by is said only if they answer, and whoever else does" do
    shelf, truck, gone, hers, window, robber = played(:cast_unseen)
    refute_includes [shelf, gone], "Allan"
    refute_includes [shelf, gone], "Lue"
    assert_equal ["Rosewell", "Eloise", "Criminal"], [truck, hers, robber]
    refute_includes window, "Kalvin"
  end

  test "someone in another's clothes is said by the name they go by in their box" do
    assert_equal ["Luciano", "Hawkestone", "Gentleman"], played(:disguised)
  end

  test "someone whose name the game still hides is unknown, though the editor or the sheet tells it" do
    assert_equal Array.new(6, "Unknown"), played(:hidden)
  end

  test "an extra is said by their box or the word the boxes have for their clothes, and whoever sells says so" do
    assert_equal ["Lady", "Nurse", "Hipster", "Karl", "Gangster B", "shopkeeper", "Bartender, shopkeeper", "Vendor"], played(:extras)
  end

  test "an extra is never said by the box of the other sex, or of who talks over them, on their page" do
    assert_equal ["Gangster", "Lady", "Lady", "Man", "Waitress", "Police officer", "Gangster"], played(:other_speaker)
  end

  test "an extra whose box cannot be told from the others is said by their clothes" do
    assert_equal ["Gentleman", "Gangster", "Gangster B", "Ghost"], played(:undecided)
  end

  test "a page with no box, or with more than theirs, takes the name of the pages before it, else of those after" do
    assert_equal ["Mr. Ito", "Mr. Ito", "\"Food\" Salesman"], played(:other_pages)
  end

  test "a page takes no name from a page on which the event is someone else, nor someone else's where it was told by its own" do
    assert_equal ["Lady", "Kiddo", "Gangster", "Lady"], played(:other_wearers)
  end

  test "whom the player controls for a scene, and who only speaks on another's page, name no event there, though they do elsewhere" do
    assert_equal [["Flores", "Gangster", "Gangster"], ["Old man"], ["Marco"], ["Door"], ["Clefairy"], ["Sparkle"]], played(:played)
  end

  test "a trainer is said by their box or their clothes, not by a class the game only writes beside a name" do
    assert_equal ["Gangster", "Tourist"], played(:trainers)
  end

  test "a Pokemon is said by its species or the name the game gives it, an Unown with its letter" do
    assert_equal ["Pikachu", "Fearow", "Unown C", "Rockruff", "Swinub", "Truffles", "Mamoswine", "Calisson and Praline", "Brick",
                  "Sandygast", "Maractus", "Eyes glowing in the dark"],
                 played(:pokemon)
  end

  test "a box is said by what it holds, closed or open, whatever the editor hid in it" do
    move, open, ghost = played(:boxes)
    assert_match(/\AItem, /, move)
    assert_equal ["Chest, open", "Chest, closed"], [open, ghost]
  end

  test "a thing is said by what is seen, not by what it is for" do
    assert_equal ["red smell", "Sparkle", "Sign", "Trash can", "Eyes glowing in the dark", "Key", "Door", "Digging spot", "Dresser",
                  "Totally a Tree", "Fainted Pokémon", "Eloise (Rook)", "Gravestone", "Sprite", "Smoke"], played(:things)
  end

  test "what someone leaves behind, or the spot they were at, is not said by their name" do
    assert_equal %w[object Emblem object], played(:left_behind)
  end

  test "smoke, bins, notes and machines are things; a nurse and Truffles are not" do
    assert_equal [:objects, :objects, :objects, :objects, :objects, :people, :people], played(:filed)
    assert_equal [true, false], played(:walls)
  end
end
