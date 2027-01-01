# The Pokemon Xenoverse profile loaded whole, over doubles with the shape of its scripts, every hook it declares bound:
# the boy/girl choice, the starter choice and the place past its third Pokemon, the pause menu, the bag and its quantity
# box, the battle bag's pages, the message box's speaker, the trainer card's badges, the party's commands, the summary,
# the controls, the tournament's bracket, the title, the pictures that are all words, the achievements' notices, the credits,
# the game modes, the shop, the map names and the preload script. In a process of its own, since its overrides would reach
# every other test here.
class XenoverseProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # Hooks.wrap answers false and notes nothing when the class is absent: once the core is loaded, every hook the
    # profile declares that did not bind is kept here, so a double missing from this world fails the binding test.
    UNBOUND_HOOKS = []
    module UnboundNote
      def wrap(cname, meth, opts = {}, &mw)
        bound = super
        UNBOUND_HOOKS.push("#{cname}##{meth}") if bound == false && defined?(CORE_MISSING) && !opts[:optional]
        bound
      end
    end
    HOOK_TRAP = TracePoint.new(:end) do |tp|
      mod = tp.self
      if defined?(PokeAccess::Hooks) && mod.equal?(PokeAccess::Hooks) && !mod.singleton_class.ancestors.include?(UnboundNote)
        mod.singleton_class.prepend(UnboundNote)
      end
    end
    HOOK_TRAP.enable

    Pic = Struct.new(:bitmap, :visible, :opacity, :x) do
      def disposed?; false; end
    end
    Mon = Struct.new(:name, :type1, :type2)
    MugName = Struct.new(:visible, :active, :name)
    FANCY_BADGE_NAMES = ["Medaglia Radice", "Medaglia Competizione", "Medaglia Zucchero"]

    def drawTextExH(*_args); end
    def pbBitmap(_name); end
    def pbHiddenPower(iv); [iv[0], 47]; end
    def pbBGMPlay(_param, _volume = nil, _pitch = nil); end
    def pbDrawOutlineText(bitmap, x, y, width, height, string, base = nil, shadow = nil, align = 0); end
    def pbEnterPokemonName(*_args); ""; end
    def pbEnterText(*_args); ""; end
    def pbShowMap(_region = -1, _wallmap = true); end
    def pbMGH; end

    # 0044_Messages: a message stays on the screen for the frames $during_message runs, and its window goes once it closes;
    # a list answers $answered.
    module Kernel
      def self.pbMessageDisplay(*_args); $during_message.call if $during_message; end
      def self.pbDisposeMessageWindow(_window); end
      def self.pbMessage(text, *_rest)
        pbMessageDisplay(nil, text)
        pbDisposeMessageWindow(nil)
      end
      def self.pbShowCommands(*_args); $answered; end
    end

    module MessageTypes
      def self.getFromMapHash(map_id, name)
        return name unless map_id == $game_map.map_id
        { "Aster" => "Professor Aster", "Capitano" => "Captain",
          "Emilio" => "Emil", "Egidio" => "Elliot", "Funesto" => "Ropert" }.fetch(name, name)
      end
    end

    RETRODEX = [25]
    UNLOCKMGSWITCH = 108
    module PBTrainers
      MONTANARO, MERCANTEELDIW, MAMMA, TEAMDIMENSION = 137, 103, 185, 90
      NAMES = { 5 => "Montanero", 65 => "Posadera", 90 => "Team Dimension", 137 => "(Hiker)", 103 => "(Merchant)", 185 => "(Mom)" }
      def self.getName(id); NAMES[id]; end
    end
    module PBSpecies
      SHYLEON, GENGAR, TAPUKOKOX = 1021, 94, 1233
    end

    # 0000_Settings: Surf asks the fifth badge, by index.
    HIDDENMOVESCOUNTBADGES = false
    BADGEFORSURF = 4

    class XenoverseStyle
      def disposed?; false; end
    end

    class Scene_Intro
      def initialize(screen); @screen = screen; end
      def update; end
    end

    # 0238_GameModeScreen: both labels outlined on one sprite as it opens, the selected mode's rules on another.
    class GameModeScreen
      def initialize
        @sprites = { 'classicinfo' => Spr.new, 'info' => Spr.new }
        pbDrawOutlineText(@sprites['classicinfo'].bitmap, 300, 100, 200, 30, "Moderna")
        pbDrawOutlineText(@sprites['classicinfo'].bitmap, 50, 100, 200, 30, "Classica")
      end
      def drawInfo(index = 0, _max = 40)
        pbDrawOutlineText(@sprites['info'].bitmap, 10, 200, 400, 30, "Regole #{index}")
      end
      def endscene; end
    end

    module Fullbox
      def self.makeSprite(*_args); end
    end

    class MugWrapper
      def initialize(box); @mugname = box; end
    end

    class Fullbox_Choice
      def initialize(*_args); end
      def loop; end
      def setSelection(*_args); end
      def select; end
      def dispose; end
    end

    # 0168_Gender: the question painted on the card, the choice in @select.
    class PokemonGenderSelectScene
      attr_accessor :select
      def update; end
      def pbStartScene
        @sprites = {}
        @select = 0
        pbDrawTextPositions(nil, [["Is it a boy or a girl?", 256, 16, 2]])
      end
      def pbEndScene; end
    end

    # 0151_SceltaStarter: the Si/No labels painted at construction, the question once a Pokemon is taken.
    class SceltaStarter
      attr_accessor :select, :selected, :confirm
      def initialize(pokemon)
        @select, @selected, @confirm = 0, false, 0
        @sprites = { 'shyleonDet' => Pic.new(nil, true, 255), 'trishoutDet' => Pic.new(nil, true, 255),
                     'shulongDet' => Pic.new(nil, true, 255), 'confirm' => Pic.new(Object.new),
                     'si' => Pic.new(Object.new), 'no' => Pic.new(Object.new) }
        pbDrawTextPositions(@sprites['si'].bitmap, [["Si", 40, 6, 2]])
        pbDrawTextPositions(@sprites['no'].bitmap, [["No", 40, 6, 2]])
        @data = { "pkmn_0" => pokemon[0], "pkmn_1" => pokemon[1], "pkmn_2" => pokemon[2] }
      end
      def ask(name)
        @selected = true
        pbDrawTextPositions(@sprites['confirm'].bitmap, [["Vuoi scegliere #{name}?", 256, 310, 2]])
      end
      def gettinginput; end
      def input_action; end
      def closescene; end
    end

    # 0194_NewMenu_Scene: items with their translated label, the cursor moved by handleInput.
    class NewMenu_Item
      attr_reader :displayedName
      def initialize(name); @displayedName = name; end
      def select; end
    end

    class NewMenu
      def initialize(items); @items, @index, @looping, @sprites = items, 0, true, { "mg" => Object.new }; end
      def open
        update
        @index = 1
        handleInput
      end
      def update; end
      def handleInput; end
      def close; end
    end

    BagDouble = Struct.new(:registeredItem)

    # 0225_NewBag: the pocket's name and rows, the info box painting the item's name, the quantity box painting "x005".
    class NewBagScreen
      def pbStartScene(bag)
        @pocketNames = ["", "Strumenti", "Medicine"]
        @curPocketIndex, @curPocket, @index, @bag, @switching = 1, [[1, 3], [2, 1]], 0, bag, false
        @s = { "qtbg" => Pic.new(Object.new) }
        @sprites = { "lowerbar" => Spr.new }
        pbDrawTextPositions(@sprites["lowerbar"].bitmap, [["Order", 102, 3, 1], ["Sort", 252, 3, 1], ["Close", 465, 3, 1]])
        drawItemInfo
      end
      def drawItemInfo; pbDrawTextPositions(nil, [[["Pozione", "Antidoto"][@curPocket[@index][0] - 1], 16, 198, 0]]); end
      def update; end
      def updatePocket(p)
        @curPocketIndex, @curPocket, @index = p, [], 0
      end
      def pbChangeSelection; end
      def pbRefresh; end
      def setPocket(_p, pocket); @curPocket = pocket; update; end
      def pbDisplay(_text); end
      def pbConfirm(_text); true; end
      def pbChooseNumber(_helptext, _qty)
        pbDrawTextPositions(@s["qtbg"].bitmap, [["x" + sprintf("%03d", 5), 130, 5, 1]])
        PokeAccess::Frame.run_pollers
        5
      end
      def pbShowCommands(_helptext, _commands)
        @cmdid = 1
        PokeAccess::Frame.run_pollers
        $bag_keys = [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
        0
      end
      def pbEndScene; end
    end

    # 0230_NewMart: the buy chooser over a painted grid, drawItemInfo given the grid's index after each move.
    class MartAdapter
      def getMoney; 3000; end
      def getQuantity(_item); 2; end
      def getName(item); ["", "Pozione", "Antidoto"][item]; end
      def getDisplayName(item); getName(item); end
      def getPrice(_item); 300; end
      def getDisplayPrice(_item); "300"; end
      def getDescription(_item); "Cura."; end
      def getBattlePrice(_item); 5; end
    end

    class PokemonMartScene
      def initialize; @buying, @stock, @adapter, @bpmode = true, [1, 2], MartAdapter.new, false; end
      def pbChooseBuyItem
        drawItemInfo(0)
        drawItemInfo(1)
        nil
      end
      def drawItemInfo(index); end
    end

    # 0177 and 0196: the databox's battler, and the command menu of a double battle.
    BoxBattler = Struct.new(:name, :index, :hp, :totalhp, :boss, :hpMoltiplier, :owned, :pokemon, :isMega?)
    class NextGenDataBox
      def initialize(battler, battle); @battler, @loaded, @playerpoke, @scene = battler, true, false, SceneOf.new(battle); end
      def refresh; end
      def getBattler(battler); battler; end
    end
    BoxBattle = Struct.new(:opponent, :doublebattle, :battlers) do
      def pbOwnedByPlayer?(_index); true; end
    end
    class SceneOf
      def initialize(battle); @battle = battle; end
    end

    # 0218 and 0219: a Pokemon's page as updatePokemonInfo paints it, and the habitat map over it.
    FormEntry = Struct.new(:type1, :type2)
    class DexNest
      def initialize(species)
        @species, @region, @mapdata, @sprites = species, 0, [[nil, nil, [[4, 5, "Borgo Ciclamino"]]]], { "unknown" => Spr.new }
        pbDrawTextPositions(@sprites["unknown"].bitmap, [["Unknown", 256, 177, 2]])
      end
      def loadEncounters(_day = true); end
      def close; end
    end
    def pbFindEncounterDay(encounter, species); encounter.include?(species); end
    def pbFindEncounterNight(_encounter, _species); false; end

    # 0253 and 0200: the diary's list and the crafting table.
    class SecretReportScreen
      def initialize; @reports = { :id => :TamaraReports }; end
      def setUpScreen; pbDrawTextPositions(Object.new, [["Diario di ???", 128, 80, 2], ["Pagine Raccolte: 1", 128, 110, 2]]); end
      def readPage(_id); end
    end
    class ItemCrafterScene
      def initialize; @items, @item, @select, @sprites = [25, 50], 0, 3, { "overlay" => Spr.new }; end
      def action
        text(["Repel", "1/1 ,  Bacca", "0/1 ,  Pietra"])
        $craft_steps.each { |step| step.call(self) }
      end
      def text(rows); pbDrawTextPositions(@sprites["overlay"].bitmap, rows.dup.push("Crea", "Esci").map { |t| [t, 1, 1, 0] }); end
      def select=(n); @select = n; end
      def item=(n); @item = n; end
    end

    # 0254: the lobby's list and buttons, and the team picker.
    class OnlineLobby
      attr_accessor :selectionIndex, :buttonSelectionIndex
      def initialize(list); @playerList, @selectionIndex, @buttonSelectionIndex, @lastServerMessage = list, 0, 1, ""; end
      def moveSelector(by); @selectionIndex += by; end
      def enableSelector; end
      def buttonSelection(by); @buttonSelectionIndex += by; end
      def setButtonSelection(_state); end
      def updateServerMessage(text); @lastServerMessage = text; end
      def pbAvatarSelectionScreen(_window); end
      def updateStatus(_text); end
      def displayParty(_party); end
      def pbDisplayAvaiblePlayerList(list, _move = false); @playerList = list; end
      def openSettings(window)
        pbBitmap("Graphics/Battlebacks/BattlebgOnline")
        note = lambda { |text| Kernel.pbMessageDisplay(window, text, false) }
        $settings_steps = [lambda { note.call("Pick a battle background for your battles.") },
                           lambda { EAMSprite.new.fade(255, 10); EAMSprite.new.fade(255, 10, :ease_in_cubic) }, lambda { pbBitmap("Graphics/Battlebacks/BattlebgCampus") },
                           lambda { note.call("Using Rental Team: Yes") }, lambda { pbBGMPlay("VS Surge") },
                           lambda { note.call("Your Rental code is: A7x\nCAREFUL! You won't see this again, so write it down!") }]
        $settings_run.call($settings_steps)
      end
      def dispose; end
    end
    class EAMSprite
      def fade(_opacity, _frames, _ease = nil); end
    end
    module CableClub
      @partner_name = "Rem"
      def self.getOnlineBattleBackList; %w[Online Beach Campus]; end
      def self.getOnlineBGMList; ["OnlineVS", "VS Surge"]; end
      def self.pbMessageDisplayDots(window, message, frame)
        Kernel.pbMessageDisplay(window, message + "...".slice(0..(frame / 8) % 3) + "\\^", false)
      end
      def self.handle_enlist(_connection, _window); $enlist_step.call; end
    end
    class PokeBattle_CableClub
      def initialize; @scene = Struct.new(:sprites).new({ "messagewindow" => Struct.new(:text).new("") }); end
      def box; @scene.sprites["messagewindow"]; end
      def pbAwaitReadiness; $wait_run.call(self); end
      def pbSwitchInBetween(*_args); pbAwaitReadiness; $wait_run.call(self); end
      def pbDefaultChooseEnemyCommand(_index); end
    end
    class OnlinePartySelection
      def initialize(party, foes); @party, @enemyparty, @enemyname, @statuses, @annot, @selected, @max_select, @selectionIndex = party, foes, "Rem", [1, 2], ["NOT ENTERED", "VIETATO"], [], 3, 0
        @sprites = { "todo" => Spr.new, "lowerbar" => Spr.new }
        pbDrawTextPositions(@sprites["todo"].bitmap, [["Pick your Pokémons.", 4, 0, 0]])
        pbDrawTextPositions(@sprites["lowerbar"].bitmap, [["Confirm", 162, 2, 1], ["Close", 464, 2, 1], ["Select", 332, 2, 1]])
      end
      def run; $team_steps.each { |step| step.call(self) }; end
      def choose; @selected.push(@party[0]); end
      def move; @selectionIndex = 1; end
      def moveParties(_state, _frames = 20); end
      def pbShowCommands(*_args); $answered; end
      def updateCmds; end
      def updateStatuses; end
      def pbDisplay(message); Kernel.pbMessageDisplay(nil, message); end
    end

    class PokeBattle_Scene
      def initialize(battle = nil); @battle = battle; end
      def pbCommandMenuEx(*_args); $command_run.call(self) if $command_run; end
      def pbFightMenu(*_args); $fight_run.call(self) if $fight_run; end
    end

    # 0177_EliteBattle_UI: the command row, its labels outlined on every refresh, and the moves with the Mega button.
    class NextGenCommandWindow
      attr_accessor :index
      def initialize; @index = 0; end
      def refreshCommands(_index)
        %w[LOTTA ZAINO POKéMON FUGGI].each_with_index { |label, i| pbDrawOutlineText(nil, 50 * i, 70 * i + 37, 90, 44, label) }
      end
      def update; end
    end
    class NextGenFightWindow
      attr_accessor :index, :battler
      def initialize(battler); @battler, @index, @usedMega, @showMega = battler, 0, false, true; end
      def update; end
      def megaButtonTrigger; @usedMega = !@usedMega; end
    end
    MegaBattle = Struct.new(:open) do
      def pbCanMegaEvolve?(_index); open; end
    end

    # 0177_EliteBattle_UI: a pocket's paged grid, its name and page count.
    class NewBattleBag
      def initialize
        @selPocket, @item, @pocket, @page, @pages, @pname, @back, @ret = 1, 0, [[1, 2]], 0, 2, "Medicine", false, nil
      end
      def show; end
      def hide; end
      def update; end
      def useItem?; false; end
      def getItemText(_n); "Medicines"; end
    end

    class DexObtained
      def addPokemonInfo; end
      def inloop; end
      def whatToDo; end
      def update; end
      def message(*_args); end
      def endscene; end
    end

    # 0222_NewParty: the command list paints its question and a button per command, the cursor at @index.
    class PokemonScreen_Scene
      def pbShowCommands(helptext, commands, y = nil, index = 0, pkmn = nil, x = 0)
        return -1 if pkmn.nil?
        @cmds = {}
        commands.each_index { |i| @cmds["cmd#{i}"] = Spr.new }
        pbDrawTextPositions(Object.new, [[helptext, 30, 348, 0]])
        [0, 1].each { |i| @index = i; updateCmds }
        $party_keys = [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
        @index
      end
      def updateCmds; end
      def pbStartScene(party, help, annotations = nil, several = false)
        @party, @activecmd = party, 0
        @sprites = { "confirm" => Spr.new, "pokemon0" => Struct.new(:text, :preselected).new(annotations && annotations[0], false) }
        @sprites["pokemon0"].instance_variable_set(:@text, annotations[0]) if annotations
        pbDrawTextPositions(@sprites["confirm"].bitmap, [["Conferma", 162, 3, 1]]) if several
      end
      def pbChangeSelection(_key, _from); 6; end
      def pbChoosePokemon(_switching = false, _several = false, _cancel = true); pbChangeSelection(2, 0); end
    end

    class PokemonSummary
      def pbStartScreen(*_args); end
    end

    # 0223_NewSummary: Stats on page two and Memo on page four, their paragraphs written with drawTextExH; each page
    # notes whether the profile's capture is the one armed while it paints.
    class PokemonSummaryScene
      def drawPageTwo
        ($page_armed ||= []).push(PokeAccess::PaintCapture.armed?(:xenoverse_summary_stats))
        drawTextExH(nil, 16, 300, 480, 2, "Cresce in fretta.", nil, nil)
      end
      def drawPageFour
        ($page_armed ||= []).push(PokeAccess::PaintCapture.armed?(:xenoverse_summary_memo))
        drawTextExH(nil, 16, 80, 480, 2, "Incontrato a Borgo Ciclamino.", nil, nil)
      end
      def pbUpdate; end
      # The moves page: the cursor's slot, and the move that stands out, which is another one while it is picked up.
      def ordering(index, out)
        @sprites = { "movesel" => Struct.new(:index, :visible).new(index, true) }
        @pages = {}
        2.times { |i| @pages["move#{i}"] = Struct.new(:color).new(Struct.new(:alpha).new(i == out ? 0 : 40)) }
        pbUpdate
      end
    end

    # 0228_NewCommandScreen: each page a sprite with its descriptions painted top to bottom, the page in sight at x 0.
    class CommandScreen
      def initialize
        @page = 0
        @sprites = { "page1" => Spr.new, "page2" => Spr.new(512) }
        pbDrawTextPositions(@sprites["page1"].bitmap, [["Muoviti", 200, 40, 0], ["Conferma", 200, 90, 0],
                                                       ["Annulla", 200, 140, 0], ["Corri", 200, 190, 0],
                                                       ["Salva", 200, 240, 0]])
        pbDrawTextPositions(@sprites["page2"].bitmap, [["Registro", 200, 40, 0], ["Menu", 200, 90, 0],
                                                       ["Squadra", 200, 140, 0], ["Borsa", 200, 190, 0]])
        $controls_steps.each { |step| step.call(self) }
      end
      def turn
        @page = 1
        @sprites["page1"].x, @sprites["page2"].x = -512, 0
      end
    end

    # 0250_Tournament: the bracket's picture from the first round's pool and those still in.
    class PWT
      def initialize(player, difficulty, trainerpool = nil, doublebattle = false, testpool = false)
        @firstPool, @pool = trainerpool, trainerpool
      end
      def showChart; end
    end

    # The PokeWES screens (0197, 0129, 0216-0220) and the Mystery Gift (0247), with their methods' arities.
    class PokeWES
      def initialize(scene = false)
        @index, @sprites = 0, {}
        @text, @text1, @text2, @text3 = [["PokéDex", 256, 310, 2]], [["Funzioni MN", 256, 310, 2]], [["Mappa", 256, 310, 2]], [["Obiettivi", 256, 310, 2]]
      end
      def commands; $wes_steps.each { |step| step.call(self) }; end
      def on(index); @index = index; end
    end
    Shade = Struct.new(:alpha)
    View = Struct.new(:color, :gone) do
      def disposed?; gone; end
    end
    # The gems' names and descriptions, painted on overlays that update shows for a gem already won alone.
    class MNScene
      def initialize(scene = false, scenemap = nil)
        @index, @viewport = 0, View.new(Shade.new(0), false)
        @name, @overlay = [["Kaiserium N", 348, 31, 2]], Object.new
        @name1, @overlay1 = [["Ikarium N", 348, 31, 2]], Object.new
        drawTextExH(@overlay, 268, 65, 218, 6, "Un arbusto fastidioso?")
        drawTextExH(@overlay1, 268, 65, 218, 6, "Il potente Scaleon.")
        pbDrawTextPositions(@overlay, @name)
        pbDrawTextPositions(@overlay1, @name1)
        $gem_steps.each { |step| step.call(self) }
      end
      def on(index); @index = index; end
      def dark(alpha); @viewport.color.alpha = alpha; end
    end
    class AchievementsScreen
      def initialize; end
      def openScene; PokeAccess::Frame.run_pollers; end
    end
    class DexSearch
      def initialize(viewport, dexmain, dextype)
        @fieldIndex, @sprites, @buttonTexts = 1, {}, %w[Search Reset Exit]
        6.times { |i| updateField(i, "Type #{i}", "-") }
      end
      def updateField(i, name, text, _value = nil)
        @sprites["field#{i}"] = Spr.new
        pbDrawTextPositions(@sprites["field#{i}"].bitmap, [[name, 67, 3, 2], [text, 207, 3, 2]])
      end
      def handleInput; $search_steps.each { |step| step.call(self) }; end
      def choose(picked)
        DexSearchChoice.new(nil, ["-", "Fire"], 0).selectChoice
        updateField(@fieldIndex, "Type 1", picked)
      end
      def reset; @fieldIndex = 8; 6.times { |i| updateField(i, "Type #{i}", "-") }; end
    end
    class DexSearchChoice
      def initialize(viewport, options, default); @input, @selectionIndex = options, default; end
      def selectChoice; PokeAccess::Frame.run_pollers; end
    end
    class DexInfo
      def initialize(species, _dextype, _dexmain)
        @species, @forms, @formIndex, @shiny, @formDescriptions = species, [0, 1], 0, false, { "1_1" => FormEntry.new(3, nil) }
        updatePokemonInfo
        @sprites = { "fixedoverlay" => Spr.new }
        pbDrawTextPositions(@sprites["fixedoverlay"].bitmap, [["Close", 460, 346, true], ["Habitat", 98, 346, true]])
      end
      def turn; @formIndex, @shiny = 1, true; end
      def updatePokemonInfo
        pbDrawTextPositions(nil, [["Topo Pokémon", 265, 79, 0], ["0.4 m", 339, 141, 0], ["6.0 kg", 339, 166, 0]])
        pbDrawTextPositions(nil, [["Accumula", 260, 220, 0], ["elettricità.", 260, 240, 0]])
        pbDrawTextPositions(nil, [["Show Shiny", 282, 346, 1]])
        pbDrawTextPositions(nil, [["Pikachu", 303, 28, 0], ["012", 268, 28, true]])
      end
      def close; end
    end
    class MysteryGiftScene
      def initialize
        @selIndex, @messages = 0, ["Enter your code and get your Mystery Gift.", "Quit the Mystery Gift menu."]
        @commands = { "code" => Spr.new, "exit" => Spr.new }
        pbDrawTextPositions(@commands["code"].bitmap, [["Get a Mystery Gift", 141, 8, 2]])
        pbDrawTextPositions(@commands["exit"].bitmap, [["Quit", 141, 8, 2]])
        $gift_steps.each { |step| step.call(self) }
      end
      def commands; end
      def reEnableButtonScreen; PokeAccess::Frame.run_pollers; end
    end

    # 0117_PScreen_TrainerCard's back: one picture per earned badge (@obtBadge), the cursor at @index.
    class PokemonTrainerCardScene
      def pbTrainerCard; end
      def back(earned, index)
        @sprites = { "medals" => Pic.new(nil, true, 255), "sfade" => Pic.new(nil, true, 0) }
        @retro, @obtBadge, @index = true, earned, index
      end
    end

    # A sprite with a bitmap of its own, which the screens paint their labels onto, and a place.
    class Spr
      attr_accessor :bitmap, :x, :y
      def initialize(x = 0, y = 0); @bitmap, @x, @y = Object.new, x, y; end
      def disposed?; false; end
    end

    # 0239_Misc: the braille box, its text drawn as dots until C or B.
    def pbDisplayBrailleText(text = "", height = -1); end

    # 0224_NewNameEntry: the keyboard naming screen paints its own hint under the field.
    class PokemonEntryScene
      def pbStartScene(helptext, minlength, maxlength, initialText, subject = 0, pokemon = nil)
        pbDrawTextPositions(Object.new, [["Enter text using the keyboard. Press ENTER to confirm.", 256, 2, 2]])
      end
    end

    # 0226_NewStorage: the box's 16 slots and the party's 6 under @selIndex, its painted box name and lower bar, the
    # action buttons' painted labels; the loop runs the steps the play hands it, a frame each.
    Box = Struct.new(:currentbox)
    Party = Struct.new(:party)
    class Storage
      attr_accessor :currentBox
      def initialize; @currentBox, @boxes = 0, [[nil] * 16, [nil] * 16]; end
      def [](i); @boxes[i]; end
    end
    class NewPokemonStorage
      attr_accessor :sel, :held, :party0
      def initialize
        @storage, @selIndex, @heldmon = Storage.new, 0, nil
        @party0 = Mon.new("Shyleon")
        def @party0.level; 7; end
        def @party0.markings; 2; end
        @sprites = { "box" => Spr.new, "partybox" => Spr.new, "boxname" => Spr.new, "lbo" => Spr.new }
        @sprites["box"].instance_variable_set(:@currentbox, @storage[0])
        def (@sprites["box"]).currentbox; @currentbox; end
        party = [@party0]
        @sprites["partybox"].instance_variable_set(:@party, party)
        def (@sprites["partybox"]).party; @party; end
        pbDrawTextPositions(@sprites["boxname"].bitmap, [["Box 1", 138, 4, 2]])
        pbDrawTextPositions(@sprites["lbo"].bitmap, [["Jump", 102, 3, 1], ["Actions", 280, 3, 1], ["Close", 474, 3, 1]])
        @acsel = (0...5).map { Object.new }
        %w[Move Summary Item Mark Free].each_with_index { |t, i| pbDrawTextPositions(@acsel[i], [[t, 75, 4, 2]]) }
        handling
      end
      def handling
        $storage_steps.each { |step| step.call(self) }
      end
      def step(sel, held); @selIndex, @heldmon = sel, held; end
      def slide; @storage.currentBox = 1; end
      def slid(pokemon)
        @storage[1][0] = pokemon
        @sprites["box"].instance_variable_set(:@currentbox, @storage[1])
        pbDrawTextPositions(@sprites["boxname"].bitmap, [["Box 2", 138, 4, 2]])
      end
      def open_actions
        @index = 1
        @s = { "bar" => Spr.new, "sac0" => Spr.new }
        pbDrawTextPositions(@s["bar"].bitmap, [["Shyleon", 10, 10, 0], ["Lv.  7", 150, 10, 0]])
      end
      def showCommands(_helptext, _commands)
        @c, @cmdid = { "box" => Spr.new }, 0
        PokeAccess::Frame.run_pollers
        $pc_keys = [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
        @c = nil
        0
      end
      def giveItem(_pkmn); Kernel.pbMessage("A Shyleon viene dato Potion da tenere."); true; end
      def on_action(index); @index = index; end
      def chooseNumber(_helptext, _qty, _min = 0, _cancel = 0); 1; end
      def setMarkings(_pkmn)
        @m = { "box" => Spr.new, "cursor" => Spr.new(348, 0) }
        pbDrawTextPositions(@m["box"].bitmap, [["Markings", 10, 10, 0]])
      end
      def mark_at(x); @m["cursor"].x = x; end
    end

    # 0227_NewOptions: a bar per option with its values under selIndex, the row under @index.
    Opt = Struct.new(:name)
    Bar = Struct.new(:options, :selIndex)
    class PokemonOptionScene
      def pbStartScene
        @PokemonOptions = [Opt.new("Velocità testo"), Opt.new("Scena lotta")]
        @sprites = { "banner" => Spr.new, "lowerbar" => Spr.new,
                     "opt0" => Bar.new(%w[Lento Medio Veloce], 1), "opt1" => Bar.new(%w[On Off], 0) }
        pbDrawTextPositions(@sprites["banner"].bitmap, [["Settings", 71, 13, 0]])
        pbDrawTextPositions(@sprites["lowerbar"].bitmap, [["Default", 104, 3, 1], ["Save", 280, 3, 1], ["Back", 474, 3, 1]])
        @index = 0
      end
      def pbOptions
        $option_steps.each { |step| step.call(self, @sprites) }
      end
      def index=(i); @index = i; end
    end

    # 0045_TextEntry: Del takes the character after the cursor.
    class Window_TextEntry_Keyboard
      Helper = Struct.new(:text)
      def initialize(text); @helper = Helper.new(text); end
      def revDelete
        return false if @helper.text.empty?
        @helper.text = @helper.text[1..-1]
        true
      end
    end

    # 0229_NewMovelearner: the question painted as it opens, each move read as drawMoveInfo paints it, and its own Yes/No.
    class MoveRelearnerScene
      def pbStartScene(pokemon, moves)
        @pokemon = pokemon
        @pastmoves = moves
        pbDrawTextPositions(Object.new, [["Teach which move to #{pokemon.name}?", 256, 10, 2]])
        drawMoveInfo(0)
      end
      def drawMoney; pbDrawTextPositions(Object.new, [["Money", 24, 16, 0], ["$3000", 225, 16, 1]]); end
      def drawMoveInfo(_index); end
      def pbUpdate; end
      def pbConfirm(msg)
        @s = { "yes" => Spr.new(496, 226), "no" => Spr.new(496, 266) }
        pbDrawTextPositions(@s["yes"].bitmap, [["Sì", 44, 5, 2]])
        pbDrawTextPositions(@s["no"].bitmap, [["No", 44, 5, 2]])
        $confirm_steps.each { |step| step.call(@s); pbUpdate }
        true
      end
      def pbEndScene; end
    end

    # 0216_DEX_MAIN: the grid's species under @selIndex up to the last seen, the counts and description painted above.
    class DexMain
      def initialize(list)
        @dexlist, @selIndex, @lastpokemonIndex = list, 0, list.length - 1
        @sprites = { "overlay" => Spr.new }
        pbDrawTextPositions(@sprites["overlay"].bitmap, [["2", 206, 12, true], ["1", 152, 12, true]])
        pbDrawTextPositions(@sprites["overlay"].bitmap, [["Progress", 20, 9, false], ["Pokédex di Eldiw", 266, 9, false],
                                                         ["Close", 460, 346, true], ["Search", 276, 346, true]])
      end
      def inputHandle
        $dex_steps.each { |step| step.call(self) }
      end
      def showMainDex; end
      def sel=(i); @selIndex = i; end
    end

    # 0195_Achivements: the notice of an achievement, painted as it slides in; a hidden one paints nothing and one that
    # comes while another is in sight waits for it to leave.
    Achiv = Struct.new(:title, :progress, :amount, :hidden)
    $waiting_notices = []
    class Achievement_UI
      class << self
        def onChangeProgress(achiv)
          return if achiv.hidden
          return $waiting_notices.push(achiv) if $notification
          $notification = achiv
          pbDrawShadowText(nil, 88, 18, 262, 24, achiv.title, nil, nil, 1)
          graphicProgress(nil, achiv)
          :shown
        end
        def deleteNotification
          $notification = nil
          onChangeProgress($waiting_notices.shift) unless $waiting_notices.empty?
        end
        def graphicProgress(bitmap, achiv)
          if achiv.progress >= achiv.amount
            pbDrawShadowText(bitmap, 88, 40, 262, 28, "Completato!", nil, nil, 1)
          else
            pbDrawShadowText(bitmap, 88, 40, 70, 28, "#{achiv.progress}/#{achiv.amount}", nil, nil, 2)
          end
        end
      end
    end

    # 0236_Credits2.0: the constructor reads the roll's lines, paints the farewell unseen and plays the whole scene.
    class Credits
      def initialize(strange = false, alternative = false)
        @credits = ["Created by:", "Starkey", "", "\"Pok\xE9mon Essentials\" was created by:", "Marin<s>KleinStudio"]
        @sprites = { "tfp" => Pic.new(nil, true, 0) }
        pbDrawOutlineText(nil, 0, 0, 512, 384, "Grazie di aver giocato!")
        showCredits
      end
      def showCredits; $credits_steps.each { |step| step.call(@sprites["tfp"]) }; end
    end

    # 0199_MLG_Items: an item's picture, held until a key unless its name is given for a message.
    def show_MLG_Item(file, string = nil); end

    # 0170_TreasureHook: the hook in its lane (@corsia) and the obstacles coming up, read as the scene updates.
    Img = Struct.new(:width, :height)
    class Hook
      attr_accessor :hits, :position, :image
      def initialize; @corsia, @hits, @position, @image = 3, 0, [146, 60], Img.new(48, 48); end
      def lane=(l); @corsia = l; @position[0] = 512 / 6 * l - 24; end
    end
    class Obstacle
      attr_accessor :type, :position, :image
      def initialize(lane, y, type); @type, @position, @image = type, [512 / 6 * lane - 24, y], Img.new(48, 48); end
    end
    class TreasureHookScene
      attr_reader :sprites
      def pbStartScene
        @sprites = { "bg" => Spr.new, "hook" => Hook.new, "obs1" => Obstacle.new(1, 500, 1), "obs2" => Obstacle.new(2, 500, 1) }
      end
      def update; end
      def pbEndScene; end
    end
  RUBY

  PLAY = <<-'RUBY'
    HOOK_TRAP.disable
    probe(:unbound_hooks) { UNBOUND_HOOKS.uniq }

    def texts(log)
      log.map { |entry| entry[0] }
    end

    def gender_play
      scene = PokemonGenderSelectScene.new
      opened = said { scene.pbStartScene }
      moved = said { scene.select = 1; scene.update }
      scene.pbEndScene
      probe(:gender) { [texts(opened), texts(moved)] }
    end

    def starter_play
      scene = SceltaStarter.new([Mon.new("Shyleon"), Mon.new("Trishout"), Mon.new("Shulong")])
      first = said { scene.input_action }
      past = said { scene.select = 3; scene.gettinginput }
      back = said { scene.select = 2; scene.gettinginput }
      asked = said { scene.ask("Shulong"); scene.gettinginput }
      scene.closescene
      probe(:starter) { [texts(first), texts(past), texts(back), texts(asked)] }
    end

    def menu_play
      menu = NewMenu.new([NewMenu_Item.new("Pokedex"), NewMenu_Item.new("Squadra")])
      probe(:menu) { texts(said { menu.open }) }
    end

    def bag_play
      scene = NewBagScreen.new
      opened = said { scene.pbStartScene(BagDouble.new(0)) }
      opened_details = PokeAccess::Info.row_text
      opened_item = PokeAccess::Info.info_text
      scene.pbShowCommands("Pozione?", %w[Usa Getta])
      probe(:bag_keys) { $bag_keys + [opened_item, PokeAccess::Info.info_text, PokeAccess::Info.row_text == opened_details] }
      empty = said { scene.updatePocket(2) }
      empty_details = PokeAccess::Info.row_text
      scene.updatePocket(1)
      quantity = said { scene.pbChooseNumber("Quante?", 10) }
      scene.pbEndScene
      again = NewBagScreen.new
      said { again.pbStartScene(BagDouble.new(0)) }
      again.pbEndScene
      closed_details = PokeAccess::Info.row_text
      probe(:bag) { [texts(opened), texts(empty), texts(quantity), opened_details, empty_details, closed_details] }
    end

    def battle_bag_play
      bag = NewBattleBag.new
      bag.show
      probe(:battle_bag) { texts(said { bag.update }) }
      bag.hide
    end

    def fullbox_play
      $fullbox_mugshots = { "left" => [MugWrapper.new(MugName.new(true, true, "Rem"))] }
      probe(:fullbox) { texts(said { Fullbox.makeSprite("Ciao!", "Come stai?") }) }
      lit = [["Mun", true], ["Min", true], ["Rem", false]].map { |name, active| [name, MugWrapper.new(MugName.new(true, active, name))] }
      $fullbox_mugshots = lit.to_h
      probe(:fullbox_pair) { texts(said { Fullbox.makeSprite("E ora togliti dai piedi!!") }) }
      $fullbox_mugshots = nil
    end

    def badges_play
      $Trainer.badges = [true, false, true, false, false, false, false, false]
      card = PokemonTrainerCardScene.new
      PokeAccess::XenoverseBadges.watch(card)
      frames = [0, 2, 1, -1].map do |index|
        card.back([true, true], index)
        texts(said { PokeAccess::Frame.run_pollers })
      end
      PokeAccess::XenoverseBadges.unwatch
      probe(:badges) { frames }
    end

    def frame
      texts(said { PokeAccess::Frame.run_pollers })
    end

    def braille_play
      probe(:braille) { texts(said { pbDisplayBrailleText("Cerca la luce") }) }
    end

    def name_entry_play
      probe(:name_entry) { texts(said { PokemonEntryScene.new.pbStartScene("Il tuo nome?", 1, 12, "") }) }
    end

    def storage_play
      log = []
      $storage_steps = [
        lambda { |s| log.push(frame) },
        lambda { |s| s.step(5, nil); log.push(frame) },
        lambda { |s| s.step(16, nil); log.push(frame) },
        lambda { |s| s.step(16, s.party0); log.push(frame) },
        lambda { |s| s.step(1, s.party0); log.push(frame) },
        lambda { |s| s.open_actions; log.push(frame) },
        lambda { |s| s.setMarkings(s.party0); log.push(frame) },
        lambda { |s| s.mark_at(370); log.push(frame); $mark_keys = [PokeAccess::Info.info_text, PokeAccess::Info.row_text] }
      ]
      NewPokemonStorage.new
      probe(:storage) { log }
      probe(:mark_keys) { $mark_keys }
    end

    # Taking an item off the PC's Pokémon and giving it one, each with its message over the actions.
    def storage_messages_play
      log = []
      over = []
      $storage_steps = [
        lambda { |s| frame; s.step(16, nil); s.open_actions; s.on_action(2); log.push(frame) },
        lambda { |s| s.showCommands("What to do with Potion?", %w[Take Give Back]) },
        lambda { |s| $during_message = lambda { over.push(frame) }; Kernel.pbMessage("You took Potion from Shyleon."); log.push(frame) },
        lambda { |s| s.giveItem(s.party0); log.push(frame) }
      ]
      NewPokemonStorage.new
      $during_message = nil
      probe(:storage_messages) { [over, log] }
      probe(:pc_keys) { $pc_keys }
    end

    def options_play
      log = []
      $option_steps = [lambda { |s, _sp| log.push(frame) }, lambda { |s, sp| sp["opt0"].selIndex = 2; log.push(frame) },
                       lambda { |s, _sp| s.index = 1; log.push(frame) }]
      scene = PokemonOptionScene.new
      scene.pbStartScene
      scene.pbOptions
      probe(:options) { log }
    end

    def learner_play
      scene = MoveRelearnerScene.new
      scene.pbStartScene(Struct.new(:name, :level, :hp, :totalhp).new("Shyleon", 23, 45, 60), [1, 2])
      first = texts(said { scene.drawMoveInfo(0) })
      second = texts(said { scene.drawMoveInfo(1) })
      details = PokeAccess::Info.row_text
      log = []
      $confirm_steps = [lambda { |s| }, lambda { |s| s["no"].y = 256 }, lambda { |s| s["no"].y = 266 }]
      confirm = said { scene.pbConfirm("Teach Pound?") }
      scene.pbEndScene
      probe(:learner) { [first, second, texts(confirm), details, PokeAccess::MoveInfo.by_id_via_data(2)] }
    end

    def trainer_id_play
      pk = Struct.new(:ot, :publicID, :trainerID).new("Ash", 1234, 1234)
      loaned = Struct.new(:ot, :publicID, :trainerID).new("", 0, 0)
      probe(:trainer_id) { [PokeAccess::Summary.trainer_facts(pk), PokeAccess::Summary.trainer_facts(loaned)] }
    end

    def rev_delete_play
      win = Window_TextEntry_Keyboard.new("A")
      log = said { 2.times { win.revDelete } }
      probe(:rev_delete) { log }
    end

    def dex_play
      def $Trainer.seen; { 1 => true, 4 => true }; end
      def $Trainer.owned; { 1 => true }; end
      log = []
      $dex_steps = [lambda { |d| log.push(frame) }, lambda { |d| d.sel = 1; log.push(frame) },
                    lambda { |d| d.sel = 2; log.push(frame) }]
      DexMain.new([1, 2, 4]).inputHandle
      probe(:dex) { log }
    end

    def dex_search_play
      log = []
      $search_steps = [lambda { |_s| log.push(frame) }, lambda { |s| log.push(texts(said { s.reset })) }]
      search = DexSearch.new(nil, nil, "PokeDex")
      search.handleInput
      probe(:dex_search) { log + [texts(said { DexSearchChoice.new(nil, ["-", "Fire"], 0).selectChoice })] }
      again = []
      $search_steps = [lambda { |_s| frame }, lambda { |s| s.choose("-"); again.push(frame) }, lambda { |s| s.choose("Fire"); again.push(frame) },
                       lambda { |_s| Kernel.pbMessage("No Pokémon found."); again.push(frame) }, lambda { |_s| again.push(frame) }]
      DexSearch.new(nil, nil, "PokeDex").handleInput
      probe(:dex_search_again) { again }
      over = []
      limits = lambda do |s|
        ["Choose the lower limit.", "Choose the upper limit."].each do |text|
          $during_message = lambda { over.push(frame) }
          Kernel.pbMessage(text)
        end
        $during_message = nil
        over.push(frame)
      end
      $search_steps = [lambda { |_s| frame }, limits]
      DexSearch.new(nil, nil, "PokeDex").handleInput
      probe(:dex_search_limits) { over }
      rows = [["Pikachu", 0, 303, 28, 0], ["????? Pokémon", 0, 265, 79, 0], ["????? m", 0, 339, 141, 0], ["????? kg", 0, 339, 166, 0]]
      info = DexInfo.new(1, "PokeDex", nil)
      probe(:dex_uncaught) { texts(said { PokeAccess::XenoversePokedex.page(info, rows) }) }
    end

    # PokéWES as each of its apps closes over it, and the gems it opens.
    def wes_play
      log = []
      back = lambda { log.push(frame) }
      $dex_steps = [lambda { |_d| frame }]
      gems = []
      $gem_steps = [
        lambda { |s| gems.push(frame) }, lambda { |s| s.on(1); gems.push(frame) },
        lambda { |s| Kernel.pbMessage("Non puoi usare volo qui."); gems.push(frame) },
        lambda { |s| s.dark(255); Kernel.pbMessage("You can hear a crumbling sound."); gems.push(frame) }
      ]
      $game_switches[186], $game_switches[187] = false, true
      $wes_steps = [
        lambda { |_s| back.call }, lambda { |_s| DexMain.new([1, 2, 4]).inputHandle; back.call },
        lambda { |s| s.on(1); back.call }, lambda { |_s| MNScene.new; back.call }, lambda { |s| s.on(2); back.call },
        lambda { |_s| pbShowMap(-1, false); back.call }, lambda { |s| s.on(3); back.call },
        lambda { |_s| AchievementsScreen.new.openScene; back.call }, lambda { |_s| back.call }
      ]
      PokeWES.new.commands
      probe(:wes) { log }
      probe(:gems) { gems }
      $game_switches[187] = false
    end

    # The Mystery Gift's menu once a code was asked for, and the pause menu once the gifts close.
    def gift_play
      log = []
      $gift_steps = [lambda { |_s| log.push(frame) }, lambda { |s| s.reEnableButtonScreen; log.push(frame) }, lambda { |_s| log.push(frame) }]
      MysteryGiftScene.new
      menu = NewMenu.new([NewMenu_Item.new("Pokedex"), NewMenu_Item.new("Squadra")])
      menu.define_singleton_method(:update) { }
      PokeAccess::XenoverseMenu.open(menu)
      PokeAccess::XenoverseMenu.poll(menu)
      log.push(texts(said { pbMGH }))
      PokeAccess::XenoverseMenu.close(menu)
      probe(:gifts) { log + [texts(said { pbMGH })] }
    end

    def battle_menus_play
      scene = PokeBattle_Scene.new(nil)
      row = NextGenCommandWindow.new
      scene.instance_variable_set(:@commandWindow, row)
      row.refreshCommands(0)
      steps = []
      $command_run = lambda { |_s| [0, 0, 3].each { |i| row.index = i; steps.push(texts(said { row.update })) } }
      scene.pbCommandMenuEx(0, [])
      $command_run = nil
      probe(:command_row) { steps }
      fighter = Struct.new(:index, :moves).new(0, [])
      fighter.instance_variable_set(:@battle, MegaBattle.new(true))
      moves = NextGenFightWindow.new(fighter)
      scene.instance_variable_set(:@fightWindow, moves)
      toggles = []
      $fight_run = lambda { |_s| 2.times { toggles.push(texts(said { moves.megaButtonTrigger })) } }
      scene.pbFightMenu(0)
      $fight_run = nil
      probe(:mega_button) { toggles }
    end

    def hook_play
      scene = TreasureHookScene.new
      scene.pbStartScene
      opened = texts(said { scene.update })
      scene.sprites["obs1"].position[1] = 300
      scene.sprites["obs2"].position[1] = 300
      row = texts(said { scene.update })
      scene.sprites["hook"].lane = 2
      moved = texts(said { scene.update })
      scene.sprites["hook"].hits = 1
      hit = texts(said { scene.update })
      scene.pbEndScene
      probe(:hook) { [opened, row, moved, hit] }
    end

    def field_moves_play
      $game_switches[186] = false
      before = PokeAccess::FieldMoves.can?(:CUT)
      $game_switches[186] = true
      after = PokeAccess::FieldMoves.can?(:CUT)
      $game_switches[188] = true
      $Trainer.badges = [true, true, true, true, false, false, false, false]
      no_badge = PokeAccess::FieldMoves.can?(:SURF)
      $Trainer.badges[4] = true
      badge = PokeAccess::FieldMoves.can?(:SURF)
      probe(:field_moves) { [before, after, PokeAccess::FieldMoves.can?(:ROCKSMASH), no_badge, badge] }
    end

    def party_play
      scene = PokemonScreen_Scene.new
      member = TestPoke.build(:name => "Shyleon")
      shown = said { scene.pbShowCommands("Do what with Shyleon?", ["Summary", "Switch"], nil, 0, member) }
      probe(:party) { texts(shown) }
      probe(:party_keys) { $party_keys + [PokeAccess::Info.pokemon_info(member)] }
      hurt = TestPoke.build(:name => "Onix")
      def hurt.status; 3; end
      probe(:party_several) do
        opened = texts(said { scene.pbStartScene([hurt], "", ["PRIMO"], true) })
        plain = texts(said { PokemonScreen_Scene.new.pbStartScene([hurt], "Scegli") })
        [opened, plain, texts(said { scene.pbChoosePokemon(false, true) })]
      end
    end

    def summary_play
      scene = PokemonSummaryScene.new(TestPoke.build(:name => "Shyleon"))
      stats = texts(said { scene.drawPageTwo })
      memo = texts(said { scene.drawPageFour })
      probe(:summary) { [$page_armed, stats, memo] }
      power = Struct.new(:id, :name, :type, :basedamage, :accuracy, :pp, :totalpp).new(333, "Introforza", 0, 60, 100, 7, 15)
      pound = Struct.new(:id, :name, :type, :basedamage, :accuracy, :pp, :totalpp).new(1, "Botta", 0, 40, 100, 9, 35)
      holder = TestPoke.build(:name => "Onix", :iv => [5, 0, 0, 0, 0, 0])
      holder.moves = [power, pound]
      probe(:hidden_power) do
        rows = []
        PokeAccess::Summary.each_real_move(holder) { |name, _pp, _tot, type| rows.push([name, type]) }
        detail = PokeAccess::SummaryGen6.move_detail_text(scene, holder, 333)
        fought = PokeAccess::Battle.fight_type(power, Struct.new(:pokemon).new(holder))
        plain = PokeAccess::SummaryGen6.move_detail_text(scene, holder, 1)
        [rows, detail, fought, plain, PokeAccess::Data.type_name(5), PokeAccess::Data.type_name(0)]
      end
      scene.instance_variable_set(:@pokemon, holder)
      probe(:move_order) { [[0, 0], [1, 0], [1, 0], [1, 1]].map { |index, out| texts(said { scene.ordering(index, out) }) } }
      def holder.markings; 1; end
      shown = PokeAccess::Summary.marks_line(holder)
      def holder.isEgg?; @egg; end
      holder.instance_variable_set(:@egg, true)
      probe(:egg_marks) { [shown.nil?, PokeAccess::Summary.marks_line(holder)] }
      holder.instance_variable_set(:@egg, false)
      def holder.markings; 0; end
      def holder.pokerus; 16; end
      probe(:pokerus) { PokeAccess::Summary.header_icons(holder) }
    end

    def controls_play
      log = []
      $controls_steps = [lambda { |s| log.push(frame) }, lambda { |s| s.turn; log.push(frame) }]
      CommandScreen.new
      probe(:controls) { log }
    end

    def tournament_play
      pool = [$Trainer, [0, "Ana", 5], [0, "Bea", 6], [0, "Cid", 7]]
      pwt = PWT.new($Trainer, 1, pool)
      pwt.instance_variable_set(:@pool, [$Trainer, pool[1]])
      probe(:tournament) { [texts(said { pwt.showChart }), PokeAccess.clean($Trainer.name.to_s)] }
    end

    def at_level(level)
      was = PokeAccess::Config.verbosity
      PokeAccess::Config.verbosity = level
      yield
    ensure
      PokeAccess::Config.verbosity = was
    end

    def pictures_play
      shown = lambda { |name| said { Game_Picture.new(1).show(name, 0, 0, 0, 100, 100, 255, 0) } }
      probe(:pictures) { %w[Strofa negargpos gunthermoos fine furiagreninja furiagreninjaeng].map { |name| texts(shown.call(name)) } }
      probe(:item_pictures) do
        [at_level(:full) { [said { show_MLG_Item("wes") }, said { show_MLG_Item("pergamena1") }, said { show_MLG_Item("wes", "PokéWES") }] },
         at_level(:brief) { said { show_MLG_Item("wes") } }, PokeAccess::TitleScreen.hint]
      end
    end

    def achievements_play
      shown = said { Achievement_UI.onChangeProgress(Achiv.new("Medaglia Zucchero", 3, 10, false)) }
      kept = said do
        Achievement_UI.onChangeProgress(Achiv.new("Spaziotempo", 1, 1, false))
        Achievement_UI.onChangeProgress(Achiv.new("Segreto", 1, 2, true))
      end
      later = said { Achievement_UI.deleteNotification }
      Achievement_UI.deleteNotification
      probe(:achievements) { [shown, kept, later, Achievement_UI.onChangeProgress(Achiv.new("Stella", 1, 1, false))] }
    end

    # What the credits say, and how many times each frame, the end and a roll with no farewell have stopped the speech.
    def credits_play
      stops = 0
      frames = []
      was = PokeAccess.method(:stop_speech)
      PokeAccess.define_singleton_method(:stop_speech) { stops += 1 }
      frame_at = lambda do |opacity|
        lambda { |farewell| farewell.opacity = opacity; PokeAccess::Frame.run_pollers; frames.push(stops) }
      end
      $credits_steps = [frame_at.call(0), frame_at.call(255), frame_at.call(255)]
      spoken = said { Credits.new }
      ended = stops
      $credits_steps = []
      said { Credits.new(true) }
      probe(:credits) { [spoken, frames, ended, stops] }
    ensure
      PokeAccess.define_singleton_method(:stop_speech, was)
    end

    def title_play
      shown = texts(said { Scene_Intro.new(XenoverseStyle.new).update })
      other = texts(said { Scene_Intro.new(Object.new).update })
      probe(:title) { [shown, other, PokeAccess::TitleScreen.prompt] }
    end

    def game_modes_play
      scene = GameModeScreen.new
      first = texts(said { scene.drawInfo(0) })
      second = texts(said { scene.drawInfo(1) })
      scene.endscene
      probe(:game_modes) { [first, second] }
    end

    def mart_play
      probe(:mart) { texts(said { PokemonMartScene.new.pbChooseBuyItem }) }
    end

    require File.join(Harness::ROOT, "test", "support", "world_builder")

    def mugshot_target_name(commands, sprite = "Ezio", name = "EV001")
      list = commands.map { |code, text| TestCmd.new(code, [text]) }
      page = TestPage.new(:sprite => sprite, :list => list)
      event = TestGameEvent.new(:name => name, :pages => [page])
      PokeAccess::Locator.target_name(event)
    end

    def mugshot_naming_play
      probe(:mugshot_naming) do
        single = [[355, 'fbNewMugshot("Aster","ludopoli/Ezio","default",:left)']]
        continued = single + [[355, 'fbNewMugshot\\'], [655, '("Aster","ludopoli/Ezio",\\'],
                              [655, '"stupito",:left)']]
        dynamic = [[355, 'fbNewMugshot\\'], [655, '("#{raise :must_not_run}","ludopoli/Ezio","default",:left)']]
        [mugshot_target_name(single), mugshot_target_name(continued), mugshot_target_name(dynamic),
         mugshot_target_name(continued, "Other"), mugshot_target_name(continued, "Ezio", "Guide")]
      end
    end

    def dungeon_guide_play
      probe(:dungeon_guide) do
        guide = [[355, 'fbNewMugshot("Funesto","allenatori/esploratorefune","default",:left)']]
        another = [[355, 'fbNewMugshot("Funesto","ludopoli/another","default",:left)']]
        [mugshot_target_name(guide, "montanarofuga"),
         mugshot_target_name(guide, "montanarofuga", "Cave escort"),
         mugshot_target_name(guide, "other_hiker"),
         mugshot_target_name(another, "montanarofuga")]
      end
    end

    def sheet_named_mugshots_play
      probe(:sheet_named_mugshots) do
        captain = [[355, 'fbNewMugshot("Capitano","ludopoli/capitano","default",:left)']]
        emilio = [[355, 'fbNewMugshot("Emilio","allenatori/marinaio","default",:left)']]
        egidio = [[355, 'fbNewMugshot("Egidio","allenatori/marinaio","default",:left)']]
        merchant = [[355, 'fbNewMugshot("Mariano","elpidio/mercante","default",:left)'],
                    [355, "pbPokemonMart([:MIRACLESEED,:POKEBALL])"]]
        mother = [[355, "Kernel.pbSetPokemonCenter"], [355, 'fbNewMugshot("Edera","ranch/mamma","default",:left)']]
        [mugshot_target_name(captain, "capitano", "Capitano"),
         mugshot_target_name(emilio, "marinaio", "Marinaio"),
         mugshot_target_name(egidio, "marinaio", "Marinaio"),
         mugshot_target_name(captain, "capitano", "Ferry guide"),
         mugshot_target_name(captain, "marinaio", "Marinaio"),
         mugshot_target_name([], "capitano", "Capitano"),
         mugshot_target_name(merchant, "mercante", "Mercante"),
         mugshot_target_name(mother, "Mamma", "Mamma")]
      end
    end

    def lapras_naming_play
      probe(:lapras_naming) do
        specs = [
          [236, 1, "NoShadow", "LaprasMalato", 0], [236, 1, "NoShadow", "lapras guarito", 0],
          [236, 1, "NoShadow", "LaprasPGG", 3], [236, 1, "Ferry Lapras", "LaprasMalato", 0],
          [2, 5, "EV005", "lapras guarito", 0], [2, 5, "EV005", "", 0],
          [7, 5, "EV005", "lapras guarito", 0], [2, 6, "EV005", "lapras guarito", 0],
          [2, 5, "Ferry Lapras", "lapras guarito", 0]
        ]
        specs.map do |map_id, id, name, sprite, trigger|
          page = TestPage.new(:sprite => sprite, :trigger => trigger, :list => [TestCmd.new(101, ["Lapras."])])
          event = TestGameEvent.new(:id => id, :name => name, :pages => [page])
          event.instance_variable_set(:@map_id, map_id)
          PokeAccess::Locator.target_name(event)
        end
      end
    end

    def comet_event(id, x, y, list, sprite = "", trigger = 0)
      page = TestPage.new(:trigger => trigger, :sprite => sprite, :list => list)
      event = TestGameEvent.new(:id => id, :x => x, :y => y, :pages => [page], :active_page => page)
      $game_map.events[id] = event
      event
    end

    def comet_filed(event)
      locator = PokeAccess::Locator
      [locator.target_name(event)] + [:all, :objects, :exits, :people, :extras, :signs].select { |c| locator.in_category?(event, c) }
    end

    def ambient_fixture_play
      probe(:ambient_fixtures) do
        terminator = [TestCmd.new(0)]
        comments = [TestCmd.new(108, ["Flame animation"]), TestCmd.new(408, ["Ambient fixture"])] + terminator
        speech = [TestCmd.new(101, ["Put another log on the fire."])] + terminator
        specs = [
          ["NoShadow", "Camino", 0, terminator],
          ["EV018", "Lighting/Fiaccola.png", 0, comments],
          ["Lodge hearth", "Camino", 0, comments],
          ["NoShadow", "Camino", 0, speech],
          ["NoShadow", "Camino", 3, terminator]
        ]
        specs.each_with_index.map do |(name, sprite, trigger, list), index|
          page = TestPage.new(:trigger => trigger, :sprite => sprite, :list => list)
          event = TestGameEvent.new(:id => 80 + index, :name => name, :pages => [page], :active_page => page)
          comet_filed(event)
        end
      end
    end

    def comet_play
      probe(:comet) do
        say = lambda { |text| [TestCmd.new(101, [text])] }
        key = say.call("[old]C'è qualcosa nel cestino.") + [TestCmd.new(355, ["pbReceiveItemPop(:CHIAVENAVE)"])]
        empty = say.call("[old]Il cestino è vuoto.")
        before = $game_map.map_id
        begin
          $game_map.map_id = 4
          bin = [comet_filed(comet_event(20, 11, 28, key)), comet_filed(comet_event(20, 11, 28, empty))]
          not_bin = [comet_event(21, 11, 28, key), comet_event(20, 11, 28, say.call("[old]Finestra."))]
          PokeAccess::Tags.set_category(4, 20, :signs)
          tagged = comet_filed(comet_event(20, 11, 28, empty))
          $game_map.map_id = 43
          locked = comet_event(8, 15, 17, say.call("[old]La porta sembra chiusa a chiave."), "Porte1")
          door = [comet_filed(locked), PokeAccess::Locator.event_category(locked),
                  comet_filed(comet_event(8, 15, 17, say.call("[old]Vuoi usare la chiave?"), "Porte1"))]
          opened = comet_event(8, 15, 17, [TestCmd.new(201, [0, 4, 23, 28, 0, 0])], "Porte1", 1)
          not_door = [opened, comet_event(9, 15, 17, say.call("[old]La porta."), "Porte1")]
          $game_map.map_id = 4
          elsewhere = comet_event(8, 15, 17, say.call("[old]La porta sembra chiusa a chiave."), "Porte1")
          others = (not_bin + not_door + [elsewhere]).map { |ev| PokeAccess::XenoverseComet.bin?(ev) || PokeAccess::XenoverseComet.locked_door?(ev) }
          $game_map.map_id = 48
          wall = comet_event(7, 20, 15, say.call("[old]La porta sembra chiusa a chiave."), "e4wall")
          [bin, tagged, door, comet_filed(opened)[1..-1], others, [comet_filed(wall), PokeAccess::Locator.event_category(wall)]]
        ensure
          PokeAccess::Tags.delete(4, 20)
          $game_map.map_id = before
        end
      end
    end

    def merchant_chest(id, name, active, gate)
      fight = [TestCmd.new(101, ["[old]Vuoi provare ad aprire la cassa?"]), TestCmd.new(102, [["Sì", "No"], 2]),
               TestCmd.new(402, [0, "Sì"]),
               TestCmd.new(355, ["fbNewMugshot(\"Mariano\",\"elpidio/mercante\",\"default\",:left)"], 1),
               TestCmd.new(111, [12, "pbTrainerBattle(PBTrainers::MERCANTEELDIW,\"Mariano\",_I(\"Scusa!\"),false,0,true)"], 1),
               TestCmd.new(111, [12, "Kernel.pbReceiveItem(::PBItems::RARECANDY)"], 2), TestCmd.new(412, [], 2),
               TestCmd.new(123, ["A", 0], 2), TestCmd.new(411, [], 1), TestCmd.new(201, [0, 43, 13, 25, 8, 0], 2),
               TestCmd.new(412, [], 1), TestCmd.new(404)]
      pages = [TestPage.new(:sprite => "CloseOpen", :list => fight),
               TestPage.new(:sprite => "CloseOpen", :condition => gate, :list => [TestCmd.new(101, ["[old]Meglio non rischiare..."])])]
      event = TestGameEvent.new(:id => id, :name => name, :x => 39, :y => 24, :pages => pages, :active_page => pages[active])
      $game_map.events[id] = event
      event
    end

    def merchant_chest_play
      probe(:merchant_chest) do
        own = { :self_switch_valid => true, :self_switch_ch => "A" }
        shared = { :switch1_valid => true, :switch1_id => 1026 }
        chests = [merchant_chest(17, "Cassa", 0, own), merchant_chest(17, "Cassa", 1, own),
                  merchant_chest(16, "EV016", 0, shared), merchant_chest(16, "EV016", 1, shared)]
        filed = chests.map { |chest| comet_filed(chest) + [PokeAccess::Locator.event_category(chest)] }
        plain = TestPage.new(:sprite => "CloseOpen", :list => [TestCmd.new(111, [12, "Kernel.pbReceiveItem(::PBItems::DAMPROCK)"])])
        merchant = TestPage.new(:sprite => "mercante", :list => [TestCmd.new(355, ["pbTrainerBattle(PBTrainers::MERCANTEELDIW,\"Mariano\")"])])
        others = [plain, merchant].map do |page|
          PokeAccess::XenoverseNaming.merchant_chest?(TestGameEvent.new(:id => 30, :pages => [page], :active_page => page))
        end
        [filed, others]
      end
    end

    # The name and category of an event with a sheet, an editor name and script calls.
    def sheet_named(sprite, name = "EV001", scripts = [], direction = 2)
      list = scripts.map { |text| TestCmd.new(355, [text]) }.push(TestCmd.new(0))
      page = TestPage.new(:sprite => sprite, :list => list, :direction => direction)
      event = TestGameEvent.new(:id => 60, :name => name, :pages => [page], :active_page => page)
      event.direction = direction
      [PokeAccess::Locator.target_name(event), PokeAccess::Locator.event_category(event)]
    end

    def chest_named(sprite, script, open = false)
      pages = [TestPage.new(:sprite => sprite, :list => [TestCmd.new(111, [12, script])]),
               TestPage.new(:sprite => sprite, :pattern => 2, :condition => { :self_switch_valid => true, :self_switch_ch => "A" })]
      event = TestGameEvent.new(:id => 61, :name => "EV021", :pages => pages, :active_page => pages[open ? 1 : 0])
      $game_map.events[61] = event
      PokeAccess::Locator.refresh_lever_cache
      PokeAccess::Locator.target_name(event)
    ensure
      $game_map.events.delete(61)
    end

    def sheet_names_play
      probe(:sheet_names) do
        [["Montanaro"], ["Porte1", "NoShadow"], ["bimbo", "Figlio"], ["silvia"], ["GengarX"], ["Vecchio stregato"],
         ["roccechuaalt2", "/noShadow/", [], 2], ["roccechuaalt2", "/noShadow/", [], 6],
         ["Tizio Palestra", "tizio palestra", ['fbNewMugshot("???","servizi/tiziopalestra","default",:left)']],
         ["Oleandro", "EV001", ['fbNewMugshot("???","vulcano/oleandro","default",:left)']],
         ["cittadino-campus3", "EV001", ['fbNewMugshot("Emilio","campus/ragazza2","default",:left)']],
         ["cittadino-campus3", "EV001", ['fbNewMugshot("Emilio","campus/malepg","default",:left)']]].map { |args| sheet_named(*args) }
      end
      probe(:players_doubles) do
        %w[boy_walk girl_walk boy_walk_17 girl_walk_17 boy_walk_51 girl_walk_51 boy_walk_52 girl_walk_52 LaprasPGG LaprasPGgG].map { |s| sheet_named(s)[0] }
      end
      probe(:rivals) { %w[boy_walk_7 girl_walk_7].map { |s| sheet_named(s)[0] } }
      probe(:hidden_speakers) do
        shot = lambda { |name, portrait| "fbNewMugshot(\"#{name}\",\"#{portrait}\",\"default\",:left)" }
        [["silvia", ["???", "westopoli/silvia"], ["Silvia", "westopoli/Silvia"]], ["buster2", ["???", "westopoli/buster"]],
         ["goldtrainer", ["???", "vulcano/gengar"], ["???", "PostGame/gold"], ["Gold", "PostGame/gold"]],
         ["TeamDimension", ["???", "campus/dimension"]], ["", ["???", "campus/dimension"]],
         ["silvia", ["Silvia", "westopoli/silvia"], ["???", "vulcano/gengar"]], ["TeamDimension", ["55G", "campus/dimension"]]].map do |sheet, *shots|
          sheet_named(sheet, "EV001", shots.map { |name, portrait| shot.call(name, portrait) })[0]
        end
      end
      probe(:drawn_sheets) do
        [["Kay_Ombra"], ["Kay_Ombra_white"], ["Alice_ombra"], ["Alice_ombra_white"], ["aegipavimento"], ["TVApollo"],
         ["ABDance"], ["ABDance", "TOpp", [], 4]].map { |args| sheet_named(*args)[0] }
      end
      probe(:unseen_names) do
        speaker = 'fbNewMugshot("Emilio","ranch/lea","default",:left)'
        grunt = 'fbNewMugshot("DX3","campus/dimension","default",:left)'
        [speaker, grunt, 'pbDisplayBrailleText(_INTL("Regirock"))', 'Kernel.pbReceiveItem(::PBItems::REPEL)'].map { |s| sheet_named("", "EV001", [s])[0] }
      end
      probe(:chests) do
        [chest_named("CloseOpen_MT", "Kernel.pbReceiveItem(::PBItems::REPEL)"), chest_named("CloseOpen_MT", "x", true),
         chest_named("Close", "pbTrainerBattle(PBTrainers::NINJA)"), chest_named("cestini", "pbReceiveItemPop(:REPEL)")]
      end
      probe(:hard_rock) do
        list = [TestCmd.new(111, [12, "pbPerseumN"]), TestCmd.new(101, ["E una roccia molto dura."])]
        page = TestPage.new(:sprite => "spaccaroccia", :list => list)
        rock = TestGameEvent.new(:id => 62, :x => 3, :y => 3, :name => "Rock", :pages => [page], :active_page => page)
        [PokeAccess::Locator.target_name(rock), PokeAccess::Routes::Effects.gate_facet(Struct.new(:ev).new(rock))[2]]
      end
      probe(:bulb) { PokeAccess::XenoverseNaming.bulb_line(TestGameEvent.new(:pages => [TestPage.new(:sprite => "led", :direction => 4, :pattern => 2)]), "led") }
    end

    def pokedex_page_play
      def $Trainer.owned; { 1 => true }; end
      info = nil
      first = texts(said { info = DexInfo.new(1, "PokeDex", nil) })
      info.turn
      turned = texts(said { info.updatePokemonInfo })
      def (PokeAccess::PokedexInfoG6).encounters; { 7 => [nil, [1]], 8 => [nil, [2]] }; end
      def (PokeAccess::PokedexInfoG6).position(_map); [0, 4, 5]; end
      def (PokeAccess::PokedexInfoG6).size(_map); nil; end
      nest = DexNest.new(1)
      day, night = [true, false].map { |time| texts(said { nest.loadEncounters(time) }) }
      closed = texts(said { nest.close })
      probe(:dex_page) { [first, turned, day, night, closed] }
    end

    def reports_play
      screen = SecretReportScreen.new
      probe(:reports) { [texts(said { screen.setUpScreen }), texts(said { screen.readPage(3) })] }
      log = []
      $craft_steps = [lambda { |s| log.push(frame) }, lambda { |s| s.item = 1; log.push(frame) },
                      lambda { |s| s.text(["Caramelo Raro", "2/1 ,  Bacca"]); log.push(frame) },
                      lambda { |s| s.select = 2; log.push(frame) }, lambda { |s| s.select = 1; log.push(frame) }]
      ItemCrafterScene.new.action
      probe(:crafting) { log }
    end

    def online_play
      lobby = OnlineLobby.new([[7, "Ana", "x", "waiting"], [12, "Bea", "y", "trading"]])
      steps = [lambda { lobby.moveSelector(1) }, lambda { lobby.setButtonSelection(true) }, lambda { lobby.enableSelector; lobby.setButtonSelection(false) },
               lambda { lobby.buttonSelection(-1) }, lambda { lobby.updateServerMessage("Evento!") }, lambda { lobby.updateServerMessage("Evento!") },
               lambda { lobby.updateServerMessage("") }, lambda { lobby.updateServerMessage("Evento!") },
               lambda { OnlineLobby.new([]).updateServerMessage("Evento!") }]
      probe(:lobby) { steps.map { |step| texts(said { step.call }) } }
      log = []
      $team_steps = [lambda { |s| log.push(frame) }, lambda { |s| s.choose; log.push(frame) }, lambda { |s| s.move; log.push(frame) },
                     lambda { |s| log.push(texts(said { s.moveParties(true) })) }]
      OnlinePartySelection.new([TestPoke.build(:name => "Shyleon"), TestPoke.build(:name => "Gengar")], [TestPoke.build(:name => "Onix")]).run
      probe(:team) { log }
    end

    # The team picker's panel after its commands are closed, one of them is carried out, and a question or a message.
    def team_again_play
      log = []
      over = []
      $answered = 1
      $team_steps = [
        lambda { |_s| frame }, lambda { |s| $answered = -1; s.pbShowCommands; log.push(frame) },
        lambda { |s| $answered = 1; s.pbShowCommands; s.updateStatuses; log.push(frame) },
        lambda { |s| $during_message = lambda { over.push(frame) }; s.pbDisplay("Devi scegliere almeno 1 Pokémon."); log.push(frame) },
        lambda { |_s| $answered = 1; Kernel.pbShowCommands(nil, %w[Yes No], 2); log.push(frame) },
        lambda { |_s| $answered = 0; Kernel.pbShowCommands(nil, %w[Yes No], 2); log.push(frame) }
      ]
      OnlinePartySelection.new([TestPoke.build(:name => "Shyleon")], []).run
      $during_message = nil
      probe(:team_again) { [over, log] }
    end

    # The lobby's list and buttons after a question that leaves the cursor where it stood, after one that does not, and
    # after the settings, whose own button is said again once its background, a code or a message leaves.
    def lobby_again_play
      lobby = OnlineLobby.new([[7, "Ana", "x", "waiting"]])
      CableClub.instance_variable_set(:@state, :enlisted)
      lobby.updateStatus("Choose a partner.")
      steps = [
        lambda { }, lambda { Kernel.pbMessageDisplay(nil, "Do you want to start a connection with Ana?") }, lambda { },
        lambda { lobby.setButtonSelection(true); lobby.instance_variable_set(:@buttonSelectionEnabled, true) },
        lambda { Kernel.pbMessageDisplay(nil, "Skipped connection.") },
        lambda { Kernel.pbMessageDisplay(nil, "Matchmaking..."); CableClub.instance_variable_set(:@state, :unrankedMatchmaking) }
      ]
      probe(:lobby_again) do
        steps.map { |step| $enlist_step = step; texts(said { CableClub.handle_enlist(nil, nil) }) }
      end
      settings = []
      $settings_run = lambda do |_notes|
        [lambda { Kernel.pbMessageDisplay(nil, "Pick a battle background for your battles.", false) },
         lambda { EAMSprite.new.fade(255, 10, :ease_in_cubic) }, lambda { EAMSprite.new.fade(0, 10, :ease_in_cubic) },
         lambda { pbBitmap("Graphics/Battlebacks/BattlebgBeach"); EAMSprite.new.fade(255, 10, :ease_in_cubic) },
         lambda { $answered = 1; Kernel.pbShowCommands(nil, %w[Yes No], 2) }, lambda { $answered = 0; Kernel.pbShowCommands(nil, %w[Yes No], 2) },
         lambda { EAMSprite.new.fade(0, 10, :ease_in_cubic) },
         lambda { Kernel.pbMessage("No Rental Team found.") }, lambda { pbEnterText("Rental Team Code", 0, 8) },
         lambda { EAMSprite.new.fade(0, 20, :ease_in_cubic) }].each { |step| settings.push(texts(said { step.call })) }
      end
      CableClub.instance_variable_set(:@state, :enlisted)
      $enlist_step = lambda { lobby.openSettings(nil) }
      after = texts(said { CableClub.handle_enlist(nil, nil) }).last
      probe(:lobby_settings_again) { [settings, after] }
      lobby.dispose
    end

    def online_waits_play
      lobby = OnlineLobby.new([])
      lobby.dispose
      list = [[7, "Ana", "x", "waiting"], [12, "Bea", "y", "trading"]]
      egg = TestPoke.build(:name => "Uovo")
      def egg.isEgg?; true; end
      partners = [TestPoke.build(:name => "Onix"), egg]
      steps = [lambda { lobby.pbDisplayAvaiblePlayerList(list) }, lambda { lobby.updateStatus("Choose a partner.") },
               lambda { lobby.pbDisplayAvaiblePlayerList(list.dup) }, lambda { lobby.updateStatus("Choose a partner.") },
               lambda { lobby.displayParty(partners) }]
      probe(:lobby_list) { steps.map { |step| texts(said { step.call }) } }
      log = []
      $settings_run = lambda { |notes| notes.each { |step| log.push(texts(said { step.call })) } }
      lobby.openSettings(nil)
      probe(:lobby_settings) { log + [texts(said { pbBGMPlay("VS Surge"); Kernel.pbMessageDisplay(nil, "Using Rental Team: Yes") })] }
      probe(:lobby_dots) { texts(said { (0...60).each { |i| CableClub.pbMessageDisplayDots(nil, "Waiting for Rem", i) } }) }
      waits = []
      $wait_run = lambda do |battle|
        battle.box.text = "Waiting" + (waits.empty? ? " for the other player." : "...")
        waits.push(texts(said { 60.times { PokeAccess::Frame.run_pollers } }))
        battle.box.text = "Onix used Tackle."
      end
      battle = PokeBattle_CableClub.new
      battle.pbSwitchInBetween(1)
      battle.box.text = "Waiting."
      probe(:battle_waits) { waits + [texts(said { 60.times { PokeAccess::Frame.run_pollers } })] }
    end

    def battle_boxes_play
      battle = BoxBattle.new(nil, false, [])
      boss = BoxBattler.new("Raikou", 1, 250, 400, true, 4, true, Object.new, false)
      def (boss.pokemon).isShiny?; true; end
      probe(:boss_box) do
        entered = texts(said { NextGenDataBox.new(boss, battle).refresh })
        hp = [400, 250, 200, 1, 0].map { |left| boss.hp = left; PokeAccess::Battle.shown_hp(boss, true) }
        boss.totalhp = 1201
        hp.concat([1, 1201].map { |left| boss.hp = left; PokeAccess::Battle.shown_hp(boss, true) })
        plain = BoxBattler.new("Abra", 1, 10, 20, false, 0, false, nil, false)
        [entered, hp, PokeAccess::Battle.shown_hp(plain, true)]
      end
      double = BoxBattle.new(nil, true, [BoxBattler.new("Shyleon", 0), nil, BoxBattler.new("Gengar", 2)])
      probe(:whose_order) { [PokeBattle_Scene.new(double), PokeBattle_Scene.new(battle)].map { |s| texts(said { s.pbCommandMenuEx(2, []) }) } }
    end

    def marks_play
      starter = TestPoke.build(:name => "Shyleon", :species => 1021, :form => 2)
      retro = TestPoke.build(:name => "Pika", :species => 25)
      probe(:own_marks) do
        [PokeAccess::XenoverseParty.form_mark(starter), PokeAccess::XenoverseParty.form_mark(retro),
         PokeAccess::Party.panel_marks(retro), PokeAccess::Summary.header_icons(starter)]
      end
    end

    def bag_sort_play
      scene = NewBagScreen.new
      said { scene.pbStartScene(BagDouble.new(0)) }
      probe(:bag_sort) { texts(said { scene.setPocket(1, [[1, 3], [2, 1]]) }) }
      scene.pbEndScene
    end

    def trainer_play
      pk = TestPoke.build(:name => "Onix")
      pk.define_singleton_method(:ot) { "Laura" }
      pk.define_singleton_method(:otgender) { 1 }
      probe(:trainer) { PokeAccess::Summary.trainer_facts(pk)[0] }
    end

    def gift_menu_play
      $game_switches[UNLOCKMGSWITCH] = true
      probe(:gift_menu) { texts(said { NewMenu.new([NewMenu_Item.new("Pokedex"), NewMenu_Item.new("Squadra")]).open }) }
      $game_switches[UNLOCKMGSWITCH] = false
    end

    def box_change_play
      log = []
      pokemon = TestPoke.build(:name => "Onix", :level => 9, :shiny => true, :item => 1)
      $storage_steps = [lambda { |s| log.push(frame) }, lambda { |s| s.slide; log.push(frame) }, lambda { |s| s.slid(pokemon); log.push(frame) }]
      NewPokemonStorage.new
      probe(:box_change) { log + [PokeAccess::XenoverseStorage.stored_line(pokemon)] }
    end

    def compat_play
      load File.join(Harness::ROOT, "games", "xenoverse", "compat.rb")
      FontInstaller.module_eval("def self.install; :installed; end")
      probe(:compat) { FontInstaller.install }
    end

    braille_play
    name_entry_play
    storage_play
    storage_messages_play
    options_play
    learner_play
    rev_delete_play
    trainer_id_play
    dex_play
    dex_search_play
    wes_play
    gift_play
    battle_menus_play
    hook_play
    field_moves_play
    party_play
    summary_play
    controls_play
    tournament_play
    title_play
    pictures_play
    achievements_play
    credits_play
    game_modes_play
    mart_play
    mugshot_naming_play
    dungeon_guide_play
    sheet_named_mugshots_play
    lapras_naming_play
    ambient_fixture_play
    comet_play
    merchant_chest_play
    compat_play
    gender_play
    starter_play
    menu_play
    bag_play
    battle_bag_play
    fullbox_play
    badges_play
    sheet_names_play
    pokedex_page_play
    reports_play
    online_play
    online_waits_play
    team_again_play
    lobby_again_play
    battle_boxes_play
    marks_play
    bag_sort_play
    trainer_play
    gift_menu_play
    box_change_play
  RUBY

  profile "xenoverse", WORLD, PLAY

  # The game functions the profile wraps, which must be there for its readers to run.
  FUNCTIONS = %w[drawTextExH pbDrawTextPositions pbDrawOutlineText pbDisplayBrailleText pbEnterPokemonName show_MLG_Item]

  test "loads whole and binds what it declares" do
    assert_equal [[], [], [], []],
                 [played(:load_errors), played(:missing_hooks), played(:absent_functions) & FUNCTIONS, played(:unbound_hooks)]
  end

  test "the summary's pages arm the profile's capture after the core's own, so what they paint reaches its readers" do
    armed, stats, memo = played(:summary)
    assert_equal [true, true], armed
    assert_equal 1, stats.length
    refute_empty stats[0]
    assert_equal 1, memo.length
    assert memo[0].end_with?("Incontrato a Borgo Ciclamino."), memo[0]
  end

  test "Hidden Power is read with the type and power its Pokemon's IVs give, as its button and its details paint them" do
    rows, detail, fought, plain, own, normal = played(:hidden_power)
    assert_equal [["Introforza", own], ["Botta", normal]], rows
    assert detail.start_with?("Introforza. #{t(:mv_type, :t => own)}"), detail
    assert_includes detail, t(:mv_power, :p => 47)
    assert_equal 5, fought
    assert plain.start_with?("Botta. #{t(:mv_type, :t => normal)}"), plain
    assert_includes plain, t(:mv_power, :p => 40)
  end

  test "a move picked up in the summary is said once the cursor leaves it, and one pokerus mark whatever its stage" do
    assert_equal [[], [t(:sm_reorder, :name => "Introforza")], [], []], played(:move_order)
    assert_includes played(:pokerus), t(:pk_pokerus)
  end

  test "an egg's page, which paints no marks, says none" do
    assert_equal [false, nil], played(:egg_marks)
  end

  test "the party's commands follow the question the core says once, each by the button under the cursor" do
    assert_equal ["Do what with Shyleon?", "Summary", "Switch"], played(:party)
  end

  test "with the party's commands open T says the Pokemon and Ctrl+T the question with the command" do
    info, row, pokemon = played(:party_keys)
    assert_equal [pokemon, "Do what with Shyleon? Switch"], [info, row]
  end

  test "a choice of several says the key that confirms, the word at the place past the panels, and a status under its order" do
    opened, plain, chosen = played(:party_several)
    assert_equal [t(:xenoverse_named, :name => PokeAccess::KeyHints.key(:a, "Z"), :text => "Conferma")], opened
    assert_equal [], plain
    assert_equal 2, chosen.length
    assert_match(/PRIMO/, chosen[0])
    assert_includes chosen[0], PokeAccess::Party.status_word(3)
    assert_equal "Conferma", chosen[1]
  end

  test "the controls say each page's keys with the description painted beside them" do
    first, second = played(:controls)
    arrows = PokeAccess::Routes::Text.and_list([:up, :down, :left, :right].map { |b| t("btn_#{b}".to_sym) })
    assert_equal 1, first.length
    assert first[0].start_with?(t(:xenoverse_named, :name => arrows, :text => "Muoviti")), first[0]
    assert_equal 1, second.length
    assert_includes second[0], "Registro"
    refute_includes second[0], "Muoviti"
  end

  test "the tournament's bracket says the pairs still in and the trainers out as a list" do
    line, player = played(:tournament)
    out = t(:xenoverse_bracket_out, :list => t(:list_and, :rest => "Bea", :last => "Cid"))
    assert_equal [PokeAccess.sentences([t(:xenoverse_bracket), t(:xenoverse_versus, :a => player, :b => "Ana"), out])], line
  end

  test "a picture that is all words is said as it is written, and one drawn for each language by the one shown" do
    assert_equal [["Strofa"], ["WANTED. Dead or alive. Negarg Moor. 100.000$"], ["WANTED. Dead or alive. Gunther Moor. 100.000$"],
                  ["Xenoverse. Per Aspera Ad Astra"], ["Isola Shinobi"], ["Shinobi Island"]], played(:pictures)
  end

  test "the picture of an item says what it shows and the key it waits for, and nothing where a message says the item" do
    (wes, scroll, named), brief, hint = played(:item_pictures)
    assert_equal [[t(:xenoverse_pic_wes), false], [hint, false]], wes
    assert_equal [[hint, false]], scroll
    assert_equal [[], []], [named, brief]
  end

  test "an achievement's notice is said queued as it is painted, one kept back only once it shows" do
    shown, kept, later, value = played(:achievements)
    assert_equal [["Medaglia Zucchero. 3/10", false]], shown
    assert_empty kept
    assert_equal [["Spaziotempo. Completato!", false]], later
    assert_equal :shown, value, "the game's own call answers what it did"
  end

  test "the credits read their roll queued and stop what is left of it for the farewell, or for the end without one" do
    spoken, frames, ended, cut = played(:credits)
    roll = "Created by: Starkey. \"Pokémon Essentials\" was created by: Marin, KleinStudio."
    assert_equal [[roll, false], ["Grazie di aver giocato!", false]], spoken
    assert_equal [0, 1, 1], frames, "the roll is let be until the farewell shows, which is said once"
    assert_equal [1, 2], [ended, cut], "the end stops a roll still being read, and no farewell"
  end

  test "the title says its prompt over the game's own style only" do
    shown, other, prompt = played(:title)
    assert_equal [[prompt], []], [shown, other]
  end

  test "the game modes say the selected mode's label and the rules painted for it" do
    assert_equal [[PokeAccess.sentences(["Classica", "Regole 0"])], [PokeAccess.sentences(["Moderna", "Regole 1"])]],
                 played(:game_modes)
  end

  test "the shop's buy grid says each item with its price and place, the money only the first time" do
    first, second = played(:mart)
    assert first.start_with?(t(:mart_item, :name => "Pozione", :price => "300")), first
    assert first.end_with?(t(:tc_money, :n => 3000)), first
    assert second.start_with?(t(:mart_item, :name => "Antidoto", :price => "300")), second
    refute_includes second, t(:tc_money, :n => 3000)
  end

  test "Darkhole Island and the wreck name only the actual Lapras on its active page" do
    injured, recovered, riding, authored, wreck, hidden, other_map, other_event, renamed = played(:lapras_naming)
    injured_label = t(:xenoverse_lapras_injured)
    recovered_label = t(:xenoverse_lapras_recovered)
    assert_equal [injured_label, recovered_label, recovered_label], [injured, recovered, wreck]
    [riding, hidden, other_map, other_event].each { |name| refute_includes [injured_label, recovered_label], name }
    assert_equal ["Ferry Lapras", "Ferry Lapras"], [authored, renamed]
  end

  test "the dungeon guide uses the game-translated name and preserves authored names and portrait guards" do
    assert_equal ["Ropert", "Cave escort", "other hiker", "Funesto"], played(:dungeon_guide)
  end

  test "an active literal mugshot continues across event script lines and keeps the name and portrait guards" do
    assert_equal ["Professor Aster", "Professor Aster", "Aster", "Other", "Guide"], played(:mugshot_naming)
  end

  test "ambient fireplaces and torches are objects with their spoken or authored names" do
    fireplace, torch, named, talking, autorun = played(:ambient_fixtures)
    assert_equal [t(:xenoverse_fireplace), :all, :objects], fireplace
    assert_equal [t(:xenoverse_torch), :all, :objects], torch
    assert_equal ["Lodge hearth", :all, :objects], named
    assert_equal [fireplace] * 2, [talking, autorun]
  end

  test "files the S.S. Comet's bin with the objects on both pages, and its locked doors with the exits until they open" do
    bin = [t(:loc_sign_bin), :all, :objects]
    door = [t(:loc_sign_locked), :all, :exits]
    assert_equal [[bin, bin], [t(:loc_sign_bin), :all, :signs], [door, :objects, door], [:all, :exits], [false] * 5,
                  [door, :objects]],
                 played(:comet)
  end

  test "a merchant's chest is a chest among the objects, closed until its merchant is beaten, and never says its reward" do
    filed, others = played(:merchant_chest)
    closed = ["#{t(:loc_chest)}, #{t(:loc_container_closed)}", :all, :objects, :objects]
    opened = ["#{t(:loc_chest)}, #{t(:loc_container_open)}", :all, :objects, :objects]
    assert_equal [closed, opened, closed, opened], filed
    assert_equal [false, false], others
  end

  test "a sheet-named character uses its own live translated mugshot, but for a service and other authored names" do
    assert_equal ["Captain", "Emil", "Elliot", "Ferry guide", t(:xv_sailor), "Capitano", "Merchant", "Mom"],
                 played(:sheet_named_mugshots)
  end

  test "the preload script turns the font installer the game defines later into a no-op" do
    assert_nil played(:compat)
  end

  test "the boy/girl choice says the painted question first, then each picture's word" do
    opened, moved = played(:gender)
    assert_equal [PokeAccess.sentences(["Is it a boy or a girl?", t(:gsel_boy)])], opened
    assert_equal [t(:gsel_girl)], moved
  end

  test "the starter choice names each Pokemon, says the place past the third, and the painted question with its answer" do
    first, past, back, asked = played(:starter)
    assert_equal 1, first.length
    assert_match(/\AShyleon/, first[0])
    assert_equal [t(:xenoverse_starter_edge)], past
    assert_equal 1, back.length
    assert_match(/\AShulong/, back[0])
    assert_equal [PokeAccess.sentences(["Vuoi scegliere Shulong?", "Si"])], asked
  end

  test "the pause menu says each item's label" do
    assert_equal ["Pokedex", "Squadra"], played(:menu)
  end

  test "the bag says the pocket and the painted item name, an empty pocket, and the painted quantity" do
    opened, empty, quantity, opened_details, empty_details, closed_details = played(:bag)
    assert_equal 1, opened.length
    assert opened[0].start_with?(t(:bag_pocket, :name => "Strumenti")), opened[0]
    assert_includes opened[0], t(:bag_item, :name => "Pozione", :qty => 3)
    assert_equal [PokeAccess.sentences([t(:bag_pocket, :name => "Medicine"), t(:xenoverse_bag_empty)])], empty
    assert_includes quantity, t(:xenoverse_quantity, :n => 5)
    keys = PokeAccess.sentences([t(:xenoverse_bag_pocket_controls, :previous => "Q", :next => "W"), "Z: Order", "Alt: Sort"])
    assert_includes opened_details, t(:bag_item, :name => "Pozione", :qty => 3)
    assert opened_details.end_with?(keys), opened_details
    assert_equal PokeAccess.sentences([t(:xenoverse_bag_empty), keys]), empty_details
    refute_includes opened[0], keys
    refute_includes empty[0], keys
    assert_nil closed_details, "the bag closed on an item leaves neither its row nor its pocket keys on the info key"
  end

  test "the battle bag says the pocket's name and page before its first row" do
    line = played(:battle_bag)
    assert_equal 1, line.length
    assert line[0].start_with?(t(:xenoverse_bag_page, :name => "Medicine", :n => 1, :tot => 2)), line[0]
  end

  test "the message box says the visible portrait's name before its rows" do
    line = played(:fullbox)
    assert_equal 1, line.length
    assert_includes line[0], t(:xenoverse_named, :name => "Rem", :text => "Ciao! Come stai?")
  end

  test "a line two portraits lit at once speak is led by both names, and not by the one in the dark" do
    pair = t(:list_and, :rest => "Mun", :last => "Min")
    assert_equal [t(:xenoverse_named, :name => pair, :text => "E ora togliti dai piedi!!")], played(:fullbox_pair)
  end

  test "the braille box says its text as a line of dialogue" do
    assert_includes played(:braille), t(:xenoverse_braille, :text => "Cerca la luce")
  end

  test "the game's own naming screen is read by the core's keyboard reader: the question first" do
    said = played(:name_entry)
    refute_empty said
    assert_includes said.join(" "), "Il tuo nome?"
  end

  test "the PC says the box and its slot, a party slot, the held Pokemon, a place to drop it, the actions and the marks" do
    opened, empty, party, holding, drop, actions, marks, next_mark = played(:storage)
    assert_equal 1, opened.length
    assert opened[0].start_with?("Box 1"), opened[0]
    assert opened[0].end_with?(t(:pc_empty) + t(:pc_pos, :row => 1, :col => 1)), opened[0]
    assert_equal [t(:pc_empty) + t(:pc_pos, :row => 2, :col => 2)], empty
    team = t(:list_entry, :name => t(:pc_team), :n => 1, :tot => 6)
    assert_equal [t(:xenoverse_pc_party, :slot => t(:pc_slot, :name => "Shyleon", :level => 7), :entry => team)], party
    assert_equal [t(:xenoverse_pc_party, :slot => t(:xenoverse_holding, :name => "Shyleon"), :entry => team)], holding
    assert_equal [t(:pc_place, :held => "Shyleon") + t(:pc_pos, :row => 1, :col => 2)], drop
    bar = t(:xenoverse_pc_bar, :name => "Shyleon", :level => "Lv. 7")
    assert_equal [PokeAccess.sentences([bar, t(:list_entry, :name => "Summary", :n => 2, :tot => 5)])], actions
    circle = t(:xenoverse_mark, :name => t(:mk_circle), :state => t(:mk_off))
    assert_equal [PokeAccess.sentences(["Markings", circle])], marks
    assert_equal [t(:xenoverse_mark, :name => t(:mk_triangle), :state => t(:mk_on))], next_mark
  end

  test "the PC keeps quiet while a message is shown over it, and says the action again once an item is taken or given" do
    over, (opened, taken, given) = played(:storage_messages)
    item = t(:list_entry, :name => "Item", :n => 3, :tot => 5)
    bar = t(:xenoverse_pc_bar, :name => "Shyleon", :level => "Lv. 7")
    line = PokeAccess.sentences([bar, t(:mk_list, :list => t(:mk_triangle)), item])
    assert_equal [[], []], over
    assert_equal [[line], [line], [item]], [opened, taken, given]
  end

  test "a command list of the PC leaves T on the Pokemon acted on, its question and the command on Ctrl+T" do
    info, row = played(:pc_keys)
    assert info.start_with?(t(:xenoverse_pc_bar, :name => "Shyleon", :level => "Lv. 7")), info
    refute_includes info, "Item"
    assert_equal "What to do with Potion? #{t(:list_entry, :name => "Take", :n => 1, :tot => 3)}", row
  end

  test "the PC's marks leave T on the Pokemon, the question and the mark on Ctrl+T" do
    info, row = played(:mark_keys)
    assert info.start_with?(t(:xenoverse_pc_bar, :name => "Shyleon", :level => "Lv. 7")), info
    assert_equal PokeAccess.sentences(["Markings", t(:xenoverse_mark, :name => t(:mk_triangle), :state => t(:mk_on))]), row
  end

  test "the bag's commands leave T on the item, their question and the command on Ctrl+T, and give the row back" do
    info, row, item, after, row_back = played(:bag_keys)
    assert_equal [item, "Pozione? Getta", item, true], [info, row, after, row_back]
  end

  test "the options say the painted title first, then each row's name and value as either changes" do
    opened, changed, row = played(:options)
    entry = lambda { |name, value, n| t(:list_entry, :name => t(:xenoverse_named, :name => name, :text => value), :n => n, :tot => 2) }
    assert_equal 1, opened.length
    assert opened[0].start_with?(PokeAccess.sentences(["Settings", entry.call("Velocità testo", "Medio", 1)])), opened[0]
    assert_equal [entry.call("Velocità testo", "Veloce", 1)], changed
    assert_equal [entry.call("Scena lotta", "On", 2)], row
  end

  test "says the character Del takes from a name, and nothing with none left" do
    assert_equal [[t(:te_deleted_char, :c => "A"), true]], played(:rev_delete)
  end

  test "the original trainer's ID is said as painted, with no zeros before it, and unknown for a Pokemon on loan" do
    own, loaned = played(:trainer_id)
    assert_includes own, t(:sum_id, :id => "1234")
    assert_includes loaned, t(:sum_id, :id => PokeAccess::DexEntry.unknown_marks("?????"))
  end

  test "the move relearner says its question before the first move, and its Yes/No by the bouncing button after the core's question" do
    first, second, confirm, details, whole = played(:learner)
    assert_equal 1, first.length
    assert first[0].start_with?("Teach which move to Shyleon?. ") || first[0].start_with?("Teach which move to Shyleon? "), first[0]
    assert_equal 1, second.length
    refute_includes second[0], "Teach which move"
    assert_equal ["Teach Pound?", "Sì", "No"], confirm
    assert_match(/\bPP\b/, whole)
    [first[0], second[0], details].each { |line| refute_match(/\bPP\b/, line) }
  end

  test "the Pokedex search says a word for a dash and that Reset emptied it, and an uncaught page a word for its question marks" do
    field, reset, choice = played(:dex_search)
    assert_equal [t(:xenoverse_named, :name => "Type 1", :text => t(:sum_none))], field
    assert_equal [t(:xenoverse_dex_reset)], reset
    assert_equal [t(:list_entry, :name => t(:sum_none), :n => 1, :tot => 2)], choice
    page = played(:dex_uncaught)
    assert_equal 1, page.length
    refute_includes page[0], "?"
    assert_includes page[0], t(:xenoverse_named, :name => "Height", :text => t(:dex_unknown))
  end

  test "the Pokedex search says its field again after a choice, the same value too, and after it finds none" do
    line = lambda { |value| [t(:xenoverse_named, :name => "Type 1", :text => value)] }
    assert_equal [line.call(t(:sum_none)), line.call("Fire"), line.call("Fire"), []], played(:dex_search_again)
    assert_equal [[], [], line.call(t(:sum_none))], played(:dex_search_limits), "not over the second of two questions in a row"
  end

  test "PokéWES says its app again as the Pokédex, the gems, the map or the achievements close over it" do
    app = lambda { |name, n| [t(:list_entry, :name => name, :n => n, :tot => 4)] }
    assert_equal [app.call("PokéDex", 1), app.call("PokéDex", 1), app.call("Funzioni MN", 2), app.call("Funzioni MN", 2),
                  app.call("Mappa", 3), app.call("Mappa", 3), app.call("Obiettivi", 4), app.call("Obiettivi", 4), []], played(:wes)
  end

  test "a gem not won yet is unavailable and no more, and one won is said again after a message until the screen goes dark" do
    missing, won, refused, dark = played(:gems)
    assert_equal [t(:list_entry, :name => t(:opt_unavailable), :n => 1, :tot => 5)], missing
    assert_equal ["#{t(:list_entry, :name => "Ikarium N", :n => 2, :tot => 5)}. Il potente Scaleon."], won
    assert_equal [won, []], [refused, dark]
  end

  test "the gifts' menu says its button again after a code, and the pause menu its item once the gifts close" do
    opened, asked, still, paused, closed = played(:gifts)
    line = "Get a Mystery Gift. Enter your code and get your Mystery Gift."
    assert_equal [[line], [line], [], ["Pokedex"], []], [opened, asked, still, paused, closed]
  end

  test "the battle's command row says the label outlined for each place, and the Mega button each state it takes" do
    assert_equal [["LOTTA"], [], ["FUGGI"]], played(:command_row)
    assert_equal [[t(:bt_mega_on)], [t(:bt_mega_off)]], played(:mega_button)
  end

  test "the Pokedex grid names a seen Pokemon with caught or seen, and an unseen one as unknown" do
    opened, unseen, seen = played(:dex)
    assert_equal 1, opened.length
    assert opened[0].start_with?(t(:dex_region_counts, :name => "Pokédex di Eldiw", :seen => "2", :owned => "1")), opened[0]
    assert_includes opened[0], t(:dex_caught)
    assert_equal [t(:list_entry, :name => t(:dex_unknown), :n => 2, :tot => 3)], unseen
    assert_equal 1, seen.length
    assert seen[0].end_with?(", 3 de 3, " + t(:dex_seen)) || seen[0].end_with?(t(:dex_seen)), seen[0]
  end

  test "the treasure hook says its lane, each row that comes into sight, what lies ahead in a new lane, and the hits" do
    opened, row, moved, hit = played(:hook)
    assert_equal 1, opened.length
    assert opened[0].start_with?(t(:xenoverse_hook_start, :n => 3)), opened[0]
    assert_equal [t(:xenoverse_named, :name => t(:xenoverse_hook_rock), :text => "1, 2")], row
    assert_equal [t(:xenoverse_named, :name => t(:xenoverse_hook_lane, :n => 2), :text => t(:xenoverse_hook_rock))], moved
    assert_equal [t(:xenoverse_hook_hits, :n => 1)], hit
  end

  test "Cut goes by the Kaiserium N gem's switch, Surf by its gem and the fifth badge, Rock Smash by its own gem" do
    before, after, smash, no_badge, badge = played(:field_moves)
    assert_equal [false, true], [before, after]
    assert_equal false, smash
    assert_equal [false, true], [no_badge, badge]
  end

  test "the badges count the pictures shown and never read the cursor past either end" do
    at_first, past_end, at_second, before_first = played(:badges)
    entry = t(:list_entry, :name => "Medaglia Radice", :n => 1, :tot => 2)
    assert_equal [PokeAccess.sentences([t(:tr_badges, :n => 2), entry])], at_first
    assert_equal [], past_end
    assert_equal [t(:tr_badges, :n => 2)], at_second
    assert_equal [], before_first
  end

  test "a sheet is said by the game's class, character or species, or by the mod's word, never by its Italian file name" do
    names, categories = played(:sheet_names).transpose
    assert_equal ["Hiker", t(:xv_door), t(:xv_little_boy), "Silvia", "Gengar", "Vecchio stregato", t(:xv_floating_rock),
                  t(:xv_eye_symbol), t(:xv_gym_guide), t(:msg_speaker_unknown), "Emil"], names[0, 11]
    refute_equal "Emil", names[11]
    assert_equal [:people, :objects, :people], categories[0, 3]
    assert_equal [:objects, :objects], categories[6, 2]
  end

  test "the player's own sheets are the player's character, whatever their sex, and the rival's keep the rival's name" do
    assert_equal ["Personaje del jugador"] * 10, played(:players_doubles)
    assert_equal %w[Kay Alice], played(:rivals)
  end

  test "someone whose page opens hiding their name is unknown, though the page names them later or their sheet tells" do
    hidden = played(:hidden_speakers)
    assert_equal [t(:msg_speaker_unknown)] * 4, hidden[0, 4]
    refute_match(/Dimension/, hidden[4].to_s)
    assert_equal ["Silvia", "Team Dimension"], hidden[5, 2]
  end

  test "a silhouette, a hole, a screen and the dancing A and B are said by what they show" do
    assert_equal ["Silueta"] * 4 + ["Agujero", "Pantalla", "A", "B"], played(:drawn_sheets)
  end

  test "an event with no sprite is named by the one who speaks there, a grunt by their class, a braille wall or an object" do
    speaker, grunt, braille, item = played(:unseen_names)
    assert_equal ["Emil", t(:xv_braille), t(:loc_object)], [speaker, braille, item]
    assert_equal "Team Dimension", grunt
  end

  test "a machine's box says its item while closed and a chest once open; a ninja's box is one more chest and a bin a bin" do
    closed = "#{t(:loc_chest)}, #{t(:loc_container_closed)}"
    assert_equal ["#{t(:loc_object_named, :name => "Repel")}, #{t(:loc_object_closed)}",
                  "#{t(:loc_chest)}, #{t(:loc_container_open)}", closed, t(:loc_sign_bin)], played(:chests)
    assert_equal t(:xv_bulb, :letter => "P"), played(:bulb)
  end

  test "a breakable rock that says it is hard is one all the same, and the routes break it with the Perseum gem" do
    assert_equal [t(:loc_rock_smash), :PERSEUMN], played(:hard_rock)
  end

  test "a Pokédex page says its number and name, version, types and whole description, and the habitat by day and by night" do
    first, turned, day, night, closed = played(:dex_page)
    assert first[0].start_with?("012 Pikachu. #{t(:xenoverse_dex_form, :n => 1, :tot => 2)}. Topo Pokémon"), first[0]
    assert_includes first[0], "Tipo1, Tipo2"
    assert_includes first[0], "Accumula elettricità."
    assert_includes first[0], "S: Show Shiny"
    assert_includes first[0], "Z: Habitat"
    assert_includes turned[0], "#{t(:pk_shiny)}, #{t(:xenoverse_dex_form, :n => 2, :tot => 2)}"
    assert_includes turned[0], "Tipo3, Tipo2"
    assert_equal ["#{t(:xenoverse_habitat_day)}. placeBorgo Ciclamino"], day
    assert_equal ["#{t(:xenoverse_habitat_night)}. Unknown"], night
    assert closed[0].start_with?("012 Pikachu"), closed[0]
  end

  test "the diary says its title and pages found and describes a page's drawing; the crafting table its item and materials" do
    assert_equal [["Diario di ??? Pagine Raccolte: 1"], [t(:xenoverse_diary_3)]], played(:reports)
    opened, moving, moved, create, leave = played(:crafting)
    assert_equal ["#{t(:list_entry, :name => "Repel", :n => 1, :tot => 2)}. 1/1, Bacca. 0/1, Pietra"], opened.map { |l| l.gsub(/ +,\s+/, ", ") }
    assert_equal [], moving
    assert moved[0].start_with?(t(:list_entry, :name => "Caramelo Raro", :n => 2, :tot => 2)), moved[0]
    assert_equal [["Crea"], ["Esci"]], [create, leave]
  end

  test "the online lobby says its players with their state, its buttons and the server's message each time it appears" do
    player, button, back, avatar, message, same, cleared, again, next_lobby = played(:lobby)
    line = t(:xenoverse_lobby_player, :id => "00012", :name => "Bea", :status => t(:xenoverse_lobby_trading))
    assert_equal [t(:list_entry, :name => line, :n => 2, :tot => 2)], player
    assert_equal player, back
    assert_equal [t(:list_entry, :name => "Battle", :n => 2, :tot => 5)], button
    assert_equal [t(:list_entry, :name => t(:xenoverse_lobby_avatar), :n => 1, :tot => 5)], avatar
    assert_equal [["Evento!"], [], [], ["Evento!"], ["Evento!"]], [message, same, cleared, again, next_lobby]
  end

  test "the online team picker says each Pokémon, its place once chosen, who cannot enter and the rival's team" do
    first, chosen, banned, rival = played(:team)
    assert_includes first[0], t(:xenoverse_team_count, :n => 0, :tot => 3)
    assert_includes chosen[0], t(:xenoverse_team_chosen, :n => 1)
    assert_includes chosen[0], t(:xenoverse_team_count, :n => 1, :tot => 3)
    assert_match(/\AGengar.*VIETATO, 2 de 2/, banned[0])
    refute_match(/PS|HP|no disponible/, banned[0])
    assert_match(/PS/, first[0])
    assert rival[0].start_with?("Rem: "), rival[0]
    assert first[0].start_with?("Pick your Pokémons. "), first[0]
    assert_includes first[0], t(:xenoverse_named, :name => PokeAccess::KeyHints.key(:a, "Z"), :text => "Confirm")
    assert first[0].end_with?(t(:xenoverse_named, :name => "F5", :text => t(:xenoverse_team_rival))), first[0]
  end

  test "the lobby says where its cursor stands as it opens and after F5, and whose team its top bar shows" do
    first, status, refreshed, back, partner = played(:lobby_list)
    ana = t(:list_entry, :name => t(:xenoverse_lobby_player, :id => "00007", :name => "Ana", :status => t(:xenoverse_lobby_waiting)), :n => 1, :tot => 2)
    assert_equal [], first
    assert_equal ["Choose a partner.", ana, t(:xenoverse_lobby_help, :key => "F5")], status
    assert_equal [ana], refreshed
    assert_equal ["Choose a partner.", ana], back
    assert_equal 1, partner.length
    assert_match(/\ARem: .+, Egg\z/, partner[0])
  end

  test "the lobby's settings say each button over its note, the background in sight, the music's place and the code spelled" do
    first, shown, turned, last, music, code, after = played(:lobby_settings)
    assert_equal [t(:list_entry, :name => "Battle Background", :n => 1, :tot => 5), "Pick a battle background for your battles."], first
    assert_equal [t(:list_entry, :name => "Online", :n => 1, :tot => 3)], shown
    assert_equal [t(:list_entry, :name => "Campus", :n => 3, :tot => 3)], turned
    assert_equal [t(:list_entry, :name => "Use Rental Team", :n => 5, :tot => 5), "Using Rental Team: Yes"], last
    assert_equal [t(:list_pos, :i => 2, :n => 2)], music
    assert_equal t(:xenoverse_spelled, :text => "A, 7, x"), code[1]
    assert_equal ["Using Rental Team: Yes"], after
  end

  test "the team picker says its panel again after its commands, a message or a question left unanswered, never over one" do
    over, log = played(:team_again)
    closed, carried, told, refused, confirmed = log
    assert_match(/\AShyleon/, closed[0])
    assert_equal [[], [closed] * 4, []], [over.flatten, [closed, carried, told, refused], confirmed]
  end

  test "the lobby says where its cursor stands after a question that leaves it there, and a setting its button" do
    ana = [t(:list_entry, :name => t(:xenoverse_lobby_player, :id => "00007", :name => "Ana", :status => t(:xenoverse_lobby_waiting)), :n => 1, :tot => 1)]
    battle = t(:list_entry, :name => "Battle", :n => 2, :tot => 5)
    quiet, asked, still, moved, skipped, searching = played(:lobby_again)
    assert_equal [[], ana[0], [], [battle], battle], [quiet, asked.last, still, moved, skipped.last]
    assert_equal ["Matchmaking..."], searching
    (note, shown, hidden, beach, refused, taken, left, none, no_code, closing), after = played(:lobby_settings_again)
    setting = PokeAccess.sentences([note[0], note[1]])
    assert_equal [t(:list_entry, :name => "Online", :n => 1, :tot => 3)], shown
    assert_equal [setting, setting, setting, setting, []], [hidden.last, left.last, none.last, no_code.last, closing]
    second = [t(:list_entry, :name => "Beach", :n => 2, :tot => 3)]
    assert_equal [second, second, []], [beach.last(1), refused, taken], "said again as it is not taken, not once it is"
    assert_equal battle, after
  end

  test "a line whose dots move while the online play waits is said once, in the lobby and in a battle that waits long" do
    assert_equal ["Waiting for Rem"], played(:lobby_dots)
    assert_equal [["Waiting for the other player"], ["Waiting"], []], played(:battle_waits)
  end

  test "a boss's HP is said by the bar in front and the bars left, and its box's caught ball and golden name as marks" do
    entered, hp, plain = played(:boss_box)
    assert_equal [t(:bt_marks_entry, :name => "Raikou", :marks => [t(:dex_caught), t(:pk_shiny)].join(", "))], entered
    bar = lambda { |pct, left| t(:xenoverse_boss_hp, :hp => t(:bt_hp_pct, :n => pct), :n => left) }
    assert_equal [bar.call(100, 3), bar.call(50, 2), bar.call(100, 1), bar.call(1, 0), bar.call(0, 0),
                  bar.call(1, 0), bar.call(100, 3)], hp
    assert_equal t(:bt_hp_pct, :n => 50), plain
  end

  test "a double battle says whose order is asked, and a single one nothing" do
    assert_equal [["Gengar"], []], played(:whose_order)
  end

  test "the Retro mark and a starter's form mark are said where the party and the summary draw them" do
    form, none, panel, header = played(:own_marks)
    assert_equal [t(:xenoverse_form_2), nil, [t(:xenoverse_retro)]], [form, none, panel]
    assert_includes header, t(:xenoverse_form_2)
  end

  test "sorting a pocket says so though its row is the same, and the menu names the gift's key once" do
    assert played(:bag_sort)[0].start_with?(t(:xenoverse_sorted)), played(:bag_sort)[0]
    first, second = played(:gift_menu)
    assert_equal ["Pokedex. S: #{t(:xenoverse_gift)}", "Squadra"], [first, second]
  end

  test "the summary says the original trainer without a sex, as its first page paints the name in one colour" do
    assert_equal t(:sum_ot, :name => "Laura"), played(:trainer)
  end

  test "the PC says the box L and R bring once it has settled, and the star and item of a stored Pokémon" do
    _opened, sliding, slid, line = played(:box_change)
    assert_equal [], sliding
    assert slid[0].start_with?("Box 2. Onix"), slid[0]
    assert_includes line, t(:pk_shiny)
    assert_includes line, t(:pty_item)
  end
end
