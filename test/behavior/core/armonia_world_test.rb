# Armonía's profile loaded whole in a process of its own: how its events are named, what its routes ask for at a cracked
# rock and an old trunk, who speaks by the portrait on the screen, and what its pictures and its album say.
class ArmoniaWorldTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder").to_s
    module PBTrainers
      TEAMROCKETMNEGRO = 56
      def self.getName(id); id == 56 ? "Miembro Nytia&Co." : ""; end
    end
    module PBTypes
      FIRE = 10
      def self.getName(id); id == 10 || id == :FIRE ? "Fuego" : ""; end
    end
    module PBSpecies
      DODRIO = 85
      BRAVIARY = 511
      KIWONO = 143
      def self.getName(id); { 16 => "Hagalit", 143 => "Kiwono", 230 => "Relefand", 511 => "Braviary" }[id].to_s; end
    end
    module PBItems
      POKEBALL = 4
      TELETRUM = 616
      RELICGOLD = 90
      XSPDEF = 91
      def self.getName(id); { 4 => "Poké Ball", 616 => "PokeAyuda Teletrum", 90 => "Real Oro", 91 => "Defensa Especial X" }[id].to_s; end
    end
    def getID(mod, sym); mod.const_get(sym); end
    def pbHasType?(type); $arm_types.to_a.include?(type); end
    class PokeBattle_Scene
      def pbChangePokemon(_battler, _pokemon); :drawn; end
    end
    ALBUM_PAGES = 3
    ALBUM_SWITCHES = [101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112]
    class Game_Picture
      attr_reader :name, :opacity
      def initialize; @name = ""; @opacity = 0; end
      def show(name, _origin, _x, _y, _zx, _zy, opacity, _blend); @name = name; @opacity = opacity; end
      def move(_duration, _origin, _x, _y, _zx, _zy, opacity, _blend); @target = opacity; end
      def update; @opacity = @target; end
      def erase; @name = ""; @opacity = 0; end
    end
    class AlbumScene
      def show; showPage(0); end
      def showPage(page); @page = page; end
    end
  RUBY

  PLAY = <<-'RUBY'
    class ArmPic; attr_accessor :name; def initialize; @name = ""; end; end
    class ArmScreen; attr_reader :pictures; def initialize; @pictures = Hash.new { |h, k| h[k] = ArmPic.new }; end; end
    $game_screen = ArmScreen.new
    $Trainer = Struct.new(:name, :party).new("Alba", [])

    def arm_text(line); TestCmd.new(101, [line]); end
    def arm_script(line); TestCmd.new(355, [line]); end
    def arm_branch(line); TestCmd.new(111, [12, line]); end

    def arm_event(map, id, name, sheet, *pages)
      $game_map.map_id = map
      built = pages.map { |list| TestPage.new(:trigger => 0, :sprite => sheet, :list => list) }
      ev = TestGameEvent.new(:id => id, :x => 3, :y => 3, :name => name, :pages => built, :active_page => built[0])
      ev.instance_variable_set(:@event, Struct.new(:pages, :name).new(built, name))
      PokeAccess::Locator.clear_verdicts
      ev
    end

    def arm_name(*args); PokeAccess::Locator.target_name(arm_event(*args)); end

    probe(:cast) do
      [arm_name(36, 18, "BurkeaNytia", "AABurkea3_1", [arm_text("...")]), arm_name(84, 13, "leila", "Leila OW4", [arm_text("...")]),
       arm_name(85, 24, "Hermana", "aahermana2", [arm_text("...")]), arm_name(46, 2, "boss", "BW (47_1)", [arm_text("...")]),
       arm_name(196, 15, "jo", "aaempresaria", [arm_text("...")])]
    end
    probe(:staff) do
      idle = arm_name(108, 12, "Trainer(3)", "aaempresarioblanco", [arm_text("...")])
      fight = [arm_script("pbTrainerBattle(PBTrainers::TEAMROCKETMNEGRO,1)")]
      beaten = arm_event(43, 9, "Trainer(4)", "aaempresario1", [arm_text("...")], fight)
      page = beaten.instance_variable_get(:@event).pages[0]
      page.condition = TestCondition.new(:self_switch_valid => true, :self_switch_ch => "A")
      PokeAccess::Locator.clear_verdicts
      [idle, PokeAccess::Locator.target_name(beaten)]
    end
    probe(:asleep) do
      PokeAccess::Locator.hidden?(arm_event(88, 11, "EV011", "Pokemon 09", [arm_text("Feestorm está profundamente dormido.")]))
    end
    probe(:unmet) do
      $game_self_switches = {}
      first = arm_event(104, 14, "Florent", "OW_floren", [])
      unseen = PokeAccess::Locator.target_name(first)
      later = arm_event(208, 4, "Constella", "OW_Constella", [arm_text("...")])
      $game_self_switches[[208, 4, "A"]] = true
      [unseen, PokeAccess::Locator.target_name(later), arm_name(18, 7, "Anne", "BW062", [arm_text("...")])]
    end
    probe(:jedmed) do
      $game_self_switches = {}
      spared = arm_event(189, 2, "bicho", "pingopiramide", [])
      spared.instance_variable_get(:@page).condition = TestCondition.new(:self_switch_valid => true, :self_switch_ch => "A")
      altar = arm_event(189, 4, "megdedxikito", "pingopiramide_0", [])
      before = [spared, altar].map { |ev| PokeAccess::Locator.target_name(ev) }
      $game_self_switches[[189, 9, "B"]] = true
      PokeAccess::Locator.clear_verdicts
      [before, [spared, altar].map { |ev| PokeAccess::Locator.target_name(ev) }]
    end
    probe(:pair) { arm_name(19, 26, "morgan size(2,1)", "MaryHeim", [arm_text("\\c[6]Burkea:</c> Yo era la jovencita de la uni.")]) }
    probe(:sheet_rows) do
      [2, 4, 8].map do |row|
        ev = arm_event(147, 8, "roca6", "velitas", [])
        ev.direction = row
        [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.event_category(ev)]
      end
    end
    probe(:doors) do
      [arm_name(181, 12, "EV012", "puertacampeona", [arm_text("La puerta está cerrada. No parece que se pueda abrir.")]),
       arm_name(181, 12, "EV012", "puertacampeona", []),
       arm_name(58, 1, "EV001", "PuertaNytia", [arm_text("Se necesita una tarjeta de acceso.")])]
    end
    probe(:species) do
      [arm_name(94, 2, "haga", "016", [arm_text("...")]), arm_name(60, 2, "EBE", "230", [arm_text("...")]),
       arm_name(49, 21, "EV021", "animacionpigargo", []), arm_name(128, 7, "blanco", "143_blanco", [arm_text("Ono...")])]
    end
    probe(:things) do
      [["antorcha", "Anne"], ["pingateletrum", "roca"], ["doors10", "Home door"], ["fotos", "EV041"], ["BW164", "EV008"]].map do |sheet, name|
        ev = arm_event(28, 2, name, sheet, [])
        [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.event_category(ev)]
      end
    end
    probe(:labels) do
      [arm_name(66, 13, "evento", "BW (16)", [arm_text("...")]), arm_name(52, 13, "publico1", "BW (48)", [arm_text("...")]),
       arm_name(156, 47, "pepita", "BW (89)", [arm_script("pbPokemonMart([1])")])]
    end
    probe(:tiles) do
      [arm_name(81, 1, "EV001", "", [arm_text("Artista: @EduarPokeN")]), arm_name(22, 7, "EV007", "", [arm_text("Es un peluche.")]),
       arm_name(156, 5, "EV005", "", [arm_text("¿Le gustaría realizar un entrenamiento de <b>Ataque</b>?")]),
       arm_name(77, 26, "EV026", "", [arm_text("Ruta 3. Cuidado con las madrigueras de Yakucha.")])]
    end
    gold = [arm_branch("Kernel.pbItemBall(PBItems::RELICGOLD)")]
    bin = [arm_text("La papelera está llena de documentos."), arm_branch("Kernel.pbReceiveItem(PBItems::XSPDEF)")]
    emptied = [arm_text("La papelera está vacía.")]
    spots = [[144, 18, "ball1", "", gold], [74, 26, "ball1", "", gold], [59, 15, "EV015", "", bin], [155, 25, "EV025", "", gold, emptied]]
    probe(:spots) { spots.map { |s| arm_name(*s) } }
    probe(:spots_assist) do
      PokeAccess::Config.puzzle_assist = true
      names = spots.map { |s| arm_name(*s) }
      PokeAccess::Config.puzzle_assist = false
      names
    end
    probe(:ball) { arm_name(33, 7, "ball1", "BW164", [arm_branch("Kernel.pbReceiveItem(PBItems::RELICGOLD)")]) }

    probe(:gates) do
      rock = arm_event(12, 3, "roca", "pingateletrum", [arm_text("Es una roca agrietada."), arm_branch("$PokemonBag.pbHasItem?(:TELETRUM)")])
      trunk = arm_event(47, 7, "EV007", "aatronco", [arm_text("Es un viejo tronco."), arm_branch("pbHasType?(:FIRE)")])
      record = Struct.new(:ev)
      [rock, trunk].map { |ev| PokeAccess::Routes::Effects.gate_facet(record.new(ev)) }
    end
    probe(:clear) do
      moves = PokeAccess::FieldMoves
      fire = { :item => :arm_fire_type }
      without = moves.clear?(fire)
      $arm_types = [:FIRE]
      [without, moves.clear?(fire), moves.clearer(fire), moves.clearer(:item => :TELETRUM)]
    end

    def arm_say(face, line, slot = 1)
      $game_screen.pictures[slot].name = face
      PokeAccess.lead_with_message_speaker(line)
      t = PokeAccess.take_head
      PokeAccess.drop_message_speaker
      t
    end
    probe(:speakers) do
      $game_map.map_id = 169
      [arm_say("Enana5", "Perdóooon..."), arm_say("Enana6", "De verdad."), arm_say("Prenadita4", "\\c[3]Minerva:</c> ¿Me escuchas?"),
       arm_say("Prenadita8", "..."), arm_say("Enana2", "¡Ya está aquí!"), arm_say("", "¡Ding, dong!"), arm_say("Enana2", "Mami...")]
    end
    probe(:strangers) do
      $game_map.map_id = 101
      unknown = arm_say("Leila", "Mi nombre es Leila.")
      arm_say("Leila", "\\c[6]Leila:</c> Encantada.")
      arm_say("Ayana", "Hola.")
      [unknown, arm_say("Leila", "Adiós.")]
    end
    probe(:loaded) do
      seen = { 18 => ["Hegelserio", [18, 43, "A"]], 101 => ["Leila", [101, 70, "A"]], 128 => ["Thorn_Serio", [128, 5, "B"]],
               208 => ["Aris_4", [208, 4, "A"]], 95 => ["Morgan", 62] }
      seen.map do |map, (face, scene)|
        $game_map.map_id = map
        $game_self_switches = {}
        $game_switches[62] = false
        $PokemonGlobal = Object.new
        before = arm_say(face, "...")
        scene.is_a?(Array) ? $game_self_switches[scene] = true : $game_switches[scene] = true
        $PokemonGlobal = Object.new
        [before, arm_say(face, "...")]
      end
    end
    probe(:every_stranger) do
      known = PokeAccess::ArmoniaNaming::NAMED_BY.keys
      [PokeAccess::ArmoniaSpeakers::STRANGERS.keys, PokeAccess::ArmoniaNaming::UNMET.keys].map { |maps| maps.reject { |m| known.include?(m) } }
    end
    probe(:relabelled) do
      $game_map.map_id = 208
      arm_say("Burkea9_3", "\\c[6]Mary:</c> Uf.")
      arm_say("Drei", "Hombre.")
      [arm_say("Burkea9_8", "\\sh¡\\PN!"), arm_say("Florent", "Tch.", 2)]
    end

    probe(:shouted) do
      $game_map.map_id = 189
      $game_self_switches = {}
      $game_screen.pictures[2].name = ""
      first = arm_say("Negbed2", "Humano... Mi nombre es...")
      arm_say("Burkea9_3", "¿Jedmed? ¿Quién es Jedmed?")
      hinted = arm_say("Negbed2", "Yo era un dios.")
      arm_say("Negbed1", "\\sh¡JEDMED!")
      arm_say("", "Yo era un dios adorado.")
      [first, hinted, arm_say("Negbed2", "Recuerdo un mural.")]
    end
    probe(:other_game) do
      $game_map.map_id = 189
      arm_say("", "...")
      $PokemonGlobal = Object.new
      started = arm_say("Negbed2", "Debes ir y restaurar mi mural.")
      $PokemonGlobal = Object.new
      $game_self_switches = { [189, 9, "B"] => true }
      [started, arm_say("Negbed2", "Debes ir y restaurar mi mural."), arm_say("Negbed1", "Con mi poder...")]
    end

    ArmMon = Struct.new(:species, :form)
    ArmBattler = Struct.new(:pokemon, :pbThis)
    probe(:heads) do
      dodrio = ArmMon.new(85, 0)
      battler = ArmBattler.new(dodrio, "Dodrio salvaje")
      draw = lambda { |pk| said { PokeBattle_Scene.new.pbChangePokemon(battler, pk) }.map { |l| l[0, 2] } }
      marks = lambda { PokeAccess::Battle.shown_marks(battler) }
      out = [draw.call(dodrio), marks.call]
      dodrio.form = 1
      down = [draw.call(dodrio), marks.call]
      battler.pokemon = ArmMon.new(170, 1)
      [out, down, [draw.call(battler.pokemon), draw.call(dodrio), marks.call]]
    end
    probe(:snow) { [PokeAccess::Battle.weather_name(4), PokeAccess::Battle.weather_name(3)] }

    def arm_show(name, opacity = 255); said { Game_Picture.new.show(name, 0, 0, 0, 100, 100, opacity, 0) }; end
    probe(:pictures) { [arm_show("Foto_10g"), arm_show("Foto_10g"), arm_show("fanart37"), arm_show("creditos3"), arm_show("Ayana3")] }
    probe(:faded_in) do
      picture = Game_Picture.new
      placed = said { picture.show("flashback2", 0, 0, 0, 100, 100, 0, 0) }
      moved = said { picture.move(20, 0, 0, 0, 100, 100, 255, 0) }
      picture.update
      [placed, moved, said { picture.erase; picture.show("flashback2", 0, 0, 0, 100, 100, 0, 0) }]
    end
    probe(:pictures_brief) do
      PokeAccess::Config.verbosity = :brief
      lines = [arm_show("foto_2"), arm_show("creditos3").length]
      PokeAccess::Config.verbosity = :full
      lines
    end
    probe(:engraving) do
      worn = arm_show("maobra2")
      PokeAccess::Config.puzzle_assist = true
      Game_Picture.new.erase
      whole = arm_show("maobra2")
      PokeAccess::Config.puzzle_assist = false
      [worn, whole]
    end
    probe(:every_picture) do
      art = ((1..44).to_a - [7, 19, 20, 21]).map { |n| "fanart#{n == 1 ? '' : n}" }
      names = art + PokeAccess::ArmoniaPictures::PHOTOS.keys + PokeAccess::ArmoniaPictures::SCENES.keys
      names.reject { |n| PokeAccess::ArmoniaPictures.line(n).to_s =~ /\A[^_]{12,}\z/ }
    end
    probe(:album) do
      $game_switches[101] = true
      $game_switches[104] = true
      first = said { AlbumScene.new.showPage(0) }
      kept = PokeAccess::Info.info_text
      last = said { AlbumScene.new.showPage(2) }
      [first, last, kept, said { AlbumScene.new.show }, PokeAccess::Info.info_text.to_s]
    end
  RUBY

  profile "armonia", WORLD, PLAY

  test "the profile loads whole under its engine" do
    assert_equal [], played(:load_errors)
  end

  test "the cast is said by the name the game gives them, and Nytia's staff by their class" do
    assert_equal ["Burkea", "Leila", "April", "Charles", "Miembro Nytia&Co."], played(:cast)
  end

  test "someone the game has not named yet is unknown until their scene is seen" do
    assert_equal [t(:msg_speaker_unknown), "Constella", t(:loc_person)], played(:unmet)
  end

  test "Jedmed is someone until his own scene names him, whatever his event's page" do
    assert_equal [[t(:msg_speaker_unknown)] * 2, %w[Jedmed Jedmed]], played(:jedmed)
  end

  test "a sheet that draws two of the cast says both" do
    assert_equal "Burkea, Heim", played(:pair)
  end

  test "the candles' sheet is a rock in the row that draws one" do
    assert_equal [t(:arm_n_candles), t(:arm_n_candles), t(:arm_n_rock)].map { |n| [n, :objects] }, played(:sheet_rows)
  end

  test "a door whose text says it is shut is a locked door, any other a door" do
    assert_equal [t(:loc_sign_locked), t(:arm_n_door), t(:arm_n_door)], played(:doors)
  end

  test "a member of the staff who only talks is said by the class too, and one beaten as beaten" do
    assert_equal ["Miembro Nytia&Co.", t(:loc_trainer_beaten, :name => "Miembro Nytia&Co.")], played(:staff)
  end

  test "the tiles a sleeping Pokémon lies over are left to the event that draws it" do
    assert_equal true, played(:asleep)
  end

  test "a Pokémon is said by the species it shows, but for one the game names" do
    assert_equal %w[Hagalit EBE Braviary Kiwono], played(:species)
  end

  test "a thing is said by what its sheet draws and filed among the objects" do
    names = [t(:arm_n_torch), t(:arm_n_cracked_rock), t(:arm_n_door), t(:arm_n_photo_spot), "Poké Ball"]
    assert_equal names.map { |n| [n, :objects] }, played(:things)
  end

  test "an editor name that names nobody is left out" do
    assert_equal [t(:loc_person), "Público", t(:loc_shopkeeper)], played(:labels)
  end

  test "what the tiles draw is said by the event's place or its words, a sign that only mentions one as a sign" do
    assert_equal [t(:arm_n_painting), t(:arm_n_plush), t(:arm_n_training, :stat => "Ataque"), t(:loc_sign)], played(:tiles)
  end

  test "an unseen item is said as the vase, the spot or the bin it is in, and with the puzzle assist by its name" do
    assert_equal [t(:arm_n_vase), t(:loc_object), t(:loc_sign_bin), t(:loc_sign_bin)], played(:spots)
    named = ["Real Oro", "Real Oro", "Defensa Especial X", "Real Oro"].map { |n| t(:loc_object_named, :name => n) }
    assert_equal named, played(:spots_assist)
    assert_equal t(:loc_object_named, :name => "Real Oro"), played(:ball)
  end

  test "the routes ask for the Teletrum at a cracked rock and for a Fire type at an old trunk" do
    assert_equal [[:arm_n_cracked_rock, nil, :TELETRUM], [:arm_n_trunk, nil, :arm_fire_type]], played(:gates)
    assert_equal [false, true, t(:arm_fire_type, :type => "Fuego"), "PokeAyuda Teletrum"], played(:clear)
  end

  test "a line whose portrait changes and whose text names nobody is led by who speaks" do
    assert_equal ["Fae", nil, nil, nil, "Fae", nil, "Fae"], played(:speakers)
    assert_equal [t(:arm_unknown_speaker), "Leila"], played(:strangers), "someone until the game names them"
    assert_equal %w[Mary Florent], played(:relabelled), "by the last name written with the portrait, the one on top first"
  end

  test "whom the player has met is told by the save, with no name heard since it was loaded" do
    assert_equal %w[Hegel Leila Thorn Aris Morgan].map { |name| [t(:arm_unknown_speaker), name] }, played(:loaded)
    assert_equal [[], []], played(:every_stranger), "each map with a stranger has the scene that names them"
  end

  test "a Dodrio that buries its heads or pulls them out as a round ends is said, and its heads underground among its marks" do
    out, down, others = played(:heads)
    assert_equal [[[t(:arm_bt_heads_out, :name => "Dodrio salvaje"), false]], []], out
    assert_equal [[[t(:arm_bt_heads_in, :name => "Dodrio salvaje"), false]], [t(:arm_bt_heads_down)]], down
    assert_equal [[], [], []], others, "another species, or a Dodrio's sprite on another by Transform"
  end

  test "the hail of its battles is the snow its own words say" do
    assert_equal [t(:w_snow), t(:w_sandstorm)], played(:snow)
  end

  test "someone unknown is named once their own line writes their name, not another's" do
    assert_equal [t(:arm_unknown_speaker), t(:arm_unknown_speaker), "Jedmed"], played(:shouted)
  end

  test "a name heard in one game is not said in another, where the scenes seen tell who is known" do
    assert_equal [t(:arm_unknown_speaker), "Jedmed", nil], played(:other_game)
  end

  test "a picture says what it shows once as it comes up, and a portrait nothing" do
    photo, again, art, thanks, portrait = played(:pictures)
    assert_equal [[t(:arm_photo_10, :player => "Alba"), false]], photo.map { |l| l[0, 2] }
    assert_equal [t(:arm_art_37), "Pokémon Armonía. ¡Gracias por jugar!"], [art[0][0], thanks[0][0]]
    assert_equal [[], []], [again, portrait]
    assert_equal [[], 1], played(:pictures_brief), "the words are said without the descriptions"
    assert_equal [], played(:every_picture)
  end

  test "a picture placed unseen is said as it is faded in" do
    placed, moved, again = played(:faded_in)
    assert_equal [[], [t(:arm_pic_flashback2)], []], [placed, moved.map { |l| l[0] }, again]
  end

  test "an engraving is said with its gaps, and whole with the puzzle assist" do
    worn, whole = played(:engraving)
    assert_equal t(:arm_engraving, :text => "La r-za h--ana l- v-nera-a a c--bio d- su p--er."), worn[0][0]
    assert_equal t(:arm_engraving_whole, :text => "La raza humana le veneraba a cambio de su poder."), whole[0][0]
  end

  test "the album says each unlocked photo by its place on the page" do
    first, last, kept, opened, closed = played(:album)
    head = t(:alb_gallery, :page => t(:alb_page, :n => 1, :tot => 3), :n => 2)
    rows = [t(:arm_album_top_left, :photo => t(:arm_photo_1, :player => "Alba")), t(:arm_album_bottom_right, :photo => t(:arm_photo_4))]
    assert_equal [["#{head}. #{rows.join('. ')}", true]], first.map { |l| l[0, 2] }
    assert_equal t(:alb_gallery, :page => t(:alb_page, :n => 3, :tot => 3), :n => 0), last[0][0]
    assert_equal first, opened, "the first page as the album opens, inside its own loop"
    assert_equal [first[0][0], ""], [kept, closed], "the info key keeps the page until the album closes"
  end

  test "its lines tell no one what to do nor call them by you" do
    address = { :es => /\b(?:te|ti|tú|tus?|has|puedes|estás)\b/i, :en => /\byou(?:r|rs)?\b/i, :fr => /\b(?:vous|vos|votre)\b/i,
                :de => /\b(?:du|dich|dir|dein\w*)\b/i, :pt => /\bvocês?\b/i, :pl => /\b(?:cię|ciebie|tobie|twój|twoj\w*)\b/i }
    found = address.map do |code, words|
      PokeAccess::I18n.table(code).select { |key, text| key.to_s.index("arm_") == 0 && text.to_s =~ words }.map { |key, _t| [code, key] }
    end
    assert_equal [], found.flatten(1)
  end
end
