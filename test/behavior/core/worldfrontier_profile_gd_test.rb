# World Frontier's profile loaded whole, with the common it imports, over doubles with the shape of its scripts: the
# summary's first and columns pages, the item icon of its party panels, the field its battles open with, its
# achievements' progress, its language list's title, and the locator's names, the Battle Temple's own events included.
# In a process of its own, since its overrides would reach every other test here.
class WorldfrontierProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    require File.join(Harness::ROOT, "test", "support", "tile_world")
    $game_self_switches = {}
    $PokemonGlobal = Struct.new(:frente_pwt_regalo_lideres).new(false)

    # Its battle and scene (0151_Battle, 0191_Battle_Scene) as far as their messages go, and the Battle Camera's edit of
    # the scene (001_Camera): the intro shows the battle's first message, and the one the battle asks for is dropped.
    require File.join(Harness::ROOT, "test", "support", "sky_messages")
    module Battle
      attr_reader :scene
      def pbDisplay(msg); @scene.pbDisplayMessage(msg); end
      def pbDisplayBrief(msg); @scene.pbDisplayMessage(msg, true); end
      def pbDisplayPaused(msg); @scene.pbDisplayPausedMessage(msg); end
      class Scene
        [:pbDisplayMessage, :pbDisplayPausedMessage].each { |meth| remove_method(meth) }
        include SkyMessages
        alias ebs_pbDisplayPausedMessage pbDisplayPausedMessage
        def pbDisplayPausedMessage(msg)
          return @ebs_suppress_next_paused = false if @ebs_suppress_next_paused
          ebs_pbDisplayPausedMessage(msg)
        end
        alias ebs_pbDisplayMessage pbDisplayMessage
        def pbDisplayMessage(msg, brief = false)
          return @ebs_suppress_next_paused = false if @ebs_suppress_next_paused && !brief
          ebs_pbDisplayMessage(msg, brief)
        end
        def ebs_intro_with_zoom(msg)
          pbDisplayPausedMessage(msg)
          @ebs_suppress_next_paused = true
        end
      end
    end
    class WfMessageBattle
      include Battle
      def initialize(scene); @scene = scene; end
    end

    # The classes the temple's trainers fight as, under the names the game's data gives them.
    module GameData
      class TrainerType
        NAMES = { :CALVO => "Calvo", :LIDER => "Líder" }
        def self.try_get(id); NAMES[id.to_sym] ? new(id.to_sym) : nil; end
        def self.get(id); try_get(id); end
        def initialize(id); @i = id; end
        def name; NAMES[@i]; end
      end
    end

    # The main stats, in the order the summary's columns page lists them.
    module GameData
      class Stat
        MAIN = [:HP, :ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED]
        def self.each_main; MAIN.each { |s| yield get(s) }; end
        def id; @i; end unless method_defined?(:id)
      end
    end

    # The temple's data: the info of each trainer it placed, by event.
    module BattleTemple
      def self.data; { :trainers => { 24 => { :name => "Aníbal", :trainer_type => :LIDER } } }; end
    end

    # 001_OpeningField.rb cut down: a battle whose field is already drawn swallows the messages that tell it.
    module FrenteOpeningFieldDisplay
      def pbDisplay(msg); return if wf_skip_opening_field_display?(msg); super; end
      def wf_skip_opening_field_display?(msg); @drawn && msg =~ /sol|dimensiones/ ? true : false; end
    end
    class WfFieldBattle
      def initialize(drawn); @drawn = drawn; end
      def pbDisplay(msg); pbMessageDisplay(nil, msg); end
      prepend FrenteOpeningFieldDisplay
    end

    # 000_Logros.rb and 002_Logros_WF.rb cut down: the achievements, which all begin at LOGRO_OCULTO, the state each one is
    # kept in and the screen, whose loop paints the focused one on entry and on each move.
    class Logros
      LOGRO_OCULTO = 1; LOGRO_ACTIVO = 2; LOGRO_COMPLETADO = 3
      NOMBREOCULTO = "????"
      def self.logros
        [["WF_01", "Primer paso", "Gana.", LOGRO_OCULTO], ["WF_02", "Racha", "Gana 30.", LOGRO_OCULTO],
         ["WF_03", "Símbolo", "Consigue uno.", LOGRO_OCULTO]]
      end
    end
    module WF_Logros
      DEBUG_MOSTRAR_PROGRESO = true
      def self.progreso_texto(id); { "WF_02" => "12/30", "WF_03" => "1/1" }[id]; end
    end
    WF_KEPT = { "WF_03" => Logros::LOGRO_COMPLETADO }
    class LogroIcon
      attr_reader :index
      def initialize(index); @index = index; end
      def name; Logros.logros[index][1].to_s; end
      def desc; Logros.logros[index][2].to_s; end
      def status; WF_KEPT[Logros.logros[index][0]] || Logros::LOGRO_OCULTO; end
    end
    class Logros_Scene
      def initialize(moves)
        @moves = moves
        @indexSel = 0
        @descOffset = 0
        @logros = (0...Logros.logros.size).map { |i| LogroIcon.new(i) }
        pbUpdate
      end

      def pbUpdate
        showTexts(0)
        loop do
          Graphics.update
          break if @moves.empty?
          wf_set_selection(@indexSel + @moves.shift)
        end
      end

      def wf_set_selection(new_index)
        @indexSel = new_index % @logros.size
        showTexts(@indexSel)
      end

      def showTexts(index); @shown = @logros[index].name; end
    end

    # The bag's own team panels, chosen among in a loop of its own.
    class PokemonBag_Scene
      def initialize(panels)
        @sprites = {}
        panels.each_with_index { |panel, i| @sprites["pokemon#{i}"] = panel }
        @activecmd = 0
      end
      def pbChoosePoke; Graphics.update; end
    end

    # The Mystery Gift's end (026_UI_MysteryGift): the gift comes down the screen, then the message.
    def pbReceiveGiftAnimation(gift, trainer, mg_viewport = nil); pbMessageDisplay(nil, "¡Se ha recibido el regalo!"); end

    # Lin's language list as far as its title goes.
    class LanguageOption_Scene
      def initialize; @sprites = { "title" => Struct.new(:text).new("IDIOMA / LANGUAGE") }; end
      def update; :updated; end
    end

    # 0093_TextEntry.rb and 0092_Messages.rb cut down: the field a search types in, a key at a time, up to its length.
    class WindowTextEntryKeyboardPerKey
      Helper = Struct.new(:text) do
        def insert(ch); text.length < 5 ? (self.text = text + ch; true) : false; end
        def delete; text.empty? ? false : (self.text = text[0..-2]; true); end
      end
      def initialize(text); @helper = Helper.new(text); end
      def insert(ch); return false unless @helper.insert(ch); true; end
      def delete; return false unless @helper.delete; true; end
    end
    def pb_free_text_with_on_input(_msg_window, current_text, _password_box, _max_length, _width = 240, keys = nil)
      keys.call(WindowTextEntryKeyboardPerKey.new(current_text))
    end

    # A Pokemon as the summary's pages read it.
    class WfSumMon
      attr_accessor :gmax, :able
      def initialize; @able = true; end
      def gmax_factor?; @gmax; end
      def dynamax_able?; @able; end
      def dynamax_lvl; 7; end
      def current_mechanic_name; "Teracristal"; end
      def ev; { :HP => 2, :ATTACK => 32, :SPEED => 32 }; end
      def totalhp; 150; end
      def attack; 120; end
      def defense; 80; end
      def spatk; 70; end
      def spdef; 85; end
      def speed; 130; end
      def happiness; 200; end
      def item; :LEFTOVERS; end
    end
    class Pokemon; EV_LIMIT = 66 unless const_defined?(:EV_LIMIT); end
  RUBY

  PLAY = <<-'RUBY'
    # The mod's frame runs with the engine's.
    def Graphics.update; PokeAccess::Frame.run_pollers; end

    # An event as the locator meets it: its map, id, editor name and its pages' [sheet, script calls, self switch], the
    # live one the last whose switch, if any, is on.
    def wf_event(map, id, name, pages, live = 0)
      built = pages.map do |sheet, calls, self_switch, trigger|
        list = (calls || []).map { |c| TestCmd.new(355, [c]) } + [TestCmd.new(0, [])]
        TestPage.new(:sprite => sheet, :list => list, :trigger => trigger || 0,
                     :condition => self_switch ? { :self_switch_valid => true, :self_switch_ch => self_switch } : {})
      end
      ev = TestGameEvent.new(:id => id, :name => name, :pages => built, :active_page => built[live])
      ev.instance_variable_set(:@map_id, map)
      ev
    end

    def wf_name(*args); PokeAccess::Locator.target_name(wf_event(*args)); end

    # A battle's first lines, its first one asked for as given: the intro's own words, or a raid's others.
    def wf_opening(shown, asked, how)
      battle = WfMessageBattle.new(Battle::Scene.new)
      SkyMessages.clocked do
        said do
          battle.scene.ebs_intro_with_zoom(shown)
          SkyMessages.waited += 3.0
          battle.send(how, asked)
          battle.pbDisplayBrief("¡Adelante, Pikachu!")
          battle.pbDisplay("¡Pero falló!")
        end
      end
    end
    probe(:bag_and_back) { [:bt_cmd_bag, :pc_cancel].map { |key| PokeAccess::BattleScene.command_word(key) } }
    probe(:messages) do
      wild = "¡Un Onix salvaje te corta el paso!"
      [[wild, wild, :pbDisplayPaused], [wild, wild, :pbDisplay],
       ["¡Un Onix dinamaxizado te corta el paso!", wild, :pbDisplayPaused]].map { |args| wf_opening(*args) }
    end
    probe(:summary) do
      mon = WfSumMon.new
      plain = PokeAccess::Summary.trainer_facts(mon)
      mon.gmax = true
      mon.able = false
      [plain, PokeAccess::Summary.trainer_facts(mon), PokeAccess::Dynamax.meter(mon), PokeAccess::EnhancedPokemonUI.happiness(mon)]
    end
    probe(:columns) { PokeAccess::SummaryGameData.allstats_text(WfSumMon.new) }
    # A move whose category is the one its icon draws for this Pokemon, not its data's.
    WfMove = Struct.new(:id, :name, :shown) do
      def type; :WATER; end
      def pp; 15; end
      def total_pp; 20; end
      def display_type(_pk); :WATER; end
      def display_category(pk); pk.name == "Onix" ? shown : 2; end
    end
    probe(:move_categories) do
      pk = TestPoke.build(:name => "Onix", :moves => [WfMove.new(:SURF, "Surf", 1), WfMove.new(:TACKLE, "Placaje", 0)])
      PokeAccess::SummaryGameData.moves_text(pk)
    end
    # The party panels as 0336_UI_Party and 0564_Party UI build them: the ball sprite kept under the ball's id.
    def wf_party(*mons)
      scene = PokemonParty_Scene.new(mons)
      PokeAccess.ivar(scene, :@sprites).each_value do |panel|
        sprite = Object.new
        sprite.instance_variable_set(:@current_mode, "ULTRABALL_sel")
        panel.instance_variable_set(:@ballsprite, sprite)
      end
      scene
    end

    probe(:party) do
      scene = wf_party(Poke.build(:name => "Uno"), Poke.build(:name => "Dos", :item => :LEFTOVERS))
      moved = said { scene.move_cursor(1) }
      kept = PokeAccess::Info.row_text
      back = said { scene.pbChoosePokemon; scene.pbChoosePokemon }
      [moved, kept, back, said { scene.move_cursor(0) }]
    end
    probe(:bag_party) do
      panel = Object.new
      panel.instance_variable_set(:@pokemon, Poke.build(:name => "Dos", :item => :LEFTOVERS))
      said { PokemonBag_Scene.new([panel]).pbChoosePoke }
    end
    probe(:field) do
      said { WfFieldBattle.new(true).pbDisplay("¡Hace mucho sol!"); WfFieldBattle.new(true).pbDisplay("¡Adelante!") }
    end
    probe(:field_told) { said { WfFieldBattle.new(false).pbDisplay("¡Hace mucho sol!") } }
    probe(:search) do
      typing = lambda do |field|
        field.insert("a")
        field.insert("b")
        3.times { field.delete }
      end
      [["Pika", false], ["", false], ["Pika", true]].
        map { |text, password| said { pb_free_text_with_on_input(nil, text, password, 5, 240, typing) } }
    end
    probe(:bp_exit) do
      scene = Object.new
      { :@stock => [:PROTEIN], :@grid_cursor_index => 0 }.each { |iv, v| scene.instance_variable_set(iv, v) }
      PokeAccess::WfShops.bp(scene)
      scene.instance_variable_set(:@grid_cursor_index, 1)
      [said { PokeAccess::WfShops.bp(scene) }, PokeAccess::Info.info_text]
    end
    probe(:gift) { said { pbReceiveGiftAnimation([1, 2, :LEFTOVERS, "Regalo"], nil) } }
    probe(:logros) { said { Logros_Scene.new([1, 1, 1]) } }
    probe(:language) { said { scene = LanguageOption_Scene.new; scene.update; scene.update } }

    probe(:people) do
      [["NPC recepcion", "NPC_Staff_Gym_M"], ["EV006", "NPC_Montanero_G1"], ["EV006", "NPC_Veterano_G6_F"],
       ["EV035", "NPC_Carrito_bebe"], ["Treto 2", "NPC_Treto"], ["mananti", "LEADER_G4_Mananti_OW"],
       ["EV015", "NPC_Especial_kmario"]].map { |n, sheet| wf_name(195, 60, n, [[sheet, ["pbMessage(\"Hola\")"]]]) }
    end
    probe(:people_en) do
      PokeAccess::Config.language = :en
      [["EV006", "NPC_Domadragon_Hoenn"], ["EV008", "NPC_Policia_Jefe"], ["EV015", "NPC_Calvo"], ["EV032", "NPC_Chica_G1"],
       ["EV043", "NPC_Triatleta_Hoenn_1"], ["Guía", "NPC_Staff_Gym_F"], ["Guía", ""]].
        map { |n, sheet| wf_name(195, 60, n, [[sheet, ["pbMessage(\"Hola\")"]]]) }
    ensure
      PokeAccess::Config.language = :es
    end
    probe(:things) do
      [["EV001", "OBJ_antorcha"], ["World .noshadow", "OBJ_Bolamundo"], ["bandera .noshadow [h4]", "OBJ_bandera_roj"]].
        map do |n, sheet|
          ev = wf_event(195, 60, n, [[sheet, []]])
          [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.event_category(ev)]
        end
    end
    probe(:hidden) do
      [[2, 261, "Flash 1.shadowless", "OBJ_varios_2"], [3, 19, "flecha .noshadow", "FlechaSalida"],
       [195, 111, "Escena Treto 2 size(11,1)", ""], [6, 30, "TempleBossStand", "POKEMONTRAINER_ProtaM"],
       [195, 6, "Barco .noshadow", "OBJ_Barco4"]].
        map { |map, id, n, sheet| PokeAccess::Locator.hidden?(wf_event(map, id, n, [[sheet, []]])) }
    end
    probe(:center) do
      pc = wf_event(204, 3, "EV003", [["", ["openPCStorageFromPauseMenu"]]])
      shop = wf_event(204, 9, "Tienda megapiedras", [["NPC_Operadora1", ["tienda_PB_ataquesZ"]]])
      [PokeAccess::Locator.target_name(pc), PokeAccess::Locator.target_name(shop), PokeAccess::Locator.shop_event?(shop)]
    end
    probe(:met) do
      who = lambda do
        [wf_name(204, 7, "EV007", [["POKEMONTRAINER_G8_Bolifacio_2_OW", ["cambiar_ball_por_PB"]]]),
         wf_name(204, 17, "EV017", [["ENTRENADOR_SKYFLYER", ["pbPWTRegaloLideres"]]])]
      end
      before = who.call
      $game_variables[130] = 6
      $PokemonGlobal.frente_pwt_regalo_lideres = true
      [before, who.call, wf_name(2, 260, "EV015", [["ENTRENADOR_Skyflyer", []]])]
    end
    probe(:temple) do
      fight = ["pbTrainerIntro(:CALVO)", "pbBattleTempleTrainerBattle(9)", "pbTrainerEnd"]
      trainer = [["NPC_Calvo", fight, nil, 2], ["NPC_Calvo", ["pbBattleTempleTrainerHint(9)"], "A"]]
      boss = [["LEADER_G2_Anibal_OW", ["pbBattleTempleBossBattle"]], ["LEADER_G2_Anibal_OW", [], "A"]]
      item = wf_event(6, 21, "TempleItem", [["OBJ_Pokeball", ["pbBattleTemplePickupItem(21)"]]])
      { :healer => wf_name(6, 22, "TempleHealer", [["NPC_Enfermera", ["pbBattleTempleHealer(22)"]]]),
        :item => [PokeAccess::Locator.target_name(item), PokeAccess::Locator.item_ball?(item)],
        :trainer => [wf_name(6, 9, "Trainer(4)", trainer), wf_name(6, 9, "Trainer(4)", trainer, 1)],
        :boss => [wf_name(6, 24, "TempleBoss", boss), wf_name(6, 24, "TempleBoss", boss, 1)] }
    end
  RUBY

  profile("worldfrontier", WORLD, PLAY, "gamedata")

  test "the battle's bag and the way back to the first order are said by the words their picture paints" do
    assert_equal [t(:rem_menu_bag), t(:bb_back)], played(:bag_and_back)
  end

  test "page one says what it paints: the G-Max Factor it lacks, the Dynamax level and the mechanic, no friendship" do
    plain, gmax, meter, happiness = played(:summary)
    assert_equal ["Gigamax: No.", t(:dmax_level, :n => 7), "Mecánica: Teracristal."], plain
    assert_equal [t(:dmax_level, :n => 0), "Mecánica: Teracristal."], gmax, "the header names the factor it has"
    assert_equal [nil, nil], [meter, happiness]
  end

  test "the moves page, all a summary opened locked shows of them, says each move's category by the icon it draws" do
    rest = "#{t(:mv_type, :t => 'TypeWATER')}. %s. #{t(:mv_pp, :pp => 15, :tot => 20)}"
    list = "Surf. #{format(rest, t(:cat_special))}, Placaje. #{format(rest, t(:cat_physical))}"
    assert_equal t(:sm_moves, :list => list), played(:move_categories)
  end

  test "the columns page says each stat's value and points, and the points spent, with no IV" do
    said = played(:columns)
    assert_match(/\A#{Regexp.escape(t(:sm_stats))}\. /, said)
    assert_match(/#{Regexp.escape(t(:wf_sm_row, :stat => 'StatATTACK', :tot => 120, :ev => 32))}/, said)
    assert_match(%r{EVs: 66 / 66}, said)
    refute_match(/IV/, said)
  end

  test "a party panel says the item and the ball it draws, and no level, on a move, on the row kept and back at the list" do
    moved, kept, back, bare = played(:party)
    said = moved[0][0]
    assert_equal 1, moved.length
    assert_includes said, t(:wf_pty_item, :item => PokeAccess::Data.item_name(:LEFTOVERS))
    assert_includes said, t(:sum_ball, :b => PokeAccess::Data.item_name(:ULTRABALL))
    refute_match(/25/, said, "the panel paints no level")
    assert_includes kept, t(:wf_pty_item, :item => PokeAccess::Data.item_name(:LEFTOVERS))
    assert_equal [[said, false]], back, "back at the list after a choice"
    refute_match(/#{Regexp.escape(t(:pty_item))}|#{Regexp.escape(t(:wf_pty_item, :item => ''))}/, bare[0][0])
  end

  test "the bag's panels, which draw the stock icon and the level, say those" do
    line = played(:bag_party)[0][0]
    assert_match(/ 25\b/, line)
    assert_match(/, #{Regexp.escape(t(:pty_item))}\z/, line)
  end

  test "a message the opening field swallows is said once, queued, and any other as the game shows it" do
    assert_equal [["¡Hace mucho sol!", false], ["¡Adelante!", false]], played(:field)
    assert_equal [["¡Hace mucho sol!", false]], played(:field_told)
  end

  test "an achievement not completed is pending, whatever its kept state, and says its progress where the game paints one" do
    lines = played(:logros).map { |line, _cut| line }
    assert_equal 4, lines.length
    assert_match(/\APrimer paso, #{Regexp.escape(t(:ach_pending))}\. Gana\./, lines[0])
    assert_match(%r{\ARacha, #{Regexp.escape(t(:ach_pending))}, 12/30\. Gana 30\.}, lines[1])
    assert_match(%r{\ASímbolo, #{Regexp.escape(t(:ach_done))}, 1/1\. }, lines[2])
    assert_equal lines[0], lines[3]
  end

  test "a search says what its field holds as it opens, the letters it takes and those it loses, not one it turned away" do
    lost = lambda { |c| [t(:te_deleted_char, :c => c), true] }
    held, empty, secret = played(:search)
    assert_equal [[t(:nm_current, :t => "Pika"), false], ["a", true], lost.call("a"), lost.call("a"), lost.call("k")], held
    assert_equal [["a", true], ["b", true], lost.call("b"), lost.call("a")], empty
    star = t(:key_asterisk)
    assert_equal [[star, true], lost.call(star), lost.call(star), lost.call(star)], secret, "a password, neither held nor typed"
  end

  test "the Battle Point shop's exit cell is what the info key answers with on it, not the item before it" do
    spoken, info = played(:bp_exit)
    assert_equal ["Dejar de comprar", "Dejar de comprar"], [spoken[0][0][/\A[^,.]*/], info]
  end

  test "a Mystery Gift is left to the game's messages, which name what it grants" do
    assert_equal [["¡Se ha recibido el regalo!", false]], played(:gift)
  end

  test "the language list opens on its title, said once" do
    assert_equal [["IDIOMA / LANGUAGE", false]], played(:language)
  end

  test "people are named by their post, their class as the game spells it or their name" do
    assert_equal [t(:wf_n_receptionist), "Montañero", "Veterana", t(:wf_n_baby), "Treto", "Mananti", t(:loc_person)],
                 played(:people)
  end

  test "in another language the people are named in it, not in the Spanish of their sheets and editor names" do
    assert_equal ["Dragon Tamer", "Police chief", "Skinhead", "Girl", "Triathlete", "Guide", "Guide"], played(:people_en)
  end

  test "what the map draws on people's sheets is filed as objects under its own words" do
    assert_equal [:wf_n_torch, :wf_n_globe, :wf_n_flag_red].map { |key| [t(key), :objects] }, played(:things)
  end

  test "the camera flashes, the marker arrows, the scene's strip and the player's double are left out" do
    assert_equal [true, true, true, true, false], played(:hidden)
  end

  test "the Pokemon Center's PC and clerks are named by what they open" do
    assert_equal [t(:loc_pc), t(:wf_n_clerk_z), true], played(:center)
  end

  test "Bolifacio and Skyflyer are strangers until the game has said who they are, and Skyflyer in the crowd one of it" do
    assert_equal [[t(:msg_speaker_unknown)] * 2, ["Bolifacio", "Skyflyer"], t(:loc_person)], played(:met)
  end

  test "the Battle Temple's events are named by what they are, its trainers by class and beaten once they are" do
    temple = played(:temple)
    assert_equal t(:loc_healing_attendant), temple[:healer]
    assert_equal [t(:loc_object), true], temple[:item]
    assert_equal ["Calvo", t(:loc_trainer_beaten, :name => "Calvo")], temple[:trainer]
    assert_equal ["Líder Aníbal", t(:loc_trainer_beaten, :name => "Líder Aníbal")], temple[:boss]
  end

  test "its battle scene's messages are said once each, the first as the intro shows it and not as the scene drops it" do
    rest = [["¡Adelante, Pikachu!", false], ["¡Pero falló!", false]]
    wild = [["¡Un Onix salvaje te corta el paso!", false]] + rest
    assert_equal [wild, wild, [["¡Un Onix dinamaxizado te corta el paso!", false]] + rest], played(:messages)
  end

  test "its hooks bind over its classes and none of its files fails to load" do
    assert_equal [], played(:load_errors)
  end
end
