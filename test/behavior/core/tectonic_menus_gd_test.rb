# Pokémon Tectonic's own copies of stock menus, over doubles that keep what its Chasm scripts do: the PC's box names and
# padlock and its panel's HP bar, the summary's pages, the bag's two steps (a pocket, then its items) and the icons at the
# foot of the party showcase. In a process of its own, since its overrides would reach every other test here.
class TectonicMenusGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    # PokemonStorage.rb: a box has no name to read but getName(its index), and says whether it is locked.
    class PokemonBox
      attr_writer :name
      def initialize(name, pokemon = []); @name = name; @pokemon = pokemon; @locked = 0; end
      def getName(index); @name || _INTL("Box {1}", index + 1); end
      def [](i); @pokemon[i]; end
      def lock; @locked = 1; end
      def isLocked?; @locked == 1; end
    end
    class PokemonStorage
      attr_accessor :currentBox
      def initialize(boxes); @boxes = boxes; @currentBox = 0; end
      def [](x, y = nil); y.nil? ? @boxes[x] : @boxes[x][y]; end
    end
    class PokemonStorageScene
      def pbSetCursorMode(v); @cursormode = v; end
    end
    class PokemonStorageScreen
      attr_reader :multiSelectedSlots
      def initialize; @multiSelectedSlots = []; end
      def pbHeldPokemon; nil; end
      def toggleMultiSelection(slot); @multiSelectedSlots.push(slot); end
    end

    module GameData
      class Stat
        NAMES = { :HP => "HP", :ATTACK => "Attack", :DEFENSE => "Defense", :SPECIAL_ATTACK => "Sp. Atk",
                  :SPECIAL_DEFENSE => "Sp. Def", :SPEED => "Speed" }
        def self.each_main; NAMES.keys.each { |id| yield new(id) }; end
        def id; @i; end
        def name; NAMES[@i]; end
      end
      class Tribe
        def self.legal_tribes_count; 3; end
      end
      class Item
        def is_consumable_key_item?; @i == :KEYDIGITSLIP; end
      end
    end
    def getTribeName(tribe); tribe.to_s.capitalize; end
    def pbGetMapNameFromId(id); { 7 => "Route 1" }[id].to_s; end

    # Summary.rb: page one writes where the Pokemon was obtained in two lines, page three its Style Points and tribes, and
    # page four the names of its moves alone.
    class PokemonSummary_Scene
      def drawPage(page)
        overlay = nil
        case page
        when 1 then drawPageOne(overlay)
        when 3 then drawPageThree(overlay)
        when 4 then pbDrawTextPositions(overlay, [["MOVES", 26, 10]].concat(@pokemon.moves.map { |m| [m.name, 126, 80] }))
        end
      end

      def drawPageOne(overlay)
        textpos = [["Species", 238, 74], ["OT", 238, 138], [@pokemon.owner.name, 435, 138], ["ID No.", 238, 170],
                   [format("%05d", @pokemon.owner.public_id), 435, 170]]
        textpos.push([_INTL("Obtained at level {1} in", @pokemon.obtain_level), 238, 236])
        mapname = pbGetMapNameFromId(@pokemon.obtain_map)
        mapname = _INTL("a faraway place") if mapname.empty?
        textpos.push([mapname, 238, 264])
        textpos.push(["Exp. Points", 238, 298], ["1,000", 488, 298])
        pbDrawTextPositions(overlay, textpos)
      end

      def drawPageThree(overlay)
        pbDrawTextPositions(overlay, [["HP", 304, 70], ["40/40", 492, 70]])
      end
    end

    class PokemonBag
      attr_accessor :lastpocket
      attr_reader :pockets
      def self.pocketNames; ["", "Items", "Medicine", "Key Items"]; end
      def self.numPockets; 3; end
      def initialize(pockets); @pockets = pockets; @lastpocket = 1; @choices = {}; end
      def getChoice(pocket); @choices[pocket] || 0; end
      def setChoice(pocket, i); @choices[pocket] = i; end
      def pbIsRegistered?(_item); false; end
    end
    class PokemonMartAdapter
      def getDisplayName(item); item.to_s.capitalize; end
      def getDescription(item); "About #{item}."; end
    end

    # Window_PokemonBag.rb, its rows left to the reader.
    class Window_PokemonBag < Window_DrawableCommand
      attr_reader :pocket
      def initialize(bag); super(); @bag = bag; @adapter = PokemonMartAdapter.new; @active = false; self.pocket = 1; end
      def pocket=(value); @pocket = value; self.index = @bag.getChoice(value); end
      def itemCount; @bag.pockets[@pocket].length + 1; end
      def item; (@bag.pockets[@pocket][self.index] || [])[0]; end
    end

    # PokemonBag_Scene.rb: a pocket is picked with the item list asleep and its items browsed with it awake, each step a
    # loop over the keys a test queues; both draw through pbRefresh.
    class PokemonBag_Scene
      attr_accessor :keys
      attr_reader :list
      def initialize(bag); @bag = bag; @keys = []; @list = Window_PokemonBag.new(bag); @sprites = { "itemlist" => @list }; end
      def pbStartScene; pbRefresh; end
      def pbRefresh; pbRefreshIndexChanged; end
      def pbRefreshIndexChanged; end
      def pbUpdate; @list.update; end

      def pbChooseItem(openPocketImmediately = false)
        loop do
          key = openPocketImmediately ? :use : @keys.shift
          return nil if key.nil? || key == :back
          newpocket = @list.pocket
          newpocket = newpocket == PokemonBag.numPockets ? 1 : newpocket + 1 if key == :right
          if key == :use
            if @bag.pockets[newpocket].length > 0
              openPocketImmediately = false
              selection = pbChooseItemEx
              return selection if selection
              pbRefresh
            else
              openPocketImmediately = false
            end
          end
          if @list.pocket != newpocket
            @list.pocket = newpocket
            @bag.lastpocket = newpocket
            pbRefresh
          end
        end
      end

      def pbChooseItemEx
        @list.active = true
        pbRefresh
        loop do
          pbUpdate
          case @keys.shift
          when :down
            @list.index += 1
            @bag.setChoice(@list.pocket, @list.index)
          when :use then return @list.item
          else return nil
          end
        end
      ensure
        @list.active = false
      end
    end

    module Randomizer
      def self.on?; $randomized; end
    end

    # PartyShowcase.rb: the constructor paints the page and runs the screen's loop, one frame here.
    class PokemonPartyShowcase_Scene
      def initialize(npcTrainer, flags, party = [])
        @npcTrainer = npcTrainer
        @flags = flags
        @party = party
        drawPartyShowcase
        PokeAccess::Frame.run_pollers
      end
      def renderShowcaseInfo(index, pk)
        drawFormattedTextEx(nil, 4, index * 100, 200, "#{pk.name} Lv. #{pk.level}")
      end
      def drawPartyShowcase
        @party.each_with_index { |pk, i| renderShowcaseInfo(i, pk) }
        pbDrawImagePositions(nil, [["Graphics/Pictures/icon_tribal_bonus", 4, 360]])
        drawFormattedTextEx(nil, 32, 364, 512, "None")
        drawFormattedTextEx(nil, 316, 364, 160, "v3.4.2") unless @npcTrainer
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    def pc(storage)
      scene = PokemonStorageScene.new(storage)
      scene.instance_variable_set(:@screen, PokemonStorageScreen.new)
      scene
    end

    probe(:box_names) do
      storage = PokemonStorage.new([PokemonBox.new(nil), PokemonBox.new("Donation Box 1"), PokemonBox.new("Fire")])
      scene = pc(storage)
      first = said { scene.pbUpdateOverlay(0) }
      row = said { scene.pbUpdateOverlay(-1) }
      storage.currentBox = 1
      donation = said { scene.pbUpdateOverlay(-1) }
      storage.currentBox = 2
      storage[2].lock
      locked = said { scene.pbUpdateOverlay(-1) }
      scene.pbUpdateOverlay(3)
      storage.currentBox = 0
      [first, row, donation, locked, said { scene.pbUpdateOverlay(3) }].map { |lines| lines.map { |l| l[0] } }
    end

    probe(:hp_bar) do
      [30, 0].map do |hp|
        pk = TestPoke.build(:name => "Onix", :hp => hp, :totalhp => 40)
        said { pc(PokemonStorage.new([PokemonBox.new("Box 1", [pk])])).pbUpdateOverlay(0) }[0][0]
      end
    end

    Owner = Struct.new(:name, :public_id, :gender)
    TecMove = Struct.new(:id, :name, :type, :pp, :total_pp)
    def member(ev, tribes, map = 7)
      pk = TestPoke.build(:name => "Onix", :ev => ev, :moves => [TecMove.new(:SLAM, "Slam", :NORMAL, 5, 20)])
      pk.define_singleton_method(:owner) { Owner.new("Rojo", 12345, 0) }
      pk.define_singleton_method(:obtain_level) { 12 }
      pk.define_singleton_method(:obtain_map) { map }
      pk.define_singleton_method(:tribes) { tribes }
      pk
    end
    def page(pk, number); said { PokemonSummary_Scene.new(pk).drawPage(number) }.map { |l| l[0] }; end
    NO_POINTS = { :HP => 0, :ATTACK => 0, :DEFENSE => 0, :SPECIAL_ATTACK => 0, :SPECIAL_DEFENSE => 0, :SPEED => 0 }

    probe(:page_one) { [page(member(NO_POINTS, []), 1), page(member(NO_POINTS, [], 99), 1)] }
    probe(:page_three) do
      [page(member(NO_POINTS.merge(:HP => 10, :SPEED => 20), [:loyal, :scrappy]), 3), page(member(NO_POINTS, []), 3),
       page(member(NO_POINTS, [:loyal, :scrappy, :caretaker]), 3)]
    end
    probe(:page_four) do
      scene = PokemonSummary_Scene.new(member(NO_POINTS, []))
      [said { scene.drawPage(4) }.map { |l| l[0] }, PokeAccess::Summary.moves_text(scene.pokemon)]
    end

    def bag_scene(pockets)
      scene = PokemonBag_Scene.new(PokemonBag.new([[], *pockets]))
      scene.pbStartScene
      scene
    end
    def choosing(scene, keys, opens = false)
      scene.keys = keys
      picked = nil
      lines = said { picked = scene.pbChooseItem(opens) }.map { |l| l[0] }
      [lines, picked]
    end
    ITEMS = [[:POTION, 3], [:ETHER, 1]]

    probe(:bag_steps) do
      scene = nil
      opened = said { scene = bag_scene([ITEMS, [], []]) }.map { |l| l[0] }
      [opened, choosing(scene, [:use, :down, :back, :use, :back]), choosing(scene, [:right])]
    end
    probe(:bag_menu) do
      scene = bag_scene([ITEMS, [], []])
      picked = choosing(scene, [:use, :use])
      cancelled = choosing(scene, [:use])
      scene.instance_variable_get(:@bag).pockets[1].replace([[:POTION, 2]])
      used = said { scene.pbRefresh }
      reopened = choosing(scene, [:use], true)
      scene.instance_variable_get(:@bag).pockets[1].clear
      [picked, cancelled, used, reopened, said { scene.pbRefresh }.map { |l| l[0] }, choosing(scene, [], true)]
    end
    probe(:bag_rows) do
      scene = bag_scene([[[:KEYDIGITSLIP, 4], [:KEYROD, 1]], [], []])
      rows = (0..2).map { |i| scene.list.index = i; PokeAccess::Menus.bag_row(scene.list, i) }
      [rows, PokeAccess::Menus.bag_hides_qty?(:KEYDIGITSLIP)]
    end

    probe(:showcase_member) do
      onix = TestPoke.build(:name => "Onix", :shiny => true)
      said { PokemonPartyShowcase_Scene.new(false, ["perfect"], [onix]) }.map { |l| l[0] }
    end
    probe(:showcase) do
      shown = lambda { |npc, flags| said { PokemonPartyShowcase_Scene.new(npc, flags) }.map { |l| l[0] } }
      plain = shown.call(false, [])
      perfect = shown.call(false, ["perfect"])
      $randomized = true
      [plain, perfect, shown.call(false, %w[perfect cursed]), shown.call(true, [])]
    end
  RUBY

  profile "tectonic", WORLD, PLAY, "gamedata"

  test "loads with no error" do
    assert_equal [], played(:load_errors)
  end

  test "the PC names a box as its boxes answer it, with the padlock of a locked one" do
    first, row, donation, locked, turned = played(:box_names)
    empty = t(:pc_empty)
    assert_equal ["Box 1. #{empty}#{t(:pc_pos, :row => 1, :col => 1)}"], first
    assert_equal ["Box 1. #{t(:pc_box_hint)}"], row
    assert_equal ["Donation Box 1. #{t(:pc_box_hint)}"], donation
    assert_equal ["#{t(:pc_box, :name => 'Fire')}, #{t(:tec_pc_locked)}. #{t(:pc_box_hint)}"], locked
    assert_equal ["Box 1. #{empty}#{t(:pc_pos, :row => 1, :col => 4)}"], turned
  end

  test "the PC's panel says its HP bar as a percentage, and none for a fainted Pokemon" do
    hurt, fainted = played(:hp_bar)
    assert_includes hurt, t(:bt_hp_pct, :n => 75)
    refute_includes fainted, t(:bt_hp_pct, :n => 0)
  end

  test "page one says where and at what level it was obtained, and the trainer's name with no sex" do
    known, far = played(:page_one)
    assert_equal 1, known.length
    assert known[0].end_with?(" Obtained at level 12 in Route 1."), known[0]
    assert far[0].end_with?(" Obtained at level 12 in a faraway place."), far[0]
    assert_includes known[0], t(:sum_ot, :name => "Rojo")
  end

  test "page three says the Style Points it writes and the tribes" do
    some, none, all = played(:page_three)
    assert_includes some[0], "Style Points: HP 10, Speed 20. Tribes: Loyal, Scrappy."
    refute_includes none[0], "Style Points"
    assert_includes none[0], "Tribes: None."
    assert_includes all[0], "Tribes: All."
  end

  test "page four says the names of the moves and the type that colours them, with no PP" do
    page, prompt = played(:page_four)
    assert_equal [t(:sm_moves, :list => "Slam. #{t(:mv_type, :t => 'TypeNORMAL')}")], page
    assert_equal page[0], prompt
  end

  test "opening a pocket reads its row alone, closing it says the pocket again and reopening it the row" do
    opened, browsed, moved = played(:bag_steps)
    items = t(:list_entry, :name => "Items", :n => 1, :tot => 3)
    ether = "Ether: 1, #{list_place(2, 3)}"
    assert_equal [items], opened
    assert_equal [["Potion: 3, #{list_place(1, 3)}", ether, items, ether, items], nil], browsed
    assert_equal [t(:list_entry, :name => "Medicine, EMPTY", :n => 2, :tot => 3)], moved[0]
  end

  test "an item's menu cancelled says the pocket it goes back to; one that acts goes on in the list" do
    picked, cancelled, used, reopened, emptied, after = played(:bag_menu)
    items = t(:list_entry, :name => "Items", :n => 1, :tot => 3)
    row = "Potion: 3, #{list_place(1, 3)}"
    assert_equal [[row], :POTION], picked
    assert_equal [[items, row, items], nil], cancelled
    assert_equal [], used
    assert_equal [["Potion: 2, #{list_place(1, 2)}"], :POTION], reopened
    assert_equal [t(:list_entry, :name => "Items, EMPTY", :n => 1, :tot => 3)], emptied
    assert_equal [[], nil], after
  end

  test "a key item a use spends keeps its count in the bag alone, and the last row says what it paints" do
    rows, storage_hides = played(:bag_rows)
    assert_equal ["Keydigitslip: 4, #{list_place(1, 3)}", "Keyrod, #{list_place(2, 3)}", "CLOSE POCKET, #{list_place(3, 3)}"], rows
    assert_equal true, storage_hides
  end

  test "the showcase says of each member what its icons show, with the foot's icons said too" do
    line = played(:showcase_member)[0]
    assert_includes line, "Onix Lv. 25, #{t(:pk_shiny)}"
  end

  test "the showcase's foot names its tribal bonuses, and its own icons after the page, none of these on a trainer's" do
    plain, perfect, all, npc = played(:showcase)
    foot = "#{t(:tec_show_tribal)} None"
    assert_equal ["#{foot}, v3.4.2"], plain
    assert_equal ["#{foot}, v3.4.2, #{t(:tec_show_perfect)}"], perfect
    assert_equal ["#{foot}, v3.4.2, #{t(:tec_show_randomizer)}, #{t(:tec_show_cursed)}, #{t(:tec_show_perfect)}"], all
    assert_equal [foot], npc
  end

  private

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end
end
