# Anil's event names (games/anil/naming.rb): the mapper's tags dropped for what the sheet draws, the sheets in the
# game's spelling, the characters by the name their lines give, the things filed as objects under a name of their own,
# and nothing given away: a Pokemon posing as an item, a check on a truck or a speaker the game still hides. Gamedata pass.
class AnilNamingGdTest < PokeAccessTest
  ID = 71

  def setup
    super
    $game_map.map_id = 4
  end

  test "a tag of the mapper's gives way to the sheet, said in the game's spelling" do
    { ["cienta", "cientifico"] => "científico", ["poke", "montanero"] => "montañero", ["NPC", "jugon"] => "jugón",
      ["ça", "nobla"] => "dama", ["Poke Lider", "prismaf"] => "guardiana Prisma" }.each do |(tag, sheet), name|
      assert_equal name, named(tag, sheet), tag
    end
  end

  test "a tag read from the map as raw bytes is dropped too" do
    assert_equal "dama", named("ça".dup.force_encoding("ASCII-8BIT"), "nobla")
    assert_equal "chavala", named("Niña bloqueo".dup.force_encoding("ASCII-8BIT"), "chavala2")
  end

  test "an editor name that says who someone is stays" do
    assert_equal "Daisy", named("Daisy", "criadora")
    assert_equal "oponente", named("oponente", "cipres")
  end

  test "a species' symbol for a name gives way to the species its sheet draws, a longer name stays" do
    assert_equal "Pikachu", named("RAGINGBOLT", "PIKACHU")
    assert_equal "Zapdos Galar", named("ZAPDOS GALAR", "145_1")
  end

  test "the characters are said by the name their lines give, the rival by the one the player gave" do
    { "Lider 2 bw" => "Misty", "surge" => "Teniente Surge", "trchar000" => "Rojo", "trchar001" => "Hoja",
      "oak" => "Prof. Oak", "azul" => "Azul" }.each { |sheet, name| assert_equal name, named("EV071", sheet), sheet }
    $game_variables[12] = "Gary"
    assert_equal "Gary", named("azul lab", "azul2")
  end

  test "who the game still calls ??? is unknown, and by name once the lines give it" do
    hidden = [TestCmd.new(101, ["\\c[2]<b>???:</b>\\c[0] ¿Quién anda ahí?"]), TestCmd.new(0, [])]
    shown = [TestCmd.new(101, ["\\c[2]<b>Prisma:</b>\\c[0] ¿Eres el Campeón?"]), TestCmd.new(0, [])]
    assert_equal [t(:msg_speaker_unknown), "Prisma"], [named("prisma", "prisma", hidden), named("prisma", "prisma", shown)]
  end

  test "the things its sheets draw are objects with a name of their own" do
    { "nubehumo" => t(:phen_cave), "chapoteo" => t(:anil_splash), "estatuaPersian" => t(:anil_persian_statue),
      "nidoIncursion" => "Nido Alfa", "sombrita" => t(:anil_shadow), "arbolito" => t(:loc_cut_tree),
      "golperoca" => t(:loc_rock_smash) }.each do |sheet, name|
      ev = event("EV071", sheet)
      assert_equal [name, :objects], [loc.target_name(ev), loc.event_category(ev)], sheet
    end
  end

  test "a Pokemon posing as an item ball, the check on the truck and a tag over a shadow give nothing away" do
    fight = [TestCmd.new(355, ["WildBattle.start(:PARAS,18)"]), TestCmd.new(0, [])]
    assert_equal t(:loc_object), with_species(:PARAS) { named("Ball falsa", "objeto", fight) }
    assert_equal t(:anil_truck), named("MEW", "")
    assert_equal t(:anil_shadow), named("HOOH", "sombrita")
  end

  test "what the map draws is named by the words it says, a sign staying one" do
    { "<b>Prof. Oak</b>: ¿Quieres a \\v[3] como Pokémon inicial?" => t(:anil_starter_ball),
      "¿Quieres abrir la puerta magnética?" => t(:anil_magnetic_door),
      "¿Quieres usar el Equipo de Escalada?" => t(:loc_rock_climb), "¡Una máquina expendedora!" => t(:anil_vending_machine),
      "Parece que hay un Pokémon profundamente dormido... Es imposible pasar por aquí." => "Snorlax" }.each do |line, name|
      assert_equal name, named("EV071", "", [TestCmd.new(101, [line]), TestCmd.new(0, [])]), line
    end
    assert_equal t(:loc_sign), named("EV071", "", [TestCmd.new(101, ["Casa de <b>Hoja</b>"]), TestCmd.new(0, [])])
  end

  test "the cup of a Pokemon Center is named by the common event it runs" do
    assert_equal t(:anil_cup), named("EV071", "", [TestCmd.new(117, [6]), TestCmd.new(0, [])])
  end

  test "the unseen events that move the backdrop or set the battle style are not listed" do
    move = [TestCmd.new(355, ["pbPanoramaMove(4,4)"]), TestCmd.new(0, [])]
    assert loc.hidden?(event("Combate fijo", "", move))
    refute loc.hidden?(event("EV071", "", move))
  end

  test "what people do is said in words where the editor name tells it in English or short" do
    { "Coin seller" => :anil_coin_seller, "Move Deleter" => :anil_center_assistant, "Tutor Huevo" => :anil_egg_tutor,
      "Day Care Lady" => :anil_daycare_lady }.each { |tag, key| assert_equal t(key), named(tag, "criadora"), tag }
  end

  test "an event that leads somewhere keeps its way out for a name" do
    assert_nil PokeAccess::AnilNaming.event_name(World.event(:kind => :door, :id => ID, :name => "Coin seller"))
  end

  private

  def t(*args); PokeAccess::I18n.t(*args); end

  def loc; PokeAccess::Locator; end

  # Runs the block with a game that knows only these species.
  def with_species(*ids)
    sp = GameData::Species
    sp.define_singleton_method(:try_get) { |i| ids.include?(i) ? sp.get(i) : nil }
    yield
  ensure
    sp.singleton_class.send(:remove_method, :try_get)
  end

  # What the locator calls an action event of the editor name, sheet and commands given.
  def named(name, sheet, list = nil); loc.target_name(event(name, sheet, list)); end

  # An action event of one page on the current map.
  def event(name, sheet, list = nil)
    page = TestPage.new(:trigger => 0, :sprite => sheet, :list => list || [TestCmd.new(101, ["Hola."]), TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => ID, :x => 14, :y => 20, :name => name, :pages => [page])
    $game_map.events[ID] = ev
    World.next_frame
    PokeAccess::Caches.reset_all
    ev
  end
end
