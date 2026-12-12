# What the locator says for the names the naming census found said badly (core/nav/locator_naming.rb): a sheet's file
# name, scenery filed among people, the editor's filler and item words, copy numbers, CamelCase, underscores and
# capitals, its notes, and texts that mix encodings.
class LocatorNameCensusTest < PokeAccessTest
  Loc = PokeAccess::Locator

  def teardown
    World.clear_events
    World.next_frame
    super
  end

  test "an unnamed someone is called by the speaker its text names, else by the words its sheet keeps, else a person" do
    cases = [["NPC 01", "MELIA: Hola."], ["HGSS_094", "\\xn[Gangster]¿Qué miras?"], ["NPC_Hombre_1", "Buenas."],
             ["npcOilRigWorker", "Hello."], ["Hoenn NPC 01", "Hello."], ["HGSS_094", "Hello."],
             ["BW (40)", "\\xn[\\PN]Hi."], ["Team Magma Grunt Male", "NURSE JOY: Rest here."],
             ["Team Magma Grunt Male", "Officer Jenny: Halt."], ["Team Magma Grunt Male", "Halt."],
             ["GSC_OldMan", "\\GOLD MAN: Hi."], ["Character_Eclipse", "\\xn[???]Hm."], ["GSC_CoolTrainer", "Hello."],
             ["NPC GC 10", "Hello."], ["NPCz", "Hello."], ["NPCMarinero", "Hello."], ["HGSScartago", "Hello."],
             ["trainer_FOOBARIST", "Hello."], ["trainer084", "Hello."], ["NPC 05", "\\sh\\c[7]GRUNT: Out!"],
             ["VMelia Red", "Hi."], ["PirateDSurf", "Hi."], ["DPPt Tower Old Guy", "Hi."]]
    said = cases.each_with_index.map { |(sheet, text), i| Loc.target_name(event(40 + i, "EV#{40 + i}", sheet, [text])) }
    assert_equal ["Melia", "Gangster", "Hombre", "Oil Rig Worker", t(:loc_person), t(:loc_person), t(:loc_person),
                  "Nurse Joy", "Officer Jenny", "Team Magma Grunt Male", "OLD MAN", "Eclipse", "Cool Trainer",
                  t(:loc_person), t(:loc_person), "Marinero", "cartago", "Foobarist", t(:loc_person), "Grunt",
                  "Melia Red", "Pirate Surf", "Tower Old Guy"], said
  end

  test "unnamed scenery is called by its sheet's words, less copy marks, numbers and family codes, else as filed" do
    sheets = ["light1 (3) - Copy", "11Firea", "Cositos de fuego1", "QuestBubbleGSC", "tv", "e4_7"]
    said = sheets.each_with_index.map do |sheet, i|
      ev = World.event(:id => 60 + i, :sprite => sheet)
      [Loc.target_name(ev), Loc.event_category(ev)]
    end
    assert_equal [["light", :people], ["Firea", :people], ["Cositos de fuego", :people], ["Quest Bubble", :people],
                  ["tv", :people], [t(:loc_person), :people]], said
  end

  test "doing nothing moves no one to the objects by its sheet's name, as a character standing still has any name" do
    filed = [World.event(:id => 1, :sprite => "meliaow"), World.event(:id => 2, :sprite => "ZZCIRA"),
             World.event(:id => 3, :sprite => "BW_giovanni"), World.event(:id => 4, :sprite => "fuego")]
    assert_equal [:people] * 4, filed.map { |ev| Loc.event_category(ev) }
  end

  test "Essentials' Pokemon Centre balls, berry trees and item balls are objects, the first two said by their sheet" do
    filed = ["Healing balls left", "berrytreeLIECHIBERRY", "itemball"].each_with_index.map do |sheet, i|
      ev = event(70 + i, "EV#{70 + i}", sheet, ["..."])
      [Loc.target_name(ev), Loc.event_category(ev)]
    end
    assert_equal [["Healing balls left", :objects], ["berrytree Liechiberry", :objects], [t(:loc_object), :objects]],
                 filed
  end

  test "the editor's filler words name no one: the sheet's trainer class, else a person, is said instead" do
    said = ["NPC", "Person", "ppl 2", "generic", "citizen", "persona", "Nurse"].each_with_index.map do |name, i|
      Loc.target_name(event(80 + i, name, "trchar065", ["¡Hola!"]))
    end
    said << Loc.target_name(event(87, "NPC", "HGSS_135", ["Hi."]))
    assert_equal ["Posadera"] * 6 + ["Nurse", t(:loc_person)], said
  end

  test "an item word on loot drawn with an object's sheet is an object, any other name on it stays" do
    loot = [TestCmd.new(355, ["chooseRandomItem"])]
    said = [["Item", "Object ball"], ["pokeball", "Object ball"], ["Items 2", "Objeto"], ["Balloon", "Object_Balloons"],
            ["ItemChest", "ObjectChest"], ["Item", "HGSS_094"]].each_with_index.map do |(name, sheet), i|
      Loc.target_name(event(90 + i, name, sheet, loot))
    end
    assert_equal [t(:loc_object)] * 3 + ["Balloon", "Item Chest", "Item"], said
  end

  test "a copy number stuck to a name goes unless the name is a species'; a number apart stays" do
    said = with_species(:PORYGON2 => 233) do
      ["Bambo36", "Senador1", "Porygon2", "Vending machine 3", "Ar2ro", "Rival1 Theo"].each_with_index.map do |name, i|
        Loc.target_name(event(100 + i, name, "NPC 01", ["..."]))
      end
    end
    assert_equal ["Bambo", "Senador", "Porygon2", "Vending machine 3", "Ar2ro", "Rival Theo"], said
  end

  test "an editor name is said in words: CamelCase and underscores split, capitals of four letters or more capitalized, runs of capitals kept" do
    names = ["QuestGiver", "Sleeping_Event", "GYARADOS", "ESTANTERIA MALVADA", "McDonald", "TV", "NPCGuard", "AVA",
             "Rich BOY", "MACHOKEmudanza", "ATM", "GOOD ROD", "HTTP"]
    said = names.each_with_index.map { |name, i| Loc.target_name(event(110 + i, name, "NPC 01", ["..."])) }
    assert_equal ["Quest Giver", "Sleeping Event", "Gyarados", "Estanteria Malvada", "McDonald", "TV", "NPCGuard", "AVA",
                  "Rich BOY", "MACHOKEmudanza", "ATM", "Good Rod", "HTTP"], said
  end

  test "a noShadow stuck to a name and a \\reflection note are no part of it" do
    own = ["luznoshadow", "Aus_noshadow", "ItemChest \\reflection", "noShadows"].map do |name|
      Loc.own_name(TestGameEvent.new(:id => 1, :name => name))
    end
    assert_equal ["luz", "Aus_", "ItemChest", "noShadows"], own
    assert_equal "Aus", Loc.target_name(event(120, "Aus_noshadow", "NPC 01", ["..."]))
  end

  test "a label the mapper marks as a placeholder is no name: who speaks names the event, as Nightmare's Mom" do
    mom = event(152, "MOM(Placeholder)", "NPC 28", ["\\c[3]Mom\\c[0]: Ready for your big day?"])
    victor = event(153, "Placeholder for Victor", "", ["..."])
    said = [Loc.target_name(mom), Loc.target_name(victor)]
    assert_equal "Mom", said[0]
    refute_match(/placeholder/i, said[1])
  end

  test "a sheet the game names is said by its words, whatever copy number it ends in; a name of its own still wins" do
    Loc.sheet_names("zzsheetow" => "burguesa")
    said = [Loc.target_name(event(150, "EV150", "zzsheetow2", ["..."])), Loc.target_name(event(151, "Melia", "zzsheetow", ["..."]))]
    assert_equal ["burguesa", "Melia"], said
  ensure
    Loc::SHEET_WORDS.delete("zzsheetow")
  end

  test "a sign whose lines mix a binary text and a UTF-8 one is named, and its texts read as UTF-8" do
    binary = "Caf\xC3\xA9 del puerto".dup.force_encoding("ASCII-8BIT")
    list = [TestCmd.new(101, [binary]), TestCmd.new(401, ["Abierto día y noche."]), TestCmd.new(0, [])]
    page = TestPage.new(:trigger => 0, :sprite => "", :list => list)
    sign = $game_map.events[130] = TestGameEvent.new(:id => 130, :pages => [page])
    assert_equal t(:loc_sign), Loc.target_name(sign)
    assert_equal ["Café del puerto", "Abierto día y noche."], Loc.list_texts(list)
  end

  # An action-button event on the map named name, drawn with sheet and showing each of texts (a command when one is).
  def event(id, name, sheet, texts)
    list = texts.map { |x| x.is_a?(TestCmd) ? x : TestCmd.new(101, [x]) } + [TestCmd.new(0, [])]
    page = TestPage.new(:trigger => 0, :sprite => sheet, :list => list)
    ev = $game_map.events[id] = TestGameEvent.new(:id => id, :x => id % 20, :y => 3, :name => name, :pages => [page])
    World.next_frame
    ev
  end

  # Runs the block with the gen-6 species constants given (name => number) defined on PBSpecies, removed after.
  def with_species(consts)
    consts.each { |k, v| PBSpecies.const_set(k, v) }
    yield
  ensure
    consts.each_key { |k| PBSpecies.send(:remove_const, k) if PBSpecies.const_defined?(k) }
  end

  # A spoken text by its key.
  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end
end
