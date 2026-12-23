# The Rejuvenation profile loaded whole, with the common it shares with Reborn, over doubles with the shape of its
# scripts: its message codes, the controls page, the title menu, the default ball's slot, the party's grey panels, the
# types and powers of the summary and the relearner, the glitched summary, the experience at the level cap, the Pokedex's
# entry and forms, the battle boxes' level and sex, the party beside a machine, the PC's marks and search, the Voltorb Flip's
# keys and the options' help. In a process of its own, since its overrides would reach every other test here.
class RejuvenationProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    module RjWorld
      Move = Struct.new(:move, :name, :type, :category, :basedamage, :accuracy, :maxpp)
      Named = Struct.new(:name)
      System = Struct.new(:variables)
      Cache = Struct.new(:pkmn, :moves, :abil, :natures, :types, :items, :RXsystem)
      Mon = Struct.new(:name, :species, :gender, :level, :hp, :totalhp, :moves, :type1, :type2, :unusable, :stolen,
                       :form, :status, :item, :obtainLevel, :timeReceived, :obtainMode, :timeEggHatched, :flickerID)
      class Mon
        attr_accessor :fakeOT, :flickerLocation, :markings, :exp
        def ability; nil; end
        def growthrate; :MediumFast; end

        # The words under the summary's "To Next Lv.": the figure, or that the cap or the top is reached.
        def getEXPBarText(tts: false)
          startexp = PBExp.startExperience(level, growthrate)
          endexp = PBExp.startExperience(level + 1, growthrate)
          if [endexp, exp].include?(startexp) && level >= PBExp.currentHardCapLevel
            return level >= PBExp.currentMaxLevel ? _INTL("Max level reached.") : _INTL("Level cap reached.")
          end
          (tts ? "0%, " : "") + (endexp - exp).to_s
        end
        def personalID(_raw = false); 1234; end
        def zmoves; nil; end
        def egg?; false; end
        def isEgg?; false; end
        def isShiny?; false; end
      end
      def self.mon(name, opts = {})
        pk = Mon.new(name, :EEVEE, :N, 20, 40, 40, [], :NORMAL, nil)
        opts.each { |k, v| pk.send("#{k}=", v) }
        pk
      end
    end

    $cache = RjWorld::Cache.new({},
      { :TACKLE => RjWorld::Move.new(:TACKLE, "Tackle", :NORMAL, :physical, 40, 100, 35),
        :HIDDENPOWER => RjWorld::Move.new(:HIDDENPOWER, "Hidden Power", :NORMAL, :special, 60, 100, 15),
        :RETURN => RjWorld::Move.new(:RETURN, "Return", :NORMAL, :physical, 1, 100, 20) },
      {}, {}, { :NORMAL => RjWorld::Named.new("Normal"), :ICE => RjWorld::Named.new("Ice"), :FIRE => RjWorld::Named.new("Fire") },
      {}, RjWorld::System.new({ 979 => "s:$Trainer.numbadges", 701 => "Name" }))

    # A party move, made from its symbol, with no id.
    class PBMove
      attr_accessor :move, :pp
      def initialize(move); @move = move; @pp = $cache.moves[move].maxpp; end
      def name; $cache.moves[@move].name; end
      def type; $cache.moves[@move].type; end
      def totalpp; $cache.moves[@move].maxpp; end
    end

    Object.send(:remove_const, :PBExperience) if defined?(PBExperience)
    module PBExp
      MAXLEVEL = 150
      def self.startExperience(level, _growth); [level, MAXLEVEL].min**3; end
      def self.currentHardCapLevel; 50; end
      def self.currentMaxLevel; 100; end
    end

    # The PC's marks by name, and its search: a block each Pokemon is asked.
    def getMarkingNames; [_INTL("Circle"), _INTL("Square"), _INTL("Triangle"), _INTL("Diamond")]; end
    module BoxSearchHandler
      @@currentsearch = nil
      def self.clearSearch; @@currentsearch = nil; end
      def self.setSearch(&block); @@currentsearch = block; end
      def self.hasSearch?; !@@currentsearch.nil?; end
      def self.matchesSearch?(pkmn); @@currentsearch.call(pkmn); end
    end
    RjWorld::Boxes = Struct.new(:mons, :party) do
      def currentBox; 0; end
      def [](_box, index); mons[index]; end
    end

    # The options: the text box holds the first row's help from the opening on.
    class PokemonOptionScene
      Row = Struct.new(:index) { def [](_i); 0; end }
      def pbStartScene
        @sprites = { "textbox" => FakeTextWin.new, "option" => Row.new(1) }
        help("Choose to have your character run automatically.")
        pbUpdate
      end
      def help(text); @sprites["textbox"].text = text; end
      def pbEndScene; end
    end

    def getMoveName(m); $cache.moves[m] ? $cache.moves[m].name : ""; end
    def getMoveDesc(_m); ""; end
    def getTypeName(t); $cache.types[t] ? $cache.types[t].name : ""; end
    def getItemName(i); { :REDKEY => "Red Key", :GREATBALL => "Great Ball", :TM01 => "TM01" }[i].to_s; end
    def getItemDescription(_i); ""; end
    def getAbilityName(_a, _short = false); ""; end
    def getAbilityDesc(_a); ""; end
    def getNatureName(_n); ""; end
    def getMonName(s, _f = 0); { :EEVEE => "Eevee", :LUNALA => "Lunala" }[s].to_s; end
    def getMessageVariable(id); id == 979 ? "7" : $game_variables[id].to_s; end
    def pbMoveSummaryType(m, _pk); m.move == :HIDDENPOWER ? :ICE : $cache.moves[m.move].type; end
    def pbMoveSummaryPower(m, _pk); m.move == :RETURN ? 102 : $cache.moves[m.move].basedamage; end
    def pbIsTM?(i); i == :TM01; end
    def pbGetTM(_i); :TACKLE; end
    def _INTL(text, *_a); text; end
    def tts(text, _interrupt = false); text; end

    # The bag's own answer for each member: 0 unable, 1 able, 2 learned.
    $rj_learn = [1, 2, 0]
    $rj_asked = 0
    class PokemonBag
      attr_accessor :defaultBall
      def self.pbPartyCanLearnThisMove?(_move); $rj_asked += 1; $rj_learn; end
    end

    # The title menu's panels, told apart by their id, and the scene that keeps their commands.
    class PokemonLoadPanel
      attr_reader :ttsText
      def initialize(title, id, trainer = nil); @title = title; @id = id; @trainer = trainer; refresh; end

      def retitle(title)
        @title = title
        refresh
      end

      def refresh
        rows = @id == :Continue ? [["Route 1", 386, 10], [@trainer.name, 112, 64], ["Pokedex", 32, 112], ["12/30", 206, 112]] : []
        pbDrawTextPositions(nil, [[@title, 32, 10]] + rows)
        @ttsText = @title.dup
        @ttsText += "\nCurrent version: 14.0.32" if @id == :CheckingForUpdates
      end
    end

    class PokemonLoadScene
      attr_reader :commands, :sprites
      def pbStartScene(commands, ids, trainer, _framecount, _mapid)
        @commands = commands
        @sprites = {}
        commands.each_with_index { |c, i| @sprites["panel#{i}"] = PokemonLoadPanel.new(c, ids[i], trainer) }
      end
      def pbUpdate; end
    end

    # The controls screen as Controls.rb keeps it: its keys move @index, set nowhere, and its reader says the line
    # @ttsIndex is on, which only a page being drawn sets. press runs its loop's body for a key.
    class DefaultControlsScene
      TotalPages = 2
      PAGES = [["General Controls", "C: Confirm", "X: Cancel"], ["Battle Controls", "A: Details"]]

      def initialize(page = 0); @page = page; end
      def pbRender; drawPage(true); yield(self) if block_given?; pbEndScene; end

      def drawPage(starting = false)
        @texts, @images = [], []
        PAGES[@page].each_with_index { |line, i| @texts.push [line, 14, 8 + 28 * i, 0, nil, nil] }
        @ttsIndex = 0
        ttsCurrentLine
        @texts.each { |text| text[0].clone }
      end

      def press(key)
        case key
        when :ctrl_down
          @index += 1
          @index = 0 if @index >= @texts.length
          ttsCurrentLine
        when :ctrl_up
          @index -= 1
          @index = @texts.length - 1 if @index <= -1
          ttsCurrentLine
        when :right
          @page += 1
          @page = 0 if @page > TotalPages - 1
          drawPage
        end
      end

      def ttsCurrentLine
        textarray = @texts[@ttsIndex]
        text = textarray[0].clone
        text += "\nUse Ctrl + Up or Down keys to navigate between lines." unless @tipSpoken
        @tipSpoken = true
        tts(text, true)
      end

      def pbEndScene; end
    end

    # The ball slot of the command menu.
    class DefaultBallDisplay
      def initialize(can); @can = can; end
      def pbSet(_index); @canthrow = @can; end
    end

    class PokemonScreen_Scene
      def pbStartScene(party, _help, _annotations = nil, _multiselect = false, autoheal: false)
        @party = party
        @picture = autoheal
      end
    end

    # The Pokedex entry: the types painted for any species seen, the rest and the mark for the form caught.
    class PokemonPokedexScene
      def pbChangeToDexEntry(pk)
        owned = $Trainer.pokedex.meaningful_owned?(pk.species, pk.form)
        pbDrawTextPositions(nil, [["133  Eevee", 244, 38], ["HT", 318, 158], [owned ? "Evolution Pokemon" : "????? Pokemon", 244, 70],
                                  [owned ? "0.3 m" : "????.? m", 466, 158]])
      end
    end

    class PokedexFormScene
      attr_writer :egg, :battle
      def pbUpdate; pbDrawTextPositions(nil, [["Eevee", 256, 298], ["Gender: Male", 256, 330]]); end
    end

    # The battle boxes and the battlers in them.
    class BossPokemonDataBox
      attr_reader :shieldCount, :visible
      def initialize(battler); @battler = battler; @shieldCount = 1; end
      def refresh; end
      def appear; end
    end

    class SosPokemonDataBox
      def initialize(battler); @battler = battler; end
      def refresh; end
    end

    class RjWorld::Scene
      def initialize(sprites); @sprites = sprites; end
    end
    RjWorld::Battle = Struct.new(:scene)
    RjWorld::Battler = Struct.new(:index, :level, :gender, :type1, :type2, :effects, :pokemon, :battle)
  RUBY

  PLAY = <<-'RUBY'
    module RjPlay
      M = RjWorld

      def self.clean(text); PokeAccess.clean(text); end

      # The lines a block says, without their interrupt flags.
      def self.lines(&block); said(&block).map { |text, _interrupt| text }; end

      # The scene opened with its panels, and the summary it says.
      def self.title_menu
        scene = PokemonLoadScene.new
        lines = lines { scene.pbStartScene(["Continue", "Updates: Checking..."], [:Continue, :CheckingForUpdates], trainer, 0, 5) }
        first = scene.commands.dup
        scene.pbUpdate
        checking = scene.commands[1]
        scene.sprites["panel1"].retitle("Updates: Up to date")
        scene.pbUpdate
        { :lines => lines, :first => first, :checking => checking, :done => scene.commands }
      end

      def self.trainer
        t = Object.new
        def t.name; "Ana"; end
        def t.party; []; end
        t
      end

      def self.controls
        steps = []
        PokeAccess::Info.set_info(:text, "Fight. Turn 3", "Fight")
        DefaultControlsScene.new.pbRender do |s|
          steps = [:right, :ctrl_down, :ctrl_down].map { |key| said { s.press(key) } }
          @info = PokeAccess::Info.info_text
        end
        { :open => said { DefaultControlsScene.new.pbRender }, :steps => steps, :info => @info,
          :closed => [PokeAccess::Info.info_text, PokeAccess::Info.row_text] }
      end

      # What a page turned to says with the cursor of the page before moved to a line first.
      def self.turned_after(*moves)
        turned = nil
        DefaultControlsScene.new.pbRender do |s|
          moves.each { |key| s.press(key) }
          turned = said { s.press(:right) }
        end
        turned
      end

      def self.ball_slot
        $PokemonBag = PokemonBag.new
        $PokemonBag.defaultBall = :GREATBALL
        slot = DefaultBallDisplay.new(true)
        first = lines { slot.pbSet(0) }
        again = lines { slot.pbSet(0) }
        none = lines { DefaultBallDisplay.new(false).pbSet(0) }
        PokeAccess::Config.verbosity = :brief
        { :first => first, :again => again, :none => none, :brief => lines { DefaultBallDisplay.new(true).pbSet(0) } }
      ensure
        PokeAccess::Config.verbosity = :full
      end

      def self.party_hint(opts)
        scene = PokemonScreen_Scene.new
        party = [M.mon("Vee")]
        opts.empty? ? scene.pbStartScene(party, "Choose") : scene.pbStartScene(party, "Choose", nil, **opts)
        [lines { scene.pbChoosePokemon }, lines { scene.pbChoosePokemon }]
      end

      def self.member(opts); PokeAccess::Party.member_line(M.mon("Vee", opts)); end

      def self.moves; [PBMove.new(:HIDDENPOWER), PBMove.new(:RETURN)]; end

      # The memo page redrawn frame after frame with another date.
      def self.glitched
        pk = M.mon("Vee", :timeReceived => :Glitched, :obtainMode => 0)
        scene = PokemonSummaryScene.new(pk)
        lines do
          ["Jan. 12, 2304", "May 3, 1207"].each do |date|
            scene.instance_variable_set(:@memo_paint, "Bold nature.\n#{date}\nFaraway place")
            scene.drawPageTwo(pk)
          end
        end
      end

      def self.entry(owned)
        PokeAccess::Util.define_singleton_method(:dex_owned?) { |_sp| true }
        dex = Object.new
        dex.define_singleton_method(:meaningful_owned?) { |_s, form| owned == form }
        $Trainer.define_singleton_method(:pokedex) { dex }
        lines { PokemonPokedexScene.new.pbChangeToDexEntry(M.mon("Vee", :form => 1)) }
      end

      def self.forms
        scene = PokedexFormScene.new
        plain = lines { scene.pbUpdate }
        scene.egg = true
        egg = lines { scene.pbUpdate }
        scene.egg = false
        scene.battle = true
        [plain, egg, lines { scene.pbUpdate }].flatten
      end

      # A battler in slot index, its box made by the block.
      def self.battler(index, gender = :F, mon_opts = {})
        b = M::Battler.new(index, 50, gender, :NORMAL, nil, {}, M.mon("Foe", mon_opts))
        b.battle = M::Battle.new(M::Scene.new({ "battlebox#{index}" => (block_given? ? yield(b) : Object.new) }))
        b
      end

      def self.shown(b); [PokeAccess::Battle.shown_level(b), PokeAccess::Battle.shown_sex(b)]; end

      def self.levels(switch)
        $game_switches[switch] = true if switch
        [shown(battler(1))[0], shown(battler(0))[0], shown(battler(1) { |b| BossPokemonDataBox.new(b) }),
         shown(battler(3) { |b| SosPokemonDataBox.new(b) }), shown(battler(1, :F, :obtainLevel => :Undefinable))[0]]
      ensure
        $game_switches[switch] = false if switch
      end

      def self.disguised(effect)
        b = battler(1)
        b.effects[effect] = M::Battler.new(1, 50, :M, :FIRE, :ICE, {}, M.mon("Disguise"))
        [PokeAccess::Battle.shown_sex(b), PokeAccess::Battle.shown_types(b)]
      end

      def self.machine
        $Trainer.define_singleton_method(:party) { @rj_party ||= %w[Ada Bo Cy].map { |n| RjWorld.mon(n) } }
        decorator = PokeAccess::BagMachinesRV
        read = lambda { |item| decorator.marks(nil, item).map { |k| PokeAccess::I18n.t(*k) } }
        first = [read.call(:TM01), read.call(:REDKEY)]
        read.call(:TM01)
        asked = $rj_asked
        PokeAccess::BagMachinesRV.reset
        $rj_learn = [0, 0, 0]
        { :marks => first, :asked => asked, :nobody => read.call(:TM01) }
      end

      # The PC's Mark menu on a Pokemon with its square set: a row per mark, the button flipping the one under the cursor,
      # the rows built anew as it does.
      def self.mark_menu
        scene = PokemonStorageScene.new
        rows = lambda { |bits| getMarkingNames.each_with_index.map { |n, i| (bits & (1 << i) == 0 ? "<o=64>" : "") + n } }
        scene.marking_loop = lambda do |_selected, pk|
          drawTextEx(nil, 0, 0, 332, 1, "Mark your Pokemon.")
          win = Window_AdvancedCommandPokemon.new(rows.call(pk.markings))
          win.update
          [:use, :down, :down].each do |key|
            key == :down ? win.index += 1 : pk.markings ^= (1 << win.index)
            win.commands = rows.call(pk.markings)
            win.update
          end
        end
        said { scene.pbMark([0, 0], M.mon("Vee", :markings => 0b0010)) }
      end

      # What a slot of the box and of the party adds to its line, with no search, with one that finds Vee and after it.
      def self.search_marks
        scene = PokemonStorageScene.new
        mons = [M.mon("Vee"), M.mon("Bo"), nil]
        scene.instance_variable_set(:@storage, M::Boxes.new(mons, mons.reverse))
        marks = lambda { [:slot_marks, :party_slot_marks].map { |m| (0..2).map { |i| PokeAccess::Party.send(m, scene, i) } } }
        out = [marks.call]
        BoxSearchHandler.setSearch { |pk| pk.name == "Vee" }
        out.push(marks.call)
        BoxSearchHandler.clearSearch
        out.push(marks.call)
      end

      # The experience lines of a Pokemon at a level with so much more experience than the level starts at.
      def self.exp_lines(level, more)
        PokeAccess::Summary.exp_facts(M.mon("Vee", :level => level, :exp => level**3 + more))
      end

      # The keys the Voltorb Flip board is told with, out of the Blindstep mode and in it.
      def self.voltorb_keys
        [false, true].map do |blind|
          $game_switches[:Blindstep] = blind
          PokeAccess::Minigames.vf_keys
        end
      ensure
        $game_switches[:Blindstep] = false
      end

      def self.options_help
        scene = PokemonOptionScene.new
        scene.pbStartScene
        first = PokeAccess::Info.info_text
        scene.help("")
        scene.pbUpdate
        [first, PokeAccess::Info.info_text]
      end
    end

    $Trainer.define_singleton_method(:numbadges) { 7 }
    $game_variables[701] = "Geara"

    probe(:trembling) { ["CRESCENT: \\st[You've ruined us...]", "\\st[YOU...\\| WILL...]"].map { |t| RjPlay.clean(t) } }
    probe(:names) { RjPlay.clean("\\PNUpper! \\PNLower? \\PN.") }
    probe(:variables) { RjPlay.clean("TO ME, \\vu[701]? You've \\v[979] badges, \\v[701].") }
    probe(:pictures) { RjPlay.clean("This <icon=redkey> was here <fn=whatsapp emoticons>B</fn>") }
    probe(:log_marks) { ["<char>MADELIS: Let's have a change of scenery!", "<nolog>Sensei..."].map { |t| RjPlay.clean(t) } }
    probe(:pauses) { RjPlay.clean("One\u{e000}two \u{e003}three\u{e004}!") }
    probe(:title_menu) { RjPlay.title_menu }
    probe(:card_dex) { PokeAccess::TrainerCard.line_text("Pokedex 12 / 34") }
    probe(:controls) { RjPlay.controls }
    probe(:controls_turned) { [RjPlay.turned_after(:ctrl_up), RjPlay.turned_after(:ctrl_down)] }
    probe(:ball_slot) { RjPlay.ball_slot }
    probe(:auto_heal) { [RjPlay.party_hint(:autoheal => true), RjPlay.party_hint({})] }
    probe(:unusable) { RjPlay.member(:unusable => true, :hp => 0) }
    probe(:stolen) { RjPlay.member(:stolen => true) }
    probe(:sexes) { [:M, :F, :N].map { |g| PokeAccess::Party.sign_phrase(RjPlay::M.mon("Vee", :gender => g)) } }
    probe(:moves_page) { PokeAccess::Summary.moves_text(RjPlay::M.mon("Vee", :moves => RjPlay.moves)) }
    probe(:move_detail) { PokeAccess::Info.move_by_id_info(RjPlay::M.mon("Vee", :moves => RjPlay.moves), :RETURN) }
    probe(:learnt_detail) { PokeAccess::Info.move_by_id_info(RjPlay::M.mon("Vee"), :HIDDENPOWER) }
    probe(:relearnt) do
      PokeAccess::RejuvSummaryMoves.owned_by(RjPlay::M.mon("Vee")) { PokeAccess::MoveInfo.by_id_via_data(:HIDDENPOWER, :learn_move) }
    end
    probe(:unowned_move) { PokeAccess::MoveInfo.by_id_via_data(:HIDDENPOWER, :learn_move) }
    probe(:move_by_symbol) { PokeAccess::Info.move_info_by_id(:TACKLE) }
    probe(:glitched) { RjPlay.glitched }
    probe(:entry_seen) { RjPlay.entry(0) }
    probe(:entry_owned) { RjPlay.entry(1) }
    probe(:forms) { RjPlay.forms }
    probe(:levels) { [nil, :Level_qmarks, :Level_999].map { |s| RjPlay.levels(s) } }
    probe(:safari_level) do
      $game_switches[:Level_qmarks] = true
      level = PokeAccess::Battle.shown_level(RjPlay::M.mon("Wild"))
      $game_switches[:Level_qmarks] = false
      [level, PokeAccess::Battle.shown_level(RjPlay::M.mon("Wild"))]
    end
    probe(:disguises) { [:Illusion, :clearDisguise].map { |e| RjPlay.disguised(e) } }
    probe(:machine) { RjPlay.machine }
    probe(:mark_menu) { RjPlay.mark_menu }
    probe(:marks) { [0b0101, 0].map { |bits| PokeAccess::Marking.shown(RjPlay::M.mon("Vee", :markings => bits)) } }
    probe(:search_marks) { RjPlay.search_marks }
    probe(:exp_lines) { [[50, 0], [50, 7], [49, 0], [100, 0]].map { |level, more| RjPlay.exp_lines(level, more) } }
    probe(:options_help) { RjPlay.options_help }
    probe(:voltorb_keys) { RjPlay.voltorb_keys }
  RUBY

  profile("rejuvenation", WORLD, PLAY)

  test "the profile loads without an error" do
    assert_equal [], played(:load_errors)
  end

  test "a trembling text keeps its words" do
    assert_equal ["CRESCENT: You've ruined us...", "YOU... WILL..."], played(:trembling)
  end

  test "the player's name goes in capitals or small letters where the message paints it so" do
    name = TestTrainer.new.name
    assert_equal "#{name.upcase}! #{name.downcase}? #{name}.", played(:names)
  end

  test "a variable goes in capitals or as the game works it out, and any other as kept" do
    assert_equal "TO ME, GEARA? You've 7 badges, Geara.", played(:variables)
  end

  test "an item's icon in a line is its name, and a letter of the smiley font a smiley" do
    assert_equal "This Red Key was here #{t(:rj_emoticon)}", played(:pictures)
  end

  test "the marks a line carries for the game's logs are not said" do
    assert_equal ["MADELIS: Let's have a change of scenery!", "Sensei..."], played(:log_marks)
  end

  test "the characters that stand for pauses are not said" do
    assert_equal "One two three!", played(:pauses)
  end

  test "the continue panel, known by its id, is said as it paints itself" do
    assert_equal ["Route 1. Ana. Pokedex #{t(:rv_dex_counts, :owned => 12, :seen => 30)}"], played(:title_menu)[:lines]
  end

  test "the trainer card's Pokedex counts, painted with spaces round the slash, say what each one counts" do
    assert_equal "Pokedex #{t(:rv_dex_counts, :owned => 12, :seen => 34)}", played(:card_dex)
  end

  test "the Updates command says what its panel paints, the version with it, as the check ends" do
    menu = played(:title_menu)
    assert_equal "Updates: Checking...", menu[:first][1]
    assert_equal "Updates: Checking... Current version: 14.0.32", menu[:checking]
    assert_equal ["Continue", "Updates: Up to date. Current version: 14.0.32"], menu[:done]
  end

  test "a controls page is said whole behind its heading, and its lines go from the heading on" do
    said = played(:controls)
    tip = "Use Ctrl + Up or Down keys to navigate between lines."
    assert_equal [["General Controls #{tip}", true], ["C: Confirm. X: Cancel", false]], said[:open]
    assert_equal [[["Battle Controls", true], ["A: Details", false]], [["A: Details", true]], [["Battle Controls", true]]], said[:steps]
    assert_equal "Battle Controls. A: Details", said[:info]
  end

  test "a page turned to with the cursor on a line of the one before starts on its heading" do
    page = [["Battle Controls", true], ["A: Details", false]]
    assert_equal [page, page], played(:controls_turned), "from a line the new page does not reach, and from one it does"
  end

  test "the controls page gives the info key and the focused row back to the screen it opened over" do
    assert_equal ["Fight. Turn 3", "Fight"], played(:controls)[:closed]
  end

  test "the default ball's slot is said once a battle, while a ball can be thrown and hints are said" do
    said = played(:ball_slot)
    assert_equal [t(:rj_ball_slot, :key => "Z", :ball => "Great Ball")], said[:first]
    assert_equal [[], [], []], [said[:again], said[:none], said[:brief]]
  end

  test "the auto-heal picture's key is said once, behind the member the party opens on" do
    with, without = played(:auto_heal)
    assert_equal [t(:rj_autoheal, :key => "Q")], with[0].last(1)
    assert_equal 1, with.flatten.count(t(:rj_autoheal, :key => "Q"))
    refute_includes without.flatten, t(:rj_autoheal, :key => "Q")
  end

  test "a member left unusable is out of the battle, with no HP nor state" do
    line = played(:unusable)
    assert_includes line, t(:rj_out_of_battle)
    [t(:bt_hp_exact, :hp => 0, :tot => 40), t(:pk_fainted)].each { |t| refute_includes line, t }
  end

  test "a stolen member keeps its HP and is out of the battle" do
    line = played(:stolen)
    assert_includes line, t(:bt_hp_exact, :hp => 40, :tot => 40)
    assert_operator line, :end_with?, ", #{t(:rj_out_of_battle)}"
    words = %w[es en fr de pl pt].map { |code| PokeAccess::I18n.table(code)["rj_out_of_battle"] || PokeAccess::I18n.table(code)[:rj_out_of_battle] }
    assert_equal ["no participa en el combate", "not taking part in the battle", "ne participe pas au combat", "nimmt nicht am Kampf teil",
                  "nie bierze udziału w walce", "não participa da batalha"], words, "it has not fainted"
  end

  test "the sexes given as symbols have their signs" do
    assert_equal [" #{PokeAccess::Party::SIGNS[0]}", " #{PokeAccess::Party::SIGNS[1]}", ""], played(:sexes)
  end

  test "the summary's moves carry the type painted for the Pokemon" do
    assert_match(/Hidden Power\. #{Regexp.escape(t(:mv_type, :t => 'Ice'))}/, played(:moves_page))
    assert_match(/Return\. #{Regexp.escape(t(:mv_type, :t => 'Normal'))}/, played(:moves_page))
  end

  test "a move's detail carries the power painted for the Pokemon, and one about to be learnt its data" do
    assert_match(/\AReturn\..*#{Regexp.escape(t(:mv_power, :p => 102))}/, played(:move_detail))
    assert_match(/\AHidden Power\. #{Regexp.escape(t(:mv_type, :t => 'Ice'))}/, played(:learnt_detail))
  end

  test "the relearner's line carries the type painted for the Pokemon, and a move nobody is taught its own" do
    assert_match(/\AHidden Power\. #{Regexp.escape(t(:mv_type, :t => 'Ice'))}/, played(:relearnt))
    assert_match(/\AHidden Power\. #{Regexp.escape(t(:mv_type, :t => 'Normal'))}/, played(:unowned_move))
  end

  test "a move known only by its symbol is described with its data" do
    assert_match(/\ATackle\. #{Regexp.escape(t(:mv_type, :t => 'Normal'))}/, played(:move_by_symbol))
  end

  test "a glitched memo, painted anew every frame, is said once with its date as unreadable" do
    assert_equal ["#{t(:sm_memo)}. Bold nature. Time received is unreadable. Faraway place."], played(:glitched)
  end

  test "a form only seen has its types and no caught mark, though another form was caught" do
    line = played(:entry_seen).first
    assert_includes line, t(:pdx_type, :t => "Normal")
    refute_includes line, t(:dex_caught)
    assert_includes played(:entry_owned).first, t(:dex_caught)
  end

  test "the form page says the egg and the battle form its picture shows" do
    base = "Eevee, Gender: Male"
    assert_equal [base, "#{base}, #{t(:pty_egg)}", "#{base}, #{t(:rj_dex_battle_form)}"], played(:forms)
  end

  test "a foe's level is the one its box paints: none on a boss's, question marks or 999 by the game's switches" do
    unknown = t(:bt_level_unknown)
    sign = " #{PokeAccess::Party::SIGNS[1]}"
    plain, marks, top = played(:levels)
    assert_equal [50, 50, [nil, ""], [nil, sign], unknown], plain
    assert_equal [unknown, 50, [nil, ""], [nil, sign], unknown], marks
    assert_equal [999, 50, [nil, ""], [nil, sign], unknown], top
  end

  test "a Safari's wild Pokemon, which is no battler, has a foe's level" do
    assert_equal [t(:bt_level_unknown), 20], played(:safari_level)
  end

  test "a disguised foe is said with the sex and types of the one it passes for, as its box paints them" do
    passed = [" #{PokeAccess::Party::SIGNS[0]}", %w[Fire Ice]]
    assert_equal [passed, passed], played(:disguises)
  end

  test "a machine in the bag says who in the party can learn it and who knows it, asking the game once" do
    said = played(:machine)
    assert_equal [[t(:tut_can_list, :names => "Ada"), t(:tut_knows_list, :names => "Bo")], []], said[:marks]
    assert_equal 1, said[:asked]
    assert_equal [t(:tut_nobody)], said[:nobody]
  end

  test "the PC's Mark menu says which marks are set, each by its name, and the one changed at once" do
    on, off = [:mk_on, :mk_off].map { |k| lambda { |name| "#{name}, #{t(k)}" } }
    assert_equal [["Mark your Pokemon.", false], [off["Circle"], false], [on["Circle"], true], [on["Square"], true],
                  [off["Triangle"], true]], played(:mark_menu)
  end

  test "a Pokemon's marks are said by the names the Mark menu has for them" do
    assert_equal [%w[Circle Triangle], []], played(:marks)
  end

  test "while a search stands, the slots left in colour say they match it, in the box and in the party" do
    match = [t(:ss2_tint_match)]
    none = [[], [], []]
    assert_equal [[none, none], [[match, [], []], [[], [], match]], [none, none]], played(:search_marks)
  end

  test "at the level cap or the top level the summary says the words painted there, and the experience left elsewhere" do
    exp = lambda { |level, more = 0| t(:sum_exp, :n => level**3 + more) }
    left = lambda { |level, more = 0| t(:sum_exp_next, :n => (level + 1)**3 - level**3 - more) }
    assert_equal [[exp[50], "Level cap reached."], [exp[50, 7], left[50, 7]], [exp[49], left[49]],
                  [exp[100], "Max level reached."]], played(:exp_lines)
  end

  test "the Voltorb Flip's button is said to open the notes, and in Blindstep, where it opens none, to give a hint" do
    exit = t(:piano_exit, :key => "X")
    assert_equal [:mg_vf_memo_key, :rj_vf_hint_key].map { |k| "#{t(k, :key => 'Z')}. #{exit}" }, played(:voltorb_keys)
  end

  test "the options' first row has its help on the info key as the screen opens, and a row with none has nothing" do
    assert_equal ["Choose to have your character run automatically.", nil], played(:options_help)
  end
end
