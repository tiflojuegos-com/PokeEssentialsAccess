# Revival's names (games/revival/naming.rb), with the profile loaded whole in a process of its own: a mapper's shorthand
# and a sheet's file name give way to the character, the species with its state, the trainer's class, the look of who
# nobody names or the thing drawn; the bins called "Item" are bins, and what draws a thing is filed with the objects.
class RevivalNamingGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # An event drawn at an opacity and on a frame of its sheet.
    class SeenEvent < TestGameEvent
      attr_accessor :opacity, :pattern
      def initialize(opts = {})
        super
        @opacity = opts.fetch(:opacity, 255)
        @pattern = opts.fetch(:pattern, 0)
        @direction = opts.fetch(:direction, 2)
      end
    end

    # An action event called name, drawn with sprite, saying text; opts as SeenEvent takes them, :pages its others.
    def seen(name, sprite, text = nil, opts = {})
      @next = (@next || 0) + 1
      list = (opts[:list] || []) + (text ? [TestCmd.new(101, [text])] : []) + [TestCmd.new(0, [])]
      page = TestPage.new(:trigger => opts.fetch(:trigger, 0), :sprite => sprite, :list => list)
      pages = (opts[:before] || []) + [page]
      ev = SeenEvent.new({ :id => @next, :x => @next, :y => 3, :name => name, :pages => pages,
                           :active_page => page }.merge!(opts))
      $game_map.events[@next] = ev
      World.next_frame
      ev
    end

    def named(*args); PokeAccess::Locator.target_name(seen(*args)); end
    def lang(key, vars = {}); PokeAccess::I18n.t(key, vars); end
  RUBY

  PLAY = <<-'RUBY'
    probe(:characters) do
      [named("EV006", "ZZCIRAanim2"), named("liderena", "mila"), named("tartufo", "equiposigmamarama", "¡Alto!"),
       named("noshadow", "ZZTUNIAMO"), named("EV001", "princesaanim"), named("EV009", "zerinnec", "<ac>..."),
       named("nullin", "zerin")]
    end
    probe(:hidden) do
      [named("hesalia", "hesalia", "<ac><b>???:</b> Mmmh..."), named("hesalia", "hesalia", "Hola."),
       lang(:rv_look_woman)]
    end
    probe(:looks) do
      [named("EV003", "hisperahombrenormal00", "Hola."), named("EV009", "NPC 11", "Hola."),
       named("NPC de Combates Indis", "NPC 23", "Hola."), named("EV015", "hisperanina01", "Hola.")]
    end
    probe(:looks_said) { [:rv_look_man, :rv_look_old_woman, :rv_look_woman, :rv_look_girl].map { |k| lang(k) } }
    probe(:own) { [named("Marisol", "cocinerojohto"), named("EV029", "NPC 02_1", "<b>Pequeño Timmy:</b> ¡Hala!")] }
    probe(:things) do
      [named("noshadow", "fuego"), named("Item", "Object ball flota", nil, :opacity => 0),
       named("noshadow", "CONTADOR", nil, :direction => 4, :pattern => 1), named("door", "Puertas3x2")]
    end
    probe(:things_said) do
      [lang(:rv_thing_fire), lang(:loc_sign_bin), lang(:rv_thing_display, :n => 5), lang(:rv_thing_door)]
    end
    probe(:filed) do
      %w[fuego pctunia ZZCIRA].map do |s|
        ev = seen("EV090", s, "Hola.")
        [:people, :objects].select { |cat| PokeAccess::Locator.in_category?(ev, cat) }
      end
    end
    probe(:unseen) { [named("EV012", "ABOMASNOW", "Una foto.", :opacity => 0), lang(:loc_sign)] }
    probe(:chooser) do
      $game_map.map_id = 125
      grey = [TestPage.new(:sprite => "ZZRUFIO")]
      [named("EV008", "brillito", nil, :list => [TestCmd.new(102, [["Jugar como Rufio", "No"], 2])]),
       named("EV002", "seleccion", nil, :before => grey), lang(:rv_chooser_played, :who => "Rufio")]
    end
    probe(:species) do
      naming = PokeAccess::RevivalNaming
      PokeAccess::Locator.define_singleton_method(:sprite_species_named) do |sheet|
        %w[CATERPIE BANETTE FEAROW CELEBIshiny].include?(sheet) ? sheet[/\A[A-Z]+/].capitalize : nil
      end
      [["CATERPIE", 2], ["BANETTEsobao", 2], ["BANETTEmmsobao", 2], ["FEAROWOSCURO", 2], ["CELEBIshiny", 2], ["fuego", 2]].map do |sheet, dir|
        naming.pokemon_name(sheet, seen("Pokemon terrestre", sheet, nil, :direction => dir))
      end
    end
    probe(:pineco) do
      loc = PokeAccess::Locator
      loc.define_singleton_method(:sprite_species_named) { |sheet| %w[PINECO CATERPIE].include?(sheet) ? sheet.capitalize : nil }
      loc.define_singleton_method(:species_key) { |name| %w[PUPITAR CATERPIE PINECO].include?(name) ? name.to_sym : nil }
      [named("pupi", "PINECO"), named("Pineco", "PINECO"), loc.drawn_species("PINECO"), loc.drawn_species("CATERPIE")]
    end
    probe(:species_said) do
      ["Caterpie", lang(:rv_look_asleep, :pokemon => "Banette"), lang(:rv_look_asleep, :pokemon => "Banette"),
       lang(:rv_look_shadow, :pokemon => "Fearow"), "Celebi, #{PokeAccess::Party.shiny_word(nil)}", nil]
    end
  RUBY

  profile("revival", WORLD, PLAY, "gamedata")

  test "the Pineco the game calls Pupitar keeps that name" do
    assert_equal ["Pupitar", "Pineco", nil, "Caterpie"], played(:pineco)
  end

  test "a character's sheet is said by the name the game gives them, whatever the mapper called it" do
    assert_equal ["Cira", "Mila", "Márama", "Tunia", "Lissandra", "Nullin", "Nullin"], played(:characters)
  end

  test "who the game still hides behind question marks is told by their look" do
    hidden, met, woman = played(:hidden)
    assert_equal [woman, "Hesalia"], [hidden, met]
  end

  test "townsfolk are told by what they look like, and an own name or a named speaker wins" do
    assert_equal played(:looks_said), played(:looks)
    assert_equal ["Marisol", "Pequeño Timmy"], played(:own)
  end

  test "a thing is told as what it is, an unseen Item as the bin it is in, and things are filed with the objects" do
    assert_equal played(:things_said), played(:things)
    assert_equal [[:objects], [:objects], [:people]], played(:filed)
  end

  test "an event at opacity 0 is a sign, not the sheet left on it" do
    said, sign = played(:unseen)
    assert_equal sign, said
  end

  test "the parts of the story are told by the choice each sparkle offers and by whose part has been played" do
    offer, played_part, said = played(:chooser)
    assert_equal ["Jugar como Rufio", said], [offer, played_part]
  end

  test "a Pokemon's sheet is told by its species and the state its file name adds" do
    assert_equal played(:species_said), played(:species)
  end
end
