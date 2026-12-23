# The Pokemon Decades profile loaded whole, over doubles with the shape of its scripts: its events named as they look,
# its keys said where they ship, its emeralds, its summary's titles and efforts, its credit pictures, and what its battles,
# trades and Full Restore show without a message. In a process of its own, since its overrides would reach every other test here.
class DecadesProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # The species its sheets draw and the trainer classes its battles call, under the names the game's data gives them.
    module GameData
      class Species
        NAMES = { :RIBOMBEE => "Ribombee", :MUK => "Muk", :VULPIX => "Vulpix" }
        def self.try_get(id); NAMES[id] ? new(id) : nil; end
        def name; NAMES.fetch(@i, "Species#{@i}"); end
      end

      class Stat
        Main = Struct.new(:id, :name)
        MAIN = [[:HP, "PS"], [:ATTACK, "Ataque"], [:DEFENSE, "Defensa"], [:SPECIAL_ATTACK, "At. Esp."],
                [:SPECIAL_DEFENSE, "Def. Esp."], [:SPEED, "Velocidad"]].map { |id, name| Main.new(id, name) }
        def self.each_main; MAIN.each { |s| yield s }; end
      end
    end
    { :KANTOIAN_HGSS_BROCK => "Kantoian Gym Leader", :HOENNIAN_ORAS_NINJABOY => "Hoennian Ninja Boy",
      :KANTOIAN_DPP_OAK => "Kantoian Pokemon Professor", :UNOVAIAN_CHAMPION => "Unova's Champion",
      :UNOVAIAN_B2W2_CHARLES_BARKLEY => "THE" }.each { |id, name| GameData::TrainerType::NAMES[id] = name }

    # The encounter list's text window as drawPresent fills it: the heading, then the line on levels under it.
    class EncounterList_Scene
      Window = Struct.new(:text)
      def initialize; @sprites = { "locwindow" => Window.new("") }; @index = 0; end
      def drawPresent
        @sprites["locwindow"].text = "<ac><c2=43F022E8>Ruta 1: Hierba</c2></ac><al><c2=7FF05EE8>Evolution Lines are Level Scaled</c2></al>" \
                                     "<c2=63184210>-----</c2>"
      end
    end

    # What a battle gives a Pokemon as the game's pbGainExpOne does, a level at a time and a move at some; the stubs' Battle
    # is a module, so the battle includes it.
    module Battle
      Gainer = Struct.new(:name, :level, :pokemonIndex)
      def pbFindBattler(idx); @gainer.pokemonIndex == idx ? @gainer : nil; end
      def pbLearnMove(_idx, move); PokeAccess.say_dialogue("learned #{move}"); end

      def pbGainExpOne(idx, *_rest)
        2.times do
          b = pbFindBattler(idx)
          b.level += 1 if b
          pbLearnMove(idx, @moves[b.level]) if b && @moves[b.level]
        end
        :gained
      end

      # The animations its messages were left with, the ones of a round's end skipped where the messages are.
      attr_accessor :field, :battlers, :round_end
      def pbSpeedyEndOfRound?; @round_end; end
      def pbCommonAnimation(_name, _user = nil, _targets = nil); :shown; end

      class Battler
        attr_accessor :status, :effects
        def pbThis; "The wild #{name}"; end
        def pbContinueStatus; :continued; end
      end

      class Scene
        def initialize(battle = nil); @battle = battle; end
        def pbThrow(_ball, _shakes, _critical, _target, _show_player = false); :thrown; end
        def pbThrowSuccess; :caught; end
      end
    end

    # The weathers and terrains with the animation each starts with.
    module GameData
      Started = Struct.new(:id, :animation, :name)
      { :BattleWeather => [:Rain, "Rain"], :BattleTerrain => [:Grassy, "GrassyTerrain"] }.each do |kind, row|
        const_set(kind, Module.new) unless const_defined?(kind)
        const_get(kind).define_singleton_method(:try_get) { |id| id == row[0] ? Started.new(id, row[1], row[1]) : nil }
      end
    end
    module PBEffects; Protect = 90 unless const_defined?(:Protect); end

    class DecadesBattle
      include Battle
      def initialize(gainer, moves); @gainer, @moves = gainer, moves; end
    end

    class PokemonTrade_Scene
      def initialize(pokemon2); @pokemon2 = pokemon2; end
      def pbScene2; :shown; end
    end

    # The animated title's scene, which keeps the title in @screen once its splash images are over, and their names.
    class Scene_Intro
      def title!; @screen = :title; end
    end
    class IntroEventScene
      SPLASH_IMAGES = ["splash1", "splash2"]
    end

    class PokemonBag_Scene; end

    module ItemHandlers
      # Decades' Full Restore always takes effect, a Potion only on a hurt Pokémon.
      def self.triggerUseOnPokemon(item, _qty, pkmn, _scene)
        return false if item != :FULLRESTORE && pkmn.hp == pkmn.totalhp
        pkmn.hp = pkmn.totalhp
        true
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    # An event of the game: its editor name and sheet, and on its page a battle's call, a transfer to map or nothing.
    def dec_event(name, sheet, script = nil, map = nil, id = 9)
      list = []
      list.push(TestCmd.new(355, [script])) if script
      list.push(TestCmd.new(201, [0, map, 1, 1, 0, 0])) if map
      page = TestPage.new(:trigger => map ? 1 : 0, :sprite => sheet, :list => list.push(TestCmd.new(0, [])))
      TestGameEvent.new(:id => id, :x => 5, :y => 5, :name => name, :pages => [page])
    end

    def dec_names(rows)
      rows.map { |row| PokeAccess::Locator.target_name(dec_event(*row)) }
    end

    def battle(id, name); "TrainerBattle.start(:#{id},\"#{name}\")"; end

    probe(:profile_name) { PokeAccess::Game.profile_name }

    probe(:pokemon) { dec_names([["Overworld_Pokemon", "object_RIBOMBEE"], ["Quest_Pokemon", "object_MUK_1"],
                                      ["Overworld_Pokemon", "Object_VULPIX"], ["EV002", "Object_RockSmash"]]) }
    probe(:pokemon_kind) do
      %w[object_MUK_1 Object_VULPIX].map { |s| PokeAccess::Locator.event_category(dec_event("Quest_Pokemon", s)) }
    end

    probe(:characters) do
      dec_names([["Trainer V4", "NPC_HGSS_Brock_Casual", battle(:KANTOIAN_HGSS_BROCK, "Brock (1v1)")],
                 ["Trainer V4", "NPC_DPP_Professor_Oak", battle(:KANTOIAN_DPP_OAK, "Professor Oak (1v1)")],
                 ["Trainer V4", "NPC_B2W2_Iris_Champion", battle(:UNOVAIAN_CHAMPION, "Iris (1v1)")],
                 ["Trainer V4", "NPC_B2W2_Charles_Barkley", battle(:UNOVAIAN_B2W2_CHARLES_BARKLEY, "Hero of Kanto (1v1)")]])
    end
    probe(:common) do
      dec_names([["Trainer V4", "NPC_ORAS_Ninja_Boy", battle(:HOENNIAN_ORAS_NINJABOY, "Lung (1v1)")],
                 ["Trainer NPC", "NPC_ORAS_Ninja_Boy", battle(:HOENNIAN_ORAS_NINJABOY, "Lao")]])
    end
    probe(:unnamed_trainers) do
      begin
        PokeAccess::Config.name_trainers = false
        dec_names([["Trainer V4", "NPC_HGSS_Brock_Casual", battle(:KANTOIAN_HGSS_BROCK, "Brock (1v1)")]])
      ensure
        PokeAccess::Config.name_trainers = true
      end
    end

    probe(:roles) do
      dec_names([["Quest NPC", "NPC_FRLG_Ruin_Maniac"], ["Quest NPC", "NPC_HGSS_Swimmer_Woman_Walking"],
                 ["Travel NPC", "NPC_ORAS_Sailor"], ["Story Mode Type Master", "NPC_USUM_Hiker"],
                 ["TVVisual", "Object_Television_News"], ["Galar/Hisui PKMN Generator", "Object_Ball"]])
    end

    probe(:borders) do
      loc = PokeAccess::Locator
      names = { 190 => "Mystery Zone 1", 77 => "Cherryhill City" }
      loc.define_singleton_method(:map_name) { |id| names[id] }
      [loc.hidden?(dec_event("size(1,128)", "", nil, 190)), loc.hidden?(dec_event("size(128,1)", "", nil, 190)),
       loc.hidden?(dec_event("size(1,3)", "", nil, 77)), loc.hidden?(dec_event("Exit", "", nil, 190))]
    end

    probe(:keys) do
      ["Press the S Key to change the first one.", "During a battle, Press the T Key to inspect.",
       "Hold down the [CTRL] Key before any battle.", "Hold down CTRL and select Run",
       "registered, press Ctrl to search"].map { |l| PokeAccess::KeyHints.localize(l, nil, true) }
    end

    probe(:emeralds) { [1, 3].map { |n| PokeAccess::I18n.t(:tr_badges, :n => n) } }

    probe(:titles) do
      PokeAccess::Summary.with_hints("Data", ["Info [C] Easy IV", "Species Muk", "[S] resets EVs", "View mementos:"])
    end
    probe(:efforts) do
      pk = Struct.new(:ev).new({ :HP => 4, :ATTACK => 252, :DEFENSE => 0, :SPECIAL_ATTACK => 0, :SPECIAL_DEFENSE => 8,
                                 :SPEED => 1 })
      PokeAccess::SummaryGameData.stats_extras(pk).first
    end

    probe(:levels) do
      battle = DecadesBattle.new(Battle::Gainer.new("Muk", 20, 2), 21 => "Sludge")
      said { battle.pbGainExpOne(2, nil, 1, [], false) }
    end
    probe(:levels_at_once) do
      battle = DecadesBattle.new(Battle::Gainer.new("Muk", 20, 2), {})
      said { battle.pbGainExpOne(2, nil, 1, [], false) }
    end
    probe(:levels_off_the_field) do
      battle = DecadesBattle.new(Battle::Gainer.new("Muk", 20, 2), {})
      said { battle.pbGainExpOne(4, nil, 1, [], false) }
    end

    probe(:unsaid) do
      battle = DecadesBattle.new(nil, {})
      battle.instance_variable_set(:@showAnims, true)
      battle.field = Struct.new(:weather, :terrain).new(:Rain, :Grassy)
      muk = Battle::Battler.new("Muk", 20, 40, 1)
      muk.effects = { PBEffects::Protect => true }
      shown = lambda { |*args| said { battle.pbCommonAnimation(*args) } }
      out = [shown.call("Rain"), shown.call("GrassyTerrain"), shown.call("Sun"), shown.call("Protect", muk),
             shown.call("SpikyShield", muk), shown.call("StatUp", muk)]
      muk.effects = { PBEffects::Protect => false }
      out.push(shown.call("Protect", muk))
      battle.round_end = true
      out.push(shown.call("Rain"))
      battle.round_end = false
      battle.instance_variable_set(:@showAnims, false)
      out.push(shown.call("Rain"))
    end
    probe(:lost_turns) do
      [:FROZEN, :SLEEP, :POISON].map do |status|
        muk = Battle::Battler.new("Muk", 20, 40, 1)
        muk.status = status
        said { muk.pbContinueStatus }
      end
    end
    probe(:throws) do
      battle = DecadesBattle.new(nil, {})
      battle.battlers = [nil, Battle::Battler.new("Muk", 20, 40, 1)]
      scene = Battle::Scene.new(battle)
      [4, 3].map do |shakes|
        said do
          scene.pbThrow(:POKEBALL, shakes, false, 1)
          scene.pbThrowSuccess if shakes == 4
        end
      end
    end

    def traded(form)
      pk = Struct.new(:name, :species_data).new("Vulpix", Struct.new(:form_name).new(form))
      said { PokemonTrade_Scene.new(pk).pbScene2 }.map { |l| l[0] }
    end
    probe(:trade) { [traded("Alolan"), traded(nil)] }

    probe(:full_restore) do
      pk = Struct.new(:name, :hp, :totalhp).new("Muk", 3, 90)
      use = lambda { |item| said { ItemHandlers.triggerUseOnPokemon(item, 1, pk, nil) }.map { |l| l[0] } }
      first = [use.call(:FULLRESTORE), use.call(:POTION)]
      pk.hp = 3
      first.push(use.call(:POTION))
    end
    probe(:full_restore_in_bag) do
      pk = Struct.new(:name, :hp, :totalhp).new("Muk", 3, 90)
      (1..2).map { said { ItemHandlers.triggerUseOnPokemon(:FULLRESTORE, 1, pk, PokemonBag_Scene.allocate) }.map { |l| l[0] } }
    end
    probe(:encounter_note) do
      scene = EncounterList_Scene.new
      said { 2.times { scene.drawPresent } }
    end
    probe(:splashes) do
      $scene = Scene_Intro.new
      lines = [said { PokeAccess::Frame.run_pollers }, said { PokeAccess::Frame.run_pollers }]
      $scene = Scene_Intro.new
      $scene.title!
      lines.push(said { PokeAccess::Frame.run_pollers })
    end
  RUBY

  profile "decades", WORLD, PLAY, "gamedata"

  test "the encounter list says once the line it writes under its heading, queued" do
    assert_equal [["Evolution Lines are Level Scaled", false]], played(:encounter_note)
  end

  test "loads whole and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
    refute_includes played(:absent_functions), "ItemHandlers.triggerUseOnPokemon"
    assert_equal "decades", played(:profile_name)
  end

  test "a Pokemon on the map is said by the species its sheet draws and filed with the people" do
    assert_equal ["Ribombee", "Muk", "Vulpix"], played(:pokemon).first(3)
    refute_match(/rocksmash/i, played(:pokemon).last)
    assert_equal [:people, :people], played(:pokemon_kind)
  end

  test "a known character is said by class and name, a word of both once" do
    assert_equal ["Kantoian Gym Leader Brock", "Kantoian Pokemon Professor Oak", "Unova's Champion Iris",
                  "THE Hero of Kanto"], played(:characters)
  end

  test "a trainer with a common sheet is said by the class alone, and with names off, as a trainer" do
    assert_equal ["Hoennian Ninja Boy", "Hoennian Ninja Boy"], played(:common)
    assert_equal [t(:loc_trainer)], played(:unnamed_trainers)
  end

  test "an editor name with only a role gives way to what the sheet shows" do
    assert_equal ["Ruin Maniac", "Swimmer Woman", "Sailor", "Type Master", "TV", "Galar Hisui Pokémon Generator"],
                 played(:roles).map { |n| n.dup.force_encoding("UTF-8") }
  end

  test "the borders to a Mystery Zone are left out, any other exit stays" do
    assert_equal [true, true, false, false], played(:borders)
  end

  test "the keys the texts name are said where they ship" do
    alt_t = PokeAccess::ConfigMenu.keyname(PokeAccess::Keyboard.with_alt(0x54))
    tab = PokeAccess::ConfigMenu.keyname(0x09)
    assert_equal ["Press the S Key to change the first one.", "During a battle, Press the #{alt_t} Key to inspect.",
                  "Hold down the [#{tab}] Key before any battle.", "Hold down #{tab} and select Run",
                  "registered, press #{tab} to search"], played(:keys)
  end

  test "the badges are emeralds" do
    assert_equal [t(:dec_emeralds, :n => 1), t(:dec_emeralds, :n => 3)], played(:emeralds)
  end

  test "a summary page's title says what the accept key does there, among its hints" do
    assert_equal "Data [C] Easy IV. [S] resets EVs. [C] View mementos.", played(:titles)
  end

  test "the skills page says the efforts it writes, Attack's on both the attack rows" do
    row = lambda { |stat, n| t(:ev_row, :stat => stat, :n => n) }
    rows = [row.call("PS", 4), row.call("Ataque", 252), row.call("Defensa", 0), row.call("At. Esp.", 252),
            row.call("Def. Esp.", 8), row.call("Velocidad", 1)]
    assert_equal "#{rows.join(', ')}.", played(:efforts).dup.force_encoding("UTF-8")
  end

  test "a level gained in battle is said from the box, before the move it brings" do
    level = lambda { |n| ["Muk sube al nivel #{n}", false] }
    assert_equal [level.call(21), "learned Sludge", level.call(22)],
                 played(:levels).map { |l| l[0] == "learned Sludge" ? l[0] : l }
    assert_equal [level.call(22)], played(:levels_at_once)
  end

  test "one with no box in the battle gains in silence" do
    assert_equal [], played(:levels_off_the_field)
  end

  test "what a battle shows by an animation alone is said: its weather, its terrain and the shield that stops a move" do
    shield = ["#{t(:dec_shielded, :name => 'The wild Muk')}", false]
    assert_equal [[[t(:bt_weather, :w => t(:w_rain)), false]], [[t(:bt_grassy), false]], [], [shield], [shield], [], [], [], []],
                 played(:unsaid), "a sun not out, a stat's rise, Max Guard's own message, a round's end and the animations off say nothing"
  end

  test "a turn lost to the ice is said, a sleep that writes its message is not" do
    frozen, asleep, poisoned = played(:lost_turns)
    assert_equal 1, frozen.length
    assert_match(/The wild Muk/, frozen[0][0])
    assert_equal [[], []], [asleep, poisoned]
  end

  test "a ball that closes for good says who it caught, one that opens nothing" do
    assert_equal [[[t(:dec_caught, :name => "Muk"), false]], []], played(:throws)
  end

  test "the Pokemon that arrives in a trade is said, with its form when it has one" do
    assert_equal [[t(:dec_trade_arrives, :name => "Vulpix, Alolan")], [t(:dec_trade_arrives, :name => "Vulpix")]],
                 played(:trade)
  end

  test "a Full Restore that works says the hit points it leaves, another item says nothing more" do
    assert_equal [["Muk, #{t(:bt_hp_exact, :hp => 90, :tot => 90)}"], [], []], played(:full_restore)
  end

  test "a Full Restore used in the bag is left to its panel where that changes, and says the hit points where it does not" do
    assert_equal [[], ["Muk, #{t(:bt_hp_exact, :hp => 90, :tot => 90)}"]], played(:full_restore_in_bag)
  end

  test "the two credit pictures are said as they read, queued, once, and not once the title is up" do
    first, again, titled = played(:splashes)
    assert_equal [false, false], first.map { |l| l[1] }
    assert_match(/\APokémon Essentials\. 2011-2023 Maruno\./, first[0][0].dup.force_encoding("UTF-8"))
    assert_match(/\APokémon Decades\. A non-profit fan game by Hazy Crazy\./, first[1][0].dup.force_encoding("UTF-8"))
    assert_equal [[], []], [again, titled]
  end
end
