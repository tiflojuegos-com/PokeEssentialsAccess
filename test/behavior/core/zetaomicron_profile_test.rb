require "rbconfig"
require "tempfile"

# The Zeta and Omicron profile loaded whole in a process of its own (its overrides would reach every other test here),
# over stand-ins shaped as the games' own classes: pause menu, bag keys, challenge menu, function-built shops, online
# trade and diploma.
class ZetaomicronProfileTest < PokeAccessTest
  # The Zeta-shaped classes, declared before the profile loads so its hooks find them.
  WORLD = <<-'RUBY'
    class PokemonMenu
      attr_reader :filed
      def initialize(scene); @scene = scene; end
      def pbStartPokemonMenu; @filed = PokeAccess::Speech.category_of(nil); end
    end
    class Scene_Map
      attr_reader :menu
      def call_menu; @menu = PokemonMenu.new(nil); @menu.pbStartPokemonMenu; end
    end
    module Input
      class << self
        alias_method :zo_world_trigger?, :trigger?
        def trigger?(b); ($zo_keys || []).include?(b) || zo_world_trigger?(b); end
      end
    end
    def pbIsImportantItem?(i); i >= 600; end

    # The challenge menu's controls, as the animation editor builds them.
    class UIControl; attr_accessor :label; def initialize(label); @label = label; end; end
    class PlainText < UIControl; end
    class Button < UIControl; end
    class Checkbox < Button; attr_reader :checked; def checked=(v); @checked = v; end; end
    class ControlWindow
      attr_reader :controls
      def initialize; @controls = []; end
      def addControl(c); @controls.push(c); @controls.length - 1; end
      def addButton(c); addControl(Button.new(c)); end
      def update; nil; end
      def value(i); @controls[i].checked; end
    end
    def pbNuzlockeMenu
      w = ControlWindow.new
      w.addControl(PlainText.new("Choose the settings for your challenge run."))
      nuz = w.addControl(Checkbox.new("Nuzlocke"))
      rnd = w.addControl(Checkbox.new("Randomized"))
      w.addButton("OK")
      ($zo_frames || []).each { |keys| $zo_keys = keys; w.update }
      $zo_keys = []
      [w.value(nuz), w.value(rnd)]
    end

    # The shops a function builds, down to their money window, sized as it is made.
    def zo_money_shop(money, result)
      gold = Window_UnformattedTextPokemon.new("Money:\n$#{money}")
      gold.resizeToFit(gold.text, 512)
      gold.text = "Money:\n$#{money - 100}" if $zo_buy
      result
    end
    def pbBuyUpgradesPre; zo_money_shop(500, :pbBuyUpgradesPre); end
    def pbBuyIDs; zo_money_shop(501, :pbBuyIDs); end
    def pbBattleIDs; zo_money_shop(502, :pbBattleIDs); end

    class ZoBag
      attr_reader :pockets, :registeredItem, :registeredItem2, :registeredItem3
      def initialize(pockets, reg)
        @pockets = pockets
        @registeredItem, @registeredItem2, @registeredItem3 = reg
      end
    end
    class ZoBagWindow
      attr_reader :pocket
      def initialize(bag, pocket); @bag = bag; @pocket = pocket; end
    end

    class ZoBox; attr_accessor :text; def initialize(t = ""); @text = t; end; end
    # The icon the trade draws for a Pokemon, as Omicron picks it: the egg's for an egg, else its species'.
    def pbPokemonTradeFile(pokemon, eggsteps, _personal_id)
      eggsteps.to_i > 1 ? "Graphics/Pictures/iconEgg.png" : format("Graphics/Icons/icon%03d.png", pokemon)
    end
    class ZoOverlay; attr_reader :bitmap; def initialize; @bitmap = Object.new; end; end
    # The online trade as 0170_Trade.rb paints it: the team headings, then a data panel per offer on its own overlay,
    # the partner's before its question.
    class Scene_Trade
      def initialize(user, theirs)
        @username = user
        @theirparty = theirs
        @index = 1
        @waiting = ZoBox.new("Waiting...")
        @overlay = ZoOverlay.new
        @overlay2 = ZoOverlay.new
        @overlay3 = ZoOverlay.new
      end
      def main; mylist; $zo_inside.call(self) if $zo_inside; :traded; end
      def mylist
        pbDrawTextPositions(@overlay.bitmap, [["Zed's list", 91, 14, 2], ["#{@username}'s list", 390, 14, 2]])
      end
      def move(i); @index = i; update_selector; end
      def update_selector; nil; end
      # The menu the accept key opens on a slot: what it answers is what the player does there.
      def check_input(answer = nil)
        return unless answer
        PokeAccess.speak("What do you want to do?", true)
        PokeAccess::Info.set_info(:text, "Summary") if answer == :summary
        @pokemonselected = true if answer == :offer
      end
      def their_list; nil; end
      def trade_declined; @theirchosen = nil; end
      def show_information
        pk = $Trainer.party[@index - 1]
        pbDrawTextPositions(@overlay2.bitmap, [[pk.name, 40, 12, 2], ["Lv: #{pk.level}", 105, 0, 0],
                                               ["Item: NONE", 2, 27, 0], ["\u2642", 90, 12, false]])
      end
      def receiveoffer(pk); @theirchosen = pk; end
      def their_info
        pbDrawTextPositions(@overlay2.bitmap, [["Stray", 0, 0, 0]])
        pbDrawTextPositions(@overlay3.bitmap, [[@theirchosen.name, 440, 12, 2], ["Lv: #{@theirchosen.level}", 257, 0, 0],
                                               ["Move 1: --", 257, 99, 0], ["\u2640", 390, 12, false]])
        $zo_before_question = SpeakCapture.log.map { |text, interrupt| [text, interrupt] }
        :asked
      end
    end
    # The diploma as 0103_PokemonDiploma.rb runs it: its heading window, then a frame update per loop.
    class Scene_Diploma
      def main
        @sprites = { "header" => ZoBox.new($zo_heading || "Diploma") }
        3.times { update }
        :diploma
      end
      def update; nil; end
    end

    module PBSpecies; LUGIA = 249; end

    # Zeta's trainer classes by number, as its PBTrainers names them: Team Olympus's grunts fight as 74 and its
    # commanders as 75, while their sheets trchar075 and trchar074 carry the other number.
    module PBTrainers
      RIVAL1 = 4
      FISHERMAN = 15
      CAMPER = 26
      LEADER_Demetri = 65
      TEAMASGARD_M = 74
      TEAMASGARD_F = 75
      ZO_NAMES = { 4 => "Rival", 15 => "Fisherman", 26 => "Camper", 65 => "Gym Leader", 74 => "Team Olympus", 75 => "Olympus Commander",
                   76 => "Olympus Admin", 148 => "Developer" }
      def self.getName(id); ZO_NAMES[id]; end
    end
  RUBY

  # The scenes, each a method of ZetaScenes whose plain-data value is reported under its name; each starts from the
  # mod's state reset and an empty speech log.
  SCENES = <<-'RUBY'
    SHIPPED_AT_LOAD = PokeAccess::Remap.defaults.dup
    class TestPoke; attr_accessor :type1, :type2, :eggsteps; end

    module Stage
      # The [text, interrupt] pairs spoken since the last call; the log starts afresh.
      def self.heard
        out = SpeakCapture.log.map { |text, interrupt| [text, interrupt] }
        SpeakCapture.clear
        out
      end

      # The game's Controls screen holding rows ([action, key name] pairs, nil for a blank row) while the block runs.
      def self.with_controls(rows)
        was = $PokemonSystem
        row = Struct.new(:controlAction, :keyName)
        $PokemonSystem = rows ? Struct.new(:gameControls).new(rows.map { |r| r && row.new(r[0], r[1]) }) : Object.new
        yield
      ensure
        $PokemonSystem = was
      end

      # The bag's rows for a pocket's entries and the three registered slots.
      def self.bag_rows(entries, registered)
        win = ZoBagWindow.new(ZoBag.new([[], entries], registered), 1)
        (0...entries.length).map { |i| PokeAccess::Menus.bag_row(win, i) }
      end

      # What the locator calls an event shaped as Zeta's maps hold it: its editor name, its sheet and its pages, each a
      # command list, the later ones behind self switch A, the live one at live; with its category under :category.
      def self.named(name, sheet, lists, live = 0, map = 1, turns = false)
        $game_map.map_id = map
        PokeAccess::Locator.instance_variable_set(:@lever_map, nil)
        pages = lists.each_with_index.map do |list, i|
          TestPage.new(:sprite => sheet, :list => list, :pattern => turns ? i : 0,
                       :condition => { :self_switch_valid => i > 0, :self_switch_ch => "A" })
        end
        ev = TestGameEvent.new(:id => 7, :name => name, :pages => pages, :active_page => pages[live])
        $game_map.events.clear
        $game_map.events[7] = ev
        World.next_frame
        PokeAccess::Locator.clear_verdicts
        name == :category ? PokeAccess::Locator.event_category(ev) : PokeAccess::Locator.target_name(ev)
      end

      # The name and the category the locator gives an event on a map, as named builds it, its pages drawn turned.
      def self.filed(name, sheet, lists, map)
        said = named(name, sheet, lists, 0, map, true)
        [said, PokeAccess::Locator.event_category($game_map.events[7])]
      end

      # A script command, a message and a transfer, as an event's list holds them.
      def self.script(text); TestCmd.new(355, [text]); end
      def self.says; TestCmd.new(101, ["Hello."]); end
      def self.leaves; TestCmd.new(201, [0, 5, 1, 1]); end

      # The challenge menu run over one frame per key list, as [what was said, what the accept returned].
      def self.challenge(frames)
        $zo_frames = frames
        picked = pbNuzlockeMenu
        [heard, picked]
      ensure
        $zo_frames = nil
      end

      # A player's party of the given [name, level, species] while the block runs.
      def self.with_party(mons)
        was = $Trainer
        party = mons.map { |n, l, sp| Poke.build(:name => n, :level => l, :species => sp || 1) }
        $Trainer = Struct.new(:party, :name).new(party, "Zed")
        yield
      ensure
        $Trainer = was
      end
    end

    module ZetaScenes
      def self.pause_menu
        map = Scene_Map.allocate
        map.call_menu
        { :inside => map.menu.filed, :after => PokeAccess::Speech.category_of(nil) }
      end

      def self.bag_keys
        { :rows => Stage.bag_rows([[7, 3], [601, 1], [8, 2]], [7, 601, 7]),
          :none => Stage.bag_rows([[9, 1]], [0, 0, 0]) }
      end

      def self.bag_rebound
        rows = Array.new(19)
        rows[16] = ["Registered #1", "A"]
        rows[17] = ["Registered #2", ""]
        { :rows => Stage.with_controls(rows) { Stage.bag_rows([[7, 3], [8, 1]], [7, 8, 0]) } }
      end

      def self.challenge_menu
        Stage.with_controls(nil) do
          heard, picked = Stage.challenge([[], [Input::DOWN], [Input::RIGHT], [Input::UP]])
          { :heard => heard, :picked => picked }
        end
      end

      def self.challenge_ends
        Stage.with_controls(nil) do
          heard, picked = Stage.challenge([[], [Input::UP], [Input::LEFT], [Input::DOWN], [Input::DOWN], [],
                                           [Input::RIGHT], [Input::LEFT]])
          { :heard => heard, :picked => picked }
        end
      end

      def self.challenge_keys
        bound = Stage.with_controls([["Action", "C"], ["Action", "Space"], ["Cancel", "X"], ["Cancel", "Esc"]]) do
          PokeAccess::InsurgenceChallenges.keys_text
        end
        insurgent = Stage.with_controls([["Action", "C"], ["Cancel/Menu", "F1"]]) { PokeAccess::InsurgenceChallenges.keys_text }
        { :bound => bound, :insurgent => insurgent }
      end

      def self.challenge_outside
        w = ControlWindow.new
        w.addControl(Checkbox.new("Loose"))
        $zo_keys = [Input::DOWN]
        w.update
        { :heard => Stage.heard }
      ensure
        $zo_keys = []
      end

      def self.shops
        $zo_buy = true
        results = [pbBuyUpgradesPre, pbBuyIDs, pbBattleIDs]
        { :heard => Stage.heard, :results => results }
      ensure
        $zo_buy = nil
      end

      def self.shop_closed
        pbBuyIDs
        Stage.heard
        w = Window_UnformattedTextPokemon.new("Money:\n$7")
        w.resizeToFit(w.text, 512)
        w.text = "Money:\n$6"
        { :heard => Stage.heard }
      end

      def self.trade
        Stage.with_party([["Sparky", 12, 25], ["Eevee", 30, 133]]) do
          egg = Poke.build(:name => "Egg", :level => 1, :species => 175)
          egg.eggsteps = 2560
          trade = Scene_Trade.new("Ash", [Poke.build(:name => "Togepi", :level => 5, :species => 175), egg])
          trade.mylist
          opening = Stage.heard
          trade.move(1)
          still = Stage.heard
          trade.move(2)
          trade.move(3)
          trade.move(4)
          moves = Stage.heard
          trade.move(5)
          off = Stage.heard
          trade.move(1)
          Stage.heard
          trade.show_information
          { :opening => opening, :still => still, :moves => moves, :off => off, :waiting => Stage.heard }
        end
      end

      def self.trade_arrival
        Stage.with_party([["Sparky", 12, 25]]) do
          egg = Poke.build(:name => "Egg", :level => 1, :species => 175)
          egg.eggsteps = 2560
          trade = Scene_Trade.new("Ash", [Poke.build(:name => "Togepi", :level => 5, :species => 175), egg])
          trade.mylist
          Stage.heard
          trade.their_list
          arrived = Stage.heard
          empty = Scene_Trade.new("Ash", [])
          empty.mylist
          Stage.heard
          empty.their_list
          { :arrived => arrived, :empty => Stage.heard }
        end
      end

      def self.trade_panels
        Stage.with_party([["Pikachu", 12]]) do
          $Trainer.party[0].type1 = 13
          $Trainer.party[0].type2 = 13
          trade = Scene_Trade.new("Ash", [])
          trade.show_information
          mine = { :heard => Stage.heard, :info => PokeAccess::Info.info_text }
          offer = Poke.build(:name => "Togepi", :level => 5)
          offer.type1 = 0
          offer.type2 = 4
          trade.receiveoffer(offer)
          asked = trade.their_info
          before = $zo_before_question
          Stage.heard
          pbDrawTextPositions(trade.instance_variable_get(:@overlay3).bitmap, [["Later", 0, 0, 0]])
          info, later = PokeAccess::Info.info_text, Stage.heard
          trade.trade_declined
          trade.move(1)
          { :mine => mine, :asked => asked, :before => before, :info => info, :later => later,
            :declined => Stage.heard, :back => PokeAccess::Info.info_text }
        end
      ensure
        $zo_before_question = nil
      end

      def self.trade_menu
        Stage.with_party([["Sparky", 12, 25]]) do
          trade = Scene_Trade.new("Ash", [])
          trade.mylist
          Stage.heard
          trade.check_input
          still = Stage.heard
          trade.check_input(:summary)
          summary, info = Stage.heard, PokeAccess::Info.info_text
          trade.update_selector
          after = Stage.heard
          trade.check_input(:offer)
          { :still => still, :summary => summary, :info => info, :after => after, :offer => Stage.heard }
        end
      end

      def self.trade_ball
        Object.send(:define_method, :pbBallTypeToBall) { |n| { 3 => :MASTERBALL }[n] }
        Stage.with_party([["Pikachu", 12]]) do
          $Trainer.party[0].define_singleton_method(:ballused) { 3 }
          Scene_Trade.new("Ash", []).show_information
          { :panel => Stage.heard[0][0], :ball => PokeAccess::Summary.ball_name($Trainer.party[0]) }
        end
      ensure
        Object.send(:remove_method, :pbBallTypeToBall)
      end

      def self.trade_close
        Stage.with_party([["Pikachu", 12]]) do
          inside = nil
          $zo_inside = lambda do |scene|
            scene.move(1)
            inside = PokeAccess::Info.info_text
          end
          result = Scene_Trade.new("Ash", []).main
          { :result => result, :inside => inside, :after => PokeAccess::Info.info_text }
        end
      ensure
        $zo_inside = nil
      end

      def self.diploma
        { :result => Scene_Diploma.new.main, :heard => Stage.heard }
      end

      def self.diploma_painted
        $zo_heading = "Diplôme"
        Scene_Diploma.new.main
        { :heard => Stage.heard }
      ensure
        $zo_heading = nil
      end

      def self.diploma_brief
        PokeAccess::Config.verbosity = :brief
        Scene_Diploma.new.main
        { :heard => Stage.heard }
      end

      # The Move Master's custom move and Hidden Power, as the fight menu and the summary paint them.
      def self.custom_move
        PBTypes.const_set(:STEEL, 8) unless PBTypes.const_defined?(:STEEL)
        $game_variables[100] = "Blaze"
        $game_variables[98] = 16
        move = Struct.new(:id)
        { :custom => PokeAccess::MoveInfo.painted(move.new(579), "Custom Move", "???"),
          :hidden_power => PokeAccess::MoveInfo.painted(move.new(333), "Hidden Power", "Normal"), :steel => PBTypes.getName(8) }
      ensure
        $game_variables[100] = $game_variables[98] = 0
      end

      def self.field_moves
        core = PokeAccess::FieldMoves
        was = core.method(:knows?)
        core.define_singleton_method(:knows?) { |_move| true }
        $game_switches[6] = false
        off = core.can?(:CUT)
        $game_switches[6] = true
        { :off => off, :on => core.can?(:CUT) }
      ensure
        $game_switches[6] = false
        core.define_singleton_method(:knows?, was)
      end

      def self.locator_names
        demetri = Stage.script('pbTrainerBattle(PBTrainers::LEADER_Demetri,"Demetri",_I("Fine."),false)')
        moore = Stage.script('pbTrainerBattle(PBTrainers::FISHERMAN,"Moore",_I("Dammit!"),false)')
        double = Stage.script('pbDoubleTrainerBattle(PBTrainers::TEAMASGARD_F,"Apollo",2,_I("No"),PBTrainers::TEAMASGARD_F,"Artemis",1)')
        athena = Stage.script('pbTrainerBattle(PBTrainers::TEAMASGARD_F,"Athena",_I("Kid!"),false,2)')
        moore_as = lambda { |who| Stage.script("pbTrainerBattle(PBTrainers::FISHERMAN,\"#{who}\",_I(\"Dammit!\"),false)") }
        two_items = [Stage.script("Kernel.pbItemBall(PBItems::REPEL)"), Stage.script("Kernel.pbItemBall(PBItems::POTION)")]
        { :species => Stage.named("dunsparce", "527", [[Stage.script("pbWildBattle(PBSpecies::WOOBAT,20)")]]),
          :woobat => PokeAccess::Data.species_name(527),
          :copied_leader => Stage.named("miranda", "trchar065", [[demetri]]),
          :copied_beaten => Stage.named("miranda", "trchar065", [[demetri], [Stage.says]], 1),
          :shorthand => Stage.named("s", "trchar015", [[moore]]),
          :sight_named => Stage.named("Trainer(3)", "trchar015", [[moore]]),
          :summoner => Stage.named("odin", "trchar076", [[athena]]),
          :partner => Stage.named("rival", "trchar004", [[double]]),
          :apollo => Stage.named("thor", "trchar148", [[Stage.says]]),
          :artemis => Stage.named("loki", "trchar149", [[Stage.says]]),
          :athena => Stage.named("freyja", "trchar074", [[Stage.says]]),
          :shadow => Stage.named("hooh", "shadowlugia", [[Stage.says]]),
          :snubbull_owner => Stage.named("snubbull", "trchar026", [[Stage.says]]),
          :thor_grunt => Stage.named("thor", "trchar075", [[Stage.says]]),
          :grunt => Stage.named("EV012", "trchar075", [[Stage.says]]),
          :row => Stage.named("7row", "trchar075", [[Stage.says]]),
          :professor => Stage.named("professor", "phone001", [[Stage.says]]),
          :random_ball => Stage.named("trade master", "Object ball", [two_items]),
          :starter_ball => Stage.named("Grass ball", "Object ball", [[Stage.says]]),
          :noted => Stage.named("scientist_left", "trchar011", [[Stage.says]]),
          :noted_sign => Stage.named("Town Map left", "", [[Stage.says]]),
          :door => Stage.named("Dept door left", "", [[Stage.leaves]]),
          :wall => Stage.named(:category, "elevatorwall", [[]]),
          :zeus => Stage.named("odin", "trchar076", [[Stage.says]]),
          :meteor_odin => Stage.named("odin", "trchar076", [[Stage.says]], 0, 251),
          :may => Stage.named("brendan", "NPC 18", [[moore_as.call("Brendan")], [moore_as.call("May")]], 1),
          :first_fight => Stage.named("maxie", "NPC 18", [[moore_as.call("Maxie"), moore]]),
          :flower => Stage.named("startingflower", "", [[Stage.says]], 0, 76),
          :machine => Stage.named("Slot Machine 6", "", [[Stage.says]]),
          :warp_guard => Stage.named("Warp NPC", "NPC 01", [[Stage.says]]),
          :base_nurse => Stage.named("EV023", "NPC 16", [[Stage.script("Kernel.pbSetPokemonCenter"), Stage.says]]),
          :named_nurse => Stage.named("nurse joy", "NPC 16", [[Stage.says]]),
          :duel => Stage.named("Duel NPC", "trchar015", [[Stage.says]]),
          :choices => Stage.named("Choices NPC", "NPC 08", [[Stage.says]]),
          :counter => Stage.named("Double battles NPC", "NPC 23", [[Stage.says]]),
          :frejya => Stage.named("frejya", "trchar074", [[Stage.says]]),
          :interviewer => Stage.filed("interviewer", "NPC 38", [[Stage.says, Stage.script("pbReceiveItem(PBItems::POTION)"),
                                                                 TestCmd.new(123, ["A", 0])], [Stage.says]], 93),
          :interviewer_elsewhere => Stage.filed("interviewer", "NPC 38", [[Stage.says, Stage.script("pbReceiveItem(PBItems::POTION)"),
                                                                           TestCmd.new(123, ["A", 0])], [Stage.says]], 94),
          :walled => Stage.named(:category, "e4wall", [[Stage.says]]) }
      end

      def self.autorun
        was = $game_switches
        $game_switches[86] = false
        PokeAccess::ZetaAutorun.tick
        quiet = Stage.heard
        $game_switches[86] = true
        PokeAccess::ZetaAutorun.tick
        on = Stage.heard
        PokeAccess::ZetaAutorun.tick
        still = Stage.heard
        $game_switches = was.dup
        $game_switches[86] = false
        PokeAccess::ZetaAutorun.tick
        loaded = Stage.heard
        $game_switches[86] = true
        PokeAccess::ZetaAutorun.tick
        { :quiet => quiet, :on => on, :still => still, :loaded => loaded, :again => Stage.heard }
      ensure
        $game_switches = was
        $game_switches[86] = false
      end

      def self.skadar_doors
        door = lambda do |map|
          $game_map.map_id = map
          $game_switches[188] = false
          shut = TestPage.new(:trigger => 1)
          open = TestPage.new(:trigger => 1, :condition => { :switch1_valid => true, :switch1_id => 188 },
                              :list => [TestCmd.new(201, [0, 449, 4, 7, 8, 0]), TestCmd.new(0, [])])
          ev = TestGameEvent.new(:id => 2, :name => "poke", :x => 22, :y => 19, :pages => [shut, open],
                                 :active_page => shut)
          $game_map.events.clear
          $game_map.events[2] = ev
          World.next_frame
          PokeAccess::Locator.clear_verdicts
          [PokeAccess::Locator.transfer_event?(ev), PokeAccess::Locator.transfer_command_dest(ev)]
        end
        { :skadar => door.call(308), :elsewhere => door.call(307),
          :switch => PokeAccess::World::Flags.read([:switch, 188]) }
      end

      def self.check_move
        PBItems.const_set(:SKELETONKEY, 585) unless PBItems.const_defined?(:SKELETONKEY)
        ask = lambda do |src, knows, items|
          core = PokeAccess::FieldMoves
          was = core.method(:knows?)
          bag = $PokemonBag
          begin
            core.define_singleton_method(:knows?) { |_m| knows }
            $PokemonBag = Object.new
            $PokemonBag.define_singleton_method(:pbQuantity) { |id| items.include?(id) ? 1 : 0 }
            PokeAccess::World::Flags.instance_variable_set(:@moves, nil)
            PokeAccess::EventPages::ScriptCondition.evaluate(src, :face => 8, :act => true)
          ensure
            core.define_singleton_method(:knows?, was)
            $PokemonBag = bag
          end
        end
        climb = "Kernel.pbCheckMove(PBMoves::ROCKCLIMB) != nil"
        key = "Kernel.pbCheckMove(PBMoves::SECRETPOWER) != nil"
        { :climb => [ask.call(climb, true, []), ask.call(climb, false, [])],
          :key => [ask.call(key, false, [585]), ask.call(key, false, [])] }
      end

      def self.machete_tree
        PBItems.const_set(:MACHETE, 586) unless PBItems.const_defined?(:MACHETE)
        page = TestPage.new(:list => [TestCmd.new(111, [12, "$PokemonBag.pbQuantity(PBItems::MACHETE) > 0"])])
        gate = { :move => :CUT, :ev => TestGameEvent.new(:id => 9, :x => 3, :y => 3, :pages => [page]) }
        was = $PokemonBag
        [586, 0].map do |held|
          $PokemonBag = Object.new
          $PokemonBag.define_singleton_method(:pbQuantity) { |id| id == held ? 1 : 0 }
          [PokeAccess::FieldMoves.clear?(gate), PokeAccess::FieldMoves.clearer(gate) == PokeAccess::FieldMoves.item_name(:MACHETE)]
        end
      ensure
        $PokemonBag = was
      end

      def self.safari_exit
        state = Object.new
        Object.send(:define_method, :pbSafariState) { state }
        door = World.touch(:id => 9, :x => 6, :y => 8, :name => "poke", :list => [TestCmd.new(355, ["Kernel.endSafariGame"])])
        PokeAccess::Locator.clear_verdicts
        named = PokeAccess::Locator.target_name(door)
        state.instance_variable_set(:@start, [614, 5, 6, 2])
        [named, PokeAccess::Locator.script_transfer_dest("Kernel.endSafariGame"), PokeAccess::World::Probe.plain?]
      ensure
        Object.send(:remove_method, :pbSafariState)
      end

      def self.follower_key
        extra = PokeAccess::Remap.extras.find { |e| e[0] == :zo_follower }
        { :extra => extra && extra[0, 3], :button => PokeAccess::Remap.extra_buttons[:zo_follower],
          :on_o => PokeAccess::Remap.sym_for_extra(0x4F), :on_r => PokeAccess::Remap.sym_for_extra(0x52),
          :shipped => SHIPPED_AT_LOAD[:zo_follower], :alt_o => PokeAccess::Keyboard.code_for("Alt+O") }
      end

      def self.controls_rows
        PokeAccess::Remap.defaults.merge!(SHIPPED_AT_LOAD)
        row = Struct.new(:controlAction, :keyName, :keyCode)
        win = Object.new
        win.instance_variable_set(:@controls, [row.new("Remove Follower", "O", 0x4F), row.new("Registered #1", "Q", 0x51)])
        { :rows => [0, 1].map { |i| PokeAccess::FlSetControls.row(win, i) },
          :moved => PokeAccess::KeyHints.bound_name(:zo_follower) }
      end
    end

    ZetaScenes.singleton_methods(false).sort.each do |name|
      Reset.before_test
      outcome = begin
        [:ok, ZetaScenes.send(name)]
      rescue StandardError, ScriptError, SystemStackError => e
        [:error, "#{e.class}: #{e.message} at #{(e.backtrace || []).first(3).join(' < ')}"]
      end
      puts "REPORT #{name} #{[Marshal.dump(outcome)].pack('m0')}"
    end
    nets = { :raw_codes => SpeakCapture.raw_offenders.map { |_test, text| text }, :arity => ArityNet.offenders,
             :errors => ERRS }
    puts "REPORT nets #{[Marshal.dump([:ok, nets])].pack('m0')}"
  RUBY

  # The process's share of tools/coverage.rb's measure: the mod's line and branch coverage written beside the test
  # processes' own, as test_helper.rb writes it.
  COVERAGE = <<-'RUBY'
    if ENV["PA_COVERAGE"]
      require "coverage"
      require "json"
      Coverage.setup(:lines => true, :branches => true, :eval => true)
      Coverage.resume
      at_exit do
        root = File.expand_path(Dir.pwd).tr("\\", "/") + "/"
        out = {}
        Coverage.result.each do |path, cov|
          rel = path.tr("\\", "/").sub(root, "")
          next unless rel =~ %r{\A(core|games|plugins|loader)/}
          branches = {}
          (cov[:branches] || {}).each { |cond, targets| targets.each { |t, n| branches["#{cond.inspect}|#{t.inspect}"] = n } }
          out[rel] = { "lines" => cov[:lines], "branches" => branches }
        end
        File.write("#{ENV['PA_COVERAGE']}_zetaomicron_profile.json", JSON.generate(out))
      end
    end
  RUBY

  test "loads whole, with no load error" do
    assert_equal [], observed(:nets)[:errors]
  end

  test "the Machete in the bag clears the tree whose page takes it, and is what the route names" do
    assert_equal [[true, true], [false, false]], observed(:machete_tree)
  end

  test "the Safari Zone's way out leads to where the player came in, and an event's end keeps the passability answers" do
    assert_equal [t(:loc_exit), [614, nil, nil], true], observed(:safari_exit)
  end

  test "no text of these screens reaches speech with raw control codes" do
    assert_equal [], observed(:nets)[:raw_codes]
  end

  test "no one-parameter block of the mod is handed several values on these screens" do
    assert_equal [], observed(:nets)[:arity]
  end

  test "the pause menu counts as a menu over the map while it runs, and the map is the map again after" do
    assert_equal({ :inside => :menu, :after => :nav }, observed(:pause_menu))
  end

  test "a bag row says the key badge left on top, the last of the three drawn in one spot, and never the core's mark" do
    want = ["Item7: 3, #{t(:zo_bag_key, :key => 'E')}, #{list_place(1, 4)}",
            "Item601, #{t(:zo_bag_key, :key => 'W')}, #{list_place(2, 4)}",
            "Item8: 2, #{list_place(3, 4)}"]
    assert_equal want, observed(:bag_keys)[:rows]
    assert_equal ["Item9: 1, #{list_place(1, 2)}"], observed(:bag_keys)[:none]
  end

  test "a registered key is named as the game's Controls screen binds it, a blank binding by its default letter" do
    want = ["Item7: 3, #{t(:zo_bag_key, :key => 'A')}, #{list_place(1, 3)}",
            "Item8: 1, #{t(:zo_bag_key, :key => 'W')}, #{list_place(2, 3)}"]
    assert_equal want, observed(:bag_rebound)[:rows]
  end

  test "the challenge menu opens on its prompt, the keys and the first checkbox, then moves and flips" do
    keys = t(:ins_challenge_keys, :accept => t(:key_enter), :cancel => t(:key_escape))
    want = [["Choose the settings for your challenge run. #{keys} Nuzlocke, #{t(:val_off)}", false],
            ["Randomized, #{t(:val_off)}", true], [t(:val_on), true], ["Nuzlocke, #{t(:val_off)}", true]]
    assert_equal want, observed(:challenge_menu)[:heard]
    assert_equal [nil, true], observed(:challenge_menu)[:picked]
  end

  test "the challenge menu's focus stops at either end, a frame with no key is silent, and left flips as right does" do
    keys = t(:ins_challenge_keys, :accept => t(:key_enter), :cancel => t(:key_escape))
    want = [["Choose the settings for your challenge run. #{keys} Nuzlocke, #{t(:val_off)}", false],
            ["Nuzlocke, #{t(:val_off)}", true], [t(:val_on), true], ["Randomized, #{t(:val_off)}", true],
            ["Randomized, #{t(:val_off)}", true], [t(:val_on), true], [t(:val_off), true]]
    assert_equal want, observed(:challenge_ends)[:heard]
    assert_equal [true, false], observed(:challenge_ends)[:picked]
  end

  test "the challenge menu's keys are the ones the game's Controls screen binds to Action and Cancel" do
    assert_equal t(:ins_challenge_keys, :accept => "C, Space", :cancel => "X, Esc"), observed(:challenge_keys)[:bound]
    assert_equal t(:ins_challenge_keys, :accept => "C", :cancel => "F1"), observed(:challenge_keys)[:insurgent]
  end

  test "a control window outside the challenge menu is left alone" do
    assert_equal [], observed(:challenge_outside)[:heard]
  end

  test "the upgrade shop and the Sim Depot's ID shops say their money window as they open and after a purchase" do
    want = ["Money: $500", "Money: $400", "Money: $501", "Money: $401", "Money: $502", "Money: $402"]
    assert_equal want.map { |line| [line, false] }, observed(:shops)[:heard]
    assert_equal [:pbBuyUpgradesPre, :pbBuyIDs, :pbBattleIDs], observed(:shops)[:results]
  end

  test "a money window made after a shop has closed says nothing" do
    assert_equal [], observed(:shop_closed)[:heard]
  end

  test "the trade opens on the player's first Pokemon, queued, and each slot moved to says the species its icon shows" do
    seen = observed(:trade)
    mine = "Zed's list"
    assert_equal [["Especie25, #{mine}, #{list_place(1, 2)}", false]], seen[:opening], "the species, not the nickname"
    assert_equal [], seen[:still]
    theirs = "Ash's list"
    assert_equal [["Especie133, #{mine}, #{list_place(2, 2)}", true], ["Especie175, #{theirs}, #{list_place(1, 2)}", true],
                  ["#{t(:pty_egg)}, #{theirs}, #{list_place(2, 2)}", true]],
                 seen[:moves], "no level, which the screen does not paint, and an egg where the game draws one"
  end

  test "the partner's team is said, queued, once its icons are drawn: its heading, then what each icon shows" do
    seen = observed(:trade_arrival)
    assert_equal [["Ash's list, Especie175, #{t(:pty_egg)}", false]], seen[:arrived]
    assert_equal [], seen[:empty]
  end

  test "a slot off both teams says nothing, and an offer says its panel and then the waiting box, queued" do
    seen = observed(:trade)
    assert_equal [], seen[:off]
    assert_equal [["Sparky \u2642, Lv: 12, Item: NONE", false], ["Waiting...", false]], seen[:waiting]
  end

  test "back from a slot's menu or a summary the slot is said again, queued, and back on the info key, but not once offered" do
    seen = observed(:trade_menu)
    slot = "Especie25, Zed's list, #{list_place(1, 1)}"
    menu = ["What do you want to do?", true]
    assert_equal [[], [menu, [slot, false]], slot, [], [menu]], seen.values_at(:still, :summary, :info, :after, :offer)
  end

  test "an offer's data panel ends with the ball it draws" do
    seen = observed(:trade_ball)
    refute_nil seen[:ball]
    assert_equal t(:sum_ball, :b => seen[:ball]), seen[:panel].split(", ").last
  end

  test "the trade's focused slot stays on the info key while it runs and is forgotten as it closes" do
    seen = observed(:trade_close)
    assert_equal :traded, seen[:result]
    assert_equal "Especie1, Zed's list, #{list_place(1, 1)}", seen[:inside]
    assert_nil seen[:after]
  end

  test "an offer's data panel is said as painted, queued, with its types, and stays on the info key" do
    seen = observed(:trade_panels)
    line = "Pikachu \u2642, Lv: 12, Item: NONE, #{t(:online_trade_types, :types => 'Tipo13')}"
    assert_equal [[line, false], ["Waiting...", false]], seen[:mine][:heard]
    assert_equal line, seen[:mine][:info]
  end

  test "the partner's offer is said before its question, its own overlay alone, and the info key keeps it" do
    seen = observed(:trade_panels)
    line = "Togepi \u2640, Lv: 5, Move 1: --, #{t(:online_trade_types, :types => 'Tipo0, Tipo4')}"
    assert_equal :asked, seen[:asked]
    assert_equal [[line, false]], seen[:before]
    assert_equal line, seen[:info]
  end

  test "a panel's overlay painted after the offer's paint is not said again" do
    assert_equal [], observed(:trade_panels)[:later]
  end

  test "an offer turned down, whose panels go with no message, is said, then the slot again, which the info key takes" do
    seen = observed(:trade_panels)
    assert_equal [[t(:online_trade_declined), false], [seen[:back], false]], seen[:declined]
    assert_match(/\AEspecie1, /, seen[:back])
  end

  test "the diploma is said once as it opens by its heading, queued, with both keys that leave it" do
    seen = observed(:diploma)
    keys = t(:list_or, :rest => t(:key_enter), :last => t(:key_escape))
    assert_equal :diploma, seen[:result]
    assert_equal [["Diploma. #{t(:title_press, :key => keys)}", false]], seen[:heard]
  end

  test "the diploma's heading is the one its window paints" do
    keys = t(:list_or, :rest => t(:key_enter), :last => t(:key_escape))
    assert_equal [["Diplôme. #{t(:title_press, :key => keys)}", false]], observed(:diploma_painted)[:heard]
  end

  test "the diploma leaves its key out while key hints are not said, still queued" do
    assert_equal [["Diploma", false]], observed(:diploma_brief)[:heard]
  end

  test "the mod asks the game's own rule whether a field move can be used: Cut waits for switch 6" do
    assert_equal({ :off => false, :on => true }, observed(:field_moves))
  end

  test "the game's O moves to Alt+O, off the mod's configuration key, as the raw key its Controls screen binds" do
    seen = observed(:follower_key)
    assert_equal [:zo_follower, 0x4F, :zo_key_o], seen[:extra]
    assert_nil seen[:button], "Input::O reads the Controls screen's binding, which a player may move off O"
    assert_equal [:zo_follower, nil], seen.values_at(:on_o, :on_r)
    refute_nil seen[:shipped]
    assert_equal seen[:alt_o], seen[:shipped]
  end

  test "the Controls screen says the key the mod moved a row's key to, and any other as painted" do
    seen = observed(:controls_rows)
    refute_nil seen[:moved]
    assert_equal [t(:chr_value, :name => "Remove Follower", :value => seen[:moved]),
                  t(:chr_value, :name => "Registered #1", :value => "Q")], seen[:rows]
  end

  test "a Pokemon's sheet names the event by its species, whatever Pokemon the editor named it after" do
    seen = observed(:locator_names)
    assert_equal seen[:woobat], seen[:species]
  end

  test "a trainer the editor named after another, or with shorthand, is named as its one battle introduces it" do
    seen = observed(:locator_names)
    assert_equal "Gym Leader Demetri", seen[:copied_leader]
    assert_equal t(:loc_trainer_beaten, :name => "Gym Leader Demetri"), seen[:copied_beaten]
    assert_equal "Fisherman Moore", seen[:shorthand]
  end

  test "a trainer named for its sight, someone who calls another to fight and a double battle's partner keep theirs" do
    seen = observed(:locator_names)
    assert_equal "Fisherman", seen[:sight_named]
    assert_equal t(:zo_zeus), seen[:summoner]
    assert_equal t(:zo_jake), seen[:partner]
  end

  test "Team Olympus's commanders and the professor are said as the game names them, its grunts by their class" do
    seen = observed(:locator_names)
    assert_equal [t(:zo_apollo), t(:zo_artemis), t(:zo_athena), t(:zo_professor_oak)],
                 seen.values_at(:apollo, :artemis, :athena, :professor)
    assert_equal ["Team Olympus"] * 3, seen.values_at(:thor_grunt, :grunt, :row)
    assert_equal "Camper", seen[:snubbull_owner], "the Snubbull's owner"
    assert_equal "Especie249", seen[:shadow], "a Shadow Pokemon by its species"
  end

  test "a Poke Ball named for something else says what it holds, one that says which ball it is stays" do
    seen = observed(:locator_names)
    assert_equal [t(:loc_object), "Grass ball"], seen.values_at(:random_ball, :starter_ball)
  end

  test "an editor's note on where someone stands is left out of the name, a door's name is core's" do
    seen = observed(:locator_names)
    assert_equal [PokeAccess::Locator.said_name("scientist"), "Town Map"], seen.values_at(:noted, :noted_sign)
    refute_equal "Dept door", seen[:door]
  end

  test "the villain is Zeus as both versions' battles name him, Odin on Zeta's Meteor Landing, where its battle says Odin" do
    seen = observed(:locator_names)
    assert_equal [t(:zo_zeus), t(:zo_odin)], seen.values_at(:zeus, :meteor_odin)
  end

  test "a trainer with several battles is named by its live page's first, where its editor name is one of theirs" do
    seen = observed(:locator_names)
    assert_equal ["Fisherman May", "Fisherman Maxie"], seen.values_at(:may, :first_fight)
  end

  test "an editor's word for one event is what a sighted player sees there, and a copy number is left out" do
    seen = observed(:locator_names)
    assert_equal [t(:zo_flower), PokeAccess::Locator.said_name("Slot Machine")], seen.values_at(:flower, :machine)
    assert_equal [PokeAccess::Locator.said_name("interviewer"), :people], seen[:interviewer]
    assert_equal :objects, seen[:interviewer_elsewhere][1], "a toggle that gives an item is a container elsewhere"
  end

  test "the nurse's sheet says who heals outside a Pokemon Centre under no name of the mapper's" do
    seen = observed(:locator_names)
    assert_equal [t(:loc_healing_attendant), "nurse joy"], seen.values_at(:base_nurse, :named_nurse)
  end

  test "an editor's name for what an event does is said as who its sheet shows, a service's name keeps its words" do
    seen = observed(:locator_names)
    assert_equal [t(:zo_guard), "Fisherman", t(:loc_look_girl)], seen.values_at(:warp_guard, :duel, :choices)
    assert_equal PokeAccess::Locator.said_name("Double battles"), seen[:counter]
    assert_equal t(:zo_athena), seen[:frejya]
  end

  test "the elevator's walls and the wall shut over an entrance are filed with objects" do
    assert_equal [:objects, :objects], observed(:locator_names).values_at(:wall, :walled)
  end

  test "the autorun key's new state is said once its switch flips, and not when a load brings other switches" do
    seen = observed(:autorun)
    said = [[t(:zo_autorun_on), false]]
    assert_equal [[], said, [], [], said], seen.values_at(:quiet, :on, :still, :loaded, :again)
  end

  test "Skadar City's doors lead where they go whichever way the player faces, as its facing switch reads on" do
    seen = observed(:skadar_doors)
    assert_equal [true, 449], seen[:skadar]
    assert_equal [false, nil], seen[:elsewhere]
    assert_equal true, seen[:switch]
  end

  test "the custom move is said by the name and the type the player gave it, Hidden Power as Normal, the type it is painted with" do
    seen = observed(:custom_move)
    assert_equal [["Blaze", seen[:steel]], ["Hidden Power", "Normal"]], seen.values_at(:custom, :hidden_power)
  end

  test "an event's pbCheckMove reads as the game answers it: a Pokemon that knows the move, or the item for it" do
    seen = observed(:check_move)
    assert_equal [[true, false], [true, false]], seen.values_at(:climb, :key)
  end

  # The scenes' outcomes from one run of the profile's process, shared by the class's tests: { name => [status,
  # value] }, and the raw output under :raw.
  def self.reports
    @reports ||= begin
      out = profile_output
      found = { :raw => out }
      out.scan(/^REPORT (\w+) (\S+)$/) { |name, data| found[name.to_sym] = Marshal.load(data.unpack1("m0")) }
      found
    end
  end

  # The output of a gen-6 process that measures its coverage when asked, declares the world, loads the toolkit with
  # the profile and plays the scenes, run from a file in the mod's folder.
  def self.profile_output
    needs = %w[speak_capture poke_builder reset arity_net world_builder].map { |f| "require #{File.join(Harness::ROOT, 'test', 'support', f).inspect}" }
    script = [COVERAGE, "require #{File.join(Harness::ROOT, 'test', 'support', 'harness').inspect}", WORLD,
              "ERRS = Harness.load_all('zetaomicron')", needs, "SpeakCapture.install", SCENES].flatten.join("\n")
    file = Tempfile.new(["pa_zetaomicron_profile", ".rb"])
    begin
      file.write(script)
      file.close
      IO.popen([{ "PA_ENGINE" => "gen6" }, RbConfig.ruby, file.path], :err => [:child, :out], :chdir => Harness::ROOT) do |io|
        io.read
      end.to_s
    ensure
      file.unlink
    end
  end
  private_class_method :profile_output

  private

  # What the scene of that name observed; a scene that raised, or never ran, fails the test.
  def observed(name)
    reports = self.class.reports
    status, value = reports.fetch(name) { flunk "the profile's process reported no #{name}: #{reports[:raw][0, 800]}" }
    flunk "#{name} raised in the profile's process: #{value}" unless status == :ok
    value
  end

  # The Spanish text of an i18n key.
  def t(key, vars = {})
    PokeAccess::I18n.t(key, vars)
  end
end
