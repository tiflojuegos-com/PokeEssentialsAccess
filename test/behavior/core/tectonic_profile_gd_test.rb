# The Pokémon Tectonic profile loaded whole, over doubles shaped as its Chasm scripts: the tiling cards menus, the
# battle's command buttons, fight outcomes and stat steps, the scrolling text pages, the Style Points screen, the move
# tutors' list, the circuit board, the MasterDex rows, pages, matchups and cursors, the item text screens, the healing
# display, its field rules, event names, avatars' bars, Battle Info's table, Voltorb Flip for points and the quest log.
# In a process of its own, since its overrides would reach every other test here.
class TectonicProfileGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # The tiling cards menu down to what its reader reads: the cards, the index promptButtons keeps, the greying.
    class TilingCardsMenu_Scene
      attr_accessor :index
      def initialize(cards, idle = [])
        @cardButtons = cards
        @idle = idle
        @buttonSelectionIndex = 0
      end
      def move(i); @buttonSelectionIndex = i; end
      def buttonActive?(id); !@idle.include?(id); end
      def promptButtons; nil; end
      def pressButton(_i); yield if block_given?; false; end
    end
    class TilingCardsPauseMenu_Scene < TilingCardsMenu_Scene; end

    # v19 has no Battle::Scene, by whose absence the core knows its battle scene.
    Battle.send(:remove_const, :Scene)

    # Chasm Battle's command buttons: the picture rows of each mode.
    class CommandMenuDisplay
      MODES = [[0, 8, 2, 1, 11, 3], [0, 8, 12, 1, 11, 9], [0, 8, 2, 1, 11, 4], [5, 7, 2, 6, 11, 3], [0, 8, 2, 1, 11, 3],
               [0, 8, 12, 1, 11, 10]]
      def setTexts(v); v; end
      def setIndexAndMode(i, m); [i, m]; end
    end
    class FightMenuDisplay; def toggleExtraInfo; nil; end; end
    class PokeBattle_Scene
      def pbShowPokemonAbilitySplash(*a); nil; end
      def pbShowTribeSplash(*a); nil; end
      def updateTurnCountReminder(*a); nil; end
      def setAvatarTargetReticleOnIndex(*a); nil; end
      def pbChooseTarget(*_a); PokeAccess::Battle.doubles?(Object.new); end
      def pbCommandMenu(index, _first); pbCommandMenuEx(index, ["", "Fight", "Dex", "Ball", "Pokémon", "Info", "Run"], 0); end
      def pbCommandMenuEx(_index, texts, mode = 0)
        window = CommandMenuDisplay.new
        window.setTexts(texts)
        window.setIndexAndMode(0, mode)
      end
      def pbHPChanged(_battler, _old, _anim = false); nil; end

      # Both animations read the number to float over each battler and leave it at 0.
      def pbDamageAnimation(battler, _effectiveness = 0, _fast = false); battler.damageState.displayedDamage = 0; end
      def pbHitAndHPLossAnimation(targets, _fast = false); targets.each { |t| t[0].damageState.displayedDamage = 0 }; end
    end
    class PokeBattle_Battle
      def pbExtraAttackPhase; yield; end
    end
    class BattleInfoDisplay; def refresh; nil; end; end
    Predictor = Struct.new(:effectiveness, :power) do
      def initialize(*a); super; @effectiveness = a[0]; @basePower = a[1]; end
    end
    Foe = Struct.new(:name, :moveOutcomePredictor)
    class TecBattler
      def initialize(foes); @foes = foes; end
      def eachOpposing; @foes.each { |f| yield f }; end
    end

    # The scrolling pages: the lines, the offset, the checkboxes beside each entry, and the title drawPage paints.
    class AchievementsListScene
      def initialize(lines, boxes); @displayText = lines; @checkboxesHeights = boxes; @offset = 0; @linesToShow = 2; end
      def scroll(o); @offset = o; drawPage; end
      def drawPage
        drawFormattedTextEx(nil, 32, 4, 512, "<outln2>Achievements: Main Story</outln2>")
        drawFormattedTextEx(nil, 422, 4, 512, "[1/2]")
        @displayText[@offset, @linesToShow + 1].each_with_index { |l, i| drawFormattedTextEx(nil, 36, 58 + 30 * i, 450, l) }
      end
      def pbEndScene; nil; end
    end
    class TribalBonusScene < AchievementsListScene; end
    class CollectionRewardsListScene < AchievementsListScene; end

    # The Style Points screen: its index, the Pokemon's points and the rows drawNameAndStats paints.
    class StyleValueScene
      attr_accessor :index
      def initialize(pk); @pokemon = pk; @index = 0; end
      def pbEndScene; nil; end
      def drawNameAndStats
        ev = @pokemon.ev
        pbDrawTextPositions(nil, [["Adjust Pikachu's Style", 256, 0], ["Style Points", 98, 52], ["HP", 98, 92],
                                  [ev[:HP].to_s, 218, 92],
                                  ["Attack", 98, 124], [ev[:ATTACK].to_s, 218, 124], ["Final Stats", 298, 52],
                                  ["HP", 298, 92], ["150", 430, 92], ["Attack", 298, 124], [(85 + ev[:ATTACK]).to_s, 430, 124],
                                  ["Defense", 98, 156], ["0", 218, 156], ["EHP", 458, 52], ["Defense", 298, 156],
                                  ["80", 430, 156], ["120", 458, 156],
                                  ["Pool", 200, 298], [(50 - ev.values.inject(0) { |a, b| a + b }).to_s, 200, 338],
                                  ["Style", 298, 298], [ev[:ATTACK] > 10 ? "Aggressive" : "Balanced", 298, 338]])
      end
    end
    StylePk = Struct.new(:ev)

    # The move tutors' list: three tabs of move ids and the command window's index.
    class MoveLearner_Scene
      def initialize(moves); @moves = moves; @tabSelected = 0; @sprites = { "commands" => Struct.new(:index).new(0) }; end
      def at(tab, i); @tabSelected = tab; @sprites["commands"].index = i; pbDrawMoveList; end
      def pbDrawMoveList; nil; end
      def pbEndScene; nil; end
    end
    # The MoveDex's list, redrawn as its own loops redraw it: on a move of the cursor, and as an entry, the search grid
    # or a search ends. The grid's block answers each search it runs: the list it finds, or nil for one that finds none.
    class MoveDex_Scene
      def initialize(ids); @moveList = ids.map { |i| { :move => i } }; @scroll = 0; end
      def pbRefresh; nil; end
      def at(row); @scroll = row; pbRefresh; end
      def leave; at(-1); end
      def entry; @scroll = yield(@scroll); pbRefresh; end
      def results(ids); @moveList = ids.map { |i| { :move => i } }; @scroll = 0; @searchResults = true; end
      def updateSearchCursor(_i); nil; end
      def acceptSearchResults2
        found = yield
        results(found) if found
        found ? true : false
      end
      def pbDexSearch
        updateSearchCursor(0)
        nil until acceptSearchResults2 { yield }
        pbRefresh
      end
      def pbEndScene; nil; end
    end

    # An entry's pages and the loops that scroll its learners and its details, a key a frame, over thirteen details of
    # which ten show at a time; Back returns each to the top and repaints as its loop ends.
    class MoveDex_Entry_Scene
      attr_accessor :keys
      def initialize(page = 1)
        @currentSpeciesList = [[[:BULBASAUR, 12], [:ODDISH, 0]], [[:PIKACHU, 20]]]
        @partyPokemonSpecies = [:PIKACHU]
        @ownedPokemonSpecies = [:ODDISH]
        @moveDetailsText = (1..13).map { |i| "<u>Line</u> #{i}" }
        @detailLinesToShow = 9
        @index = 0
        @page = page
        @scroll = 0
        @columnSelected = 0
      end
      def drawPage(_p = nil)
        rows = [["BY LEVEL", 10, 4], ["Bulbasaur", 30, 60]]
        rows = @moveDetailsText[@scroll..@scroll + 9].each_with_index.map { |l, i| [l, 36, 60 + 30 * i] } if @page == 4
        pbDrawTextPositions(nil, rows)
      end
      def scrolling
        @scroll = 0
        loop do
          Input.update
          key = @keys.shift || :back
          if key == :back
            @scroll = 0
            drawPage
            break
          end
          yield key
          drawPage
        end
      end
      def pbScrollSpeciesList
        @columnSelected = 0
        scrolling { |c, r| @columnSelected = c; @scroll = r }
      end
      def pbScrollDetailsList; scrolling { |top| @scroll = top }; end
      def pbEndScene; nil; end
    end
    class PokemonPokedex_Scene
      def pbDexSearch; nil; end
      def updateSearch2Cursor(_i); nil; end
      def acceptSearchResults2; yield; end
    end
    module System; def self.show_settings; :open; end; end

    # The DexNav down to its loop: the icons by encounter group, a key a frame, and the command menu, whose answer opens
    # the MasterDex, stars the species or searches for it, which leaves the search's window over the map.
    DexIcon = Struct.new(:species, :form)
    class NewDexNav
      attr_accessor :keys
      def initialize(groups, labels)
        @pkmnsprites = groups
        @encounterlabels = labels
        @encounterTypesCompletion = {}
        labels.each { |l| @encounterTypesCompletion[l] = false }
        @navigationRow = 0
        @navigationColumn = 0
      end
      def updateNavArrow; nil; end
      def frames(n); n.times { Input.update }; end
      def openMainDexNavScreen(_groups)
        loop do
          Input.update
          updateNavArrow
          key = @keys.shift
          return if key.nil?
          @navigationColumn += 1 if key == :right
          next unless key == :use
          command = pbMessage("Do what with this species?")
          icon = @pkmnsprites[@navigationRow][@navigationColumn]
          $PokemonGlobal.starred.push(icon.species) if command == :star
          pbFadeOutIn { frames(3) } if command == :masterdex
          next unless command == :search
          pbMessage("Oh!")
          frames(3)
          $PokemonTemp = Struct.new(:currentDexSearch).new([GameData::Species.get(:"#{icon.species}_#{icon.form}"), nil, 0, nil])
          return $search_overlay = DexNav_SearchOverlay.new
        end
      end
    end
    class DexNav_SearchOverlay
      def initialize; @sprites = { "search" => Struct.new(:text).new("") }; drawSearchOverlay; end
      def drawSearchOverlay
        found = $PokemonTemp.currentDexSearch[0]
        @sprites["search"].text = "#{found.name}\nSticky Hold\nNo item\nMirror Coat\n"
        Input.update
      end
    end
    def searchActive?; $PokemonTemp && $PokemonTemp.currentDexSearch.is_a?(Array); end
    def pbMessage(_text); $menu_answers.shift; end
    def pbFadeOutIn; yield; end
    class PokemonBag_Scene
      def pbRefreshIndexChanged; nil; end
      def pbChooseItem(_open = false); nil; end
      def pbChooseItemEx; nil; end
    end
    class PokemonStorageScene; def pbSetCursorMode(v); @cursormode = v; end; end
    class PokemonStorageScreen
      attr_reader :multiSelectedSlots
      def initialize; @multiSelectedSlots = []; end
      attr_accessor :cap
      def toggleMultiSelection(slot)
        i = @multiSelectedSlots.index(slot)
        return i ? @multiSelectedSlots.delete_at(i) : nil if @cap && @multiSelectedSlots.length >= @cap
        i ? @multiSelectedSlots.delete_at(i) : @multiSelectedSlots.push(slot)
      end
    end
    class PokemonOption_Scene_Base; def pbStartScene; nil; end; def pbUpdate; nil; end; def pbEndScene; nil; end; end
    class MapBottomSprite; def waypointName=(v); @w = v; end; end
    class LocationWindow; def initialize(name, _d = nil); @name = name; end; end
    # The binoculars' camera: centred on the spot, then panned four tiles right.
    # The process kinds PictureEx#setName and moveXY push, as 0044_PictureEx.rb numbers them.
    class Processes
      XY = 0
      Name = 13
    end

    class Game_Map
      def controlledCameraPreview(x, y, *_a); centerCameraOnSpot(x, y); centerCameraOnSpot(x + 4.04, y); end
      def centerCameraOnSpot(x, y); [x, y]; end
    end
    class QuestList_Scene; def pbQuestDetailsScreen; nil; end; end

    # The circuit board: its components and the cursor.
    CIRCUIT_COMPONENTS = { :turntable => { :states => 4 }, :tswitch_left => { :states => 2 } }
    CIRCUIT_PUZZLES = { :TURNTABLE_BOARD => { :interactables => [[:turntable, 3, 3, 1]] } }
    CircuitPart = Struct.new(:componentID, :x, :y, :state)
    class CircuitPuzzle_Screen
      def initialize(parts); @components = parts; @cursorX = 3; @cursorY = 3; end
      def at(x, y); @cursorX = x; @cursorY = y; end
      def startPuzzle; nil; end
    end

    # The MasterDex list window and the entry scene's page titles.
    def speciesInfoViewable?(sp); sp != :MEW; end
    class Window_Pokedex; end
    class PokemonPokedexInfo_Scene
      def pageTitles; %w[INFO ABILITIES]; end
      def pbScroll; nil; end
      def pbScrollEvolutions; nil; end
      def pbChooseForm; nil; end
      def at(lists, h, s); @scrollableLists = lists; @horizontalScroll = h; @scroll = s; end
    end

    def readRaggedJournalPage(_n)
      Window_UnformattedTextPokemon.new("Page 2")
      Window_AdvancedTextPokemon.new("The <b>rain</b> fell.")
      $info_inside = PokeAccess::Info.info_text
    end
    def readTimelostAlabaster; nil; end
    def pbScrollableTextSelection(options, _i = 0)
      w = Window_AdvancedTextPokemon.new("")
      w.text = options[0]
      w.text = options[0]
      w.text = options[1]
    end
    def showPartyHealing(*_a); nil; end
    def pbListScreenGuide(title, lister, _brk = true)
      Window_UnformattedTextPokemon.new(title)
      lister.refresh(0)
      $info_inside = PokeAccess::Info.info_text
    end
    def playerCanSurf?; ($surf_messages ||= []).push("Your flame would go out if you surfed now!"); false; end
    class BattleGuideLister
      def initialize(texts); @texts = texts; @explanationWindow = Window_AdvancedTextPokemon.new(""); end
      def refresh(i); @explanationWindow.text = @texts[i]; end
    end
    HealPk = Struct.new(:name, :hp, :totalhp, :status) do
      def egg?; false; end
    end

    # The type chart the matchup pages compute with, answered as Tectonic's Effectiveness answers it.
    module Effectiveness
      CHART = { [:FIRE, :GRASS] => 2.0, [:ICE, :GRASS] => 2.0, [:ICE, :GHOST] => 2.0, [:WATER, :FIRE] => 2.0,
                [:GRASS, :WATER] => 2.0, [:FIRE, :WATER] => 0.5, [:WATER, :GRASS] => 0.5, [:WATER, :GHOST] => 0.5,
                [:GRASS, :FIRE] => 0.5, [:NORMAL, :GHOST] => 0.0 }
      def self.calculate_one(atk, dfn); dfn.nil? ? 1.0 : (CHART[[atk, dfn]] || 1.0); end
      def self.calculate(atk, defs); defs.compact.uniq.inject(1.0) { |m, d| m * calculate_one(atk, d) }; end
      def self.ineffective?(v); v == 0; end
      def self.barely_effective?(v); v > 0 && v < 0.5; end
      def self.not_very_effective?(v); v > 0 && v < 1; end
      def self.hyper_effective?(v); v > 2; end
      def self.super_effective?(v); v > 1; end
    end
    # The game data the matchup pages, the evolutions cursor and the avatars' boxes read: every form a Grass and
    # Ghost one, an avatar's bars as many as its Pokemon says.
    module GameData
      class Type
        def self.each; [:NORMAL, :FIRE, :WATER, :GRASS, :ICE, :GHOST, :QMARKS].each { |i| yield new(i) }; end
        def id; @i; end
        def pseudo_type; @i == :QMARKS; end
      end
      class Species
        Form = Struct.new(:species, :type1, :type2, :name, :get_prevolutions, :form) do
          def id; form.to_i > 0 ? :"#{species}_#{form}" : species; end
        end
        def self.get_species_form(sp, form); Form.new(sp, :GRASS, :GHOST, "Species#{sp}", [], form); end
        def id; @i; end
        def name; "Species#{@i.to_s.sub(/_\d+\z/, '')}"; end
        def form; @i.to_s[/_(\d+)\z/, 1].to_i; end
        def form_name; { :SHELLOS => "West Sea", :SHELLOS_1 => "East Sea" }[@i].to_s; end
      end
      class Avatar
        def self.get_from_pokemon(bars); Struct.new(:num_health_bars).new(bars); end
      end
      # The move panel's last row and the marks a list paints on a name: Slam a Punch move with +1 priority and a
      # signature one, every move aimed at one target.
      class Move
        def tagLabel; @id == :SLAM ? "Punch" : nil; end
        def priorityLabel; @id == :SLAM ? "+1" : "0"; end
        def is_signature?; @id == :SLAM; end
        def target; :NearFoe; end
      end
      class Target
        def self.get(_t); new; end
        def get_targeting_label; "One"; end
      end
      # A species' abilities on the MasterDex page, Leafy a signature one.
      class Ability
        def self.get(id); new(id); end
        def initialize(id); @id = id; end
        def name; @id.to_s.capitalize; end
        def is_signature?; @id == :LEAFY; end
      end
      class Species::Form; def abilities; [:OVERGROW, :LEAFY]; end; end
    end
    # A learner's species by its types, and whether one of its evolutions has a type (the game's MasterDex helper).
    LearnSp = Struct.new(:type1, :type2)
    LearnPk = Struct.new(:species_data)
    def isAnyEvolutionOfType(sp, type); sp.type1 == :TYPE5 && type == :TYPE1; end
    # The title's event scene: its labels added through EventScene#addLabel, as open_title_screen adds them.
    class EventScene; def addLabel(_x, _y, w, text); drawFormattedTextEx(nil, 0, 0, w, text); end; end
    class IntroEventScene < EventScene
      SPLASH_IMAGES = ['splash1']
      def open_title_screen(status)
        addLabel(0, 220, 512, "<c3=FFFFFFFF,000000FF><ac><outln2>Version 3.4.2</outln2></ac></c3>")
        addLabel(0, 260, 512, "<c3=FF2211FF,DDEEEEFF><ac><outln2>#{status}</outln2></ac></c3>")
      end
    end
    # The title's scene, its event scene set once the splash has faded in.
    class Scene_Intro; def initialize(ev); @eventscene = ev; end; end
    # The town map at (5, 4), its healing spot at (12, 4) and the Totems its tracker places.
    class PokemonRegionMap_Scene
      def initialize
        @mapX = 5
        @mapY = 4
        @map = ["Region", "map", [[12, 4, "City"]]]
        @waypoints = []
        @sprites = {}
      end
      def pbStartScene(*_a); true; end
      def pbMapScene(mode = 0); mode; end
      def pbEndScene; nil; end
      def pbGetMapLocation(_x, _y); ""; end
      def pbGetHealingSpot(x, y); [x, y] == [12, 4] ? [7, 1, 1] : nil; end
    end
    # The area page's encounters: Oddish on maps 10 and 11, Pidgey on 13, at the town map squares given.
    module GameData
      class Encounter
        Enc = Struct.new(:map, :types)
        def self.each_of_version(_v)
          [Enc.new(10, :ODDISH), Enc.new(11, :ODDISH), Enc.new(13, :PIDGEY)].each { |e| yield e }
        end
      end
    end
    def pbFindEncounter(types, species); types == species; end
    def getDisplayedPositionOfGameMap(id); { 10 => [0, 3, 4], 11 => [0, 5, 6], 13 => [0, 9, 9] }[id]; end
    AVATAR_OVERKILL_RESISTANCE = 0.75
    def describeEvolutionMethod(_method, param); "at level #{param}"; end
    def getEvolutionsRecursive(sp); { sp.species => [[:IVY, :Level, 16]], :IVY => [[:VENU, :Level, 32]] }; end
  RUBY

  PLAY = <<-'RUBY'
    probe(:detail_types) do
      pk = TestPoke.build(:name => "Tester")
      def pk.types; [:FIRE]; end
      [PokeAccess::Data.pokemon_types(pk).length, PokeAccess::Summary.detail_types(pk)]
    end
    probe(:profile_name) { PokeAccess::Game.profile_name }

    probe(:cards) do
      cards = { :POKEMON => { :label => "Pokémon" }, :DEXNAV => { :label => "DexNav" }, :BAG => { :label => "Item Bag" } }
      menu = TilingCardsMenu_Scene.new(cards, [:DEXNAV])
      PokeAccess::TecCards.watch(menu)
      open = said { PokeAccess::TecCards.poll }
      menu.move(1)
      grey = said { PokeAccess::TecCards.poll }
      still = said { PokeAccess::TecCards.poll }
      inner = TilingCardsMenu_Scene.new({ :SUMMARY => { :label => "Summary" } })
      nested = said do
        PokeAccess::TecCards.pressing(menu) do
          PokeAccess::TecCards.poll
          PokeAccess::TecCards.watch(inner)
          PokeAccess::TecCards.poll
          PokeAccess::TecCards.unwatch
          PokeAccess::TecCards.poll
        end
      end
      back = said { PokeAccess::TecCards.poll }
      PokeAccess::TecCards.unwatch
      pause = TilingCardsPauseMenu_Scene.new({ :DOCUMENTATION => { :label => "Documents" } })
      PokeAccess::TecCards.pressing(pause) { PokeAccess::Info.set_info(:text, "Moves have types.") }
      [open, grey, still, nested, back, PokeAccess::Info.instance_variable_get(:@kind)]
    end

    probe(:commands) do
      texts = ["", "Fight", "Dex", "Ball", "Pokémon", "Info", "Run"]
      cancel = texts[0, 6] + ["Cancel"]
      [0, 1, 5].map { |m| PokeAccess::TecBattle.command_labels(m == 1 ? cancel : texts, m) }
    end

    probe(:outcomes) do
      one = TecBattler.new([Foe.new("Onix", Predictor.new("Super", nil))])
      two = TecBattler.new([Foe.new("Onix", Predictor.new("Super", nil)), Foe.new("Golbat", Predictor.new("Neutral", "90"))])
      none = TecBattler.new([Foe.new("Onix", Predictor.new(nil, nil))])
      [one, two, none].map { |b| PokeAccess::TecBattle.outcomes(b) }
    end

    probe(:target) { [PokeBattle_Scene.new.pbChooseTarget(0, nil, nil, true), PokeAccess::Battle.doubles?(Object.new)] }
    probe(:extra_attack) do
      info = PokeAccess::Info
      info.set_info(:text, "Bite")
      during = nil
      PokeBattle_Battle.new.pbExtraAttackPhase do
        PokeAccess.speak("Eevee loses 4 HP.", false, :battle)
        during = info.info_text
      end
      [during, info.info_text]
    end

    probe(:steps) do
      b = Object.new
      b.instance_variable_set(:@steps, { :ATTACK => 2, :DEFENSE => 0, :SPEED => -1 })
      PokeAccess::Battle.stat_changes(b)
    end

    probe(:pages) do
      lines = ["<u>First Steps</u>", "Leave home.", "\n", "<u>???</u>", "Achievement hidden.", "Keep going.", "-----"]
      boxes = [["Graphics/Pictures/checkbox_active", 56], ["Graphics/Pictures/checkbox_inactive", 152]]
      page = AchievementsListScene.new(lines, boxes)
      open = said { page.drawPage }
      down = said { page.scroll(1) }
      same = said { page.drawPage }
      page.instance_variable_set(:@randomizerIconHeights, [152])
      hidden = said { page.scroll(3) }
      tail = said { page.scroll(5) }
      [open, down, same, hidden, tail]
    end

    probe(:tribes) do
      page = TribalBonusScene.new(["<u>Loyal (2/3)</u>", "Bonus text.", "\n", "<b><u>Scrappy (3/3)</u></b>"], [])
      icon = Struct.new(:pokemon)
      mon = Struct.new(:name)
      page.instance_variable_set(:@memberIconLineIndexes, [[:LOYAL, 0], [:SCRAPPY, 3]])
      page.instance_variable_set(:@tribalMemberIcons, { :LOYAL => [icon.new(mon.new("Pikachu")), icon.new(mon.new("Onix"))],
                                                         :SCRAPPY => [] })
      PokeAccess::TecPages.lines(page)
    end

    probe(:style) do
      scene = StyleValueScene.new(StylePk.new({ :HP => 10, :ATTACK => 10 }))
      open = said { scene.drawNameAndStats }
      info = [PokeAccess::Info.info_text]
      scene.index = 1
      moved = said { scene.drawNameAndStats }
      scene.instance_variable_get(:@pokemon).ev[:ATTACK] = 11
      raised = said { scene.drawNameAndStats }
      info.push(PokeAccess::Info.info_text)
      scene.index = 2
      bulk = said { scene.drawNameAndStats }
      scene.index = 7
      confirm = said { scene.drawNameAndStats }
      scene.pbEndScene
      info.push(PokeAccess::Info.info_text)
      [open, moved, raised, bulk, confirm, info]
    end

    probe(:learner) do
      scene = MoveLearner_Scene.new([[:TACKLE, :SLAM], [], [:GROWL]])
      [said { scene.at(0, 0) }, said { scene.at(0, 1) }, said { scene.at(1, 0) }]
    end

    probe(:learner_marks) do
      [[:TYPE1, :TYPE2], [:TYPE5, :TYPE5], [:TYPE6, :TYPE6]].map do |types|
        scene = MoveLearner_Scene.new([[:TACKLE, :SLAM], [], []])
        scene.instance_variable_set(:@pokemon, LearnPk.new(LearnSp.new(*types)))
        [said { scene.at(0, 0) }[0][0], said { scene.at(0, 1) }[0][0]]
      end.push(PokeAccess::Info.info_text)
    end

    probe(:dex_abilities) do
      PokeAccess::TecDexAbilities.marked(PokemonPokedexInfo_Scene.new, "Overgrow. Ability 1. Grows. Leafy. Ability 2. Leaves.")
    end

    probe(:summary_move) do
      move = Struct.new(:id, :name, :pp, :total_pp).new(:SLAM, "Slam", 5, 10)
      PokeAccess::Info.set_info(:move, nil)
      detail = PokeAccess::SummaryGameData.move_detail(nil, move)
      PokeAccess::Info.set_info(:move, move)
      [detail, PokeAccess::Info.info_text]
    end

    probe(:binoculars) do
      was_map = $game_map
      was_player = $game_player
      ev = Struct.new(:id, :name, :x, :y)
      map = Game_Map.new
      [ev.new(1, "Item", 24, 35), ev.new(2, "Hiker", 30, 33), ev.new(3, "Rock", 33, 35), ev.new(4, "Hidden", 25, 35),
       ev.new(5, "Far", 50, 35), ev.new(6, "West", 17, 35), ev.new(7, "Past west", 16, 35), ev.new(8, "North", 24, 28),
       ev.new(9, "Past south", 24, 40)].each { |e| map.events[e.id] = e }
      $game_map = map
      $game_player = Struct.new(:x, :y).new(24, 47)
      cam = PokeAccess::CameraText
      loc = PokeAccess::Locator
      listed = cam.method(:listed?)
      named = loc.method(:target_name)
      cam.define_singleton_method(:listed?) { |e| e.id != 4 }
      loc.define_singleton_method(:target_name) { |e| e.name }
      begin
        [said { map.controlledCameraPreview(24, 35) }, said { map.centerCameraOnSpot(33, 35) }]
      ensure
        cam.define_singleton_method(:listed?, listed)
        loc.define_singleton_method(:target_name, named)
      end
    ensure
      $game_map = was_map
      $game_player = was_player
    end

    probe(:estate) do
      was_map = $game_map
      was_estate = $PokEstate
      $game_map = Struct.new(:map_id, :name).new(151, "PokEstate 3 - Desert")
      $PokEstate = Struct.new(:inside) { def isInEstate?; inside; end }.new(true)
      PokeAccess::Locator.instance_variable_set(:@last_map_id, 151)
      LocationWindow.new("PokEstate 3 - Desert")
      own = PokeAccess::Locator.instance_variable_get(:@last_map_id)
      LocationWindow.new("PokÉstate 1 - Starters")
      sign = [PokeAccess::Locator.instance_variable_get(:@last_map_id), PokeAccess::Locator.map_name(151)]
      other = PokeAccess::Locator.map_name(150)
      $PokEstate.inside = false
      left = PokeAccess::Locator.map_name(151)
      LocationWindow.new("Route 3")
      [own, sign, other, left]
    ensure
      $game_map = was_map
      $PokEstate = was_estate
    end

    probe(:circuit) do
      board = CircuitPuzzle_Screen.new([CircuitPart.new(nil, 3, 3, 1)])
      PokeAccess::TecCircuit.watch(board)
      on = said { PokeAccess::TecCircuit.poll }
      board.at(4, 3)
      off = said { PokeAccess::TecCircuit.poll }
      board.at(3, 3)
      board.instance_variable_get(:@components)[0].state = 2
      turned = said { PokeAccess::TecCircuit.poll }
      PokeAccess::TecCircuit.unwatch
      [on, off, turned]
    end

    probe(:dex_rows) do
      win = Window_Pokedex.new
      d = Struct.new(:name)
      was = $PokemonGlobal
      $PokemonGlobal = Struct.new(:starred) { def speciesStarred?(sp); starred.include?(sp); end }.new([:PIKACHU, :MEW])
      rows = [PokeAccess::Menus.dex_list_row(win, { :species => :PIKACHU, :data => d.new("Pikachu"), :index => 26, :shift => true }),
              PokeAccess::Menus.dex_list_row(win, { :species => :MEW, :data => d.new("Mew"), :index => 151, :shift => false }),
              PokeAccess::Menus.dex_list_row(win, { :species => :ONIX, :data => d.new("Onix"), :index => 95, :shift => false })]
      $PokemonGlobal = was
      rows
    end

    probe(:dex_pages) do
      scene = PokemonPokedexInfo_Scene.new
      [1, 2, 9].map { |p| PokeAccess::PokedexInfoV21.page_id(scene, p) } + [PokeAccess::PokedexInfoV21.page_id(Object.new, 2)]
    end

    probe(:dex_moves) do
      scene = PokemonPokedexInfo_Scene.new
      scene.at([[[0, :SPLASH], [12, :TACKLE]]], 0, 1)
      PokeAccess::TecDexMoves.watch(scene)
      level = said { PokeAccess::TecDexMoves.poll }
      scene.at([[[0, :SPLASH], [12, :TACKLE]]], 0, 0)
      egg = said { PokeAccess::TecDexMoves.poll }
      scene.at([[:SLAM], [], [:GROWL]], 1, 0)
      empty = said { PokeAccess::TecDexMoves.poll }
      PokeAccess::TecDexMoves.unwatch
      [level, egg, empty]
    end

    probe(:mdx_entry) do
      entry = MoveDex_Entry_Scene.new
      page = said { entry.drawPage }
      entry.keys = [[0, 1], [1, 0]]
      [page, said { entry.pbScrollSpeciesList }, said { entry.drawPage }]
    end

    probe(:mdx_details) do
      entry = MoveDex_Entry_Scene.new(4)
      entry.drawPage
      entry.keys = [1, 3, 2, 0, 3]
      scrolled = said { entry.pbScrollDetailsList }
      entry.keys = [1]
      entry.define_singleton_method(:drawPage) { |*a| super(*a); ($mdx_info ||= []).push(PokeAccess::Info.info_text) }
      entry.pbScrollDetailsList
      [scrolled, $mdx_info]
    end

    probe(:mdx_list) do
      list = MoveDex_Scene.new([:SPLASH, :SLAM, :GROWL])
      out = { :open => said { list.pbRefresh }, :down => said { list.at(1) } }
      out[:entry] = said { list.entry { |row| row } }
      list.at(0)
      out[:sort] = said { list.results([:TACKLE, :SLAM, :SPLASH]); list.pbRefresh }
      out[:close] = said { list.leave }
      out
    end

    probe(:mdx_grid) do
      list = MoveDex_Scene.new([:SPLASH, :SLAM])
      list.pbRefresh
      searches = [nil, [:SLAM]]
      said { list.pbDexSearch { searches.shift } }
    end

    probe(:dexnav) do
      trainer = $Trainer
      global = $PokemonGlobal
      map = $game_map
      $game_map = Struct.new(:name).new("Feebas' Fin")
      dex = Struct.new(:seen) { def seen?(sp); seen.include?(sp); end; def owned?(_sp); false; end }
      $Trainer = Struct.new(:pokedex, :party).new(dex.new([:SHELLOS, :ODDISH]), [])
      $PokemonGlobal = Struct.new(:starred) { def speciesStarred?(sp); starred.include?(sp); end }.new([])
      icons = [["SHELLOS", 0], ["SHELLOS", 1], ["ODDISH", 0], ["MEW", 0]].map { |s, f| DexIcon.new(s.to_sym, f) }
      play = lambda do |keys, answers|
        nav = NewDexNav.new([icons], ["Puddle"])
        nav.keys = keys
        $menu_answers = answers
        said { pbFadeOutIn { nav.openMainDexNavScreen([]) } }
      end
      begin
        out = { :grid => play.call([:right, :right, :right], []) }
        out[:menu] = play.call([:use, :use, :use], [:cancel, :masterdex, :star])
        $PokemonGlobal.starred.clear
        out[:search] = play.call([:right, :use], [:search])
        $game_map = nil
        out[:map] = PokeAccess::Info.map_text
        $PokemonTemp.currentDexSearch = nil
        out[:over] = PokeAccess::Info.map_text
        out
      ensure
        $game_map = map
        $Trainer = trainer
        $PokemonGlobal = global
        $PokemonTemp = $search_overlay = nil
      end
    end

    probe(:texts) do
      journal = said { readRaggedJournalPage(1) }
      journal_info = [$info_inside, PokeAccess::Info.info_text]
      outside = said { Window_UnformattedTextPokemon.new("Loose") }
      choice = said { pbScrollableTextSelection(["You win!", "Good game."]) }
      [journal, outside, choice, journal_info]
    end

    probe(:healing) do
      party = [HealPk.new("Pikachu", 35, 35, :NONE), HealPk.new("Onix", 40, 40, :NONE), HealPk.new("Mew", 10, 10, :NONE)]
      said { showPartyHealing(party, [20, 40, 10], [0, 0, 3]) }
    end

    probe(:guide) do
      PokeAccess::Info.set_info(:text, "Documents")
      line = said { pbListScreenGuide("Battle Guide", BattleGuideLister.new(["Moves have <b>types</b>."])) }
      [line, $info_inside, PokeAccess::Info.info_text]
    end

    probe(:surf) do
      $PokemonGlobal = Struct.new(:dragonFlamesCount).new(1) unless $PokemonGlobal.respond_to?(:dragonFlamesCount)
      quiet = PokeAccess::World::Probe
      quiet.instance_variable_set(:@asking, 1)
      asked = playerCanSurf?
      quiet.instance_variable_set(:@asking, 0)
      playerCanSurf?
      [asked, $surf_messages, PokeAccess::World::Probe.plain?]
    end

    probe(:category) { [PokeAccess::MoveInfo.category_word(3), PokeAccess::MoveInfo.category_word(0)] }

    probe(:field_moves) do
      global = $PokemonGlobal
      held = $PokemonBag
      bag = Struct.new(:items) { def pbHasItem?(i); items.include?(i); end }
      fm = PokeAccess::FieldMoves
      begin
        $PokemonGlobal = Struct.new(:dragonFlamesCount).new(0)
        $PokemonBag = bag.new([])
        none = [:SURF, :WATERFALL, :DIVE, :CUT, :STRENGTH, :ROCKSMASH].map { |m| fm.can?(m) }
        $PokemonBag = bag.new([:SURFBOARD])
        board = fm.can?(:SURF)
        $PokemonGlobal.dragonFlamesCount = 1
        flame = fm.can?(:SURF)
        gates = PokeAccess::Routes::Effects.instance_variable_get(:@field_gates)
        scripts = ["pbRockSmashDynamite", "cutDownAlloyedSapling?", "cutDownAlloyedTree(93)"]
        found = scripts.map { |src| g = gates.find { |re, _l, _i| src =~ re }; g && [g[1], g[2]] }
        [none, board, flame, fm.name(:SURF), fm.item_name(:SURFBOARD), found]
      ensure
        $PokemonGlobal = global
        $PokemonBag = held
      end
    end

    probe(:matchups) do
      dex = Class.new { def pageTitles; []; end }.new
      dex.instance_variable_set(:@species, :BULB)
      dex.instance_variable_set(:@form, 0)
      rows = ["DEF. MATCHUPS", "[4/10]", "SpeciesBULB", "Weak:", "Resist:", "Immune:"]
      PokeAccess::PokedexInfoV21.painted_rows = rows
      wired = PokeAccess::PokedexInfoV21.page_text(dex, 4)
      attack = PokeAccess::TecMatchups.dex_page(dex, ["ATK. MATCHUPS", "[5/10]", "SpeciesBULB", "Super:", "Not Very:",
                                                      "No Effect:", "None", "None"])
      other = PokeAccess::TecMatchups.dex_page(dex, ["STATS", "[3/10]", "HP 45"])
      md = Object.new
      def md.type; :FIRE; end
      def md.status?; false; end
      obj = Object.new
      def obj.pbCalcTypeModSingle(m, t); Effectiveness.calculate_one(m, t); end
      mv = Object.new
      mv.instance_variable_set(:@moveData, md)
      mv.instance_variable_set(:@battleMoveObject, obj)
      move = PokeAccess::TecMatchups.move_page(mv, ["MATCHUPS", "[3/5]", "Ember", "Super: Not Very: No Effect:", "None"])
      [wired, attack, other, move]
    end

    probe(:dex_cursor) do
      scene = Object.new
      { :@species => :BULB, :@form => 0, :@gender => 0, :@evolutionIndex => 0,
        :@evolutionsArray => [[:IVY, :Level, 16], [:VENU, :Level, 32]],
        :@available => [["", 0, 0], ["Mega Form", 0, 1]] }.each { |k, v| scene.instance_variable_set(k, v) }
      outside = PokeAccess::TecDexCursor.line(scene)
      evo = PokeAccess::TecDexCursor.during(scene, :evolutions) do
        a = PokeAccess::TecDexCursor.line(scene)
        scene.instance_variable_set(:@evolutionIndex, 1)
        [a, PokeAccess::TecDexCursor.line(scene)]
      end
      forms = PokeAccess::TecDexCursor.during(scene, :forms) do
        a = PokeAccess::TecDexCursor.line(scene)
        scene.instance_variable_set(:@form, 1)
        [a, PokeAccess::TecDexCursor.line(scene)]
      end
      [outside, evo, forms, PokeAccess::TecDexCursor.line(scene)]
    end

    probe(:voltorb) do
      trainer = $Trainer
      begin
        $Trainer = Struct.new(:coins).new(300)
        [false, true].map do |coins|
          scene = Object.new
          { :@forCoins => coins, :@level => 2, :@points => 40 }.each { |k, v| scene.instance_variable_set(k, v) }
          PokeAccess::Minigames.vf_status(scene)
        end
      ensure
        $Trainer = trainer
      end
    end

    probe(:quest) do
      data = $quest_data
      begin
        $quest_data = Object.new
        def $quest_data.getQuestDescription(id, stage = nil); stage ? "#{id} at stage #{stage}" : "#{id} overview"; end
        def $quest_data.getQuestReward(id); id == :Q1 ? "Rare Candy" : "nil"; end
        [PokeAccess::QuestUI.overview(:Q1, 2), PokeAccess::QuestUI.reward(:Q1), PokeAccess::QuestUI.reward(:Q2)]
      ensure
        $quest_data = data
      end
    end

    probe(:naming) do
      ev = Struct.new(:name, :character_name)
      loc = PokeAccess::Locator
      own = ["resettrainer(4)stinkable", "distanttrainer(3)", "update -- flying bird", "updatesize(2,1)",
             "size(1,2) - Brazier", "resettrainer(4)condensedlightstinkable", "Prof. Pinewood",
             "distantresettrainer(4)stinkable", "resettrainer(4)ace", "trainer(4) factory nerd 1",
             "timeteleporterfake -- past", "size(4,2)DARKBLOCK", "FollowerPkmn", "size(3,3)hiddenitem", "secret switch",
             "hidden ladder center"].map do |n|
        loc.own_name(ev.new(n, ""))
      end
      names = [["candyrock", "", nil], ["crystalglow", "", nil], ["hiddenitem crystalglow", "", nil],
               ["OutdoorLight", "", nil], ["pushboulder", "Object_Strength", nil],
               ["update", "zAvatar_TENTACRUEL", nil], ["Nurse", "NPC 01", nil],
               ["size(8,4)hiddenitem", "Object_PlayerBoat", nil]].map { |n, g, _x| PokeAccess::TecNaming.name(ev.new(n, g)) }
      hidden = [["BoxPlaceholder", "00Overworld Placeholder"], ["BoxPlaceholder", "Followers/EEVEE"],
                ["follower(:BLACKBELT,\"Leo\")", "00Overworld Placeholder"]].map { |n, g| loc.hidden?(ev.new(n, g)) }
      [own, names, hidden]
    end

    probe(:sheets) do
      ev = Struct.new(:name, :character_name)
      sheets = [["masked villain imogene clone", "MASKEDVILLAIN"], ["Farid true", "RANGER_M4"], ["yez 5", "Trainer_Yezera"],
                ["imogene4", "TRAINER_ImogeneB"], ["vanyatt1", "CHALLENGER_Vanya"], ["Tamarind in the villa", "PROFTAHMARIND"],
                ["Goldeen trade", "GENTLEMAN2"], ["Personality Traits Lesbian", "NPC03"], ["Raikou guard 2", "ARTIST3"],
                ["Fight Club Arthur", "DRAGONTAMER"], ["Aimless swimmer", "SWIMMER_F2"], ["Beacon", "FORMERCHAMP_Chara"], ["sang", "Trainer_Sang_Masked"]]
      sheets.map { |n, g| PokeAccess::Locator.own_name(ev.new(n, g)) }
    end
    probe(:masked) do
      ev = Struct.new(:name, :character_name)
      [["masked villain imogene clone", "MASKEDVILLAIN2"], ["sang", "Trainer_Sang_Masked"]].map { |n, g| PokeAccess::TecNaming.name(ev.new(n, g)) }
    end
    probe(:looks) do
      require File.join(Harness::ROOT, "test", "support", "world_builder")
      [["Personality Traits Lesbian", "NPC03"], ["evo stone vendor", "NPC_114_Mart_F"], ["condensedlight", "NPC21"],
       ["size(1,2)hiddenitem -- Binoculars", ""], ["spacetimeshard", "Object_SpaceTimeShard"],
       ["raggedjournal2", "Object_LoosePaperTattered"]].map do |name, sheet|
        page = TestPage.new(:trigger => 0, :sprite => sheet, :list => [TestCmd.new(101, ["Hi."]), TestCmd.new(0, [])])
        event = TestGameEvent.new(:id => 60, :x => 5, :y => 5, :name => name, :pages => [page])
        PokeAccess::Locator.clear_verdicts
        PokeAccess::Locator.target_name(event)
      end
    end

    probe(:healing_machines) do
      require File.join(Harness::ROOT, "test", "support", "world_builder")
      was = $game_map.map_id
      heal = [TestCmd.new(355, ["pbSetPokemonCenter"]), TestCmd.new(314, [0]), TestCmd.new(0, [])]
      out = [[235, 1], [259, 3], [259, 4]].map do |map, id|
        $game_map.map_id = map
        page = TestPage.new(:trigger => 0, :sprite => "", :list => heal)
        event = TestGameEvent.new(:id => id, :x => 5, :y => 5, :name => "size(2,1)", :pages => [page])
        event.instance_variable_set(:@map_id, map)
        PokeAccess::Locator.target_name(event)
      end
      $game_map.map_id = was
      out
    end

    # A page that runs one script call, touched, as an unseen border or a door of the game's.
    way_out = lambda do |id, call, sheet|
      ev = Struct.new(:name, :character_name, :id, :x, :y, :direction, :pattern, :opacity).new("size(3,1)", sheet, id, 9, 10, 2, 0, 255)
      ev.instance_variable_set(:@list, [Struct.new(:code, :parameters, :indent).new(355, [call], 0)])
      ev.instance_variable_set(:@trigger, 1)
      ev
    end

    probe(:ways) do
      calls = ["mapTransitionTransfer(56,38,54)", "swingingDoorTransfer(278,20,27)", "slidingDoorTransfer(269,18,14,Down)",
               "openDoorTransfer(128,18,26)", "ajarDoorTransfer(254,13,20)", "avatarChamberDoor(:CHAMBER7KEY,291,17,16)"]
      loc = PokeAccess::Locator
      calls.each_with_index.map do |call, i|
        ev = way_out.call(700 + i, call, i == 0 ? "" : "doors")
        [loc.script_transfer_dest(call), loc.transfer_event?(ev), loc.in_category?(ev, :exits)]
      end
    end

    probe(:plots) do
      was = [$PokEstate, $PokemonStorage, $catching_minigame]
      Object.const_set(:FALLBACK_RETURN_POSITION, [136, 20, 40])
      Settings.const_set(:NUM_STORAGE_BOXES, 40)
      $PokEstate = Struct.new(:estate_box).new(0)
      box = Struct.new(:own) { def getName(n); own || "Box #{n + 1}"; end }
      $PokemonStorage = Hash.new(box.new(nil)).merge(1 => box.new("Starters"))
      loc = PokeAccess::Locator
      sides = ["transferToWesterEstate()", "transferToEasterEstate()", "swingingDoorTransfer(278,20,27)"].each_with_index.map do |call, i|
        ev = way_out.call(710 + i, call, "")
        [loc.target_name(ev), loc.in_category?(ev, :exits), PokeAccess::Routes::Effects.transfer_effect(loc.script_transfer_dest(call), 151)]
      end
      gate = lambda { loc.script_transfer_dest("$PokEstate.truckChoices()")[0] }
      stand_in = gate.call
      $PokEstate.instance_variable_set(:@estate_teleport, [59, 3, 4, 2])
      $catching_minigame = Object.new
      $catching_minigame.instance_variable_set(:@returnLocation, [37, 8, 165])
      [sides, stand_in, gate.call, loc.script_transfer_dest("$catching_minigame.endMinigame()")[0]]
    ensure
      $PokEstate, $PokemonStorage, $catching_minigame = was
      Settings.send(:remove_const, :NUM_STORAGE_BOXES)
      Object.send(:remove_const, :FALLBACK_RETURN_POSITION)
    end

    probe(:growth) do
      ev = Struct.new(:name, :character_name, :id)
      $game_self_switches ||= {}
      grown = lambda { |id| $game_self_switches[[$game_map.map_id, id, "A"]] = true; id }
      [["hiddenitemcrystalglowsize(1,2)", "", 17], ["RCC -- purple left", "", 12], ["RCC -- purple left", "", grown.call(13)],
       ["latentsoil", "berrytreewet", 22], ["latentsoil", "berrytreeAGUAVBERRY", 22]].map { |a| PokeAccess::TecNaming.name(ev.new(*a)) }
    end

    probe(:followers) do
      ev = Struct.new(:name, :character_name)
      cmd = Struct.new(:code, :parameters)
      cry = lambda { |sp| [cmd.new(355, ["Pokemon.play_cry(:#{sp}, 0)"]), cmd.new(355, ["pbMessage(\"cries out!\")"])] }
      cases = [['follower(:CAMPER,"Johnate")', "00Overworld Placeholder", :MACHOP],
               ['cursedfollower(:LEADER_Eko,"Eko")', "Followers/MACHOP", :MACHOP],
               ["randomnpcfollower(1,0)", "Followers/MACHOP", :MACHOP], ["resetfollower", "Followers/WIGGLYTUFF", :WIGGLYTUFF],
               ['follower(:CAMPER,"Johnate")', "00Overworld Placeholder", nil], ["AQUAGRUNT_M Leah", "AQUAGRUNT_M", nil],
               ["PC Box", "", nil], ["PHA(FROSLASS,Left)", "", nil], ["vespfollower", "Followers/VESPIQUEN", nil],
               ["followerAGEODUDE", "Followers shiny/AGEODUDE", nil], ['follower(:CAMPER,"Johnate")', "Followers/MACHOP_1", nil],
               ["Tornadus", "Followers/TORNADUS", nil]]
      named = cases.map do |n, g, sp|
        e = ev.new(n, g)
        e.instance_variable_set(:@list, sp ? cry.call(sp) : [])
        PokeAccess::TecNaming.name(e)
      end
      own = ['cursedfollower(:LEADER_Eko,"Eko")', 'resetcursedfollower(:ANOTHERPOSSIBLEZAIN,"Zain")',
             "randomnpcfollower(1,0)", "PHA(FROSLASS,Left)", 'imogeneAbattle -- follower(:TRAINER_Imogene_A,"Imogene",1)',
             'keoni5part1 -- follower(:TRAINER_Keoni,"Keoni",2)', "YezeraFollower"].map do |n|
        PokeAccess::Locator.own_name(ev.new(n, ""))
      end
      [named, own]
    end

    probe(:statuses) do
      pk = Struct.new(:hp, :status, :statusCount, :afraid)
      pk.send(:define_method, :afraid?) { afraid }
      boss = Struct.new(:hp, :statusCount, :bossStatusCount, :statuses)
      boss.send(:define_method, :getStatuses) { statuses }
      party = PokeAccess::Party
      [party.status_slot(pk.new(30, :NONE, 0, true)), party.status_slot(pk.new(30, :BURN, 2, false)),
       party.status_slot(pk.new(30, :BURN, 0, false)), party.status_slot(pk.new(0, :NONE, 0, false)),
       party.status_slot(pk.new(30, :NONE, 0, false)), party.fainted_suffix(pk.new(30, :NUMB, 1, false)),
       party.fainted_suffix(pk.new(30, :NONE, 0, false)),
       PokeAccess::Battle.shown_status(boss.new(90, 0, 3, [:POISON, :FROSTBITE])),
       [:BURN, :NUMB, :POISON, :FROSTBITE].map { |st| party.status_word(st) },
       [pk.new(30, :NONE, 0, true), pk.new(30, :BURN, 2, false)].map { |p| PokeAccess::Summary.header_icons(p) }]
    end

    probe(:shiny_variant) do
      pk = Struct.new(:hp, :variant, :totalhp)
      pk.send(:define_method, :shiny?) { true }
      pk.send(:define_method, :shiny_variant?) { variant }
      party = PokeAccess::Party
      variant = pk.new(30, true, 40)
      [party.shiny_word(variant), party.shiny_word(pk.new(30, false)), PokeAccess::Summary.header_icons(variant),
       party.pc_details(variant)[1]]
    end

    probe(:held_items) do
      pk = Struct.new(:items)
      [PokeAccess::Party.held_icon(pk.new([:ORANBERRY])), PokeAccess::Party.held_icon(pk.new([])),
       PokeAccess::Party.held_items(pk.new([:ORANBERRY, nil, :LEFTOVERS]))]
    end

    probe(:fight_marks) do
      disp = Object.new
      disp.instance_variable_set(:@visibility, { "shader_0" => true, "highlight_0" => true, "highlight_1" => true })
      t = PokeAccess::TecBattle
      [t.fight_mark(disp, 0), t.fight_mark(disp, 1), t.fight_mark(disp, 2)]
    end

    probe(:fight_panel) do
      disp = Object.new
      disp.instance_variable_set(:@index, 0)
      disp.instance_variable_set(:@extraInfoToggled, true)
      disp.instance_variable_set(:@visibility, { "shader_0" => true })
      move = Struct.new(:id, :name, :type, :pp, :total_pp).new(:SLAM, "Slam", :NORMAL, 3, 15)
      battler = Object.new
      def battler.eachOpposing; end
      heard = said { PokeAccess::TecBattle.read_fight_move(disp, battler, [move], true) }
      panel = PokeAccess::Tectonic.move_line(:SLAM, nil, nil, move)
      text = heard[0] ? heard[0][0].to_s : ""
      [heard.length, text.start_with?(PokeAccess.sentences([panel, PokeAccess::I18n.t(:tec_move_dimmed)])),
       text.scan("Slam").length]
    end

    probe(:panel_pp) do
      known = Struct.new(:pp, :total_pp).new(3, 15)
      [PokeAccess::Tectonic.move_line(:SLAM, nil, nil, known), PokeAccess::Tectonic.move_line(:SLAM, nil)]
    end

    probe(:illusion) do
      b = Object.new
      def b.pbTypes(_three = false, illusion = false); illusion ? [:FIRE] : [:GHOST, :GHOST]; end
      PokeAccess::Battle.shown_types(b)
    end

    probe(:quest_page) do
      data = $quest_data
      begin
        $quest_data = Object.new
        def $quest_data.getMaxStagesForQuest(_id); 3; end
        def $quest_data.getQuestGiver(_id); "Prof"; end
        def $quest_data.getQuestReward(_id); "nil"; end
        q = Struct.new(:stage, :location, :time).new(2, "Town", nil)
        empty = Object.new
        empty.instance_variable_set(:@quests, [])
        [PokeAccess::QuestUI.other_lines(q, :Q1), PokeAccess::QuestUI.text(empty, 0)]
      ensure
        $quest_data = data
      end
    end

    probe(:fly_marks) do
      totem = Object.new
      def totem.visible; true; end
      scene = Object.new
      scene.instance_variable_set(:@sprites, { "point0" => totem })
      scene.instance_variable_set(:@waypoints, [totem])
      PokeAccess::RegionMap.fly_here?(scene, 3, 4)
    end

    probe(:option_help) do
      box = Struct.new(:text).new("Sets the speed.")
      opt = Struct.new(:index).new(0)
      def opt.[](_i); 1; end
      title = Struct.new(:text).new("Audio Options")
      scene = PokemonOption_Scene_Base.new
      scene.instance_variable_set(:@sprites, { "textbox" => box, "option" => opt, "title" => title })
      heard = said { scene.pbUpdate }
      first = PokeAccess::Info.instance_variable_get(:@data)
      box.text = ""
      scene.pbUpdate
      [heard, first, PokeAccess::Info.instance_variable_get(:@kind)]
    end

    probe(:controls) { said { System.show_settings } }

    probe(:dex_star) do
      win = Object.new
      win.instance_variable_set(:@commands, [{ :species => :PIKACHU, :index => 25 }, { :species => :MEW, :index => 151 }])
      was = $PokemonGlobal
      begin
        $PokemonGlobal = Object.new
        def $PokemonGlobal.speciesStarred?(_sp); @star; end
        off = [0, 1].map { |i| PokeAccess::Menus.list_witness(win, i) }
        $PokemonGlobal.instance_variable_set(:@star, true)
        on = [0, 1].map { |i| PokeAccess::Menus.list_witness(win, i) }
        [off[0] == on[0], off[1] == on[1], off[0].length]
      ensure
        $PokemonGlobal = was
      end
    end

    probe(:dex_search_back) do
      scene = PokemonPokedex_Scene.new
      labels = PokeAccess::TecMoveDex::DEX_SEARCH
      said { scene.updateSearch2Cursor(3) }
      [said { scene.acceptSearchResults2 { false } }, said { scene.acceptSearchResults2 { true } },
       PokeAccess::Tectonic.intl(labels[3])]
    end

    # The MasterDex's header (PokemonPokedex_Scene.rb), over the whole list and over a search's results.
    probe(:dex_header) do
      count = lambda { |label, n, y| [[_INTL(label), 42, y], [n.to_s, 182, y]] }
      list = [["MasterDex", 64, -2], [_INTL("ACTION/Z to search."), 507, -2]].concat(count.call("Seen:", 1, 302))
      list.concat(count.call("Owned:", 1, 334))
      found = [["MasterDex", 64, -2], [_INTL("Search results"), 112, 302], ["12", 112, 334],
               [_INTL("ACTION/Z to search further."), 507, -2]]
      begin
        [:full, :brief].map do |level|
          PokeAccess::Config.verbosity = level
          [list, found].map do |rows|
            scene = PokemonPokedex_Scene.new
            scene.define_singleton_method(:header_rows) { rows }
            said { scene.pbRefresh }
          end
        end
      ensure
        PokeAccess::Config.verbosity = :full
      end
    end

    probe(:multiselect) do
      screen = PokemonStorageScreen.new
      scene = PokemonStorageScene.new
      scene.instance_variable_set(:@screen, screen)
      scene.instance_variable_set(:@storage, Struct.new(:currentBox).new(2))
      on = said { screen.toggleMultiSelection([2, 5]) }
      screen.toggleMultiSelection([-1, 0])
      marks = [PokeAccess::Party.slot_marks(scene, 5), PokeAccess::Party.slot_marks(scene, 4),
               PokeAccess::Party.party_slot_marks(scene, 0)]
      off = said { screen.toggleMultiSelection([2, 5]) }
      screen.cap = 1
      full = said { screen.toggleMultiSelection([2, 6]) }
      [on, marks, off, full]
    end

    probe(:commander) do
      foe = Struct.new(:name)
      battle = Struct.new(:size, :battlers)
      battle.send(:define_method, :pbSideSize) { |_side| size }
      scene = PokeBattle_Scene.new
      scene.instance_variable_set(:@battle, battle.new(2, [foe.new("Pika"), nil, foe.new("Onix")]))
      two = said { scene.pbCommandMenu(2, true) }
      scene.instance_variable_set(:@battle, battle.new(1, [foe.new("Pika")]))
      [two, said { scene.pbCommandMenu(0, true) }]
    end

    # Onix hit by number, its 100 hit points down to left, over which the option shows the numbers (0) or not.
    HitState = Struct.new(:displayedDamage, :substitute, :hpLost)
    HitFoe = Struct.new(:name, :index, :hp, :totalhp, :damageState)
    def foe_at(left, number); HitFoe.new("Onix", 1, left, 100, HitState.new(number, false, 0)); end
    def with_numbers(option)
      $Options = Struct.new(:damage_numbers).new(option)
      said { yield PokeBattle_Scene.new }
    end
    def animated(scene, foe, old); scene.pbHitAndHPLossAnimation([[foe, old, 1]], true); end
    probe(:numbers) do
      [0, 1].map do |option|
        with_numbers(option) do |scene|
          animated(scene, foe_at(58, 42), 100)
          animated(scene, foe_at(0, 90), 30)
          animated(scene, foe_at(70, 20), 70)
        end
      end
    end
    probe(:indirect_numbers) do
      with_numbers(0) do |scene|
        foe = foe_at(100, 12)
        scene.pbDamageAnimation(foe, 0, true)
        foe.hp = 88
        scene.pbHPChanged(foe, 100)
        foe.hp = 98
        scene.pbHPChanged(foe, 88)
      end
    end

    probe(:title) do
      [said { IntroEventScene.new.open_title_screen("OUT OF DATE") }, said { IntroEventScene.new.open_title_screen("") }]
    end

    probe(:speaker) do
      box = Struct.new(:text, :visible) { def disposed?; false; end }
      ask = lambda { PokeAccess.message_speakers.map { |b| PokeAccess.speaker_from(b) }.reject { |n| n.empty? } }
      $SpeakerNameWindow = box.new("Tamarind", false)
      set = ask.call
      $SpeakerNameWindow.visible = true
      shown = ask.call
      $SpeakerNameWindow.visible = false
      hidden = ask.call
      $SpeakerNameWindow = nil
      [set, shown, hidden, ask.call]
    end

    probe(:hints) do
      list = Object.new
      found = Object.new
      found.instance_variable_set(:@searchResults, [1])
      ev = Struct.new(:name, :character_name)
      notes = [["size(2,2) -- One way gate", ""], ["size(2,2) - Brazier", "Object_ReshiramBrazier"],
               ["size(1,2) -- Growing Sunflower", ""], ["updatesize(4,7) -- Fake wall", "Object_IllusoryWall"]]
      [PokeAccess::TecMoveDex.search_hint(list), PokeAccess::TecMoveDex.search_hint(found),
       PokeAccess::TecBattle.info_hint, notes.map { |n, g| PokeAccess::TecNaming.name(ev.new(n, g)) }]
    end

    probe(:fake_walls) do
      ev = Struct.new(:name, :character_name)
      cases = [["updatesize(4,5) -- Fake wall", "Object_IllusoryWall"], ["updatesize(4,5) -- Fake wall", ""],
               ["size(2,1) -- Fake wall trigger", ""], ["hiddenitemsize(2,1) -- Fake wall trigger", ""],
               ["Wall", "Object_IllusoryWall"]]
      tiled = Struct.new(:name, :character_name, :tile_id)
      cases.push(tiled.new("updatesize(4,7) -- Fake wall", "", 5096), tiled.new("updatesize(4,7) -- Fake wall", "", 0))
      [cases.map { |c| PokeAccess::TecNaming.hidden?(c.is_a?(Array) ? ev.new(*c) : c) },
       PokeAccess::Locator.hidden?(ev.new("updatesize(4,7) -- Fake wall", "Object_IllusoryWall"))]
    end

    probe(:info_table) do
      PokeAccess::TecBattleInfo.table([["Lapras"], ["Stat", "Step", "Mult", "Value"], ["Atk", "+1", "1.5x", "150"],
                                   ["Acc", "0", "1.0x", "100"]])
    end

    probe(:pulls) do
      PokeAccess::Routes::Effects.instance_variable_get(:@pull_scripts).any? { |re| re =~ "pbPushThisEvent(true)" }
    end
    probe(:bars) do
      boss = Struct.new(:boss, :pokemon, :hp, :totalhp)
      [[true, 3, 250, 300], [true, 3, 200, 300], [true, 3, 0, 300], [true, 1, 150, 300], [false, 3, 150, 300],
       [true, 3, 67, 101]].map do |v|
        PokeAccess::Battle.shown_hp(boss.new(*v), true)
      end
    end

    probe(:lineup) do
      picture = lambda do |process|
        pic = Object.new
        pic.instance_variable_set(:@processes, [process])
        pic
      end
      ball = lambda { |name| picture.call([Processes::Name, 0, 0, 0, nil, "Graphics/Pictures/Battle/#{name}"]) }
      mon = Struct.new(:status) { def able?(*args); !args.empty?; end }.new(:NONE)
      anim = Object.new
      anim.instance_variable_set(:@side, 0)
      anim.instance_variable_set(:@party, [mon, mon, mon])
      anim.instance_variable_set(:@ballCount, 3)
      anim.instance_variable_set(:@pictureEx, [picture.call([Processes::XY, 0, 8, 0, nil, 0, 0, 0, 0]),
                                               ball.call("icon_ball"), ball.call("icon_ball_status"),
                                               ball.call("icon_ball_empty")])
      def anim.getPartyIndexFromBallIndex(i); i; end
      PokeAccess::BattleLineup.animation_kinds(anim)
    end

    probe(:help_keys) do
      %w[help_q help_space help_f1 help_usekey].map do |f|
        PokeAccess::ControlsHelp.picture_key("Graphics/Pictures/Controls help/#{f}")
      end
    end

    probe(:totems) do
      tracker = Object.new
      def tracker.mapPositionHash; { "Bluepoint" => [0, 8, 4], "Casaba" => [0, 2, 4] }; end
      was = $waypoints_tracker
      $waypoints_tracker = tracker
      begin
        totem = PokemonRegionMap_Scene.new
        totem.pbMapScene(2)
        PokeAccess::TownMap.jump(totem, :right)
        fly = PokemonRegionMap_Scene.new
        fly.pbMapScene(1)
        PokeAccess::TownMap.jump(fly, :right)
        plain = PokemonRegionMap_Scene.new
        plain.pbMapScene(0)
        global = $PokemonGlobal
        $PokemonGlobal = Struct.new(:town_map_waypoints_showing).new(false)
        hidden = PokeAccess::TecTotems.squares(plain)
        $PokemonGlobal.town_map_waypoints_showing = true
        [[totem, fly].map { |s| [s.instance_variable_get(:@mapX), s.instance_variable_get(:@mapY)] },
         PokeAccess::TecTotems.squares(fly), hidden, PokeAccess::TecTotems.squares(plain)]
      ensure
        $waypoints_tracker = was
        $PokemonGlobal = global
      end
    end

    probe(:pc_dimmed) do
      faded = Object.new
      faded.instance_variable_set(:@faded, true)
      lit = Object.new
      lit.instance_variable_set(:@faded, false)
      box = Object.new
      box.instance_variable_set(:@pokemonsprites, [lit, faded])
      column = Object.new
      column.instance_variable_set(:@pokemonsprites, [faded])
      scene = Object.new
      scene.instance_variable_set(:@sprites, { "box" => box, "boxparty" => column })
      scene.instance_variable_set(:@screen, PokemonStorageScreen.new)
      [PokeAccess::Party.slot_marks(scene, 0), PokeAccess::Party.slot_marks(scene, 1),
       PokeAccess::Party.party_slot_marks(scene, 0)]
    end

    probe(:glance) do
      pk = Struct.new(:name, :level, :hp, :totalhp, :status, :statusCount, :afraid)
      pk.send(:define_method, :afraid?) { afraid }
      [PokeAccess::Info.pokemon_info(pk.new("Onix", 20, 30, 40, :NONE, 0, true)),
       PokeAccess::Info.pokemon_info(pk.new("Onix", 20, 30, 40, :BURN, 2, false)),
       PokeAccess::Party.status_slot(pk.new("Onix", 20, 30, 40, :BURN, 2, false))]
    end

    probe(:shields) do
      boss = Struct.new(:boss, :pokemon, :hp, :totalhp, :avatarPhase)
      boss.send(:define_method, :empowered?) { avatarPhase > 1 }
      full = boss.new(true, 3, 300, 300, 1)
      second = boss.new(true, 3, 150, 300, 2)
      last = boss.new(true, 3, 50, 300, 3)
      [[full, second, last].map { |b| PokeAccess::Battle.shown_hp(b, true) },
       [full, second].map { |b| PokeAccess::Battle.shown_marks(b) }]
    end

    probe(:splash) do
      ev = Object.new
      ev.instance_variable_set(:@index, 0)
      gone = Object.new
      gone.instance_variable_set(:@index, 1)
      intro = Scene_Intro.new(ev)
      [said { PokeAccess::TecTitle.splash(Scene_Intro.new(nil)) }, said { PokeAccess::TecTitle.splash(intro) },
       said { PokeAccess::TecTitle.splash(intro) }, said { PokeAccess::TecTitle.splash(Scene_Intro.new(gone)) }]
    end

    probe(:dex_types) do
      data = GameData::Species.get_species_form(:ODDISH, 0)
      [PokeAccess::PokedexInfoV21.shown_types(PokemonPokedexInfo_Scene.new, data, false),
       [:GRASS, :GHOST].map { |ty| PokeAccess::Data.type_name(ty) }]
    end

    probe(:dex_area) do
      scene = PokemonPokedexInfo_Scene.new
      scene.instance_variable_set(:@species, :ODDISH)
      scene.instance_variable_set(:@region, 0)
      scene.instance_variable_set(:@mapdata, [["Region", "map", [[3, 4, "Route 1"], [5, 6, "Cave"], [9, 9, "Bay"]]]])
      was = $PokemonGlobal
      $PokemonGlobal = Struct.new(:encounter_version).new(0)
      begin
        places = PokeAccess::PokedexInfoV21.area_places(scene)
      ensure
        $PokemonGlobal = was
      end
      text = PokeAccess::PokedexInfoV21.page_id(scene, 9)
      scene.instance_variable_set(:@showAreaMap, true)
      names = ["Route 1", "Cave"].map { |n| PokeAccess::DexEntry.place_name(n) }
      [places, text, PokeAccess::PokedexInfoV21.page_id(scene, 9), names]
    end

    probe(:dex_resort) do
      scene = PokemonPokedexInfo_Scene.new
      scene.at([[:SLAM, :TACKLE]], 0, 0)
      PokeAccess::TecDexMoves.watch(scene)
      PokeAccess::TecDexMoves.poll
      scene.at([[:TACKLE, :SLAM]], 0, 0)
      resorted = said { PokeAccess::TecDexMoves.poll }
      PokeAccess::TecDexMoves.unwatch
      resorted
    end

    probe(:box_marks) do
      %w[shiny_variant icon_trapped icon_item icon_item_super icon_item_inactive icon_item_super_inactive].map do |f|
        PokeAccess::Battle.marks_of(["Graphics/Pictures/Battle/#{f}"])
      end
    end

    probe(:first_member) do
      trainer = $Trainer
      begin
        $Trainer = Struct.new(:party).new([Struct.new(:name).new("Pikachu")])
        PokeAccess.dialogue_text("You too,  \\pfp.  I should be heading out.")
      ensure
        $Trainer = trainer
      end
    end
  RUBY

  profile "tectonic", WORLD, PLAY, "gamedata"

  test "the summary's move cursor says no types of the Pokemon's own, which its page leaves out" do
    assert_equal [1, []], played(:detail_types)
  end

  test "loads whole and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
    assert_equal "tectonic", played(:profile_name)
  end

  test "a tiling card is said with its place, a greyed one unavailable, and again when what it opened closes" do
    open, grey, still, nested, back, kind = played(:cards)
    assert_equal :trainer, kind, "back from a pause card, the info key answers with the trainer again"
    assert_equal [["Pokémon, 1 de 3", false]], open
    assert_equal [["DexNav, #{t(:opt_unavailable)}, 2 de 3", true]], grey
    assert_equal [], still
    assert_equal [["Summary, 1 de 1", false]], nested
    assert_equal [["DexNav, #{t(:opt_unavailable)}, 2 de 3", true]], back
  end

  test "the command buttons are named by the picture each mode draws, Docs and Forfeit in the mod's words" do
    wild, later, trainer = played(:commands)
    assert_equal %w[Fight Dex Ball Pokémon Info Run], wild
    assert_equal ["Fight", "Dex", t(:tec_cmd_docs), "Pokémon", "Info", "Cancel"], later
    assert_equal ["Fight", "Dex", t(:tec_cmd_docs), "Pokémon", "Info", t(:tec_cmd_forfeit)], trainer
  end

  test "a fight move's predicted outcome is the painted word, each foe named only when several show one" do
    one, two, none = played(:outcomes)
    assert_equal "Super", one
    assert_equal "#{t(:tec_outcome, :name => 'Onix', :outcome => 'Super')}. " \
                 "#{t(:tec_outcome, :name => 'Golbat', :outcome => "Neutral, #{t(:mv_power, :p => '90')}")}", two
    assert_nil none
  end

  test "a target choice in a single battle is said as a double battle's is, and only while it runs" do
    assert_equal [true, false], played(:target)
  end

  test "an avatar's further attacks keep the fight's last line on the info key, as the turn's own" do
    assert_equal ["Eevee loses 4 HP.", "Bite"], played(:extra_attack)
  end

  test "stat steps come from Tectonic's @steps" do
    assert_match(/\+2/, played(:steps))
    assert_match(/-1/, played(:steps))
  end

  test "a text page says its title and top line, each line scrolled to, the rest at the bottom, and its checkboxes" do
    open, down, same, hidden, tail = played(:pages)
    assert_equal [["Achievements: Main Story, [1/2]", false], ["First Steps. #{t(:tec_done)}", false]], open
    assert_equal [["Leave home.", true]], down
    assert_equal [], same
    assert_equal [["#{t(:msg_speaker_unknown)}. #{t(:tec_not_done)}. #{t(:tec_randomizer_off)}", true]], hidden
    assert_equal [["Keep going.", true]], tail
  end

  test "a tribe's title says the party members whose icons it shows" do
    assert_equal ["Loyal (2/3). Pikachu, Onix", "Bonus text.", nil, "Scrappy (3/3)"], played(:tribes)
  end

  test "the Style Points screen says the row with its final stat, then the value, final stat and pool, then the style" do
    open, moved, raised, bulk, confirm, info = played(:style)
    assert_equal [["Adjust Pikachu's Style. HP 10. Final Stats: 150. Style: Balanced. Pool: 30. ACTION/Z for quick set",
                   false]], open, "on opening, the title, the row, the style and the pool, queued"
    assert_equal [["Attack 10. Final Stats: 95", true]], moved
    assert_equal [["11. Final Stats: 96. Pool: 29", true], ["Style: Aggressive", false]], raised
    assert_equal [["Defense 0. Final Stats: 80. EHP: 120", true]], bulk
    assert_equal [["Confirm", true]], confirm
    assert_equal ["Adjust Pikachu's Style. HP 10. Final Stats: 150. Style: Balanced. Pool: 30",
                  "Adjust Pikachu's Style. Attack 11. Final Stats: 96. Style: Aggressive. Pool: 29", nil], info,
                 "the info key holds the screen as last drawn until it closes"
  end

  test "the move tutors' list says the tab once, then the focused move's sheet; an empty tab says None" do
    first, second, empty = played(:learner)
    assert_equal 1, first.length
    assert_match(/\APhysical\. MoveTACKLE/, first[0][0])
    assert_equal false, first[0][1]
    assert_match(/\AMoveSLAM/, second[0][0])
    assert_equal [["Special. None", true]], empty
  end

  test "a tutor's move says the marks its name is painted with and the bright rows of its panel" do
    stab, evo, plain, info = played(:learner_marks)
    sig = t(:tec_move_signature)
    assert_match(/\A(?:Physical\. )?MoveTACKLE, #{t(:tec_move_stab)}\. /, stab[0])
    assert_match(/\AMoveSLAM, #{t(:tec_move_stab)}, #{sig}\. /, stab[1])
    assert_match(/\A(?:Physical\. )?MoveTACKLE, #{t(:tec_move_stab_evo)}\. /, evo[0])
    assert_match(/\A(?:Physical\. )?MoveTACKLE\. /, plain[0])
    assert_match(/\AMoveSLAM, #{sig}\. /, plain[1])
    refute_match(/TAG|PRIORITY/, plain[0])
    assert_match(/\. TARGET: One\b/, plain[0])
    assert_match(/\. TAG: Punch\. PRIORITY: \+1\. TARGET: One\b/, plain[1])
    assert_match(/\AMoveSLAM, #{sig}\. .*TAG: Punch\. PRIORITY: \+1\. TARGET: One\z/, info)
  end

  test "the MasterDex's abilities page says a signature ability as its gold name marks it" do
    assert_equal "Overgrow. Ability 1. Grows. Leafy, #{t(:tec_ability_signature)}. Ability 2. Leaves.", played(:dex_abilities)
  end

  test "the summary's move detail and the info key's move sheet say the tag, priority and target its panel paints" do
    detail, info = played(:summary_move)
    assert_match(/\ASlam\. .*\. TAG: Punch\. PRIORITY: \+1\. TARGET: One\z/, detail)
    assert_match(/\ASlam\. .*\. TAG: Punch\. PRIORITY: \+1\. TARGET: One\z/, info)
    assert_equal 1, info.scan("TAG:").length
  end

  test "the binoculars say what is in view as it opens and as panning brings it in, once each, from the player" do
    view, outside = played(:binoculars)
    from = lambda { |dx, dy| t(:cam_from_player, :dirs => PokeAccess::Locator.dir_phrase(dx, dy)) }
    first = "Item, #{from.call(0, -12)}. Hiker, #{from.call(6, -14)}. West, #{from.call(-7, -12)}. " \
            "North, #{from.call(0, -19)}"
    assert_equal [[first, false], ["Rock, #{from.call(9, -12)}", false]], view,
                 "centerCameraOnSpot shows 7 tiles left to 8 right and 7 up to 4 down of the spot"
    assert_equal [], outside
  end

  test "a PokEstate plot's sign names the map while there, and a drive between plots of one landscape is said again" do
    own, sign, other, left = played(:estate)
    assert_equal 151, own
    assert_equal [nil, "PokÉstate 1 - Starters"], sign
    refute_equal "PokÉstate 1 - Starters", other
    refute_equal "PokÉstate 1 - Starters", left
  end

  test "the circuit board says the cell and the component with its position, again when a press turns it" do
    on, off, turned = played(:circuit)
    cell = t(:tec_circ_cell, :x => 4, :y => 4)
    assert_equal [["#{cell}, #{t(:tec_circ_turntable)}, #{t(:tec_circ_state, :n => 2, :tot => 4)}", false]], on
    assert_equal [["#{t(:tec_circ_cell, :x => 5, :y => 4)}, #{t(:tec_circ_empty)}", true]], off
    assert_equal [["#{cell}, #{t(:tec_circ_turntable)}, #{t(:tec_circ_state, :n => 3, :tot => 4)}", true]], turned
  end

  test "a MasterDex row reads its painted number, name and star, unknown where the game hides the species" do
    pika, mew, onix = played(:dex_rows)
    assert_match(/\A25, Pikachu, #{t(:tec_starred)}/, pika)
    assert_equal "151, #{t(:dex_unknown)}", mew
    assert_match(/\A95, Onix/, onix)
    refute_match(/#{t(:tec_starred)}/, onix)
  end

  test "the MasterDex entry's eleven pages are read as painted, but the first, the info page" do
    assert_equal [:page_info, :page_other, :page_other, :page_area], played(:dex_pages)
  end

  test "a MasterDex move list says the level or evolution mark before each move, and a tab of the other moves once" do
    level, egg, empty = played(:dex_moves)
    assert_match(/\A#{t(:tec_level, :n => 12)}\. MoveTACKLE/, level[0][0])
    assert_equal false, level[0][1]
    assert_match(/\A#{t(:tec_evo_move)}\. MoveSPLASH/, egg[0][0])
    assert_equal [["Special. None", true]], empty
  end

  test "a MoveDex entry page is said as painted, and while its learners scroll, the species under the cursor" do
    page, scrolled, again = played(:mdx_entry)
    assert_equal [["BY LEVEL. Bulbasaur", false]], page
    bulba, oddish, pika = [:BULBASAUR, :ODDISH, :PIKACHU].map { |sp| PokeAccess::Data.species_name(sp) }
    assert_equal [["#{bulba}, #{t(:tec_level, :n => 12)}, 1 de 2", true],
                  ["#{oddish}, #{t(:tec_evo_move)}, #{t(:dex_caught)}, 2 de 2", true],
                  ["#{pika}, #{t(:tec_level, :n => 20)}, #{t(:tec_in_party)}, 1 de 1", true]], scrolled
    assert_equal [], again
  end

  test "scrolling a MoveDex entry's details says the lines each step brings into view, and the info key what shows" do
    scrolled, info = played(:mdx_details)
    assert_equal [["Line 11", true], ["Line 12. Line 13", true], ["Line 3", true], ["Line 1. Line 2", true],
                  ["Line 11. Line 12. Line 13", true]], scrolled, "and nothing on Back, which returns to the top"
    assert_equal [(2..11), (1..10)].map { |r| r.map { |i| "Line #{i}" }.join(". ") }, info
  end

  test "the MoveDex list says its move on every repaint: opening, moving, back from an entry, sorted, never on closing" do
    said = played(:mdx_list)
    assert_match(/\AMoveDex \(3\)\. MoveSPLASH/, said[:open][0][0])
    assert_equal [1, false], [said[:open].length, said[:open][0][1]]
    { :down => /\AMoveSLAM/, :entry => /\AMoveSLAM/, :sort => /\AMoveDex \(3\)\. MoveTACKLE.*ACTION\/Z to search further\./ }.each do |step, line|
      assert_match line, said[step][0][0], step.to_s
      assert_equal [1, true], [said[step].length, said[step][0][1]], step.to_s
    end
    assert_equal [], said[:close]
  end

  test "the MoveDex's search grid says its button again after a search that finds nothing, and the list once it closes" do
    title, first, back, list = played(:mdx_grid)
    assert_equal [["Choose a Search", false], ["Name, 1 de 6", false]], [title, first]
    assert_equal ["Name, 1 de 6", true], back
    assert_match(/\AMoveDex \(1\)\. MoveSLAM/, list[0])
  end

  test "the DexNav names each form its icons show of a species the map has in several, and hides an unseen one" do
    west, east = shellos
    assert_equal [["DexNav: Feebas' Fin", false], ["Puddle. #{west}, 1 de 4", false],
                  ["#{east}, 2 de 4", true], ["SpeciesODDISH, 3 de 4", true], ["Unknown, 4 de 4", true]], played(:dexnav)[:grid]
  end

  test "back on the DexNav from the species' menu or the MasterDex, the species is said again, with its new star" do
    west = shellos[0]
    assert_equal [["#{west}, 1 de 4", true], ["#{west}, 1 de 4", true], ["#{west}, #{t(:tec_starred)}, 1 de 4", true]],
                 played(:dexnav)[:menu][2..-1]
  end

  test "a DexNav search says what its window shows once found, and the info key keeps it on the map while it lasts" do
    out = played(:dexnav)
    found = "#{shellos[1]}. Sticky Hold. No item. Mirror Coat"
    assert_equal [["#{shellos[1]}, 2 de 4", true], [found, false]], out[:search][2..-1]
    assert_equal 0, out[:map].index(found), out[:map]
    refute_includes out[:over].to_s, "Sticky Hold"
  end

  test "an item's text screen says and keeps each window it paints, and the scrollable choice its text and place once" do
    journal, outside, choice, journal_info = played(:texts)
    assert_equal [["Page 2", false], ["The rain fell.", false]], journal
    assert_equal "Page 2. The rain fell.", journal_info[0], "the info key holds the page while it is open"
    refute_equal journal_info[0], journal_info[1], "and forgets it when the page closes"
    assert_equal [], outside
    assert_equal [["You win!, 1 de 2", true], ["Good game., 2 de 2", true]], choice
  end

  test "the healing display says each Pokemon it restores, before the bars fill" do
    want = [t(:tec_heal_row, :name => "Pikachu", :from => 20, :to => 35),
            t(:tec_heal_row, :name => "Mew", :from => 10, :to => 10)].join(". ")
    assert_equal [[want, false]], played(:healing)
  end

  test "the Battle Guide says its title and each explanation after its row, and forgets it on the info key on closing" do
    said_lines, inside, after = played(:guide)
    assert_equal [["Battle Guide", false], ["Moves have types.", false]], said_lines
    assert_equal "Moves have types.", inside
    refute_equal "Moves have types.", after, "the explanation is forgotten when the guide closes"
  end

  test "the passability is plain, and asking it never shows the dragon flame's surf message" do
    asked, messages, plain = played(:surf)
    assert_equal false, asked
    assert_equal ["Your flame would go out if you surfed now!"], messages
    assert plain
  end

  test "the adaptive category has a word; the others keep core's" do
    assert_equal [t(:tec_cat_adaptive), t(:cat_physical)], played(:category)
  end

  test "no move works the field: Surf is the Surfboard's, unless a flame is carried, and the items clear the obstacles" do
    none, board, flame, surf_name, board_name, gates = played(:field_moves)
    assert_equal [false, false, false, false, false, false], none
    assert_equal [true, false], [board, flame]
    assert_equal board_name, surf_name
    assert_equal [[:loc_rock_smash, :DYNAMITESTICK], [:loc_bush, :ALLOYEDBLADE], nil], gates
  end

  test "the matchup pages say each label's types, the x4 and x0.25 ones first and marked, None where none" do
    wired, attack, other, move = played(:matchups)
    weak = "#{t(:tec_type_x4, :type => 'TypeICE')}, TypeFIRE"
    resist = t(:tec_type_quarter, :type => "TypeWATER")
    assert_equal "DEF. MATCHUPS. [4/10]. SpeciesBULB. Weak: #{weak}. Resist: #{resist}. Immune: TypeNORMAL", wired
    assert_equal "ATK. MATCHUPS. [5/10]. SpeciesBULB. Super: TypeWATER. Not Very: None. No Effect: None", attack
    assert_nil other
    assert_equal "MATCHUPS. [3/5]. Ember. Super: TypeGRASS. Not Very: TypeWATER. No Effect: None", move
  end

  test "the MasterDex's evolutions and forms cursors say the focused entry and its place, only while they run" do
    outside, evo, forms, after = played(:dex_cursor)
    assert_nil outside
    assert_equal ["SpeciesIVY at level 16. 1 de 2", "SpeciesVENU at level 32 (through SpeciesIVY). 2 de 2"], evo
    assert_equal ["SpeciesBULB. 1 de 2", "Mega Form. 2 de 2"], forms
    assert_nil after
  end

  test "Voltorb Flip played for points says the panel's points under its labels; played for coins, core's coins" do
    points, coins = played(:voltorb)
    assert_equal [t(:mg_level, :n => 2), "Total points: 300", "New points: 40"], points
    assert_equal [t(:mg_level, :n => 2), t(:mg_coins, :n => 300), t(:mg_vf_earned, :n => 40)], coins
  end

  test "the quest log's overview follows the stage, and the reward is said while the quest runs, unset ones as such" do
    assert_equal ["Q1 at stage 2", "Rare Candy", t(:quest_unset)], played(:quest)
  end

  test "an editor name's flags and the mapper's note are no name; a flag names its object, a sheet its avatar" do
    own, names, hidden = played(:naming)
    assert_equal ["Trainer", "Trainer", "", "", "", "Trainer", "Prof. Pinewood", "Trainer", "Trainer", "Trainer", "", "", "", "", "", ""],
                 own, "a trainer flag names a trainer by its battle whatever the mapper wrote beside it; a fake time " \
                      "teleporter, a shadow block, the follower's slot and what an event hides give no name of their own"
    assert_equal [t(:tec_candy_rock), t(:tec_warp_crystal), nil, t(:tec_light), t(:loc_big_rock), "SpeciesTENTACRUEL",
                  nil, t(:tec_boat)], names
    assert_equal [true, false, false], hidden
  end

  test "the healing machines of two houses, which the map draws under an event with no name, are said" do
    machine = t(:loc_healing_machine)
    assert_equal [machine, machine, t(:loc_object)], played(:healing_machines)
  end

  test "a border crossed by script and a door of the game's own are exits to the map their call names" do
    dests = [[56, 38, 54], [278, 20, 27], [269, 18, 14], [128, 18, 26], [254, 13, 20], [291, 17, 16]]
    assert_equal dests.map { |d| [d, true, true] }, played(:ways)
  end

  test "a PokEstate's sides are exits named as the sign of the plot they lead to, its gate and the contest's pier lead back" do
    sides, stand_in, back, contest = played(:plots)
    exit_to = lambda { |plot| t(:loc_exit_to, :map => plot) }
    assert_equal [[exit_to.call("PokÉstate 40"), true, [:exit]], [exit_to.call("PokÉstate 2 - Starters"), true, [:exit]]], sides[0, 2]
    refute_match(/PokÉstate/, sides[2][0], "a door is named as any other")
    assert_equal [136, 59, 165], [stand_in, back, contest]
  end

  test "a crystal reservoir, its crystals and the canyon's soil are named by what they are now, not by their flags" do
    assert_equal [:tec_mirror_reservoir, :tec_crystal_buds, :tec_crystal_climb, :tec_latent_soil, :tec_latent_seedling].map { |k| t(k) },
                 played(:growth)
  end

  test "a trainer's Pokemon is named by its cry with its trainer, a class and a name as the trainer, flags as nothing" do
    named, own = played(:followers)
    mine = lambda { |who| t(:tec_follower_of, :pokemon => "SpeciesMACHOP", :trainer => who) }
    assert_equal [mine.call("Johnate"), mine.call("Eko"), "SpeciesMACHOP", "SpeciesWIGGLYTUFF", nil,
                  "Recluta Aqua Leah", nil, "SpeciesFROSLASS", "SpeciesVESPIQUEN", "SpeciesAGEODUDE",
                  mine.call("Johnate"), "SpeciesTORNADUS"], named, "a follower is named by the sheet it shows when its page plays no cry"
    assert_equal ["", "", "", "", "", "", "Yezera"], own, "a follower(...) flag leaves nothing of the mapper's label"
  end

  test "one of the cast goes by their name alone, a note on what someone is for by none, and a masked villain by neither" do
    assert_equal ["", "Farid", "Yezera", "Imogene", "Vanya", "Tamarind", "", "", "Raikou guard", "Arthur", "Aimless swimmer",
                  "Beacon", ""], played(:sheets)
    assert_equal ["Villano enmascarado"] * 2, played(:masked), "their class as the game names it"
  end

  test "whoever the editor names by a note is said by what their sheet draws, and a light on someone names no one" do
    assert_equal [t(:loc_look_old_woman), t(:loc_shopkeeper), t(:loc_look_man), t(:tec_binoculars), t(:tec_space_time_shard),
                  t(:rv_thing_paper)], played(:looks)
  end

  test "the title says its version and the out-of-date notice after its prompt, as painted" do
    stale, current = played(:title)
    assert_equal 1, stale.length
    assert stale[0][0].end_with?(". Version 3.4.2. OUT OF DATE"), stale.inspect
    assert current[0][0].end_with?(". Version 3.4.2"), current.inspect
  end

  test "the speaker setSpeaker names leads a message only while showSpeaker paints its box, and none once removed" do
    set, shown, hidden, removed = played(:speaker)
    assert_equal [], set, "setSpeaker leaves the box hidden: a script's pbMessage after it paints no name"
    assert_equal ["Tamarind"], shown
    assert_equal [], hidden, "hidden again after each message: an item's notice after a spoken line has no speaker"
    assert_equal [], removed
  end

  test "the keys the game paints are said as painted, and the notes that only say what is seen name it" do
    search, further, info, notes = played(:hints)
    assert_equal ["ACTION/Z to search.", "ACTION/Z to search further.", "Toggle Info: ACTION/Z"], [search, further, info]
    assert_equal [t(:tec_one_way_gate), t(:tec_brazier), t(:tec_sunflower), nil], notes
  end

  test "a fake wall is left out while it shows as wall, and once opened is the locator's again" do
    each, wired = played(:fake_walls)
    assert_equal [true, false, true, false, false, true, false], each
    assert_equal true, wired
  end

  test "Battle Info's stat table says each value after its column's painted name" do
    assert_equal ["Lapras", "Atk: Step +1, Mult 1.5x, Value 150", "Acc: Step 0, Mult 1.0x, Value 100"],
                 played(:info_table)
  end

  test "an avatar with several health bars says how many still hold hit points, as its box draws them" do
    pct = lambda { |n| t(:bt_hp_pct, :n => n) }
    bars = lambda { |n| t(:tec_hp_bars, :n => n, :tot => 3) }
    assert_equal ["#{pct.call(84)}, #{bars.call(3)}", "#{pct.call(67)}, #{bars.call(2)}", "#{pct.call(0)}, #{bars.call(0)}",
                  pct.call(50), pct.call(50), "#{pct.call(67)}, #{bars.call(2)}"], played(:bars),
                 "101 hit points split as 33.67 a bar: 67 leaves the third bar empty"
  end

  test "the party lineup says each ball as its animation drew it, a Pokemon unable by default's as healthy" do
    assert_equal [:ok, :status, nil], played(:lineup)
  end

  test "the boulders pushed by pbPushThisEvent are pulled too, as the action button facing one does" do
    assert played(:pulls)
  end

  test "a status icon is said as drawn: fear first, a severe burn or numbness while its count runs, an avatar's two" do
    afraid, severe, burn, fainted, none, pc, pc_none, boss, (brn, numb, psn, frost), header = played(:statuses)
    assert_equal t(:tec_afraid), afraid
    assert_equal t(:tec_severe, :s => brn), severe
    assert_equal brn, burn
    assert_equal t(:pk_fainted), fainted
    assert_nil none
    assert_equal ", #{t(:tec_severe, :s => numb)}", pc, "the PC draws the status icon beside the level"
    assert_equal "", pc_none
    assert_equal "#{psn}, #{t(:tec_severe, :s => frost)}", boss
    assert_equal [t(:tec_afraid), t(:tec_severe, :s => brn)], header, "the summary's header draws the same icon"
  end

  test "a shiny variant's star is said as such where drawn, and as the plain star the PC draws for it" do
    assert_equal [t(:tec_shiny_variant), t(:pk_shiny), t(:tec_shiny_variant), [t(:pk_shiny), :full]],
                 played(:shiny_variant)
  end

  test "a Pokemon holding several items, with no single item reader, is said to hold one" do
    icon, none, list = played(:held_items)
    assert_equal t(:pty_item), icon
    assert_nil none
    assert_equal [:ORANBERRY, :LEFTOVERS], list
  end

  test "with the move panel open, a fight button says the panel and its shade, not the button's own parts again" do
    assert_equal [1, true, 0], played(:fight_panel)
  end

  test "a fight button says the shade or the glow painted over it" do
    assert_equal [t(:tec_move_dimmed), t(:tec_move_highlighted), nil], played(:fight_marks)
  end

  test "the battle's move panel says the PP left over the move's own total" do
    battle, dex = played(:panel_pp)
    assert_match(/\b3\b/, battle)
    assert_match(/\b15\b/, battle)
    refute_match(/\b3\b/, dex)
  end

  test "an Illusion's types are the disguise's" do
    assert_equal [PokeAccess::Data.type_name(:FIRE)].compact, played(:illusion)
  end

  test "a quest's second page paints no stage, and an empty tab says the None it paints" do
    lines, empty = played(:quest_page)
    assert lines.none? { |l| l.include?("3") }, lines.inspect
    assert_equal "None", empty
  end

  test "a shown Totem is not the fly icon" do
    assert_equal false, played(:fly_marks)
  end

  test "an options page says its title and keeps the first option's help, and an Exit row with no help empties it" do
    heard, first, kind = played(:option_help)
    assert_equal [["Audio Options", false]], heard
    assert_equal "Sets the speed.", first
    assert_nil kind
  end

  test "the options' Controls warns that mkxp-z's window needs a mouse" do
    assert_equal [[t(:controls_window), true]], played(:controls)
  end

  test "starring a MasterDex species changes its row's witness, so the row is said again, unless the row hides it" do
    assert_equal [false, true, 3], played(:dex_star)
  end

  test "the PC's multiselection says each toggle, nothing when a full box refuses one, and marks the plus's slots" do
    on, marks, off, full = played(:multiselect)
    assert_equal [], full
    assert_equal [[t(:tec_pc_selected), true]], on
    assert_equal [[t(:tec_pc_selected)], [], [t(:tec_pc_selected)]], marks
    assert_equal [[t(:tec_pc_unselected), true]], off
  end

  test "in a double battle the command menu names the Pokemon choosing, which only its bouncing box shows" do
    two, one = played(:commander)
    assert_equal [["Onix", false], ["Fight", false]], two
    assert_equal [["Fight", false]], one
  end

  test "a hit under a damage number is said in hit points, and the number too where it is another, as in a knockout" do
    shown, hidden = played(:numbers)
    assert_equal [figures(:bt_lose, 42, 58), figures(:bt_lose, 30, 0), t(:zdmg_number, :n => 90), t(:zdmg_number, :n => 20)],
                 shown.map(&:first)
    assert_equal [share(:bt_lose, 42, 58), share(:bt_lose, 30, 0)], hidden.map(&:first)
  end

  test "damage that is no move's has its number too, a heal none" do
    assert_equal [figures(:bt_lose, 12, 88), share(:bt_gain, 10, 98)], played(:indirect_numbers).map(&:first)
  end

  test "a MasterDex search that changes nothing says again the button the cursor stayed on" do
    back, done, label = played(:dex_search_back)
    assert_equal 1, back.length
    assert_match(/#{Regexp.escape(label)}/, back[0][0])
    assert_equal [], done
  end

  test "the MasterDex's header says its search key last, and leaves it out while key hints are off" do
    list, found = "MasterDex, Seen: 1, Owned: 1", "MasterDex, Search results 12"
    assert_equal [[["#{list}, ACTION/Z to search.", false]], [["#{found}, ACTION/Z to search further.", false]]],
                 played(:dex_header)[0]
    assert_equal [[[list, false]], [[found, false]]], played(:dex_header)[1]
  end

  test "the controls help names the quicksave and bicycle keys its Q and Space pictures show" do
    assert_equal ["Q", t(:key_space), "F1", "C"], played(:help_keys)
  end

  test "the town map's jump keys go through the Totems its waypoint screen draws, and the fly points in fly mode" do
    squares, fly_set, hidden, shown = played(:totems)
    assert_equal [[8, 4], [12, 4]], squares
    assert_equal [nil, nil], [fly_set, hidden], "fly mode, and the plain map with its Totems hidden, keep the fly points"
    assert_equal [[8, 4], [2, 4]].sort, shown.sort, "the plain map with its Totems shown jumps through them"
  end

  test "a PC slot whose icon a choice among the boxes dims says so, in the box and in the party column" do
    assert_equal [[], [t(:tec_pc_dimmed)], [t(:tec_pc_dimmed)]], played(:pc_dimmed)
  end

  test "the info key on a party member says its state slot as the party draws it: fear, a severe status" do
    afraid, severe, slot = played(:glance)
    assert afraid.end_with?(" #{t(:tec_afraid)}."), afraid
    refute_nil slot
    assert severe.end_with?(" #{slot}."), severe
  end

  test "an avatar's shielded bars are said with its bars, and its golden name once past the first phase" do
    hp, marks = played(:shields)
    pct = lambda { |n| t(:bt_hp_pct, :n => n) }
    bars = lambda { |n| t(:tec_hp_bars, :n => n, :tot => 3) }
    shielded = lambda { |n| t(:tec_hp_bars_shielded, :n => n) }
    assert_equal ["#{pct.call(100)}, #{bars.call(3)}, #{shielded.call(2)}",
                  "#{pct.call(50)}, #{bars.call(2)}, #{shielded.call(1)}", "#{pct.call(17)}, #{bars.call(1)}"], hp
    assert_equal [[], [t(:tec_golden_name)]], marks
  end

  test "the splash's credits are said once while the intro is on them, not before the scene is set nor after" do
    early, first, again, late = played(:splash)
    assert_equal [], early
    credits = "Pokémon Essentials. 2011-2021 Maruno. 2007-2010 Peter O. Based on work by Flameguru"
    assert_equal [[credits, false]], first
    assert_equal [[], []], [again, late]
  end

  test "a MasterDex entry says the types the info page draws for every species, caught or not" do
    shown, names = played(:dex_types)
    assert_equal names, shown
    refute_empty shown
  end

  test "the MasterDex area page with its map up says the places its squares light" do
    places, text, map, names = played(:dex_area)
    assert_equal names, places
    assert_equal [:page_other, :page_area], [text, map]
  end

  test "a MasterDex move list sorted anew under the same cursor says the move now there" do
    resorted = played(:dex_resort)
    assert_equal 1, resorted.length
    assert_match(/MoveTACKLE/, resorted[0][0])
  end

  test "a message names the party's first member where the game writes its code" do
    assert_equal "You too, Pikachu. I should be heading out.", played(:first_member)
  end

  test "the databox's shiny variant, trap and item icons are marks, a Super Item's and a greyed one's apart" do
    assert_equal [[t(:tec_shiny_variant)], [t(:tec_trapped)], [t(:pty_item)], [t(:tec_item_super)],
                  [t(:tec_item_inactive)], [t(:tec_item_super_inactive)]], played(:box_marks)
  end

  private

  # Shellos' two forms, as the DexNav says each.
  def shellos
    ["West Sea", "East Sea"].map { |form| t(:enc_form, :name => "SpeciesSHELLOS", :form => form) }
  end

  # The line of a change of Onix's hit points under a number, in hit points.
  def figures(verb, n, left)
    t(:bt_hp_change, :name => "Onix", :verb => t(verb), :n => n, :rest => t(:bt_hp_pct, :n => left))
  end

  # The line of a change of Onix's hit points with no number, as the share of its bar.
  def share(verb, n, left)
    t(:bt_hp_change_pct, :name => "Onix", :verb => t(verb), :n => n, :rest => t(:bt_hp_pct, :n => left))
  end
end
