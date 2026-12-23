# What the locator says for the names the naming census found said badly (core/nav/locator_naming.rb): a sheet's file
# name, scenery filed among people, the editor's filler and item words, copy numbers, CamelCase, underscores and
# capitals, its notes, and texts that mix encodings.
class LocatorNameCensusTest < PokeAccessTest
  Loc = PokeAccess::Locator

  test "an unnamed someone is called by the speaker its text names, else by the words its sheet keeps, else a person" do
    cases = [["NPC 01", "MELIA: Hola."], ["HGSS_094", "\\xn[Gangster]¿Qué miras?"], ["NPC_Hombre_1", "Buenas."],
             ["npcOilRigWorker", "Hello."], ["Hoenn NPC 01", "Hello."], ["HGSS_094", "Hello."],
             ["BW (40)", "\\xn[\\PN]Hi."], ["Team Magma Grunt Male", "NURSE JOY: Rest here."],
             ["Team Magma Grunt Male", "Officer Jenny: Halt."], ["Team Magma Grunt Male", "Halt."],
             ["GSC_OldMan", "\\GOLD MAN: Hi."], ["Character_Eclipse", "\\xn[???]Hm."], ["GSC_CoolTrainer", "Hello."],
             ["NPC GC 10", "Hello."], ["NPCz", "Hello."], ["NPCMarinero", "Hello."], ["HGSScartago", "Hello."],
             ["trainer_FOOBARIST", "Hello."], ["trainer084", "Hello."], ["NPC 05", "\\sh\\c[7]GRUNT: Out!"],
             ["VMelia Red", "Hi."], ["PirateDSurf", "Hi."], ["DPPt Tower Old Guy", "Hi."],
             ["HGSS_094", "\\tg[<c3=E8B0D8,D030C0>Estudiante</c3>]Hola."]]
    said = cases.each_with_index.map { |(sheet, text), i| Loc.target_name(event(40 + i, "EV#{40 + i}", sheet, [text])) }
    assert_equal ["Melia", "Gangster", "Hombre", "Oil Rig Worker", t(:loc_person), t(:loc_person), t(:loc_person),
                  "Nurse Joy", "Officer Jenny", "Team Magma Grunt Male", "OLD MAN", t(:msg_speaker_unknown), "Cool Trainer",
                  t(:loc_person), t(:loc_person), "Marinero", "cartago", "Foobarist", t(:loc_person), "Grunt",
                  "Melia Red", "Pirate Surf", "Tower Old Guy", "Estudiante"], said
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
             World.event(:id => 3, :sprite => "BW_giovanni"), World.event(:id => 4, :sprite => "fogata")]
    assert_equal [:people] * 4, filed.map { |ev| Loc.event_category(ev) }
  end

  test "a sheet drawn as a wall is an object, and someone whose name opens like one is a person" do
    sheets = %w[elevatorwall e4wall Paredes2 muros paredesDinos Wallace_1 trainer_WALLY SAMUROTT_1 Wally]
    filed = sheets.each_with_index.map { |sheet, i| Loc.event_category(event(80 + i, "EV#{80 + i}", sheet, ["..."])) }
    assert_equal [:objects] * 5 + [:people] * 4, filed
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

  test "a name typed with caps lock on is put right, and so are the short words beside it" do
    names = ["mOM", "bIRCH", "wISH gIRL", "wALLY DAD", "iPhone"]
    said = names.each_with_index.map { |name, i| Loc.target_name(event(160 + i, name, "NPC 01", ["..."])) }
    assert_equal ["Mom", "Birch", "Wish Girl", "Wally Dad", "i Phone"], said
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

  test "a number alone, or the one an editor counts a copy by, is no name" do
    said = ["1", "02", "NAME020", "Event 7", "EV012", "Event Horizon", "Nameless"].each_with_index.map do |name, i|
      Loc.target_name(event(170 + i, name, "NPC 01", ["..."]))
    end
    assert_equal [t(:loc_person)] * 5 + ["Event Horizon", "Nameless"], said
  end

  test "someone whose line the game hides the speaker of is unknown, whatever the editor calls them; a thing is not" do
    cases = [["Reverte", "NPC 05", "\\xn[???]Hola."], ["Marcus", "NPC 05", "???: Hola."],
             ["Torrente", "NPC 05", "\\c[1]<b>???:</b> Hola."], ["EV183", "HGSS_094", "??? : Hola."],
             ["Trainer(1)", "NPC 05", "???: Hola."], ["Marcus", "NPC 05", "???"], ["Monumento", "Objeto roca", "???: Hola."],
             ["Marcus", "025", "???: Hola."], ["Marcus", "", "???: Hola."]]
    said = cases.each_with_index.map { |(name, sheet, text), i| Loc.event_name(event(180 + i, name, sheet, [text])) }
    later = event(190, "Marcus", "NPC 05", ["MARCUS: Hola.", "???: Hola."])
    assert_equal [t(:msg_speaker_unknown)] * 5 + ["Marcus", "Monumento", "Marcus", "Marcus", "Marcus"],
                 said << Loc.event_name(later)
  end

  test "a stranger is told by their clothes where the sheet is a trainer class's or the profile describes it, never named" do
    Loc.sheet_names("zzviejo" => :zn_old_man, "zztorrente" => "Torrente")
    sheets = ["trchar065", "trchar065_Rosa", "zzviejo", "zztorrente"]
    said = sheets.each_with_index.map { |sheet, i| Loc.event_name(event(192 + i, "Marcus", sheet, ["???: Hola."])) }
    assert_equal ["Posadera", t(:msg_speaker_unknown), t(:zn_old_man), t(:msg_speaker_unknown)], said
  ensure
    %w[zzviejo zztorrente].each { |sheet| Loc::SHEET_WORDS.delete(sheet) }
  end

  test "a name that only tells a species gives way to the one the sheet draws, as the game spells it; a nickname stays" do
    names = [["Pikachu", "025"], ["GROUDON", "025"], ["groudon2", "025"], ["Espe", "025"], ["Chispas", "025"],
             ["Groudon", "NPC 01"], ["Groudon", "245_1"]]
    said = with_species(:PIKACHU => 25, :GROUDON => 383) do
      Loc.own_named_sheets(/\A245_1\z/)
      names.each_with_index.map { |(name, sheet), i| Loc.event_name(event(200 + i, name, sheet, ["..."])) }
    end
    assert_equal ["Especie"] * 4 + ["Chispas", "Groudon", "Groudon"], said
    assert_nil Loc.drawn_species("245_1")
  ensure
    Loc::OWN_NAMED_SHEETS.pop
  end

  test "a page with nothing that can carry the player off is not walked for where it leads" do
    walked = []
    pages = PokeAccess::EventPages
    real = pages.method(:outcome)
    pages.define_singleton_method(:outcome) { |ev, *rest| walked.push(ev.id); real.call(ev, *rest) }
    talk = event(220, "Melia", "NPC 01", ["Hola."])
    door = event(221, "", "", [TestCmd.new(201, [0, 5, 1, 1])])
    walked.clear
    assert_equal [nil, [5, 1, 1]], [Loc.walked_transfer(talk), Loc.walked_transfer(door)]
    assert_equal [221], walked.uniq
  ensure
    pages.define_singleton_method(:outcome, real)
  end

  test "a sheet the game names is said by its words, whatever copy number it ends in; a name of its own still wins" do
    Loc.sheet_names("zzsheetow" => "burguesa")
    said = [Loc.target_name(event(150, "EV150", "zzsheetow2", ["..."])), Loc.target_name(event(151, "Melia", "zzsheetow", ["..."]))]
    assert_equal ["burguesa", "Melia"], said
    Loc.sheet_names("zzsheetow" => :loc_person)
    assert_equal t(:loc_person), Loc.sheet_words("zzsheetow2"), "a key of lang/ is said in the player's language"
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
