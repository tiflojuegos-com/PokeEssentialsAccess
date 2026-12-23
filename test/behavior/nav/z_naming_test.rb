# What the locator calls Pokemon Z's events on the shipped profile (games/pokemon_z/naming.rb): people and things by what
# their sheet draws, never by the mapper's codes, notes and English labels.
class ZNamingTest < PokeAccessTest
  Loc = PokeAccess::Locator

  test "a character goes by the name the game paints, whatever note the editor left" do
    { ["crisantow2", "crisantoFinal"] => "Crisanto", ["azothaE", "NPC"] => t(:zn_azoth_elite), ["rupicow", "EV003"] => "Rúpico",
      ["azow", "az"] => "Áster Zephir", ["azTS", "az"] => "AZ", ["malvow", "EV001"] => "Malvo",
      ["monjeAcrilico", "EV009"] => "Cerúleo" }.each do |(sheet, editor), name|
      assert_equal name, named(sheet, editor), sheet
    end
  end

  test "anyone else goes by a word in the player's language, or by the speaker their first line paints" do
    assert_equal [t(:zn_girl), t(:zn_lumberjack), t(:zn_musketeer_f)],
                 [named("nina", "nina"), named("lenador2", "Trader - Basic"), named("mosqueteraw", "m11")]
    assert_equal "Andrea", named("azothaow", "NPC", "<b>Andrea</b>: Como me suponía")
    assert_equal "Christian", named("burguesow", "EV001", "\\c[3]<b>Christian:</b>\\c[0] Bonjour")
  end

  test "a character who speaks first on someone else's page does not give them their name" do
    assert_equal t(:zn_maitre), named("metre", "EV002", "\\c[3]<b>Crisanto:</b>\\c[0] Buenas")
  end

  test "whoever hides their face, or is painted as ???, stays unknown" do
    assert_equal [t(:zn_hooded), t(:zn_silhouette)], [named("mirraowCapucha", "mirra"), named("genosSilow", "genos")]
    assert_equal t(:msg_speaker_unknown), named("rosmarino", "rosmarino", "<b>???:</b> Es bonita la ciudad")
    assert_equal "Rosmarino", named("rosmarino", "rosmarino", "<b>Rosmarino:</b> Espero")
  end

  test "a thing is filed under the objects by its word, with the state its page draws" do
    { ["baya1", 8, 0] => :zn_berries, ["baya3", 6, 0] => :zn_berries_picked, ["cajaMateriales", 2, 0] => :zn_crate,
      ["cajaMateriales2", 2, 0] => :zn_crate_empty, ["velas", 2, 1] => :zn_candle_lit, ["velas", 2, 0] => :zn_candle_out,
      ["rotomGym3", 4, 0] => :zn_regent_on, ["rotomGym3", 2, 0] => :zn_regent_off, ["flecha", 2, 0] => :zn_glint,
      ["flecha", 4, 0] => :zn_note }.each do |(sheet, row, col), key|
      ev = event(sheet, "EV001/noShadow/", :direction => row, :pattern => col)
      assert_equal [t(key), :objects], [Loc.target_name(ev), Loc.event_category(ev)], sheet
    end
  end

  test "a sparkle says the mission board or the pot it is drawn over" do
    assert_equal [t(:zn_board_glint), t(:zn_pot)], [named("flecha", "tablon/noShadow/"), named("flecha", "olla1/noShadow/")]
  end

  test "a Pokemon goes by its species, not by the editor's short name, also on a sheet numbered with four digits" do
    assert_equal %w[Especie40 Especie1000 Especie267], [named("040", "wiggly"), named("1000", "EV026"), named("267_altura", "sw2")]
  end

  test "the Sharpedo of the ship's gym go by their species, not by the sheet's file name" do
    had = PBSpecies.const_defined?(:SHARPEDO)
    PBSpecies.const_set(:SHARPEDO, 319) unless had
    PokeAccess::ZNaming.instance_variable_get(:@labels).clear
    assert_equal "Especie319", named("sharpedoGym", "EV007/noShadow/")
  ensure
    PBSpecies.send(:remove_const, :SHARPEDO) unless had
  end

  test "what the Lens of Truth shows goes by what its sheet draws, and by the hidden area until then" do
    PokeAccess::Config.puzzle_assist = true
    ghost = [cmd(355, "pbWildBattle(:CHANDELURE,85,81,false,false)"), cmd(355, "Kernel.pbItemBall(PBItems::CARTAFUEGO)")]
    shown = { ["mujer2", []] => t(:zn_woman), ["galaow", []] => "Gala", ["chicoOpalo", []] => t(:loc_look_boy),
              ["chicaOpalo", []] => t(:loc_look_girl), ["cartaFlotante", []] => t(:zn_page), ["609", ghost] => "Especie609" }
    shown.each do |(sheet, list), name|
      ev = event(sheet, "#EOT SHOW", :list => list)
      assert_equal t(:loc_lens), Loc.target_name(ev), "#{sheet}, the lens down"
      with_lens(ev, 3) { assert_equal name, Loc.target_name(ev), "#{sheet}, shown" }
      with_lens(ev, 4) { assert_equal t(:loc_lens), Loc.target_name(ev), "#{sheet}, out of reach" }
    end
    key = [cmd(355, "Kernel.pbItemBall(PBItems::LLAVESECRETATORRE)")]
    ball = event("objeto", "#EOT SHOW", :list => key)
    with_lens(ball, 3) { assert_equal Loc.target_name(event("objeto", "EV044", :list => key)), Loc.target_name(ball) }
  end

  test "who gives a service is said by it first, the PC's keeper and the one who teaches moves again" do
    pc = event("anciano", "Move Deleter", :list => [cmd(355, "pbPokeCenterPC")])
    teacher = event("campesinaw", "Move Deleter", :list => [cmd(111, 12, "pbRelearnMoveScreen(pbGetPokemon(1))")])
    shop = event("campesinow", "EV005", :list => [cmd(355, "pbPokemonMart([")])
    assert_equal [service(:loc_pc, t(:zn_old_man)), service(:ib_move_relearner, t(:zn_farmer_f)), t(:loc_shopkeeper)],
                 [pc, teacher, shop].map { |ev| Loc.target_name(ev) }
  end

  test "a Pokemon that keeps a shop is said as one, with its species" do
    kecleon = event("352", "EV004", :list => [cmd(355, "pbPokemonMart([")])
    assert_equal service(:loc_shopkeeper, named("352", "EV004")), Loc.target_name(kecleon)
  end

  test "a page that asks before it hands over an item gives no item away" do
    asks = [cmd(101, "Es un viejo libro"), cmd(102, %w[Sí No], 2), cmd(355, "Kernel.pbItemBall(PBItems::REPEL)")]
    assert_equal t(:loc_object), Loc.target_name(event("", "EV026", :list => asks))
    board = event("", "size(2,1)", :list => [cmd(101, "En este tablón"), cmd(117, 51)])
    assert_equal t(:zn_mission_board), Loc.target_name(board)
  end

  test "a trainer made by number goes by that class, beaten once their page is the one the battle leaves" do
    fight = TestPage.new(:trigger => 2, :sprite => "payaso", :list => [cmd(355, "trainer = createTrainer(5, \"Gaby\", party)"),
                                                                          cmd(655, "result = customTrainerBattle(trainer, \"\")")])
    after = TestPage.new(:sprite => "payaso", :condition => { :self_switch_valid => true, :self_switch_ch => "A" })
    said = [fight, after].map do |page|
      Loc.target_name(TestGameEvent.new(:id => 11, :name => "Trainer(5)", :pages => [fight, after], :active_page => page))
    end
    assert_equal ["Montanero", t(:loc_trainer_beaten, :name => "Montanero")], said
  end

  test "a soldier of the battle carries the stars drawn beside them, by the column of their sheet, none once beaten" do
    said = [0, 2].map { |col| Loc.target_name(event("carabineraEst", "EV016", :pattern => col)) }
    assert_equal [1, 3].map { |n| t(:zn_starred, :who => t(:zn_carabineer_f), :n => n) }, said
    assert_equal t(:zn_carabineer_f), named("carabineraEnow", "EV016")
  end

  test "what a map draws with its own tiles and speaks is no sign: a coachman, a locked door, a painting, a crank" do
    { [3, 4] => t(:zn_coachman), [380, 43] => t(:loc_sign_locked), [184, 17] => t(:zn_painting), [290, 42] => t(:zn_exhibit),
      [145, 71] => t(:ship_crank_red), [360, 3] => t(:loc_healing_attendant) }.each do |(map, id), name|
      $game_map.map_id = map
      page = TestPage.new(:sprite => "", :list => [cmd(101, "Firmemente plantado"), cmd(0)])
      ev = TestGameEvent.new(:id => id, :name => "EV#{id}", :pages => [page])
      assert_equal name, Loc.target_name(ev), "map #{map} event #{id}"
    end
  end

  # Whom each of the other two builds paints by another name, as its own messages file has them.
  RENAMED = {
    :fr => { "Crisanto" => "Christian", "Melia" => "Mélia", "Alca" => "Rosa", "Anturia" => "Jeanne", "Arrayán" => "Myrtin",
             "Áster Zephir" => "Aster Zéphyr II", "Angeline" => "Angéline", "Belladona" => "Belladonne",
             "Briof" => "Louisèze", "Madame Caléndula" => "Madame Pavauchequaut", "Canola" => "Annelotte",
             "Cendera" => "Elsarotchka", "Cintia" => "Cynthia", "Clavelina" => "Claveline", "Eneldo" => "Égaux",
             "Drácena" => "Dracéna", "Archidruida Ficus" => "Archidruide Divic", "Espino" => "Le Vid",
             "Ferrofaz" => "Lit-de-Fleurs", "Genos" => "Ankoup", "Ginia" => "Brumi", "Hibis" => "Arthur",
             "Hisopo" => "Cid", "Jara" => "Belle", "Lanto" => "Drazat", "Lysson" => "Lysandre", "Cerúleo" => "Azurin",
             "Cornelio" => "Cornélius", "Narciso" => "Narcisse", "Núbila" => "Marie", "Plumanegra" => "Plumenoire",
             "Prímula" => "Primula", "Rosmarino" => "Romarin", "Rúpico" => "Stephaïstos", "Siempreviva" => "Esternelle",
             "Tileo" => "Thyméo", "Tornasola" => "France", "Urano" => "Uranus", "Volus" => "Percupio",
             "Wolfram" => "Tucker", "Xana" => "Sana", "Zafra" => "Justine", "Nácar" => "Quentin",
             "Azahara" => "Gilberte", "Margarito" => "Lachaise", "Isidora" => "Marianne", "Dendro" => "Goude",
             "Pistia" => "Ariel", "Dandelio" => "Steve", "Menta" => "Menthe", "Lila" => "Lilas", "Naranja" => "Orange" },
    :en => { "Madame Caléndula" => "Madame Marigold", "Clem" => "Clemont", "Drácena" => "Drasna",
             "Archidruida Ficus" => "Archdruid Ficus", "Ferrofaz" => "Iron Face", "Hisopo" => "Hyssop",
             "Lysson" => "Lysandre", "Cornelio" => "Gurkinn", "Narciso" => "Siebold", "Núbila" => "Nubila",
             "Plumanegra" => "Blackfeather", "Siempreviva" => "Everlast", "Tileo" => "Wikstrom", "Volus" => "Volo",
             "Xana" => "Shauna", "Margarito" => "Marigold" }
  }.freeze

  test "every character goes by the name the running build paints them by, the same where it changes none" do
    sheets = PokeAccess::ZNaming::CHARACTERS.select { |_head, who| who.is_a?(String) }
    RENAMED.each do |build, names|
      assert_empty names.keys - sheets.map { |_head, who| who }
      in_build(build) do
        sheets.each { |head, who| assert_equal names[who] || who, named(head, "EV001"), "#{build} #{head}" }
      end
    end
  end

  test "a sheet that draws two characters names both, and one that draws another in each row names who the page draws" do
    pairs = { "crisantoMirra" => %w[Crisanto Mirra], "tornasolaCrisanto" => %w[Tornasola Crisanto],
              "crisantoOlivier" => %w[Olivier Crisanto], "azAngeline" => ["Angeline", "Áster Zephir"] }
    pairs.each { |sheet, (one, other)| assert_equal t(:list_and, :rest => one, :last => other), named(sheet, "mirra"), sheet }
    riders = [[2, 0], [4, 0], [6, 0], [8, 0], [8, 1]].map do |row, col|
      Loc.target_name(event("malvoMontado", "EV004", :direction => row, :pattern => col))
    end
    assert_equal %w[Malva Malva Malvo Drácena Malvo], riders
    in_build(:fr) { assert_equal t(:list_and, :rest => "France", :last => "Christian"), named("tornasolaCrisanto", "crisanto") }
  end

  test "a type is said as the build's own table has it, the French Poison and Dragon too" do
    singleton = PBTypes.singleton_class
    original = PBTypes.method(:getName)
    singleton.send(:define_method, :getName) { |id| %w[Poison Dragon Combat][id] }
    assert_equal %w[Poison Dragon Combat], (0..2).map { |id| PokeAccess::Data.type_name(id) }
  ensure
    singleton.send(:define_method, :getName, original)
  end

  test "a map goes by the name the build paints, a gatehouse by the place it hangs from, unless the player named it" do
    info = Struct.new(:name, :parent_id)
    maps = { 9 => info.new("Pueblo Vinilo", 0), 33 => info.new("Transición", 9), 34 => info.new("Transición", 33) }
    with_maps(maps, 9 => "Bordevin", 34 => "Passerelle") do
      assert_equal ["Bordevin", t(:lo_gatehouse, :place => "Bordevin"), "Passerelle"],
                   [9, 33, 34].map { |id| Loc.map_name(id) }
      PokeAccess::MapNames.set(33, "Atajo")
      assert_equal "Atajo", Loc.map_name(33)
      PokeAccess::MapNames.delete(33)
    end
  end

  test "a gatehouse is known by the name each build gives it" do
    info = Struct.new(:name, :parent_id)
    ["Transición", "Transition", "Passerelle"].each do |name|
      with_maps({ 29 => info.new("Collage", 0), 33 => info.new(name, 29) }, 29 => "Collage", 33 => name) do
        assert_equal t(:lo_gatehouse, :place => "Collage"), Loc.map_name(33), name
      end
    end
  end

  test "the glow of a window is left out, the light that takes the player back is not" do
    assert Loc.hidden?(event("Luz2", "EV024/noShadow/"))
    refute Loc.hidden?(event("luz", "luz/noShadow/", :list => [cmd(101, "Volver"), cmd(201, 0, 5, 1, 1)]))
  end

  private

  # Runs the block with the lens in use and the player the given tiles away from ev.
  def with_lens(ev, away)
    was = [$scene, $game_player.x, $game_player.y]
    $scene = Scene_Map.new
    $scene.define_singleton_method(:eye_of_truth_time) { 300 }
    $game_player.x = ev.x + away
    $game_player.y = ev.y
    yield
  ensure
    $scene, $game_player.x, $game_player.y = was
  end

  # Runs the block as in the build of a language.
  def in_build(code)
    singleton = PokeAccess::GameLang.singleton_class
    original = PokeAccess::GameLang.method(:code)
    singleton.send(:define_method, :code) { code }
    yield
  ensure
    singleton.send(:define_method, :code, original)
  end

  # Runs the block with the game's MapInfos and the names its build paints for them.
  def with_maps(maps, painted)
    had = Loc.instance_variable_get(:@mapinfos)
    Loc.instance_variable_set(:@mapinfos, maps)
    MessageTypes.const_set(:MapNames, 21) unless (absent = MessageTypes.const_defined?(:MapNames))
    original = Object.instance_method(:pbGetMessage)
    Object.send(:define_method, :pbGetMessage) do |type, id|
      type == MessageTypes::MapNames ? painted[id].to_s : original.bind(self).call(type, id)
    end
    yield
  ensure
    Object.send(:define_method, :pbGetMessage, original)
    MessageTypes.send(:remove_const, :MapNames) unless absent
    Loc.instance_variable_set(:@mapinfos, had)
  end

  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end

  def cmd(code, *parameters)
    TestCmd.new(code, parameters)
  end

  def event(sheet, editor, opts = {})
    page = TestPage.new({ :sprite => sheet }.merge(opts))
    TestGameEvent.new(:id => 91, :name => editor, :pages => [page])
  end

  def named(sheet, editor, line = nil)
    Loc.target_name(event(sheet, editor, :list => line ? [cmd(101, line)] : []))
  end

  def service(role, who)
    t(:zn_service, :role => t(role), :who => who)
  end
end
