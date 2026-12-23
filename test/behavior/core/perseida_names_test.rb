# What Pokemon Perseida's events, people, maps, starters and pictures are called, with the profile loaded whole over events
# shaped like the game's: the cast under the name their name box gives them so far, a Pokemon in disguise by its disguise, a
# sheet of several things by the frame it draws, and the editor's shorthand never. In a process of its own, since its
# overrides would reach every other test here.
class PerseidaNamesTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    ACTIVARMANA = 47
    VARMANA = 121
    def pbMaxMana; 200; end
    def pbGoldCountDisplay; 12.5; end
    def pbGoldUnit(complete = false); complete ? " Coronas" : "<s> C</s>"; end
    def colorQuest(color); "hex-#{color}"; end

    module MessageTypes; MapNames = 21; end

    module PBSpecies
      PYROAR = 668
      SEAPPY = 1017
      WINGULL = 278
      NAMES = { 668 => "Pyroar", 1017 => "Seappy", 163 => "Hoothoot", 278 => "Wingull" }
      def self.getName(id); NAMES.fetch(id, "Especie#{id}"); end
    end

    class PokemonGlobalMetadata
      attr_accessor :boxRanch
    end

    # 0287_Pokemon_StarterSelection: the Pokemon inside each ball, and the ball the cursor is on. A frame moves it or presses
    # the ball, whose question a test answers: a yes keeps the ball in @starter.
    class PokemonStarterSelection
      Inside = Struct.new(:name, :species, :type1, :type2)

      def initialize
        @select = 1
        @starter = 0
        @data = { "pkmn_1" => Inside.new("Herbamus", 1011, 0, 0), "pkmn_2" => Inside.new("Pyraphar", 1014, 0, 0) }
      end

      def gettinginput(to = nil, answer = nil)
        @pokemon = @data["pkmn_#{@select}"]
        @select = to if to
        pressBall(answer) unless answer.nil?
      end

      def pressBall(answer)
        @starter = @select if answer
      end
    end

  RUBY

  PLAY = <<-'RUBY'
    # An event as the map shows it: name, sheet, frame ([row, column]), trigger and the commands of its page.
    def ps_event(name, sheet, opts = {})
      row, column = opts[:frame] || [0, 0]
      page = TestPage.new(:trigger => opts[:trigger] || 0, :sprite => sheet, :list => (opts[:list] || []) + [TestCmd.new(0, [])])
      ev = TestGameEvent.new(:id => opts[:id] || 7, :x => 5, :y => 5, :name => name, :pages => [page])
      ev.direction = row * 2 + 2
      ev.define_singleton_method(:pattern) { column }
      ev.define_singleton_method(:opacity) { opts[:opacity] || 255 }
      ev
    end

    # Runs the block with the game in English, whose script texts turn "Aurora" into "Dawn" though the box never asks them.
    def ps_in_english
      verbose, $VERBOSE = $VERBOSE, nil
      kept = method(:_INTL)
      PokeAccess::GameLang.singleton_class.send(:alias_method, :kept_code, :code)
      PokeAccess::GameLang.define_singleton_method(:code) { :en }
      Object.send(:define_method, :_INTL) { |text, *args| kept.call(text == "Aurora" ? "Dawn" : text, *args) }
      yield
    ensure
      PokeAccess::GameLang.singleton_class.send(:alias_method, :code, :kept_code)
      Object.send(:define_method, :_INTL) { |*args| kept.call(*args) }
      $VERBOSE = verbose
    end

    def ps_says(*lines); lines.map { |line| TestCmd.new(101, [line]) }; end
    def ps_script(line); [TestCmd.new(355, [line])]; end
    def ps_common(id); [TestCmd.new(117, [id])]; end

    def ps_name(*args)
      PokeAccess::Locator.clear_verdicts
      PokeAccess::Locator.target_name(ps_event(*args))
    end

    def ps_on(map, switches = {}, variables = {})
      $game_map.map_id = map
      switches.each { |id, on| $game_switches[id] = on }
      variables.each { |id, n| $game_variables[id] = n }
      yield
    ensure
      switches.each_key { |id| $game_switches.delete(id) }
      variables.each_key { |id| $game_variables.delete(id) }
    end

    class << $game_map
      attr_accessor :map_id
    end

    probe(:name_box) do
      speaks = lambda { |line| PokeAccess.clean(line) }
      ps_on(1) do
        [speaks.call("\\tg[A?]Hola."), speaks.call("\\tg[Gnomura]Hola."), speaks.call("\\tg[Aurora?]Hola."),
         speaks.call("\\tg[<c3=E8B0D8,D030C0>Estudiante</c3>]Hola."),
         ps_on(1, 83 => true, 92 => true) { [speaks.call("\\tg[Gnomura]Hola."), speaks.call("\\tg[Aurora?]Hola.")] }]
      end
    end

    # A bubble over the marker of the dream's voices and one over a member of the family, then a plain message.
    probe(:bubbles) do
      kept = $PokemonTemp
      $PokemonTemp = Struct.new(:speechbubble_bubble, :speechbubble_talking).new(1, 5)
      $game_map.events[5] = ps_event("Bubble", "", :id => 5)
      $game_map.events[40] = ps_event("EV040", "CorlitleoM", :id => 40)
      voice = PokeAccess.clean("\\tg[Azetheria]Buen deseo.")
      $PokemonTemp.speechbubble_talking = 40
      member = PokeAccess.clean("\\tg[Miembro]¡Yujú!")
      $PokemonTemp.speechbubble_bubble = nil
      $PokemonTemp.speechbubble_talking = 5
      $game_map.events.delete(5)
      $game_map.events.delete(40)
      plain = PokeAccess.clean("\\tg[Mamá]Hola.")
      $PokemonTemp = kept
      [voice, member, plain]
    end

    probe(:cast) do
      talk = ps_says("...")
      [ps_on(4) { ps_name("EV001", "Blazer", :list => talk) }, ps_on(1) { ps_name("EV001", "Blazer", :list => talk) },
       ps_on(40) { ps_name("EV001", "Karliah", :list => talk) },
       ps_on(40, {}, 44 => 3) { ps_name("EV001", "Karliah", :list => talk) },
       ps_on(1) { ps_name("Cazabichos", "Ryan", :list => talk) }, ps_on(1, 107 => true) { ps_name("Cazabichos", "Ryan", :list => talk) },
       ps_on(172) { ps_name("Aurora", "Heroes-Aurora", :list => talk) }]
    end

    probe(:english) do
      talk = ps_says("...")
      ps_in_english do
        [ps_on(4) { ps_name("EV001", "Mama", :list => talk) }, ps_on(1) { ps_name("EV001", "Pine", :list => talk) },
         ps_on(1) { ps_name("EV001", "CorlitleoM") }, ps_on(1) { ps_name("EV001", "Karliah", :list => talk) },
         ps_on(1) { ps_name("EV001", "Chica 1", :list => ps_says("\\tg[Mom]Hi.", "\\tg[Girl]Hi.")) },
         ps_on(1, 92 => true) { PokeAccess.clean("\\tg[Aurora?]Hi.") }]
      end
    end

    probe(:unseen) do
      hidden = lambda { |*args| PokeAccess::Locator.hidden?(ps_event(*args)) }
      ps_on(172) do
        boss = ps_script("pbWildBattle(:SPECTROME,20)")
        [hidden.call("Spectrome", "1074", :opacity => 0, :list => boss), hidden.call("Spectrome", "1074", :list => boss),
         hidden.call("Karliah", "Karliah", :opacity => 0), hidden.call("Bloq", "001", :opacity => 0, :list => ps_says("Cerrada..."))]
      end
    end

    probe(:speakers) do
      ps_on(1) do
        [ps_name("NPC1 Der", "Chica 1", :list => ps_says("\\tg[Joven Sofía]Hola.")),
         ps_name("Tipo1", "Hermandad Sombra", :list => ps_says("\\tg[Tipo Sospechoso]Largo.")),
         ps_name("Tipo1", "Hermandad Sombra"), ps_name("EV003", "Muerto"),
         ps_name("NPC1", "Chica 1", :list => ps_says("\\tg[Karliah]Hola.", "\\tg[r]Hola.", "\\tg[Tendera]Hola."))]
      end
    end

    probe(:things) do
      ps_on(1) do
        [ps_name("Gimmighoul", "Cofre2", :list => ps_script("pbWildBattle(:GIMMIGHOUL,20)")),
         ps_name("Gimmighoul", "Cofre2", :frame => [3, 0]), ps_name("Item", "CofreMana"),
         ps_name("Carrito", "Agujero", :frame => [0, 2], :list => ps_says("...")), ps_name("EV004", "Agujero", :list => ps_says("...")),
         ps_name("EV005", "Huevo", :frame => [0, 1], :list => ps_says("...")),
         ps_name("Rojo", "Muros Gym", :frame => [2, 2], :list => ps_says("...")),
         ps_name("Caldero", "Ryan_2", :frame => [1, 1], :list => ps_says("...")),
         ps_name("EV009", "EstatuasBardo", :list => ps_script("pbPlayCry(PBSpecies::PYROAR)")),
         ps_name("Huego(Seappy)", "zStarter3", :list => ps_says("...")), ps_name("Hierba", "Hierbas"),
         ps_name("Grada1", "Gente Gradas"), ps_name("EV018", "Guardia Real Bony_body"),
         ps_name("Trainer(3)", "278_1", :trigger => 2, :list => ps_says("\\tg[Alcalde]Hay que hacer algo."))]
      end
    end

    probe(:fixtures) do
      ps_on(1) do
        [ps_name("EV001", "", :list => ps_common(17)), ps_name("EV001", "", :list => ps_common(30)),
         ps_name("EV001", "", :list => ps_common(32)), ps_name("EV001", "", :list => ps_script("pbCartelRuta(1)")),
         ps_name("EV001", "003-Brillo Objeto", :list => ps_script("textbook(\"Mana\")")),
         ps_name("Expendedora 1", "", :list => ps_says("Es una máquina.")),
         ps_name("EV001", "", :list => ps_script("pbSlotMachine(1)")), ps_name("EV001", "", :list => ps_script("pbRoulette"))]
      end
    end

    probe(:unlisted) do
      hidden = lambda { |*args| PokeAccess::Locator.hidden?(ps_event(*args)) }
      $PokemonGlobal = PokemonGlobalMetadata.new
      $PokemonGlobal.boxRanch = 0
      $PokemonStorage = [[Struct.new(:species).new(668)]]
      ps_on(104) do
        [hidden.call("Farola", "light1"), hidden.call("Farola", "light1", :list => ps_says("Una farola.")),
         hidden.call("PC MON 2", ""), ps_name("PC MON 1", "668")]
      end
    end

    probe(:berries) do
      bush = lambda { |*args| PokeAccess::Locator.target_name(ps_event(*args)) }
      jumps = TestCmd.new(209, [0, nil])
      fight = TestCmd.new(111, [12, "pbWildBattle(PBSpecies::ELECTRODE,40,1,false)"])
      picked = ps_script("pbPickBerry(:CHESTOBERRY,4)")
      [ps_on(18) { bush.call("Apricorn tree", "berrytreeCHESTOBERRY", :list => picked) },
       ps_on(18) { bush.call("Apricorn tree", "invisible", :list => ps_script("pbBerryPlant")) },
       ps_on(24) do
         trap = ps_event("Apricorn tree", "Itemball", :id => 27, :list => [jumps, fight])
         $game_map.events[27] = trap
         World.next_frame
         known = PokeAccess::Locator.method(:wild_call_species)
         PokeAccess::Locator.define_singleton_method(:wild_call_species) { |s| s =~ /ELECTRODE/ ? "Electrode" : nil }
         said = PokeAccess::Locator.target_name(trap)
         PokeAccess::Locator.define_singleton_method(:wild_call_species, known)
         said
       end]
    end

    # Whose turn it is: two events with one conversation (map 106), a guard of a pair (66), the cable car's clerk, whose
    # passengers speak once it has left (97), a leader under another's sheet (54), and one whose name comes later (3).
    probe(:turns) do
      hada = ps_says("\\tg[Niño]Mamaaa.", "\\tg[Señora]A traición hijo, a traición.")
      guards = ps_says("\\tg[Guardia Real 1]Y aún no hay ni rastro.", "\\tg[Guardia Real 2]O se sabe ocultar muy bien.")
      ride = ps_says("¿Usar el teleferico?") + [TestCmd.new(201, [0, 97, 4, 24, 0, 0])] + ps_says("\\tg[Bebe]Joe.")
      [ps_on(106) { ps_name("EV014", "Nino Elfo", :id => 14, :list => hada) },
       ps_on(106) { ps_name("EV015", "Srt.Aroma", :id => 15, :list => hada) },
       ps_on(106) { ps_name("EV015", "Srt.Aroma", :id => 15, :list => ps_says("\\tg[Señora]Nunca confíes.")) },
       ps_on(66) { ps_name("EV009", "Guardia Real", :id => 9, :list => guards) },
       ps_on(66) { ps_name("EV015", "Guardia Real 2", :id => 15, :list => guards) },
       ps_on(97) { ps_name("EV011", "Operario", :id => 11, :list => ride) },
       ps_on(54) { ps_name("Lutum", "Lutum", :id => 6, :list => ps_says("\\tg[Sucellus]¡Bua, ja, ja!")) },
       ps_on(3) { ps_name("Cynan", "Cientifica2", :id => 7, :list => ps_says("\\tg[Investigadora]¡Buenas!", "\\tg[Cynan]Soy Cynan.")) }]
    end

    probe(:sellers) do
      mart = ps_script("pbPokemonMartNoSell([:POTION])")
      ps_on(60) do
        [ps_name("EV021", "Corredor", :list => ps_says("\\tg[Chico]¡Hola!") + mart),
         ps_name("EV001", "Qualia(Xatu)", :list => ps_says("\\tg[Comerciante Qualia]¡Bienvenida!") + mart + ps_says("\\tg[Qualia]¡Gracias!")),
         ps_name("EV021", "Corredor", :list => ps_says("\\tg[Chico]¡Hola!"))]
      end
    end

    # The shut door of the gym of Cetus, and the Pokemon its own box calls otherwise than its sheet (map 98).
    probe(:own_words) do
      [ps_on(69) { ps_name("Puerta Gimnasio", "doors6") }, ps_on(69) { ps_name("Puerta", "doors6") },
       ps_on(98) { ps_name("Spectrome", "974", :list => ps_says("\\tg[Spectrome]¿Tooomeee?")) }]
    end

    probe(:maps) do
      NAMES_NOW = { 72 => "Palacio Perseo[Ataque]", 7 => "Sagitta Academy" }
      def pbGetMessage(type, id); type == MessageTypes::MapNames ? NAMES_NOW[id].to_s : ""; end
      [72, 7].map { |id| PokeAccess::Locator.map_name(id) }
    end

    probe(:starter) do
      scene = PokemonStarterSelection.new
      opened = said { scene.gettinginput }
      moved = said { scene.gettinginput(2) }
      refused = said { scene.gettinginput(nil, false) }
      [opened, moved, refused, said { scene.gettinginput(nil, true) }]
    end

    probe(:pictures) do
      ["Title", "Title2", "Title3", "mafia_intro_1", "Galeria/Wallace-Elena"].map { |file| PokeAccess::PictureCues.text_for(file) }
    end
  RUBY

  profile "perseida", WORLD, PLAY

  test "the name box writes a stranger's alias as the game rewrites it, and a coloured name without its tag" do
    stranger, seller, hero, coloured, known = played(:name_box)
    assert_equal "Chica Peliroja: Hola.", stranger
    assert_equal "Mercader extraño: Hola.", seller
    assert_equal "#{t(:msg_speaker_unknown)}: Hola.", hero
    assert_equal "Estudiante: Hola.", coloured
    assert_equal ["Gnomura: Hola.", "Aurora: Hola."], known
  end

  test "a bubble over no one in sight, which the game leaves with no name box, gives no name" do
    assert_equal ["Buen deseo.", "Miembro: ¡Yujú!", "Mamá: Hola."], played(:bubbles)
  end

  test "one of the cast is called what their lines call them by then, and a hero no one has named is unknown" do
    b_masked, blazer, k_masked, karliah, bug_catcher, ryan, hero = played(:cast)
    assert_equal ["Entrenador novato", "Blazer"], [b_masked, blazer]
    assert_equal ["Entrenadora confiada", "Karliah"], [k_masked, karliah]
    assert_equal ["Cazabichos", "Ryan"], [bug_catcher, ryan]
    assert_equal t(:msg_speaker_unknown), hero
  end

  test "in English the cast goes by the names its messages carry, and a hero by the name the box never translates" do
    assert_equal ["Mom", "Professor Pine", "Member of the Corlitleo", "Karliah", "Girl", "Aurora: Hi."], played(:english)
  end

  test "one of the cast or a Pokemon left unseen until its scene stays out of the list, and an unseen shut door does not" do
    assert_equal [true, false, true, false], played(:unseen)
  end

  test "another person is called by the box of their own lines, else by their looks" do
    sofia, suspect, hooded, fallen, seller = played(:speakers)
    assert_equal "Joven Sofía", sofia
    assert_equal "Tipo Sospechoso", suspect
    assert_equal t(:zn_hooded), hooded
    assert_equal t(:perseida_fallen), fallen
    assert_equal "Tendera", seller
  end

  test "a thing is called by what its sheet draws in that frame, with nothing of the Pokemon inside a chest" do
    shut, open, mana, cart, hole, egg, wall, pot, statue, seappy, herb, crowd, body, wingull = played(:things)
    assert_equal "#{t(:loc_chest)}, #{t(:loc_container_closed)}", shut
    assert_equal "#{t(:loc_chest)}, #{t(:loc_container_open)}", open
    assert_equal "#{t(:perseida_mana_chest)}, #{t(:loc_container_closed)}", mana
    assert_equal [t(:perseida_cart), t(:op_hole)], [cart, hole]
    assert_equal t(:if_nest_egg), egg
    assert_equal t(:perseida_cetus_red_off), wall
    assert_equal t(:perseida_cauldron), pot
    assert_equal t(:perseida_bard_cry_statue, :species => "Pyroar"), statue
    assert_equal "Seappy", seappy
    assert_equal [t(:perseida_herb), t(:sv_ev_crowd), t(:perseida_headless_body)], [herb, crowd, body]
    assert_equal "Wingull", wingull
  end

  test "a fixture the map's tiles draw is called by what its page calls" do
    assert_equal [:perseida_honey_tree, :perseida_claw_machine, :loc_sign_vending, :perseida_route_sign, :rea_ev_book,
                  :loc_sign_vending, :anil_slot_machine, :perseida_roulette].map { |key| t(key) }, played(:fixtures)
  end

  test "lights with nothing to do and the meadow's empty places are left out, and its Pokemon named by their slot" do
    light, lamp, empty, pyroar = played(:unlisted)
    assert_equal [true, false, true], [light, lamp, empty]
    assert_equal "Pyroar", pyroar
  end

  test "a berry bush under the editor's apricorn name is a berry plant, and a trap ball under it a ball like any other" do
    ripe, planted, trap = played(:berries)
    assert_includes ripe, t(:loc_berry_plant)
    assert_equal t(:loc_berry_patch), planted, "nothing planted there yet"
    assert_equal t(:loc_object), trap
  end

  test "each one goes by the name of their own turn, not by another's in the same scene" do
    boy, mother, alone, first, second, clerk, leader, researcher = played(:turns)
    assert_equal %w[Niño Señora Señora], [boy, mother, alone]
    assert_equal ["Guardia Real 1", "Guardia Real 2"], [first, second]
    assert_equal "Operario", clerk
    assert_equal "Sucellus", leader
    assert_equal "Investigadora", researcher
  end

  test "someone who sells says so after their name, unless the name tells" do
    boy, qualia, talker = played(:sellers)
    assert_equal "Chico, #{t(:loc_shopkeeper)}", boy
    assert_equal "Comerciante Qualia", qualia
    assert_equal "Chico", talker
  end

  test "a gym's shut door is the gym's, and a Pokemon goes by the name its own box gives it" do
    assert_equal [t(:perseida_gym_door), t(:rea_ev_door), "Spectrome"], played(:own_words)
  end

  test "a map is called as the game's own table names it, less the editor's note" do
    assert_equal ["Palacio Perseo", "Sagitta Academy"], played(:maps)
  end

  test "the starter's balls are said by their place, the Pokemon inside only by the game's own question" do
    opened, moved, refused, taken = played(:starter)
    ball = t(:if_ka_ball)
    assert_includes opened.flatten.join(" "), ball
    assert_includes moved.flatten.join(" "), ball
    refute_includes (opened + moved).flatten.join(" "), "Herbamus"
    refute_includes (opened + moved).flatten.join(" "), "Pyraphar"
    assert_includes refused.flatten.join(" "), ball
    assert_equal [], taken
  end

  test "the title card is said once, by its last picture, and a drawing in the mod's words" do
    title, second, card, boss, drawing = played(:pictures)
    assert_equal [nil, nil], [title, second]
    assert_includes card, "Pokémon Perseida"
    assert_includes boss, "Corlitleo"
    assert_equal t(:perseida_pic_wallace), drawing
  end
end
