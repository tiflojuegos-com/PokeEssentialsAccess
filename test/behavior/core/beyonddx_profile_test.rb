# The Pokemon Beyond DX profile loaded whole, over doubles with the shape of its scripts: the Modular Pause Menu, the
# Habitat List and its pages, the Pokedex list's habitat key, the summary's EV/IV page, the Pokedex entry's info, forms
# and data pages, the trainer card's level cap, the old BW Phenomena, the Next Generation fight window's Mega button, the
# battle bag, the ghost battles, Illusion's level, the Team Rocket map and the locator's names. In a process of its own,
# since its overrides would reach every other test here.
class BeyonddxProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    require "stringio"

    MessageTypes.const_set(:MapNames, 9) unless MessageTypes.const_defined?(:MapNames)
    MessageTypes.const_set(:PlaceDescriptions, 4) unless MessageTypes.const_defined?(:PlaceDescriptions)
    # The Elite Battle System's Next Generation style (0000_Settings.rb).
    EBUISTYLE = 2
    def pbGetFSpeciesFromForm(species, _form); species; end

    # The options (0150_PScreen_Options.rb): the text box opens with the first row's help and is written again only as the
    # row changes.
    class PokemonOption_Scene
      Rows = Struct.new(:index) { def [](_row); 0; end }
      def pbStartScene(_inloadscreen = false)
        @sprites = { "textbox" => FakeTextWin.new("Adjust the volume of the background music."), "option" => Rows.new(0) }
      end
      def frames(count); count.times { pbUpdate }; end
      def pbUpdate; end
      def pbEndScene; end
    end

    def pbPocketNames
      ["", "Items", "Medicine", "Poké Balls", "TMs & HMs", "Berries", "Battle Items", "Key Items"]
    end

    # The player's caught and seen flags by species, as the habitat panels and the data page test them.
    class TestTrainer
      def owned; $bdx_owned ||= []; end
      def seen; $bdx_seen ||= []; end
    end

    # The dex data's base stats (offset 10: HP, Attack, Defense, Speed, Sp. Atk, Sp. Def) for every species.
    class FakeDexData
      STATS = [45, 49, 50, 46, 65, 66]
      alias_method :fgetb_types, :fgetb
      def fgetb
        off = @pos % 76
        @pos += 1 if off == 17
        return 8 if off == 17
        return fgetb_types unless off >= 10 && off <= 15
        @pos += 1
        STATS[off - 10]
      end
    end

    # The species the disguised Pokemon's script calls name.
    { :ELECTRODE => 101, :DRATINI => 147 }.each { |k, v| PBSpecies.const_set(k, v) unless PBSpecies.const_defined?(k) }

    # v17.2's pbRgssOpen over the town map data (region 0's points): the file read inside its block, nil returned.
    def pbRgssOpen(file, _mode = nil)
      $bdx_opened = file
      points = [[9, 3, "DIAN", "Xingjing City"], [12, 7, "SUHAYL", nil], [11, 15, "ZELENE", "Naban City"]]
      yield StringIO.new(Marshal.dump([[nil, nil, points]]))
      nil
    end

    # 0188_LavenderGhostBattle.rb's switch for the ghost maps, here a global.
    def isGhostEncountersActive?; $bdx_ghost ? true : false; end

    # The v17.2 trainer card, the only one the game has: its front paints the level cap after the badges held.
    Object.send(:remove_const, :PokemonTrainerCardScene)
    class PokemonTrainerCard_Scene
      def pbDrawTrainerCardFront
        pbDrawTextPositions(nil, [["Username", 34, 64, 0, nil, nil], ["Red", 302, 64, 1, nil, nil],
                                  ["20", 185, 310, 2, nil, nil]])
        pbDrawImagePositions(nil, [["Graphics/Pictures/Trainer Card/icon_badges", 73, 310, 0, 0, 32, 32],
                                   ["Graphics/Pictures/Trainer Card/icon_badges", 121, 310, 32, 0, 32, 32]])
      end
    end

    # The Modular Pause Menu's entry table (MODMN.rxdata): the names its refresh leaves, the player's own for the card.
    module MenuHandlers
      NAMES = { :POKEDEX => "Pokédex", :POKEMON => "Pokémon", :BAG => "Bag", :TRAINER => "Red", :SAVE => "Save" }
      def self.getName(ref); NAMES[ref]; end
    end

    # The pause menu's scene: the opening paints the Safari box, then refreshes and updates, as its pbStartScene does.
    class PokemonPauseMenu_Scene
      attr_accessor :index, :entries
      def initialize(index, box = []); @index = index; @box = box; end
      def pbStartScene; pbDrawTextPositions(nil, @box); refresh; update; end
      def refresh; @entries = [:POKEDEX, :POKEMON, :BAG, :TRAINER, :SAVE]; end
      def update; :frame; end
      def pbEndScene; :closed; end
    end

    # 0223_Habitat List.rb: the kinds' order, the list window over its rows, the list scene's title and a place's pages.
    module HabitatConfig; TypeOrder = [:grass, :place, :surf, :fish]; end
    class Window_HabitatList < Window_DrawableCommand
      def initialize(commands, index); @commands = commands; @index = index; end
      def index; @index; end
    end
    class PokemonHabitatList_Scene
      def pbStartScene; pbDrawTextPositions(nil, [["Habitat List", 256, 2, 2, nil, nil]]); end
      def pbEndScene; end
    end
    class HabitatDetailScene
      def pbStartScene(index, list, _region)
        @labels = { :grass => "Pokémon found in tall grass", :place => "Pokémon found in this place",
                    :surf => "Pokémon found by surfing", :fish => "Pokémon caught with a rod" }
        @habitat = list[index]
        @order = [:grass, :surf]
        @page = 0
        drawPage(@page)
      end
      def turn(page); @page = page; drawPage(@page); end
      def drawPage(page); @encounter = @habitat[:encounters][@order[page]]; end
      def pbEndScene; end
    end

    # The Pokedex list with its habitat button, shown once a habitat is recorded.
    class PokemonPokedex_Scene
      def initialize(shown); @sprites = { "habitat_button" => Struct.new(:visible).new(shown) }; end
      def pbStartScene; end
    end

    # The summary's fifth page as 0144_PScreen_Summary.rb paints it, under v17's name for the scene.
    Object.send(:remove_const, :PokemonSummaryScene)
    class PokemonSummary_Scene
      attr_accessor :pokemon
      def initialize(pk); @pokemon = pk; end
      def drawPage(page); drawPageFive(@pokemon) if page == 5; end
      def drawPageFive(_pk)
        pbDrawTextPositions(nil, [["HP", 248, 88, 0, nil, nil], ["4/31", 456, 88, 1, nil, nil],
                                  ["Potential", 352, 284, 0, nil, nil]])
        drawTextEx(nil, 224, 316, 282, 2, "This Pokémon's potential is decent overall.")
      end
    end

    # The Pokedex entry's forms and data pages as 0142_PScreen_PokedexEntry.rb paints them.
    class PokemonPokedexInfo_Scene
      LABELS = ["HP", "Attack", "Defense", "Sp. Atk.", "Sp. Def.", "Speed"]
      def initialize(species); @species = species; @form = 0; end
      def drawPage(page)
        case page
        when 1 then drawPageInfo
        when 2 then drawPageForms
        else drawPageData
        end
      end
      def drawPageInfo
        rows = [["001  #{PBSpecies.getName(@species)}", 216, 44, 0, nil, nil], ["Height", 282, 162, 0, nil, nil],
                ["Weight", 282, 194, 0, nil, nil]]
        rows.push($Trainer.owned[@species] ? ["Seed Pokémon", 216, 76, 0, nil, nil] : ["????? Pokémon", 216, 76, 0, nil, nil])
        pbDrawTextPositions(nil, rows)
      end
      def drawPageForms
        pbDrawTextPositions(nil, [[PBSpecies.getName(@species), 256, 296, 2, nil, nil], ["Male", 256, 328, 2, nil, nil]])
      end
      def drawPageData
        rows = []
        LABELS.each_with_index { |l, i| rows.push([l, 260, 52 + i * 32, 0, nil, nil]) }
        if $Trainer.owned[@species]
          drawTextEx(nil, 40, 264, 432, 3, "Bulbasaur are green.")
        else
          6.times { |i| rows.push(["???", 354, 52 + i * 32, 0, nil, nil]) }
        end
        pbDrawTextPositions(nil, rows)
      end
      def pbEndScene; end
    end

    # 0225_BW Phenomena.rb's Phenomenon, its kind a plain symbol.
    class Phenomenon
      attr_accessor :x, :y, :type
      def initialize(type, x, y); @type = type; @x = x; @y = y; end
      def drawAnim(sound); sound; end
    end

    # 0213_EliteBattle_3.rb's Next Generation windows and its battle bag.
    class NextGenCommandWindow; def refreshCommands; end; def update; end; end
    class NextGenDataBox
      attr_reader :battler
      def initialize(loaded, battler, scene); @loaded = loaded; @battler = battler; @scene = scene; end
      def disposed?; false; end
      def getBattler(b); b; end
      def refresh; end
    end
    class NextGenFightWindow
      def battler=(b); @battler = b; end
      def update; end
      def megaButtonTrigger; end
    end
    class NewBattleBag
      def initialize(index); @index = index; @selPocket = 0; end
      def show; end
      def update; end
      def useItem?; true; end
    end
  RUBY

  PLAY = <<-'RUBY'
    def habitat
      { :mapIDs => [5], :encounters => { :grass => { :list => [1, 4, 7, 9], :seen => true, :owned => false },
                                         :surf => { :list => [4], :seen => true, :owned => true } } }
    end

    # An event of map wearing sprite on its one action page, whose list runs the commands given (a line of text if none).
    def bdx_event(name, sprite, cmds = nil, map = 5, id = 3)
      list = (cmds || [TestCmd.new(101, ["..."])]) + [TestCmd.new(0, [])]
      page = TestPage.new(:trigger => 0, :sprite => sprite, :list => list)
      event = TestGameEvent.new(:id => id, :x => 5, :y => 5, :name => name, :pages => [page])
      event.instance_variable_set(:@map_id, map)
      event
    end

    # A foe of the ghost battles' shape: its slot, level and types, its box's sex sign and a shiny Pokemon.
    def bdx_foe
      foe = Struct.new(:index, :owned, :level, :name).new(1, true, 30, "Ghost")
      def foe.isMega?; false; end
      def foe.isShiny?; true; end
      def foe.pbTypes(_all = false); [12]; end
      foe
    end

    probe(:profile_name) { PokeAccess::Game.profile_name }
    probe(:panel_ball) do
      def pbBallTypeToBall(type); type; end
      pk = Struct.new(:ballused).new(3)
      [PokeAccess::Party.panel_marks(pk), PokeAccess::I18n.t(:sum_ball, :b => PokeAccess::Summary.ball_name(pk))]
    end
    probe(:plain_passability) { PokeAccess::World::Probe.plain? }
    probe(:pause_box) do
      scene = PokemonPauseMenu_Scene.new(2, [["Steps: 120/600", 16, 60, 0, nil, nil], ["Balls: 30", 16, 110, 0, nil, nil]])
      said { scene.pbStartScene; scene.update; scene.update }
    end
    probe(:pause_moves) do
      $Trainer.define_singleton_method(:name) { "Red" }
      scene = PokemonPauseMenu_Scene.new(0)
      scene.pbStartScene
      said { scene.update; scene.index = 3; scene.update }
    end
    probe(:habitat_rows) do
      rows = [[0, 5, { :fish => { :alert => true }, :grass => { :owned => true, :seen => true }, :surf => { :seen => true } }, true],
              [1, 6, { :place => {} }, false]]
      [PokeAccess::Menus.focused_text(Window_HabitatList.new(rows, 0)),
       PokeAccess::Menus.focused_text(Window_HabitatList.new(rows, 1))]
    end
    probe(:habitat_title) { said { PokemonHabitatList_Scene.new.pbStartScene } }
    probe(:habitat_pages) do
      $bdx_owned = [nil, true]
      $bdx_seen = [nil, true, nil, nil, true]
      scene = HabitatDetailScene.new
      [said { scene.pbStartScene(0, [habitat], 0); scene.turn(1) }, PokeAccess::Info.info_text]
    end
    probe(:dex_hint) do
      [said { PokemonPokedex_Scene.new(true).pbStartScene }, said { PokemonPokedex_Scene.new(false).pbStartScene }]
    end
    probe(:summary_five) { said { PokemonSummary_Scene.new(Object.new).drawPage(5) }.map { |l| l[0] } }
    probe(:dex_pages) do
      $bdx_owned = [nil, true]
      caught = PokemonPokedexInfo_Scene.new(1)
      unseen = PokemonPokedexInfo_Scene.new(2)
      said { caught.drawPage(2); caught.drawPage(3); unseen.drawPage(3) }.map { |l| l[0] }
    end
    probe(:phenomenon) do
      phn = Phenomenon.new(:grass, $game_player.x + 2, $game_player.y)
      [said { phn.drawAnim(true); phn.drawAnim(true) }, PokeAccess::Locator.dir_phrase(2, 0)]
    end
    probe(:mega_button) do
      fw = NextGenFightWindow.new
      fw.battler = Object.new
      said { fw.megaButtonTrigger; fw.megaButtonTrigger }
    end
    probe(:battle_bag) do
      (0..3).map do |i|
        bag = NewBattleBag.new(i)
        said { bag.show; bag.update; bag.update }.map { |l| l[0] }
      end
    end
    probe(:battle_bag_info) do
      bag = NewBattleBag.new(0)
      [{ :@selPocket => 2, :@pname => "Medicine", :@pages => 1, :@pocket => [[3, 2]], :@item => 0 }, { :@back => true },
       { :@selPocket => 0 }].map do |state|
        state.each { |k, v| bag.instance_variable_set(k, v) }
        bag.update
        PokeAccess::Info.info_text
      end
    end
    probe(:dex_info) do
      $bdx_owned = [nil, true]
      caught = PokemonPokedexInfo_Scene.new(1)
      seen = PokemonPokedexInfo_Scene.new(2)
      [said { caught.drawPage(1) }.map { |l| l[0] }, PokeAccess::Info.info_text, said { seen.drawPage(1) }.map { |l| l[0] }]
    end
    probe(:help_keys) do
      %w[help_Zkey help_Xkey help_Ckey help_Vkey help_Fkey help_f6 help_arrows].map do |f|
        PokeAccess::ControlsHelp.picture_key("Graphics/Pictures/Controls help/#{f}")
      end
    end
    probe(:card_cap) { said { PokemonTrainerCard_Scene.new.pbDrawTrainerCardFront }.map { |l| l[0] } }
    probe(:ghost_battle) do
      noted = []
      PokeAccess::Battle.define_singleton_method(:note_marks) { |_box, icons| noted.push(icons) }
      scene = Struct.new(:battle).new(Struct.new(:opponent).new(nil))
      out = [false, true].map do |ghost|
        $bdx_ghost = ghost
        foe = bdx_foe
        NextGenDataBox.new(true, foe, scene).refresh
        [PokeAccess::Battle.shown_level(foe), PokeAccess::Battle.shown_types(foe).length]
      end
      $bdx_ghost = false
      out + noted
    end
    probe(:illusion_level) do
      PBEffects.const_set(:Illusion, 42) unless PBEffects.const_defined?(:Illusion)
      foe = bdx_foe
      foe.instance_variable_set(:@fx, { PBEffects::Illusion => Struct.new(:level).new(50) })
      def foe.effects; @fx; end
      out = [false, true].map do |ghost|
        $bdx_ghost = ghost
        PokeAccess::Battle.shown_level(foe)
      end
      $bdx_ghost = false
      out
    end
    probe(:rocket_map) do
      [said { Game_Picture.new(1).show("mapRocket") }, said { Game_Picture.new(1).show("family photo") }, $bdx_opened]
    end
    probe(:names) do
      cedar = [TestCmd.new(101, ["Cedar: \\PN!"])]
      events = [bdx_event("Rival", "trchar000"), bdx_event("Rival", "trchar001"), bdx_event("Rival", "trchar014"),
                bdx_event("Professor", "trchar024", cedar), bdx_event("Police autorun", "NPC 01"),
                bdx_event("Old Lady NPC", "NPC 11"), bdx_event("NPC Girl", "trchar021"),
                bdx_event("Heal", "NPC 16"),
                bdx_event("NPC", "trapped_3", nil, 60, 3), bdx_event("NPC", "trapped_3", nil, 61, 3)]
      events.map { |ev| PokeAccess::Locator.target_name(ev) }
    end
    probe(:disguises) do
      loc = PokeAccess::Locator
      wild = [TestCmd.new(355, ["pbWildBattle(:ELECTRODE,39)"])]
      gift = [TestCmd.new(111, [12, "pbAddForeignPokemon(:DRATINI,1,_I(\"Tane\"),_I(\"Sina\"),1)"])]
      item = [TestCmd.new(355, ["pbItemBall(:POTION)"])]
      balls = lambda do
        [bdx_event("Electrode", "Object ball", wild), bdx_event("Dratini", "Object ball", gift),
         bdx_event("Item", "Object ball", item)].map { |ev| loc.target_name(ev) }
      end
      on = balls.call
      PokeAccess::Config.name_items = false
      off = balls.call
      PokeAccess::Config.name_items = true
      tv = bdx_event("Rotom", "TV", nil, 342, 1)
      looks = [tv, bdx_event("Banette", "", wild, 531, 6), bdx_event("Rotom", "TV", nil, 343, 1)].map { |ev| loc.target_name(ev) }
      page = TestPage.new(:trigger => 0, :list => [TestCmd.new(0, [])])
      rock = TestGameEvent.new(:id => 1, :x => 15, :y => 12, :name => "Deoxys", :pages => [page], :tile_id => 1362)
      rock.instance_variable_set(:@map_id, 307)
      seen = bdx_event("Deoxys", "Overworld 386_4", nil, 307, 1)
      darkrai = [bdx_event("Darkrai", "trchar000", nil, 301, 1), bdx_event("Darkrai", "trchar001", nil, 301, 1)]
      [on, off, loc.wild_call_species("pbWildBattle(:ELECTRODE,39)"), PokeAccess::Data.species_name(loc.species_key("DRATINI")),
       looks, loc.in_category?(tv, :objects), [loc.target_name(rock), loc.target_name(seen)],
       darkrai.map { |ev| loc.target_name(ev) }]
    end
    probe(:fillers) do
      pairs = [["Intro", "NPC 01"], ["Cutscene Autorun", "trchar096"], ["Item NPC", "trchar035"], ["Mart", "NPC 19"]]
      pairs.map do |name, sprite|
        [PokeAccess::Locator.target_name(bdx_event(name, sprite)), PokeAccess::Locator.target_name(bdx_event("NPC", sprite))]
      end
    end
    probe(:own_names) do
      ["Town Map left", "Cashier bottom", "Battle Club event", "NPC 1", "Dept door left"].map do |name|
        PokeAccess::Locator.own_name(bdx_event(name, ""))
      end
    end
    probe(:shown) do
      told = [["Corrupt Police", "NPC 01"], ["Fake Rocket", "trchar057"], ["Fake Rocket", "NPC 01"], ["Rocket", "Object ball"],
              ["Rocket", "trchar057"], ["Attack meteor", ""]].map { |pair| PokeAccess::Locator.own_name(bdx_event(*pair)) }
      PokeAccess::Config.puzzle_assist = true
      told.push(PokeAccess::Locator.own_name(bdx_event("Attack meteor", "")))
    ensure
      PokeAccess::Config.puzzle_assist = false
    end
    probe(:filed) do
      loc = PokeAccess::Locator
      [loc.hidden?(bdx_event("Drone", "LE", [])), loc.hidden?(bdx_event("Wall left", "elevatorwall", [])),
       loc.hidden?(bdx_event("Drone", "LE")), loc.in_category?(bdx_event("Stocks", "Stocks", []), :objects),
       loc.in_category?(bdx_event("Stocks", "Stocks", []), :people)]
    end
    probe(:first_option) do
      scene = PokemonOption_Scene.new
      scene.pbStartScene
      scene.frames(2)
      PokeAccess::Info.info_text
    end
    probe(:shiny_unseen) do
      def pbPokemonIconFile(pk); "Graphics/Icons/icon#{pk.species}"; end
      pk = TestPoke.build(:name => "Onix", :shiny => true)
      trainer = Struct.new(:party).new([pk])
      [PokeAccess::Party.member_line(pk), PokeAccess::LoadPanel.team(trainer, true)]
    end
    probe(:databox_marks) do
      noted = []
      PokeAccess::Battle.define_singleton_method(:note_marks) { |_box, icons| noted.push(icons) }
      foe = Struct.new(:index, :owned).new(1, false)
      def foe.isMega?; false; end
      def foe.isShiny?; true; end
      scene = Struct.new(:battle).new(Struct.new(:opponent).new(nil))
      NextGenDataBox.new(false, foe, scene).refresh
      NextGenDataBox.new(true, foe, scene).refresh
      noted
    end
  RUBY

  profile "beyonddx", WORLD, PLAY

  test "a party member is said with the ball it was caught in, which its panel draws" do
    marks, ball = played(:panel_ball)
    refute_equal t(:sum_ball, :b => ""), ball
    assert_equal [ball], marks
  end

  test "loads whole, with every plugin it declares, and binds what it declares" do
    assert_equal [[], []], [played(:load_errors), played(:missing_hooks)]
    assert_equal "beyonddx", played(:profile_name)
  end

  test "its passability reads nothing an event sets" do
    assert_equal true, played(:plain_passability)
  end

  test "the pause menu says the Safari box it paints, then the focused entry with its place once, both queued" do
    assert_equal [["Steps: 120/600, Balls: 30", false], ["Bag, 3 de 5", false]], played(:pause_box)
  end

  test "a move along the pause menu says the new entry, the trainer card's by the player's name and the card" do
    assert_equal [["Pokédex, 1 de 5", false], ["Red, #{t(:tc_title)}, 4 de 5", true]], played(:pause_moves)
  end

  test "a habitat row says the place, each kind's ball in the game's order and the stamp of a complete place" do
    kind = lambda { |k, s| t(:bdx_hab_kind, :kind => t(k), :state => t(s)) }
    first = ["msg5", kind.call(:bdx_hab_grass, :bdx_hab_all_caught), kind.call(:bdx_hab_surf, :bdx_hab_all_seen),
             kind.call(:bdx_hab_fish, :bdx_hab_new), t(:bdx_hab_complete)].join(", ")
    assert_equal [first, "msg6, #{kind.call(:bdx_hab_place, :bdx_hab_none)}"], played(:habitat_rows)
  end

  test "the habitat list's opening says the title it paints, queued" do
    assert_equal [["Habitat List", false]], played(:habitat_title)
  end

  test "a habitat page says the place, its label, the kind tab, the species as their panels show and the stamp" do
    first = ["msg5. Pokémon found in tall grass. #{t(:bdx_hab_grass)}, 1 de 2. Especie1, #{t(:dex_caught)}. " \
             "Especie4, #{t(:dex_seen)}. #{t(:bdx_hab_unknown, :n => 2)}. #{t(:bdx_hab_stamp, :state => t(:bdx_hab_all_seen))}", false]
    second = ["msg5. Pokémon found by surfing. #{t(:bdx_hab_surf)}, 2 de 2. Especie4, #{t(:dex_seen)}. " \
              "#{t(:bdx_hab_stamp, :state => t(:bdx_hab_all_caught))}", true]
    said, info = played(:habitat_pages)
    assert_equal [first, second], said
    assert_equal second[0], info, "the info key keeps the page whole"
  end

  test "the Pokedex list says the habitat list's key while its button shows" do
    hint = t(:hint_label_key, :label => t(:bdx_hab_list), :key => "F")
    assert_equal [[[hint, false]], []], played(:dex_hint)
  end

  test "the summary's fifth page says the EV/IV pairs and the judgement it paints, not ribbons" do
    assert_equal ["#{t(:bdx_sm_values)}. HP 4/31, Potential, This Pokémon's potential is decent overall."], played(:summary_five)
  end

  test "the Pokedex entry's second page is its forms, the third its data with each bar's base stat" do
    assert_equal ["Especie1, Male",
                  "HP 45, Attack 49, Defense 50, Sp. Atk. 65, Sp. Def. 66, Speed 46. Bulbasaur are green.",
                  "HP ???, Attack ???, Defense ???, Sp. Atk. ???, Sp. Def. ???, Speed ???"], played(:dex_pages)
  end

  test "a phenomenon of the game's own kinds is said once with its place" do
    said, where = played(:phenomenon)
    assert_equal [[t(:phen_appeared, :kind => t(:phen_grass), :where => where), false]], said
  end

  test "the Mega Evolution button says on, then off" do
    assert_equal [[t(:bt_mega_on), true], [t(:bt_mega_off), true]], played(:mega_button)
  end

  test "the battle bag's four buttons say the kind their picture names, the fourth battle items, each once" do
    assert_equal [[t(:bdx_bag_medicine)], [t(:bdx_bag_balls)], [t(:bdx_bag_berries)], [t(:bdx_bag_battle)]],
                 played(:battle_bag)
  end

  test "the battle bag's info key follows its cursor from an item to the way back and to the pockets" do
    item, back, pocket = played(:battle_bag_info)
    refute_includes [back, pocket, ""], item.to_s
    assert_equal [t(:bb_back), t(:bdx_bag_medicine)], [back, pocket]
  end

  test "the Pokedex entry's info page adds the body shape its icon shows for an owned species, on the info key too" do
    caught, info, seen = played(:dex_info)
    shape = t(:bdx_dex_shape, :shape => t(:bdx_shape_quadruped))
    assert caught[0].end_with?(", #{shape}"), caught.inspect
    assert info.end_with?(", #{shape}"), info.inspect
    refute seen[0].include?(shape), seen.inspect
  end

  test "the controls help names the letter of each key picture, and the F keys as core does" do
    assert_equal ["Z", "X", "C", "V", "F", "F6", nil], played(:help_keys)
  end

  test "the trainer card says the level cap it paints in the badge row with its label" do
    lines = played(:card_cap)
    assert lines.any? { |l| l.include?(t(:bdx_level_cap, :n => "20")) }, lines.inspect
    refute lines.any? { |l| l =~ /(?:\A|\. )20(?:\.|\z)/ }, lines.inspect
  end

  test "in a ghost battle the foe's level is unknown and its types unsaid; the gold name's shiny mark stays" do
    plain, ghost, plain_marks, ghost_marks = played(:ghost_battle)
    assert_equal [30, 1], plain
    assert_equal [t(:bt_level_unknown), 0], ghost
    assert_equal [["shiny", "battleBoxOwned"], ["shiny", "battleBoxOwned"]], [plain_marks, ghost_marks]
  end

  test "under Illusion the foe's level is the imitated Pokemon's, as the box paints it; in a ghost battle unknown" do
    assert_equal [50, t(:bt_level_unknown)], played(:illusion_level)
  end

  test "the Team Rocket map says the squares its R marks as the Town Map paints them, and a photo says nothing" do
    rocket, photo, opened = played(:rocket_map)
    assert_equal [[t(:bdx_rocket_map, :list => "placeDIAN, placeXingjing City; placeSUHAYL"), false]], rocket
    assert_equal [], photo
    assert_equal "Data/townmap.dat", opened
  end

  test "the rival, the professor and people with editor notes are said by who they are" do
    assert_equal [t(:bdx_albert), t(:bdx_julia), "Rival", "Cedar", "Police", "Old Lady", "Girl",
                  t(:loc_healing_attendant), t(:bdx_trapped)], played(:names)[0, 9]
    refute_equal t(:bdx_trapped), played(:names)[9], "the trapped people are only those of the Tree of Pain"
  end

  test "a ball that hands a Pokemon over is said by it as an item is, and one that hides a wild one as an object" do
    on, off, _wild, gift = played(:disguises)
    assert_equal [t(:loc_object), t(:loc_object_named, :name => gift)], on[0, 2]
    refute_equal t(:loc_object), on[2], "an item ball names its item with the option on"
    assert_equal [t(:loc_object)] * 3, off
  end

  test "a Pokemon that looks like a TV, a bin, a rock or the rival is said as what it looks like" do
    _on, _off, _wild, _gift, looks, tv_object, rock, darkrai = played(:disguises)
    assert_equal ["TV", "Trash", "Rotom"], looks
    assert tv_object, "the TV is filed with the objects"
    assert_equal [t(:bdx_rock), "Deoxys"], rock
    assert_equal [t(:bdx_albert), t(:bdx_julia)], darkrai
  end

  test "an editor note that names nobody is said as an event left unnamed" do
    played(:fillers).each { |named, unnamed| assert_equal unnamed, named }
  end

  test "a name that tells what the drawing does not is said as what is drawn, the meteors' forms with the assist alone" do
    assert_equal ["Police", "Rocket", "Police", "Item", "Rocket", "Meteor", "Attack meteor"], played(:shown)
  end

  test "a two-tile thing's side and a trailing note leave the name; a numbered NPC and a door's side stay" do
    assert_equal ["Town Map", "Cashier", "Battle Club", "NPC 1", "Dept door left"], played(:own_names)
  end

  test "glows and elevator walls with nothing to do are left out, and the stock board is an object" do
    assert_equal [true, true, false, true, false], played(:filed)
  end

  test "the first row of the options has its help on the info key as they open" do
    assert_equal "Adjust the volume of the background music.", played(:first_option)
  end

  test "neither the party nor the load screen's team tells a shiny, for which the game has no icon nor star" do
    played(:shiny_unseen).each { |line| refute_includes line, t(:pk_shiny) }
  end

  test "a databox notes its marks only once loaded, as its refresh paints nothing before" do
    assert_equal [["shiny"]], played(:databox_marks)
  end
end
