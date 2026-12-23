# Reminiscencia's event names (games/reminiscencia/naming.rb) through the locator, over events as its maps write them:
# townsfolk by the speaker of their lines, disguised Pokemon and chests by what is drawn, editor notes left out, shut
# house doors, and the sheets of things filed as objects. Its rules are on for these tests alone.
REMIN_NAMING_RULES = begin
  rules = PokeAccess::Locator.instance_variable_get(:@rules)
  before = {}
  rules.each { |kind, list| before[kind] = list.dup }
  path = File.join(Harness::ROOT, "games", "reminiscencia", "naming.rb")
  eval(Harness.source(path), TOPLEVEL_BINDING, path)
  added = {}
  rules.each { |kind, list| added[kind] = list - before[kind] }
  rules.each { |kind, list| list.replace(before[kind]) }
  added
end

class ReminNamingTest < PokeAccessTest
  THOUGHT = "\\tg[Anthony](Será mejor no entretenerse. Lucius necesita ayuda.)"

  def setup
    super
    @rules = PokeAccess::Locator.instance_variable_get(:@rules)
    @kept = {}
    @rules.each { |kind, list| @kept[kind] = list.dup }
    REMIN_NAMING_RULES.each { |kind, list| @rules[kind].concat(list) }
    PokeAccess::Caches.reset_all
  end

  def teardown
    @rules.each { |kind, list| list.replace(@kept[kind]) }
    super
  end

  test "someone numbered by the editor is named by who speaks in their lines, not by the player or a companion" do
    assert_equal "Anciano", named("NPC1", "NPCz10", [THOUGHT, "\\tg[Anciano]Me pregunto si los Magikarp..."])
    assert_equal "Aldeana", named("NPC5", "NPC6", ["\\tg[Lucius]Qué bien vive.", "\\tg[Aldeana]Bien por él."])
    assert_equal "Cuentacuentos", named("Storyteller", "NPCm3", ["\\tg[Cuentacuentos]Erase una vez..."])
  end

  test "a townsfolk sheet whose lines name no one says what it shows, one the game gives no look a person" do
    assert_equal t(:rem_n_boy), named("NPC1", "NPCz9", ["\\tg[Anthony](No debería molestar a la gente.)"])
    assert_equal t(:loc_person), named("NPC1", "NPCa7", ["\\tg[Anthony](...)"])
  end

  test "their name is the one of the language the game is played in" do
    GameFunctions.with(:_MAPINTL => lambda { |_map, text| text.sub("Anciana", "Old Lady") }) do
      assert_equal "Old Lady", named("NPC4", "NPCz5", ["\\tg[Anciana]¿Tú también", "quieres pan?"])
    end
  end

  test "a great trainer is unknown until the live page gives the name, as is a traveller until met" do
    assert_equal t(:msg_speaker_unknown), named("Hilda", "Hilda", [])
    assert_equal t(:msg_speaker_unknown), named("Hilda", "Hilda", ["\\tg[???]¡A pelear!"])
    assert_equal "Helen", named("Hilda", "Hilda", ["\\tg[Helen]Ha sido divertido."])
    assert_equal t(:msg_speaker_unknown), named("LocaSuicune", "Mina", [])
    $game_switches[191] = true
    assert_equal "Mina", named("LocaSuicune", "Mina", [])
    assert_equal t(:rem_n_carrier), named("PORT7", "PORT7", [])
  end

  test "a Pokemon in disguise and a chest with one inside are named by what is drawn" do
    assert_equal t(:rem_o_pokeball), named("Voltorb", "Items1", ["(...)"])
    assert_equal t(:loc_chest), named("Gimmighoul", "CofreMonedo", ["(...)"])
    assert_equal t(:rem_o_sapling), named("Sudowoodo", "SudowoodoStill", ["(...)"])
    assert_equal t(:rem_o_weeds), named("Oddish", "OddishHiding", ["(...)"])
    assert_equal t(:rem_o_tumbleweed), named("Bramblin", "Bramblin", ["(...)"])
  end

  test "the notes the scripts and the mapper leave on a name are not said" do
    assert_equal "Lucius", named("Lucius_actualizar", "Lucius", [])
    assert_equal "Phione", named("PhioneGirando", "Phione", [])
    assert_equal "Moira", named("Moi", "MoiraMartillo", [])
    assert_equal "Mahina", named("MahiEvent", "Mahina", [])
    assert_equal "Wingull", named("Wingull1_actualizar_nowb", "WingullVolando", [])
    assert_equal "Scraggy", named("ScraggyEnding", "Scraggy", [])
    assert_equal t(:rem_o_windmill), named("actualizar", "molino bw2", [])
    assert_equal "Trumbeak", named("actualizar", "Trumbeak", [])
    assert_equal "Klefki", named("Klefki", "Klefki", ["(...)"])
  end

  test "a note over the character's other form says the species drawn" do
    with_species("MOLTRES" => 146, "HOPPIP" => 187) do
      assert_equal "Especie146", named("Moira_actualizar", "Moltres", [])
      assert_equal "Especie187", named("Herido", "Hoppip", [])
    end
  end

  test "the arrow of the ferry says the boat, a clue keeps its name and any other arrow is one" do
    ferry = place("Luz", "Brillo", [TestCmd.new(117, [27])])
    assert_equal t(:rem_o_boat), PokeAccess::Locator.target_name(ferry)
    assert_equal "Pista", named("Pista3", "Brillo", ["(...)"])
    assert_equal t(:rem_o_arrow), named("Luz", "Brillo", [])
  end

  test "a house door that takes no one in is said as locked, one that does keeps the core's name" do
    shut = place("Puerta", "", lines(["\\tg[Anthony](Nada de entrar en casas ajenas...)"]), 1)
    assert_equal t(:loc_sign_locked), PokeAccess::Locator.target_name(shut)
    open = place("BarDoor", "", [TestCmd.new(201, [0, 5, 1, 1])], 1)
    refute_equal t(:loc_sign_locked), PokeAccess::Locator.target_name(open)
  end

  test "someone on the swing is said to be on it" do
    assert_equal t(:rem_o_on_swing, :name => "Lucius"), named("Columpio/Lucius", "Luciuscolumpio", [])
    assert_equal "Columpio", named("Columpio/Lucius", "columpio", [])
  end

  test "sheets that draw things are objects, and people stay people" do
    %w[Items1 CofreAzul PranaNeg Hoguerita Huevo Brillo Miasma].each do |sheet|
      ev = place("Algo", sheet, lines(["(...)"]))
      assert PokeAccess::Locator.in_category?(ev, :objects), sheet
      refute PokeAccess::Locator.in_category?(ev, :people), sheet
    end
    dish = place("Menu2", "Magikarp", lines(["(...)"]))
    assert PokeAccess::Locator.in_category?(dish, :objects)
    assert_equal t(:rem_o_food), PokeAccess::Locator.target_name(dish)
    assert PokeAccess::Locator.in_category?(place("NPC1", "NPCz1", lines(["(...)"])), :people)
  end

  test "the tavern lamps' shadows are left out" do
    assert PokeAccess::Locator.hidden?(place("shadowLampara", "shadowLampara", []))
    refute PokeAccess::Locator.hidden?(place("Lampara1_actualizar_moveshadow", "Lamparas Taberna", []))
  end

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end

  # The locator's name for an event with that editor name and sheet whose page says those messages.
  def named(editor, sheet, said)
    PokeAccess::Locator.target_name(place(editor, sheet, lines(said)))
  end

  def lines(said); said.map { |s| TestCmd.new(101, [s]) }; end

  def place(editor, sheet, list, trigger = 0)
    World.clear_events
    page = TestPage.new(:trigger => trigger, :sprite => sheet, :list => list + [TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => 3, :x => 5, :y => 5, :pages => [page], :active_page => page, :name => editor)
    $game_map.events[3] = ev
    PokeAccess::Caches.reset_all
    World.next_frame
    ev
  end

  # Runs the block with the game's species constants naming those numbers.
  def with_species(ids)
    ids.each { |name, n| PBSpecies.const_set(name, n) }
    yield
  ensure
    ids.each_key { |name| PBSpecies.send(:remove_const, name) }
  end
end
