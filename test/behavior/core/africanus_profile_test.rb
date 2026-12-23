# The Pokemon Africanvs profile loaded whole over doubles with the shape of its scripts: what the locator calls its
# people, soldiers, item balls and things by the sheet they wear, and the climbing walls on the assisted route. In a
# process of its own, as its naming rules would reach every other test here.
class AfricanusProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # Data/trainertypes.dat, items.dat and pokemon.dat: the names the doubles below ask for.
    module PBTrainers
      { :HASTATI => 74, :CARTAGINES => 72, :CENTURIONE => 145, :MARIANO => 176, :DANAO => 160 }.each { |c, n| const_set(c, n) unless const_defined?(c) }
      class << self
        def getName(id)
          { 74 => "Hastatvs", 72 => "Cartaginés", 145 => "Centurión", 176 => "Legionario", 160 => "Griego" }[id] || "Clase #{id}"
        end
      end
    end

    module PBSpecies
      const_set(:TAUROS, 128) unless const_defined?(:TAUROS)
      class << self
        def getName(id); id == const_get(:TAUROS) ? "Tauros" : "Especie #{id}"; end
      end
    end

    module PBItems
      const_set(:ESCALADA, 689) unless const_defined?(:ESCALADA)
      const_set(:TM86, 700) unless const_defined?(:TM86)
      const_set(:POKEBALL, 4) unless const_defined?(:POKEBALL)
      class << self
        def getName(id)
          { 689 => "Guantes escaladores", 700 => "MT86", const_get(:POKEBALL) => "Poké Ball" }[id] || "Objeto #{id}"
        end
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # An event of the given editor name and sheet whose live page says text, or runs the script calls given.
    def someone(name, sheet, text = nil, scripts = [])
      list = text ? [TestCmd.new(101, [text])] : []
      scripts.each { |s| list.push(TestCmd.new(355, [s])) }
      TestGameEvent.new(:name => name, :pages => [TestPage.new(:sprite => sheet, :list => list)])
    end

    # What the locator calls it, and the category it is listed under.
    def locate(*args)
      ev = someone(*args)
      cat = [:people, :objects, :signs].find { |c| PokeAccess::Locator.in_category?(ev, c) }
      [PokeAccess::Locator.target_name(ev), cat]
    end

    probe(:figures) do
      [locate("LEP", "Lucio Emilio Paulo"), locate("publioacompañante", "escipión sin casco"),
       locate("Emilia", "LiderArdiaeo", "<b>Teuto:</b> ¡Vaya!"), locate("anibal2", "ANIBALPARCHE"),
       locate("ANIBAL", "ANIBALNIÑO"), locate("Lucio", "SENADOR3")]
    end
    probe(:roles) do
      [locate("EV003", "SENADORcartago2"), locate("Senador1", "SENADORcartago3", "<b>Byblos:</b> ¡Silencio!"),
       locate("Hastati1", "matrona", "<b>Salve</b>, ciudadano."),
       locate("tipo de incognito", "tipo de incognito", "<b>Aníbal:</b> ¡Ey! Soy yo.")]
    end
    probe(:hidden_figure) { locate("vulson", "Vulson", "<b>???:</b> ¡Te he dicho que me dejes en paz!") }
    probe(:soldiers) do
      [locate("h11", "hastati escudo rojo"), locate("X+2", "cartaginés 1 lanza"),
       locate("EV043", "hastati sin escudo", "<b>Soldado:</b> ¡Salve!"),
       locate("Triarii2", "hastati escudo rojo", "<b>Cepressus:</b> ¡Corre!"),
       locate("Cepressus", "centurión con estandarte", "\\sh <b>Cepressus:</b> ¡Corre!"),
       locate("Manipulo3", "manípulo"),
       locate("a1", "Legionario mariano", "<b>Julio César:</b> ¡Muy bien, allí está la")]
    end
    # The consuls of Cannae, map 88: Varrón on the sheet every senator wears, there and anywhere else.
    probe(:consuls) do
      saved = PokeAccess::GameLang.method(:code)
      place = lambda do |map, id|
        $game_map.map_id = map
        ev = TestGameEvent.new(:id => id, :name => "Varrón", :pages => [TestPage.new(:sprite => "SENADOR6", :list => [])])
        PokeAccess::Locator.target_name(ev)
      end
      begin
        here = $game_map.map_id
        spanish = [place.call(88, 50), place.call(56, 50)]
        PokeAccess::GameLang.define_singleton_method(:code) { :en }
        spanish.push(place.call(88, 50))
      ensure
        PokeAccess::GameLang.define_singleton_method(:code, saved)
        $game_map.map_id = here
      end
    end
    probe(:recruit) { locate("Hevy", "hastati sin escudo") }
    probe(:double) do
      $Trainer = Struct.new(:name).new("Aulo")
      [locate("Prota2", "trchar001_5"), locate("EV018", "trchar000_5", "<b>Publio:</b> ¡Ven!"),
       locate("prota", "protacasco"), locate("EV002", "protacasco")]
    end
    probe(:historian) do
      [locate("GAMID", "david", "Hola, soy \"El historiador\" y"), locate("EV037", "david", "<b>Historiador:</b> ¡Ey!")]
    end
    probe(:plain_people) do
      [locate("Granjero", "HGSS_042"), locate("EV010", "HGSS_227", "<b>Rey:</b> Pasa."), locate("h", "HGSS_013"),
       locate("EV012", "HGSScartago_013", "Hola."), locate("EV001", "HGSS_008", "<b>Publio:</b> Ven.")]
    end
    probe(:english) do
      saved = PokeAccess::GameLang.method(:code)
      PokeAccess::GameLang.define_singleton_method(:code) { :en }
      begin
        [locate("Lelio", "LELIO"), locate("EV010", "HGSS_227", "<b>Rey:</b> Pasa."), locate("EV082", "matrona"),
         locate("GAMID", "david"), locate("EV037", "HGSS_008", "<b>Historiador:</b> ¡Ey!")]
      ensure
        PokeAccess::GameLang.define_singleton_method(:code, saved)
      end
    end
    # A bull to dodge on map 251, whose page ends in the king's line.
    probe(:bull) { locate("2", "Torito", "<b>Rey:</b> ¡Has fallado! ¿Quieres intentarlo") }
    probe(:things) do
      [locate("EV031", "Luz1"), locate("fuegocasapn2", "pira cepressus"), locate("EV022", "salvajes cuevas"),
       locate("EV009", "Cofre"), locate("espada", "Cofre"), locate("damoclesSILLA", "Cofre")]
    end
    ball = "Kernel.pbReceiveItem(PBItems::TM86)"
    probe(:balls) do
      $game_switches[990] = false
      plain = locate("EV027", "HGSS_094", nil, [ball])
      either = locate("EV027", "HGSS_094", nil, ["getItemRandomFromPokeball()", ball])
      $game_switches[990] = true
      mixed = locate("EV027", "HGSS_094", nil, ["getItemRandomFromPokeball()", ball])
      fixed = locate("EV027", "HGSS_094", nil, [ball])
      $game_switches[990] = false
      [plain, either, mixed, fixed, locate("planta", "HGSS_094", "¿Quieres a este?")]
    end

    probe(:map_names) do
      Object.const_set(:MessageTypes, Module.new) unless defined?(MessageTypes)
      MessageTypes.const_set(:MapNames, 21) unless MessageTypes.const_defined?(:MapNames)
      Object.send(:define_method, :pbGetMessage) { |_type, id| { 90 => "Barracones1", 43 => "Route VIII" }[id].to_s }
      spanish = [90, 43, 305, 14, 40].map { |id| PokeAccess::Locator.map_name(id) }
      saved = PokeAccess::GameLang.method(:code)
      PokeAccess::GameLang.define_singleton_method(:code) { :en }
      begin
        [spanish, PokeAccess::Locator.map_name(305)]
      ensure
        PokeAccess::GameLang.define_singleton_method(:code, saved)
      end
    end

    # A climbing wall of map 43 as the game builds it: with the gloves in the bag it offers the climb, three steps up
    # with Through on; the player below it, facing up.
    probe(:climbing) do
      $game_map.load_grid(["#####", "#...#", "#.#.#", "#.#.#", "#...#", "#####"])
      $game_map.map_id = 43
      up = [TestMoveCmd.new(37)] + [TestMoveCmd.new(4)] * 3 + [TestMoveCmd.new(38), TestMoveCmd.new(0)]
      list = [[111, [12, "$PokemonBag.pbQuantity(PBItems::ESCALADA)>0"]], [101, ["Este muro parece escalable."], 1],
              [102, [["Sí", "No"], 2], 1], [402, [0, "Sí"], 1], [209, [-1, TestMoveRoute.new(up)], 2],
              [402, [1, "No"], 1], [404, [], 1], [411, []], [412, []], [0, []]]
      page = TestPage.new(:trigger => 0, :list => list.map { |c, *a| TestCmd.new(c, *a) })
      wall = TestGameEvent.new(:id => 67, :name => "EV067", :x => 2, :y => 3, :pages => [page])
      $game_map.events.clear
      $game_map.events[67] = wall
      steps = [0, 1].map do |held|
        PokeAccess::Engine.define_singleton_method(:bag_quantity) { |_item| held }
        PokeAccess::World.reset!
        s = PokeAccess::Routes::Moves.assisted(2, 4, [0, -1, 8], 0)
        g = s.gate
        [s.x, s.y, g[:kind]] + (g[:kind] == :field ? [PokeAccess::Routes::Text.gate_route(g)] : [])
      end
      PokeAccess::Engine.define_singleton_method(:bag_quantity) { |_item| 0 }
      PokeAccess::World.reset!
      [PokeAccess::Locator.target_name(wall), steps, PokeAccess::Routes::Moves.assisted(1, 3, [1, 0, 6], 0)]
    end

    # The event of the given id on a map, on the sheet its live page wears (none by default) and with its commands.
    def placed(map, id, list, sheet = "")
      $game_map.map_id = map
      TestGameEvent.new(:id => id, :name => "EV%03d" % id, :pages => [TestPage.new(:sprite => sheet, :list => list)])
    end

    # Whoever's own line, or whoever speaks of them, gives another name than the sheet's or the editor's.
    probe(:own_names) do
      saved = PokeAccess::GameLang.method(:code)
      say = lambda { |line| [TestCmd.new(101, [line])] }
      own = lambda do
        [locate("EV001", "Eric", "No me gusta la civilización"), locate("madre1", "HGSScartago_013", "<b>Señora:</b> Gracias por venir")].map { |said| said[0] } +
          [[163, 10, say.call("<i>Salve, ego Lvcivs svm"), "Polymathy"], [33, 31, say.call("<b>Cepressus:</b> Ven aquí"), "centurión con estandarte"],
           [102, 139, say.call("<b>Emilio:</b> Hola"), "escipión con escudo"]].map { |at| PokeAccess::Locator.target_name(placed(*at)) }
      end
      begin
        spanish = own.call
        PokeAccess::GameLang.define_singleton_method(:code) { :en }
        [spanish, own.call]
      ensure
        PokeAccess::GameLang.define_singleton_method(:code, saved)
      end
    end

    # Events that run after the player or patrol and take them back, by map, id, sheet, editor name, landing tile and what
    # they say next.
    probe(:traps) do
      [[270, 31, "409", "EV031", [18, 32]], [13, 34, "Danáo", "P4", [32, 70]],
       [251, 3, "Torito", "4", [7, 15], "<b>Rey:</b> ¡Has fallado! ¿Quieres intentarlo"]].map do |map, id, sheet, editor, (x, y), line|
        $game_map.map_id = map
        list = [TestCmd.new(201, [0, map, x, y, 0, 0])]
        list.push(TestCmd.new(101, [line])) if line
        ev = TestGameEvent.new(:id => id, :name => editor, :pages => [TestPage.new(:trigger => 2, :sprite => sheet, :list => list)])
        $game_map.events.clear
        $game_map.events[id] = ev
        PokeAccess::World.reset!
        [PokeAccess::Locator.target_name(ev), PokeAccess::Sound::Scene.family_of(ev), PokeAccess::Locator.in_category?(ev, :exits)]
      end
    end

    probe(:leftovers) do
      warp = [TestCmd.new(201, [0, 60, 13, 16, 0, 0])]
      [[163, 52], [163, 40], [99, 72], [232, 29], [52, 52], [171, 7], [171, 63], [171, 66], [171, 96]].map { |map, id| PokeAccess::Locator.hidden?(placed(map, id, warp)) } +
        [PokeAccess::Locator.hidden?(placed(163, 52, warp, "SENADOR1"))]
    end

    probe(:tiles) do
      ashes = [TestCmd.new(101, ["sólo hay cenizas"])]
      shut = [TestCmd.new(101, ["No salir hasta haber vencido la"])]
      open = [TestCmd.new(201, [0, 91, 15, 15, 0, 0])]
      Object.send(:define_method, :pbGetMessage) { |_type, id| id == 91 ? "Pisae" : "" }
      [[87, 4, ashes], [87, 29, ashes], [63, 20, ashes, "000"], [280, 29, shut, "000"], [280, 29, open]].map do |at|
        PokeAccess::Locator.target_name(placed(*at))
      end
    end

    probe(:lettered) do
      const = PBSpecies.method(:getName)
      PBSpecies.define_singleton_method(:getName) { |id| id == 550 ? "Basculin" : const.call(id) }
      locate("EV009", "550r")
    end
    probe(:copied) { locate("Sergio", "HGSS_008", "Mi Mudsdale y yo vamos de ciudad en ciudad") }

    probe(:quest_marks) do
      shade = Struct.new(:red, :green, :blue)
      quest = Struct.new(:color)
      [[168, 107, 226], [255, 186, 107], [18, 235, 170], [255, 255, 255]].map do |rgb|
        PokeAccess::Quests.color_mark(quest.new(shade.new(*rgb)))
      end
    end

    probe(:shiny_icons) do
      def pbPokemonIconFile(pk)
        "Graphics/Icons/icon#{pk.species}#{pk.shiny? ? { 669 => 's', 800 => 's_1' }[pk.species] : ''}"
      end
      [669, 800, 25].map { |id| PokeAccess::Party.member_line(TestPoke.build(:name => "Tito", :species => id, :shiny => true)) }
    end
  RUBY

  profile "africanus", WORLD, PLAY

  test "the party tells a shiny member only by an icon of its own, which few species have" do
    assert_equal [true, true, false], played(:shiny_icons).map { |line| line.include?(t(:pk_shiny)) }
  end

  test "what the makers left on the maps while testing is out of the lists, and nothing else is" do
    assert_equal [true, false, true, true, false, true, true, true, false, false], played(:leftovers)
  end

  test "someone whose lines give another name than their sheet or the editor is said by the one they give, as each game writes it" do
    spanish, english = played(:own_names)
    assert_equal ["Ermitaño", "Señora", "Lvcivs", "Cepressus", "Emilio Paulo"], spanish
    assert_equal ["Hermit", "Madam", "Lvcivs", "Cepressus", "Aemilius Paulus"], english
  end

  test "the jars of ashes, the banquet's chest and the tower's shut way out are said by what their tiles show" do
    assert_equal [t(:af_n_urn), t(:af_n_urn), t(:loc_chest), t(:af_exit_shut, :map => "Pisae"),
                  t(:loc_exit_to, :map => "Pisae")], played(:tiles)
  end

  test "a Pokemon on a lettered sheet is said by its species, and a name copied over several people by none" do
    assert_equal ["Basculin", :objects], played(:lettered)
    assert_equal [t(:loc_person), :people], played(:copied)
  end

  test "a quest whose name is painted in a colour of its own says it" do
    assert_equal [t(:af_quest_purple), t(:quest_in_orange), t(:edas_quest_blue), nil], played(:quest_marks)
  end

  test "a figure is said by the name the game's dialogue gives them, whatever the editor calls the event" do
    assert_equal [%w[Paulo people], %w[Publio people], %w[Teuto people], %w[Aníbal people],
                  ["Pequeño Aníbal", "people"], ["Emilio Paulo", "people"]], named(:figures)
  end

  test "whoever a sheet only shows the trade of is said by it, or by their own line, a disguise kept" do
    assert_equal ["Senador", "Byblos", "Matrona", "Encapuchado"], played(:roles).map(&:first)
    assert_equal [%w[Historiador people]] * 2, named(:historian)
  end

  test "what runs after the player or patrols and takes them back is a moving trap by its own name, no way out" do
    assert_equal [["Especie 409", :trap, false], ["Griego", :trap, false], ["Tauros", :trap, false]], played(:traps)
  end

  test "a figure whose own line hides their name is unknown until it says it" do
    assert_equal [t(:msg_speaker_unknown), :people], played(:hidden_figure)
  end

  test "a soldier is said by the class they fight as, or by who speaks unless a figure opens the scene" do
    unit = t(:af_n_unit, :kind => "Hastatvs")
    assert_equal ["Hastatvs", "Cartaginés", "Soldado", "Hastatvs", "Cepressus", unit, "Legionario"],
                 played(:soldiers).map(&:first)
  end

  test "the consul of Cannae on a senator's sheet is said by his name, as each game writes it" do
    assert_equal %w[Varrón Senador Varro], played(:consuls)
  end

  test "a recruit is said by the name the camp gives them" do
    assert_equal ["Hevio", :people], played(:recruit)
  end

  test "the player's double in a scene is said by the player's name" do
    assert_equal ["Aulo", "Aulo", "Aulo", t(:af_conductor)], played(:double).map(&:first)
  end

  test "someone on a plain sheet keeps the editor's word, or is said by their own line, never by a figure's" do
    person = t(:loc_person)
    assert_equal ["Granjero", "Rey", person, person, person], played(:plain_people).map(&:first)
  end

  test "the English game's names are said as it writes them" do
    assert_equal %w[Laelius King Matron Historian Historian], played(:english).map(&:first)
  end

  test "fires, dust and what the chest's sheet shows are things" do
    assert_equal [[t(:af_n_fire), :objects], [t(:af_n_fire), :objects], [t(:af_n_dust), :objects]],
                 played(:things)[0, 3]
    assert_equal [t(:loc_chest), "Espada", "Trono dorado"].map { |name| [name, :objects] }, played(:things)[3, 3]
  end

  test "a bull to dodge is the Pokemon it draws, not the king who speaks once it hits" do
    assert_equal ["Tauros", :objects], played(:bull)
  end

  test "an item ball is an object said by what it holds, unless the random mode swaps it" do
    named = [t(:loc_object_named, :name => "MT86"), :objects]
    assert_equal [named, named, [t(:loc_object), :objects], named, ["Poké Ball", :objects]], played(:balls)
  end

  test "an exit says a map as the game's banner does, less the mappers' numbers, notes and the legendary of a cave" do
    spanish, english = played(:map_names)
    assert_equal ["Barracones", "Route VIII", "Cueva", "Casa"], spanish[0, 4]
    refute_nil spanish[4], "one the table lacks keeps the editor's name"
    assert_equal "Cave", english
  end

  test "a climbing wall routes across as a gate that asks for the gloves, and as a press once they are held" do
    name, steps, sideways = played(:climbing)
    assert_equal t(:af_n_climb_wall), name
    need = t(:loc_gate_route_need, :what => t(:af_n_climb_wall), :move => "Guantes escaladores")
    assert_equal [[2, 1, :field, need], [2, 1, :act]], steps
    assert_nil sideways, "only the way its climb goes"
  end

  private

  # A probe's names with their categories as strings.
  def named(probe)
    played(probe).map { |name, cat| [name, cat.to_s] }
  end
end
