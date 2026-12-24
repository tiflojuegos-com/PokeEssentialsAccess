# Stand-ins for the GameData-era engine (v17+): GameData::* and UI::* present, $player instead of $Trainer.
# Selected by PA_ENGINE=gamedata.
#
# Known divergences from the real engine (a spec relying on these tests the stub, not the game):
#   - GameData::Move.try_get never returns nil (the real one does for an unknown id); MapMetadata.try_get always
#     returns nil.
#   - Input.trigger?/press? always return false: specs call the handler they exercise directly.
#   - No surf/waterfall terrain model.
#   - The v22 UI:: screens keep only the state their readers read and the call order the dedup relies on (see below).

require File.expand_path("engine_common", File.dirname(__FILE__))

module Graphics
  def self.update; end
  def self.frame_rate; 60; end
  def self.width; 512; end
  def self.height; 384; end
  def self.transition(*a); end
  def self.freeze; end
end

module Input
  DOWN = 2; LEFT = 4; RIGHT = 6; UP = 8
  A = 11; B = 12; C = 13; X = 14; Y = 15; Z = 16; L = 17; R = 18
  CTRL = 21; ALT = 23
  class << self
    def update; end
    def dir4; 0; end
    def dir8; 0; end
    def trigger?(*a); false; end
    def press?(*a); false; end
    def repeat?(*a); false; end
  end
end

# The modern message entry: a bare top-level function (private on Object), as v19+ defines it.
def pbMessageDisplay(msgwindow, message, letterbyletter = true, commandProc = nil); message; end
module MessageTypes; REGION_LOCATION_NAMES = 13; end

def pbLoadMapInfos
  table = MAPINFO_IDS.inject({}) { |h, id| h[id] = TestMapInfo.new(id); h }
  table[36] = TestMapInfo.new(36, "Casa de \\PN")
  table
end

# Battler effect ids: Illusion (its value is the Pokemon imitated) and Type3 (a type a move added on top).
module PBEffects
  Illusion = 42
  Type3 = 43
end

module GameData
  class Move
    def self.get(id); new(id); end
    def self.try_get(id); new(id); end
    def initialize(id); @id = id; end
    def name; "Move#{@id}"; end
    def power; 40; end
    def accuracy; 100; end
    def type; :TYPE1; end
    def category; 0; end
    def description; "desc#{@id}"; end
  end
  class Type;    def self.get(i); new(i); end; def initialize(i); @i = i; end; def name; "Type#{@i}"; end; end

  # The slice of GameData::Item the bag and mart readers touch; traits by id: KEY* is important (no "xN"),
  # KEYQTY* is important but shows its count, TM* is a machine (display_name adds the move). Prices: 500, 12 BP.
  class Item
    def self.get(i); new(i); end
    def self.try_get(i); new(i); end
    def self.icon_filename(i); "Graphics/Items/#{i}"; end
    def initialize(i); @i = i; end
    def id; @i; end
    def name; "Item#{@i}"; end
    def portion_name; "Item#{@i}"; end
    def portion_name_plural; "Item#{@i}s"; end
    def description; "idesc#{@i}"; end
    def is_machine?; (@i.to_s =~ /\ATM/) ? true : false; end
    def is_important?; (@i.to_s =~ /\AKEY/) ? true : false; end
    def show_quantity?; (@i.to_s =~ /\AKEYQTY/) ? true : !is_important?; end
    def move; :THUNDERBOLT; end
    def display_name; is_machine? ? "#{name} #{GameData::Move.get(move).name}" : name; end
    def price; 500; end
    def bp_price; 12; end
    def sell_price; 250; end
  end

  # A bag pocket's name is its own id ("Medicine"), undecorated, for readable assertions.
  class BagPocket; def self.get(i); new(i); end; def initialize(i); @i = i; end; def name; @i.to_s; end; def auto_sort; false; end; end
  # Any species by any id, from a table that lists none, so no national number names one.
  class Species
    DATA = {}
    def self.get(i); new(i); end
    def initialize(i); @i = i; end
    def name; "Species#{@i}"; end
    def category; "cat#{@i}"; end
    def pokedex_entry; "dex#{@i}"; end
    def types; [:TYPE1]; end
  end
  class Ability; def self.get(i); new(i); end; def initialize(i); @i = i; end; def name; "Ability#{@i}"; end; end
  class Nature;  def self.get(i); new(i); end; def initialize(i); @i = i; end; def name; "Nature#{@i}"; end; end
  class Status;  def self.get(i); new(i); end; def initialize(i); @i = i; end; def name; "Status#{@i}"; end; end
  class Stat;    def self.get(i); new(i); end; def initialize(i); @i = i; end; def name; "Stat#{@i}"; end; end
  class Ribbon;  def self.get(i); new(i); end; def initialize(i); @i = i; end; def name; "Ribbon#{@i}"; end; def description; "rdesc#{@i}"; end; end
  class MapMetadata; def self.try_get(i); nil; end; end
  # Trainer classes, looked up only through try_get: an id the game does not have answers nil.
  class TrainerType
    NAMES = { :AQUAGRUNT_M => "Recluta Aqua", :TECHWIZARD => "Mago tecnico", :MASKEDVILLAIN => "Villano enmascarado" }
    def self.try_get(i); NAMES[i] ? new(i) : nil; end
    def initialize(i); @i = i; end
    def name; NAMES[@i]; end
  end
end

# The v22 summary visuals: set_party_index changes the shown Pokemon and then calls refresh itself (reentrant hook
# order), the one behaviour the reader's ordering depends on.
module UI
  class PokemonSummaryVisuals
    attr_accessor :party, :party_index, :pokemon, :page

    def initialize(party, party_index = 0)
      @party = party
      @party_index = party_index
      @pokemon = party[party_index]
      @page = :info
    end

    def refresh; end

    def set_party_index(new_index)
      return if @party_index == new_index
      @party_index = new_index
      @pokemon = @party[@party_index]
      refresh
    end

    def go_to_next_page(page = :skills)
      @page = page
      refresh
    end

    def refresh_move_cursor; end
    def refresh_ribbon_cursor; end

    # The moves and ribbons loops, down to their opening: the cursor placed on its first slot.
    def navigate_moves; @move_index ||= 0; refresh_move_cursor; end
    def navigate_ribbons; @ribbon_index = 0; refresh_ribbon_cursor; end
  end
end

# Settings::MAX_PARTY_SIZE, which the v22 party reader reads to tell the trailing buttons from a party slot.
module Settings; MAX_PARTY_SIZE = 6; end

# The v19-v21 party screen: a panel per member and a button row of non-panel sprites. The real choose loop sets
# selected= on every sprite itself; move_cursor, an invented name, stands for that loop body.
class PokemonPartyConfirmCancelSprite
  attr_reader :selected
  def initialize(text = "", x = 0, y = 0, narrowbox = false, viewport = nil); @text = text; @selected = false; end
  def selected=(value); @selected = value; end
end
class PokemonPartyCancelSprite < PokemonPartyConfirmCancelSprite; end
class PokemonPartyConfirmSprite < PokemonPartyConfirmCancelSprite; end
class PokemonPartyCancelSprite2 < PokemonPartyConfirmCancelSprite; end

class PokemonPartyPanel
  attr_reader :selected
  attr_accessor :preselected
  def initialize(pokemon, index = 0, viewport = nil); @pokemon = pokemon; @text = nil; @selected = false; end
  def selected=(value); @selected = value; end
  def text=(value); @text = value; end
end

class PokemonParty_Scene
  def initialize(party, multiselect = false)
    @party = party
    @sprites = {}
    party.each_with_index { |pk, i| @sprites["pokemon#{i}"] = PokemonPartyPanel.new(pk, i) }
    if multiselect
      @sprites["pokemon#{Settings::MAX_PARTY_SIZE}"] = PokemonPartyConfirmSprite.new
      @sprites["pokemon#{Settings::MAX_PARTY_SIZE + 1}"] = PokemonPartyCancelSprite2.new
    else
      @sprites["pokemon#{Settings::MAX_PARTY_SIZE}"] = PokemonPartyCancelSprite.new
    end
  end

  # The opening a spec scripts: every game's pbStartScene sets the help line and then marks the first member.
  attr_accessor :on_start
  def pbStartScene(*_a); @on_start.call if @on_start; end

  def pbSetHelpText(helptext); @helptext = helptext; end

  def pbSelect(item)
    @activecmd = item
    @sprites.each { |k, s| s.selected = (k == "pokemon#{item}") }
  end

  def move_cursor(item)
    @activecmd = item
    @sprites.each { |k, s| s.selected = (k == "pokemon#{item}") }
  end

  # The choose loop's entry, re-entered after every command with the cursor where it was, or on initialsel, once it has
  # tinted the slot a switch starts from; on_choose stands for what the player does inside the loop before the choice.
  attr_accessor :on_choose
  def pbChoosePokemon(switching = false, initialsel = -1, _canswitch = 0)
    @party.each_index { |i| @sprites["pokemon#{i}"].preselected = switching && i == @activecmd }
    @activecmd = initialsel if initialsel.is_a?(Integer) && initialsel >= 0
    @on_choose.call if @on_choose
    @activecmd
  end
end

# The sprite the v22 screens write on, whose own text method paints past pbDrawTextPositions.
class BitmapSprite
  def draw_themed_text(_string, _text_x, _text_y, _align = :left, _theme = :default, _outline = :shadow); end
end

# ===================================================================================================
# The v22 UI:: rework. Each screen's *Visuals list windows are passive, so the mod hooks each Visuals' own cursor
# callback (core/menus/v22/screen_v22.rb); these stand-ins keep only the state the readers read and the call order.
#
# Divergences from the real engine (a spec relying on these tests the stub, not the game):
#   - No @sprites layer: the pocket/stock array is the list and @index indexes it; an index past the end is the
#     trailing close row (item => nil), as in the real list.
#   - No navigate loop: a spec calls refresh_on_index_changed itself where the engine would after update_input.
#   - No animation loops: the box and party-panel slides keep only the bookkeeping the reader observes.
#   - PokemonStorageVisuals#hold_pokemon, the only invented name, sets the held Pokemon (the real one lives on
#     @sprites[:cursor]).
#   - Bag/Mart initialize does not announce, as in the real ones.
module UI
  # The common base: #index, @sprites, an empty cursor callback, and update_visuals updating every sprite it owns, as
  # the real one does through pbUpdateSpriteHash.
  class BaseVisuals
    attr_reader :index, :sprites

    def initialize; @sprites = {}; end
    def refresh; end
    def refresh_on_index_changed(old_index); end
    def update_visuals
      (@sprites || {}).each_value { |s| s.update if s.respond_to?(:update) }
    end
  end

  # Item moves go through refresh_on_index_changed; a pocket change goes through set_pocket, which calls refresh
  # instead (the split the bag reader is built on).
  class BagVisuals < BaseVisuals
    attr_reader :pocket

    def initialize(bag, mode = :normal)
      @bag = bag
      @mode = mode
      @pocket = bag.last_viewed_pocket
      @index = bag.last_viewed_index(@pocket)
      super()
      initialize_sprites
      refresh
    end

    # The sprites the screen builds before its first paint, as BaseVisuals' initialize does; none here.
    def initialize_sprites; end

    # The focused item id, or nil on the trailing "CLOSE BAG" row.
    def item
      e = pocket_items[@index]
      e && e[0]
    end

    # The current pocket's entries, past the filter if one is set.
    def pocket_items
      (@filtered_list || @bag.pockets)[@pocket]
    end

    # Keeps the entries filter_proc accepts and moves to the first pocket left with any, through set_pocket, as v22's
    # does before the screen's loop starts.
    def set_filter_proc(filter_proc)
      @filtered_list = {}
      @bag.pockets.each { |p, entries| @filtered_list[p] = entries.select { |e| filter_proc.call(e[0]) } }
      set_pocket(@filtered_list.keys.find { |p| !@filtered_list[p].empty? } || @pocket)
    end

    def refresh_move_details; end
    def set_sub_mode(sub_mode = :none); @sub_mode = sub_mode; end

    # The screen's loops, here returning at once: the item list's and the choose-item one.
    def navigate; end
    def navigate_choose_item; end

    def set_index(value)
      @index = value
      refresh_on_index_changed(nil)
    end

    def set_pocket(new_pocket)
      @pocket = new_pocket
      @bag.last_viewed_pocket = @pocket
      @index = @bag.last_viewed_index(@pocket)
      @index = 0 if @index > pocket_items.length
      refresh
    end

    def refresh_on_index_changed(old_index)
      @bag.set_last_viewed_index(@pocket, @index)
    end
  end

  # A BagVisuals subclass whose refresh_on_index_changed calls super, as the real one: both the bag hook and the sell
  # hook fire on one cursor move, and only the reader's dedup keeps the line from being said twice.
  class BagSellVisuals < BagVisuals
    def refresh_on_index_changed(old_index); super; end
  end

  # The mart's price wrapper: the unit belongs to the wrapper, not to the reader.
  class MartStockWrapper
    def initialize(stock); @stock = stock; end
    def length; @stock.length; end
    def [](index); @stock[index]; end
    def buy_price(item); item.nil? ? 0 : GameData::Item.get(item).price; end
    def buy_price_string(item); "$#{buy_price(item)}"; end
    def sell_price(item); item.nil? ? 0 : GameData::Item.get(item).sell_price; end
  end

  # The BP shop's wrapper: the same list in Battle Points instead of money.
  class BPShopStockWrapper < MartStockWrapper
    def buy_price(item); item.nil? ? 0 : GameData::Item.get(item).bp_price; end
    def buy_price_string(item); "#{buy_price(item)} BP"; end
  end

  class MartVisuals < BaseVisuals
    def initialize(stock, index = 0)
      super()
      @stock = stock
      @index = index
      initialize_sprites
      refresh
    end

    def initialize_sprites; end

    # The focused item id, or nil on the trailing "Quit shopping" row.
    def item; @stock[@index]; end

    def set_index(value)
      @index = value
      refresh_on_index_changed(nil)
    end

    def refresh_on_index_changed(old_index); end

    # The screen's loop, here returning at once.
    def navigate; end
  end

  # Inherits the cursor callback, as the real one does, so the one hook on MartVisuals covers the BP shop.
  class BPShopVisuals < MartVisuals; end

  # The Pokedex's passive species list: species is the focused id, and set_index chains to the cursor callback the
  # reader hooks.
  class PokedexVisuals < BaseVisuals
    def initialize(dex_list, index = 0); super(); @dex_list = dex_list; @index = index; end

    def species; @dex_list[@index]; end

    def set_index(value)
      @index = value
      refresh_on_index_changed(nil)
    end

    def refresh_on_index_changed(old_index); end
  end

  # The party: set_index (which both navigate loops call, and initialize too) does not chain to
  # refresh_on_index_changed. Index
  # MAX_PARTY_SIZE is Cancel, or Confirm in :choose_entry_order mode, where Cancel is MAX_PARTY_SIZE + 1.
  class PartyVisuals < BaseVisuals
    def initialize(party, mode = :normal)
      super()
      @party = party
      @mode = mode
      @multi_select = (mode == :choose_entry_order)
      @switch_index = -1
      set_index((party.length == 0) ? Settings::MAX_PARTY_SIZE : 0)
    end

    attr_reader :switch_index
    def start_switching(index); @switch_index = index; end
    def end_switching; @switch_index = -1; end
    def set_index(new_index); @index = new_index; end

    # The screen's two choosing loops, here returning at once.
    def navigate; end
    def navigate_choose_pokemon; end
  end

  # The pause menu: @commands is [[ids], [names]], shown in a real command window in @sprites[:commands] that
  # update_visuals updates (the one the generic reader hooks). The cursor starts on menu_last_choice, or 0.
  class PauseMenuVisuals < BaseVisuals
    def initialize
      super
      @sprites[:commands] = Window_CommandPokemon.new([])
      @sprites[:commands].visible = false
    end

    def set_commands(commands)
      @commands = commands
      win = @sprites[:commands]
      win.commands = @commands[1]
      win.index = (($game_temp.menu_last_choice rescue nil) || 0)
      win.visible = true
    end
  end

  # The title screen: @commands is a hash {:continue => "Continue", ...} and @index one of its keys; @save_data is
  # [[filename, save hash], ...]. set_slot_index cycles the save slot without touching @index, and keeps the wrap
  # and the unchanged-slot early return that decide whether the original runs.
  class LoadVisuals < BaseVisuals
    attr_reader :slot_index, :save_data

    def initialize(commands, save_data, default_slot_index = 0)
      super()
      @commands = commands
      @save_data = save_data
      @index = commands.keys.first
      @slot_index = default_slot_index
    end

    def set_index(new_index)
      @index = new_index
      refresh_on_index_changed(@index)
    end

    def set_slot_index(new_index, forced = false)
      return if @save_data.nil? || @save_data.empty?
      new_index += @save_data.length while new_index < 0
      new_index -= @save_data.length while new_index >= @save_data.length
      return if !forced && @slot_index == new_index
      @slot_index = new_index
    end

    # The screen's loop, here returning at once.
    def navigate; end

    # A save gone from the list (dropped by the caller): the slot left under the cursor, or the next command with none.
    def refresh_after_save_file_deleted
      return set_index(@commands.keys[1]) if @save_data.empty?
      set_slot_index([@slot_index, @save_data.length - 1].min, true)
    end
  end

  # The in-game save: @index is a numeric slot, and the wrap allows one past the last save, the empty new slot.
  class SaveVisuals < BaseVisuals
    def initialize(save_data, current_save_data = nil, default_index = 0)
      super()
      @save_data = save_data
      @current_save_data = current_save_data
      @index = default_index
    end

    def set_index(new_index, forced = false)
      slots = @save_data.length + 1
      new_index += slots while new_index < 0
      new_index -= slots while new_index >= slots
      return if !forced && @index == new_index
      @index = new_index
    end

    # The loop that chooses the slot, here returning at once.
    def navigate; end
  end

  # The PC: index -1 box name, -2 party button, -3 close, 0+ a slot; box is -1 while the party panel is up, else the
  # box number. initialize ends in set_index(@index), as the real one does, so opening announces the focused slot.
  class PokemonStorageVisuals < BaseVisuals
    attr_reader :box

    def initialize(storage, mode = :normal, index = 0)
      super()
      @storage = storage
      @mode = mode
      @index = index
      @box = (mode == :deposit) ? -1 : storage.currentBox
      @held = nil
      set_index(@index)
    end

    # The Pokemon in the storage space under the cursor (nil on a control or an empty slot).
    def slot_pokemon
      return nil if @index < 0
      return @storage.party[@index] if @box < 0
      @storage[@box][@index]
    end

    def pokemon; holding_pokemon? ? @held : slot_pokemon; end
    def holding_pokemon?; !@held.nil?; end

    # Test seam for the picked-up Pokemon (the real screen parks it on @sprites[:cursor]).
    def hold_pokemon(pkmn); @held = pkmn; end

    def set_index(new_index, no_mosaic = false)
      @index = new_index
      refresh_on_index_changed(@index)
    end

    def go_to_next_box(new_box_number = -1)
      new_box_number = (@storage.currentBox + 1) % @storage.maxBoxes if new_box_number < 0
      @storage.currentBox = new_box_number
      @box = new_box_number
    end

    def go_to_previous_box(new_box_number = -1)
      new_box_number = (@storage.currentBox + @storage.maxBoxes - 1) % @storage.maxBoxes if new_box_number < 0
      @storage.currentBox = new_box_number
      @box = new_box_number
    end

    def show_party_panel; @box = -1; set_index(0); end
    def hide_party_panel; @box = @storage.currentBox; set_index(-2); end

    # The two moves a Pokemon's menu makes by itself, which walk the cursor to the other side and, taking out, back.
    def withdraw_pokemon
      old_index = @index
      show_party_panel
      set_index(@storage.party.length)
      hide_party_panel
      set_index(old_index)
    end

    def store_pokemon(new_box, new_index)
      hide_party_panel
      go_to_next_box(new_box) if new_box != @box
      set_index(new_index)
      show_party_panel
    end

    # The buttons under the box, as the real one writes them: centred, the party's to the left.
    def refresh_buttons
      pbDrawTextPositions(nil, [["Party: #{@storage.party.length}", 270, 334], ["Exit", 446, 334]])
    end

    # The item in hand in the mode that switches items (item_in_hand= is a test seam).
    attr_accessor :item_in_hand
    def holding_item?; !@item_in_hand.nil?; end
    def item; @item_in_hand; end

    def set_sub_mode(sub_mode = :none); @sub_mode = sub_mode; end

    # The questions the screen asks through its visuals.
    def choose_box(_message, _start_box = -1); end
    def choose_box_wallpaper(_text, _options, _index = 0); end

    # The screen's loop, here returning at once.
    def navigate; end
  end
end

# The game objects the v22 screens are built with (Bag, PokemonStorage, PokemonBox), outside the engine's UI::.

# Bag: pockets is {pocket => [[item_id, quantity], ...]}; quantity sums an item over every pocket, as the real one.
class TestBag
  attr_accessor :last_viewed_pocket
  attr_reader :pockets

  def initialize(pockets, last_viewed_pocket = nil)
    @pockets = pockets
    @last_viewed_pocket = last_viewed_pocket || pockets.keys.first
    @last_viewed = {}
  end

  def last_viewed_index(pocket); @last_viewed[pocket] || 0; end
  def set_last_viewed_index(pocket, index); @last_viewed[pocket] = index; end

  def quantity(item)
    n = 0
    @pockets.each_value { |list| list.each { |e| n += e[1].to_i if e[0] == item } }
    n
  end
end

# Stand-in for PokemonBox: a named array of slots (nil = empty).
class TestBox
  attr_accessor :name

  def initialize(name, slots = []); @name = name; @slots = slots; end
  def [](i); @slots[i]; end
  def []=(i, v); @slots[i] = v; end
  def length; @slots.length; end
end

# PokemonStorage: storage[box] is the box, storage[box, i] a slot in it, storage.party the PC's party column.
class TestStorage
  attr_accessor :currentBox
  attr_reader :party

  def initialize(boxes, party = [])
    @boxes = boxes
    @party = party
    @currentBox = 0
  end

  def maxBoxes; @boxes.length; end

  def [](box, index = nil)
    return @boxes[box] if index.nil?
    @boxes[box][index]
  end
end

# The v21.1 battle menus (MenuBase, FightMenu): setIndexAndMode assigns @mode directly, never through mode= (the
# mega-toggle cue depends on it); battler is nil, so read_menu reads no move.
module Battle
  class Scene
    class MenuBase
      attr_reader :index, :mode

      def initialize; @index = 0; @mode = 0; end

      def index=(value); old = @index; @index = value; refresh if @index != old; end

      def mode=(value); old = @mode; @mode = value; refresh if @mode != old; end

      def setIndexAndMode(index, mode)
        oldIndex = @index
        oldMode = @mode
        @index = index
        @mode = mode
        refresh if @index != oldIndex || @mode != oldMode
      end

      def refresh; end
    end

    class FightMenu < MenuBase
      def battler; nil; end
    end

    # The databox, reduced to the images its refresh draws: the shiny icon and, for a caught foe (owned, a test
    # seam), draw_owned_icon's icon_own, or a Deluxe Battle Kit style's from its own folder (style_path); extra lists
    # the Graphics/UI/Battle names a plugin's or a game's box draws after them.
    class PokemonDataBox
      attr_accessor :owned, :style_path, :extra
      def initialize(battler); @battler = battler; @owned = false; @style_path = nil; @extra = []; end

      def refresh
        imagepos = [["Graphics/UI/Battle/icon_shiny", 0, 0]]
        imagepos.push(["#{@style_path || 'Graphics/UI/Battle'}/icon_own", 8, 36]) if @owned
        @extra.each { |name| imagepos.push(["Graphics/UI/Battle/#{name}", 219, 4]) }
        pbDrawImagePositions(nil, imagepos)
        :refreshed
      end
    end

    def pbDisplayMessage(msg, _brief = false); msg; end
    def pbDisplayPausedMessage(msg); msg; end

    # The Enhanced Battle UI's closing of its panels (Confirm, Cancel and Shift of the fight menu).
    def pbHideInfoUI; @enhancedUIToggle = nil; end

    # A party lineup as v21.1 builds it: its side and party, and the ball-to-party mapping it draws by, -1 for an empty
    # ball (one trainer per side, each ball its party slot).
    class Animation
      class LineupAppear < Animation
        def initialize(_sprites, _viewport, side, party, party_starts, full_anim)
          @side = side; @party = party; @partyStarts = party_starts; @fullAnim = full_anim
        end

        def getPartyIndexFromBallIndex(idx); idx < @party.length ? idx : -1; end
      end
    end
  end

  # The battler's two HP entry points, returning the amount moved; on_reduce and on_recover, test seams, run
  # inside each, where a plugin (a boss shield, a disguise) shows its own messages.
  class Battler
    attr_accessor :name, :hp, :totalhp, :index, :battle, :on_reduce, :on_recover

    def initialize(name, hp, totalhp, index = 0)
      @name = name; @hp = hp; @totalhp = totalhp; @index = index
    end

    def opposes?; @index.odd?; end

    def pbReduceHP(amt, _anim = true, _register = true, _any_anim = true)
      amt = @hp if amt > @hp
      @hp -= amt
      @on_reduce.call(self) if @on_reduce
      amt
    end

    def pbRecoverHP(amt, _anim = true, _any_anim = true)
      amt = @totalhp - @hp if amt > @totalhp - @hp
      @hp += amt
      @on_recover.call(self) if @on_recover
      amt
    end
  end
end

# UI::BaseScreen, the root of every v22 screen (Engine.has?(:ui_rework) checks it), with the four message methods
# menus/v22/screen_v22 hooks and the older names the base keeps as aliases of three of them.
module UI
  class BaseScreen
    def show_message(text); text; end
    def show_confirm_message(text); text; end
    def show_confirm_serious_message(text); text; end
    def show_choice_message(text, _choices = nil); text; end
    alias pbDisplay show_message
    alias pbConfirm show_confirm_message
    alias pbShowCommands show_choice_message
  end

  # v22's save screen from the save on: the file written is shown on its slot, then the message.
  class Save < BaseScreen
    def initialize(visuals); @visuals = visuals; end

    def save_game(slot)
      @visuals.set_index(slot, true)
      show_message("Ash saved the game.")
    end
  end

  # v22's party screen, which keeps pbShowCommands as its own alias of its show_menu.
  class Party < BaseScreen
    def show_menu(text, _options = nil, _index = 0); text; end
    alias pbShowCommands show_menu
  end
end

module Essentials; VERSION = "21.1"; end

module Game_Player_GD; end

# RMXP's map data Table (data[x,y,layer]): the ledge tile id on layer 0 of a ledge tile, 0 elsewhere.
class TestMapData
  def initialize(ledges); @ledges = ledges; end
  def [](x, y, layer)
    d = @ledges[[x, y]]
    (d && layer == 0) ? TestLedge.tile_id(d) : 0
  end
end

class Game_Map
  attr_accessor :map_id, :width, :height

  def initialize; @map_id = 1; @width = 20; @height = 20; @events = {}; @grid = nil; init_ledges; end

  def events; @events; end

  # The terrain tag at (x,y): 1 on a placed ledge (so World::Terrain.ledge? sees it), else 0.
  def terrain_tag(x, y); @ledges[[x, y]] ? 1 : 0; end

  # True while (x,y) is inside the map bounds; ledge_jump needs it to accept a landing tile.
  def valid?(x, y); x >= 0 && y >= 0 && x < @width && y < @height; end

  # Places a one-way ledge at (x,y) hopped in dir (2/4/6/8): passable only when entered moving in dir, with terrain
  # tag 1. Returns self.
  def place_ledge(x, y, dir)
    @ledges[[x, y]] = dir
    tid = TestLedge.tile_id(dir)
    @terrain_tags[tid] = 1
    (PokeAccess::World::Epoch.touch(:tiles) rescue nil)
    self
  end

  # Clears all placed ledges (the reset calls it between suites).
  def clear_ledges; init_ledges; end

  # True if a blocking event, not through, occupies (x,y).
  def blocking_event_at?(x, y)
    @events.each_value { |e| return true if e.respond_to?(:blocking) && e.blocking && !(e.respond_to?(:through) && e.through) && e.x == x && e.y == y }
    false
  end

  # Passability of a step from (x,y) in dir: a ledge only in its hop direction, a blocking event never, else open.
  def passable?(x, y, dir, _self_event = nil)
    dx = (dir == 6 ? 1 : (dir == 4 ? -1 : 0)); dy = (dir == 2 ? 1 : (dir == 8 ? -1 : 0))
    nx = x + dx; ny = y + dy
    ld = @ledges[[nx, ny]]
    return dir == ld if ld
    return false if blocking_event_at?(nx, ny)
    true
  end

  # Resets the ledges and the terrain-tag table the real Game_Map carries.
  def init_ledges; @ledges = {}; @terrain_tags = {}; @data = TestMapData.new(@ledges); (PokeAccess::World::Epoch.touch(:tiles) rescue nil); end
  def data; @data; end
end

class Game_Temp;   attr_accessor :in_menu, :message_window_showing, :in_battle, :menu_last_choice; end

# The concrete command window modern screens instantiate (the v22 pause menu keeps one in @sprites[:commands]).
class Window_CommandPokemon < Window_DrawableCommand; end
class Window_CommandPokemonColor < Window_CommandPokemon; end

# Two sibling numeric option kinds (lowest_value, highest_value): NumberOption paints "Type value/total",
# SliderOption only its value, over a bar.
class NumberOption
  attr_reader :name, :lowest_value, :highest_value
  def initialize(name, lo, hi); @name = name; @lowest_value = lo; @highest_value = hi; end
end

class SliderOption
  attr_reader :name, :lowest_value, :highest_value
  def initialize(name, lo, hi); @name = name; @lowest_value = lo; @highest_value = hi; end
end

# An options row that opens a submenu: a name over a constant value.
class ButtonOption
  attr_reader :name
  def initialize(name); @name = name; end
  def get; 0; end
end

# The options list: options, their values, and drawItem painting each row's name, the last row's being exit_word, and
# after a NumberOption's name its value in number_format ("Type %d/%d" as v21 paints it); a value set repaints.
class Window_PokemonOption < Window_DrawableCommand
  attr_accessor :exit_word, :number_format, :own_update
  def initialize(options, exit_word = "Close")
    super([])
    @options = options
    @values = Array.new(options.length, 0)
    @exit_word = exit_word
    @number_format = "Type %d/%d"
  end
  def [](i); @values[i]; end
  def []=(i, v); @values[i] = v; refresh; end
  def drawItem(index, _count, _rect)
    o = @options[index]
    pbDrawShadowText(nil, 0, 0, 0, 0, o.nil? ? @exit_word : (o.is_a?(String) ? o : o.name), nil, nil)
    return unless o.is_a?(NumberOption)
    pbDrawShadowText(nil, 0, 0, 0, 0, format(@number_format, o.lowest_value + self[index], o.highest_value - o.lowest_value + 1), nil, nil)
  end
  def refresh; (@options.length + 1).times { |i| drawItem(i, @options.length + 1, nil) }; end
  # own_update: moves the cursor without reaching Window_DrawableCommand#update, as Rejuvenation 14's does.
  def update(*a); own_update ? @index : super; end
end

# The options screen, reduced to its frame and its closing: a submenu is one of these opened from a row of another.
class PokemonOption_Scene
  def pbUpdate; end
  def pbEndScene; end
end

# The Pokegear's selection loop, rerun after every app it opens: each pass selects the focused button.
class PokegearButton
  attr_reader :name
  def initialize(name); @name = name; @selected = false; end
  def selected=(v); @selected = v; end
end
class PokemonPokegear_Scene
  attr_accessor :index
  def initialize(names); @buttons = names.map { |n| PokegearButton.new(n) }; @index = 0; end
  def pbUpdate; @buttons.each_with_index { |b, i| b.selected = (i == @index) }; end
  def pbStartScene(_commands = nil); pbUpdate; end
  def pbScene; pbUpdate; -1; end
end

# The pause menu scene, reduced to its opening, its command loop and the info box the Safari and the
# Bug-Catching Contest fill (pbShowInfo, called before the commands are shown).
class PokemonPauseMenu_Scene
  attr_reader :info
  def pbStartScene; end
  def pbShowInfo(text); @info = text; end

  # The command loop, in the game's order: a frame updates the window, then pulses; @frames lists a row per frame.
  def pbShowCommands(_commands)
    win = @sprites ? @sprites["cmdwindow"] : nil
    (@frames || []).each do |row|
      win.index = row if win
      win.update if win
      PokeAccess::Frame.run_pollers
    end
    0
  end
end

# The save screen's scene, reduced to the summary panel its pbStartScreen builds and pbEndScreen disposes.
class PokemonSave_Scene
  def pbStartScreen
    panel = "<ac><c3=209808,90F090>Ruta 5</c3></ac>Player<r><c3=0070F8,78B8E8>Ceniza</c3><br>" +
            "Time<r>3h 12m<br>Badges<r>3<br>"
    @sprites = { "locwindow" => Struct.new(:text).new(panel) }
  end
  def pbEndScreen; @sprites = {}; end
end

# The modal panel the engine blocks on until the confirm key (level-up stat gains); the modern one takes a scene.
def pbTopRightWindow(text, scene = nil); Input.update; [text, scene]; end

# A wait, cut to one of its frames.
def pbWait(_duration); Input.update; end

# The EV Allocator plugin's full-description panel (an ability's or a move's whole text), so its watch binds at load.
def pbFullAbilityWindow(text, scene = nil); [text, scene]; end

# The HGSS trainer card, reduced to its two faces: the front writes its badge count as text beside the
# icons, and the special key turns it to the back.
class PokemonTrainerCard_Scene
  def pbStartScene; pbDrawTrainerCardFront; end
  def pbDrawTrainerCardFront
    pbDrawTextPositions(nil, [["NOMBRE", 272, 54], ["Rojo", 480, 54], ["MEDALLAS", 32, 214], ["2", 304, 214],
                              ["Pulsa [D] para girar la tarjeta.", 16, 350]])
  end
  def pbDrawTrainerCardBack
    pbDrawTextPositions(nil, [["DEBUT HALL DE LA FAMA", 32, 22], ["Combates Online", 32, 134], ["4", 350, 134]])
    pbDrawImagePositions(nil, [["Graphics/UI/Trainer Card/badges0", 36, 234, 0, 0, 48, 48],
                               ["Graphics/UI/Trainer Card/badges0", 92, 234, 48, 0, 48, 48]])
  end
end

# The item storage screen under its v18+ name, shaped as the gen-6 stub's, so each spelling's capture hook is pinned.
class ItemStorage_Scene
  def initialize(title = "Withdraw\nItem"); @title = title; end

  # The real order: the item list paints first, through pbDrawTextPositions, and then pbRefresh draws the title with
  # drawTextEx.
  def pbStartScene(*a)
    pbDrawTextPositions(nil, [["Potion", 98, 14], ["Repel", 98, 46]])
    drawTextEx(nil, 0, 4, 200, 2, @title)
    drawTextEx(nil, 0, 40, 200, 2, "An ordinary potion.")
    self
  end
end
class WithdrawItemScene < ItemStorage_Scene; end

# The egg hatch scene under its modern name: the hatchling in @pokemon, and pbMain running the animation.
class PokemonEggHatch_Scene
  def initialize(pokemon = nil); @pokemon = pokemon; end
  def pbMain; :hatched; end
end

# A window that just holds text, as the phone's standing information windows do.
class FakeTextWin
  attr_accessor :text, :visible
  def initialize(t = ""); @text = t; @visible = true; end
end

# The two shop screens with standing information windows, here because core declares its watches at load. The Battle
# Point shop has pbStartScene/pbEndScene; the mart has neither, only pbStartBuyScene/pbEndBuyScene and the sell pair.
class BattlePointShop_Scene
  attr_reader :sprites

  def initialize
    @sprites = { "itemtextwindow" => FakeTextWin.new, "qtywindow" => FakeTextWin.new,
                 "battlepointwindow" => FakeTextWin.new }
    @item = nil
  end

  def pbStartScene(*a); self; end
  def pbEndScene(*a); nil; end

  # Sets the description, bag count and points as the shop rebuilds them when the focus moves.
  def focus(item, in_bag, points)
    @item = item
    @sprites["itemtextwindow"].text = item ? "Raises the Attack of one Pokemon." : "Quit shopping."
    @sprites["qtywindow"].visible = !item.nil?
    @sprites["qtywindow"].text = "In Bag:<r>#{in_bag}"
    @sprites["battlepointwindow"].text = "Battle Points:<r>#{points}"
  end
end

# The mart: the same windows with money for points, and no pbStartScene or pbEndScene, as the real one.
class PokemonMart_Scene
  attr_reader :sprites

  def initialize
    @sprites = { "itemtextwindow" => FakeTextWin.new, "qtywindow" => FakeTextWin.new,
                 "moneywindow" => FakeTextWin.new }
  end

  def pbStartBuyScene(*a); pbRefresh; self; end
  def pbStartSellScene(*a); pbRefresh; self; end
  def pbEndBuyScene(*a); nil; end
  def pbEndSellScene(*a); nil; end

  # What the mart rewrites whenever the focused item changes and after every purchase.
  def pbRefresh
    @sprites["itemtextwindow"].text = @item ? "Restores 20 HP." : "Quit shopping."
    @sprites["qtywindow"].visible = !@item.nil?
    @sprites["qtywindow"].text = "In Bag:<r>#{@in_bag}"
    @sprites["moneywindow"].text = "Money:<r>$#{@money}"
  end

  def focus(item, in_bag, money)
    @item = item
    @in_bag = in_bag
    @money = money
    pbRefresh
  end
end

# The secret bases' decoration shop (Secret Bases Remade and Royal's fork), here because its plugin reader binds at
# load: the prompts it writes in its own help window, and the frame update each of its loops runs.
class SecretBaseMart_Scene
  attr_reader :sprites

  def initialize(money = "$1.500")
    @sprites = { "moneywindow" => FakeTextWin.new("Dinero:\r\n<r>#{money}") }
  end

  def pbDisplay(msg, _brief = false); msg; end
  def pbDisplayPaused(msg); msg; end
  def pbConfirm(_msg); true; end
  def pbChooseBuyItem; @sprites["itemwindow"].item; end
  def update; :updated; end
  def pbRefresh; @sprites["itemtextwindow"].text = @leave if @leave; end
end

# The fork's shop of walls and floors, a class of its own with the same methods.
SecretBaseMartParedSuelo_Scene = SecretBaseMart_Scene.dup

# The modern phone's contact list, whose Action moves the contact under the cursor.
class Window_PhoneList < Window_CommandPokemon
  attr_accessor :switching
end

# The phone under the modern spelling, with its two windows; pbRefreshList writes the list a spec hands it.
class PokemonPhone_Scene
  attr_reader :sprites
  attr_accessor :rows
  def pbRefreshList; @sprites["list"].commands = @rows.dup; end
  def initialize; @sprites = { "bottom" => FakeTextWin.new, "info" => FakeTextWin.new }; end
  def pbStartScene(*a); self; end
  def pbEndScene(*a); nil; end
end

# The dex entry screen: drawPage paints the focused page inside a capture the mod arms, taken on every page.
class PokemonPokedexInfo_Scene
  attr_accessor :cursor
  def initialize; @species = 25; @page = 2; @cursor = :general; end
  # Paints what a spec hands it in @paint, else the two rows the area specs expect.
  def drawPage(page)
    if @paint
      @paint.call
    else
      drawTextEx(nil, 0, 0, 200, 1, "Area unknown")
      drawTextEx(nil, 0, 20, 200, 1, "Kanto")
    end
    page
  end

  # Switch Map's region switch on the area page: the page painted again for the next region.
  def toggle_area_region
    drawTextEx(nil, 0, 0, 200, 1, "Area unknown")
    drawTextEx(nil, 0, 20, 200, 1, "Johto")
  end

  # The page's text colour tags, as the plugin's shadowc3tag calls make them: black, red, blue, green.
  DATA_TEXT_TAGS = ["<c3=585850FF,A8B8B8FF>", "<c3=E82010FF,F8A8B8FF>", "<c3=0070F8FF,78B8E8FF>", "<c3=60B048FF,AED090FF>"]

  # The MUI ability or item sub-list, painted by paint_data_list.
  def pbDrawDataList(list, index, cursor = nil)
    paint_data_list(list, index, cursor || @cursor)
  end

  # The sub-list's paint as the plugin lays it out: three rows around index, each the mark a spec hands in
  # @list_marks (by list position) left of the name, the counter beneath while index is not the way back.
  def paint_data_list(list, index, cursor)
    data = (cursor == :item) ? GameData::Item : GameData::Ability
    last_idx = list.length - 1
    idx_start = (index > 1) ? index - 1 : 0
    if last_idx - index > 0
      idx_end = idx_start + 2
    else
      idx_start = (last_idx - 2 > 0) ? last_idx - 2 : 0
      idx_end = last_idx
    end
    textpos = []
    list[idx_start..idx_end].each_with_index do |id, i|
      mark = (@list_marks || [])[list.index(id)]
      textpos.push([mark, 115, 114 + 42 * i]) if mark
      textpos.push([id.is_a?(Symbol) ? data.get(id).name : id, 326, 114 + 42 * i])
    end
    textpos.push([sprintf("%d/%d", index + 1, last_idx), 115, 243]) if index < last_idx
    pbDrawTextPositions(nil, textpos)
    desc = list[index].is_a?(Symbol) ? (data.get(list[index]).description rescue "") : "Volver a los datos de la especie."
    drawFormattedTextEx(nil, 34, 294, 446, desc)
  end

  # The MUI data page: a cursor argument wins over @cursor, as in the game's "cursor = @cursor if !cursor". A spec
  # hands the section's paragraphs as [text, x, y] in @notes_paint (the stats box paints seven).
  def pbDrawDataNotes(cursor = nil)
    cursor = @cursor if !cursor
    pbDrawTextPositions(nil, @notes_hints) if @notes_hints
    if @notes_paint
      @notes_paint.each { |t, x, y| drawFormattedTextEx(nil, x, y, 400, t) }
    else
      drawFormattedTextEx(nil, 0, 0, 400, "Texto de #{cursor}.")
    end
    cursor
  end

  # The MUI species sub-list: the focused cell's name and the page ("1/2") as positions, then the box beneath as
  # the paragraphs a spec hands in @list_paint ([text, x, y]), as the game paints them.
  def pbDrawSpeciesDataList(list, index, page, maxpage, _cursor = nil)
    pbDrawTextPositions(nil, [[list[page * 12 + index].to_s, 256, 248], ["#{page + 1}/#{maxpage + 1}", 51, 249]])
    pbDrawTextPositions(nil, [[@list_head, 52, 56]]) if @list_head
    (@list_paint || []).each { |t, x, y| drawFormattedTextEx(nil, x, y, 446, t) }
    :list_drawn
  end

  # The MUI move sub-list: a command window of bare names in @sprites["movecmds"], the list on show picked
  # by @moveListIndex, its title painted first in the batch. A spec fills the lists and the window.
  def pbDrawMoveList
    title = ["LEVEL-UP", "TM/TUTOR", "INHERIT", "Z-MOVES"][@moveListIndex.to_i]
    pbDrawTextPositions(nil, [[title, 130, 51], ["PP", 144, 120]])
  end
  def pbChooseMove; end
  def pbChooseSpeciesDataList(_cursor = nil); end
  def pbCurrentMoveID
    sel = @moveList[@sprites["movecmds"].index]
    @moveListIndex == 0 ? sel[1] : sel
  end
end

# The modern Pokedex list: no header windows, one pbDrawTextPositions batch with the dex name, the focused species
# and the totals, and an open that reaches pbRefresh through pbRefreshDexList, nested in the opener.
class PokemonPokedex_Scene
  attr_reader :sprites
  def initialize
    @seen_total = 42
    @owned_total = 40
    @sprites = { "overlay" => nil, "pokedex" => DexIconSprite.new(1) }
  end
  def pbStartScene(*a); pbRefreshDexList; self; end
  def pbEndScene(*a); nil; end
  def pbRefreshDexList; pbRefresh; end
  def pbRefresh
    pbDrawTextPositions(nil, header_rows)
    :dex_drawn
  end
  # What the header paints, which a game's own copy lays out its way.
  def header_rows
    [["Pokedex", 112, 10], [PokeAccess::Data.species_name(@sprites["pokedex"].species).to_s, 112, 58],
     ["Seen:", 42, 314], [@seen_total.to_s, 182, 314], ["Owned:", 42, 346], [@owned_total.to_s, 182, 346]]
  end
  def seen_total=(n); @seen_total = n; end
  def focus_species=(id); @sprites["pokedex"].species = id; end

  # The search screen: the grid repaints on opening and after a filter changes, a cursor move only sets the cursor
  # sprite's index; moves, an invented name, stands for the loop's arrow presses.
  def pbDexSearch(moves = [])
    @orderCommands = ["Numerical", "A to Z"]
    @nameCommands = ["A", "B"]
    params = [0, 1, -1, -1, -1, -1, -1, -1, -1, -1]
    @sprites["searchcursor"] = PokedexSearchSelectionSprite.new
    pbRefreshDexSearch(params, 0)
    moves.each { |i| @sprites["searchcursor"].index = i }
    :searched
  end
  # search_rows, an invented name, are the rows the main page paints.
  attr_writer :search_rows
  def pbRefreshDexSearch(params, index)
    pbDrawTextPositions(nil, @search_rows || [])
    [params, index]
  end
  def pbRefreshDexSearchParam(mode, _cmds, _sel, index); [mode, index]; end

  # A filter's sub-screen, closed as it opens: its cursor goes back to the main page's row.
  def pbDexSearchCommands(mode, selitems, mainindex)
    @sprites["searchcursor"].mode = mode
    pbRefreshDexSearchParam(mode, @nameCommands, selitems, selitems[0])
    @sprites["searchcursor"].mode = -1
    @sprites["searchcursor"].index = mainindex
    nil
  end
end

# The move relearner of v19 to v21.1: opening draws the list, and so does each move of the cursor inside the choice loop
# (moves, an invented name, stands for the arrow presses); the loop starts again after a declined question.
class MoveRelearner_Scene
  attr_accessor :moves

  def pbStartScene(pokemon, list)
    @pokemon = pokemon
    @moves = list
    @sprites = { "commands" => Window_CommandPokemon.new(list.map { |m| GameData::Move.get(Array(m)[0]).name }) }
    pbDrawMoveList
  end

  def pbDrawMoveList; :drawn; end

  def pbChooseMove(moves = [])
    moves.each do |i|
      @sprites["commands"].index = i
      pbDrawMoveList
    end
    @moves[@sprites["commands"].index]
  end
end

# The search screen's cursor, shared by the grid (mode -1) and the filter sub-screens.
class PokedexSearchSelectionSprite
  attr_reader :index
  def initialize; @index = 0; @mode = -1; end
  def index=(value); @index = value; end
  def mode=(value); @mode = value; end
end

# The dex's icon sprite, where the screen keeps the focused species.
class DexIconSprite
  attr_accessor :species
  def initialize(id); @species = id; end
end

class HallOfFame_Scene
  def writePokemonData(pk, hall = -1)
    drawTextEx(nil, 0, 0, 200, 1, "No. 025")
    drawTextEx(nil, 0, 20, 200, 1, "#{pk ? pk.name : '?'} Lv. #{pk ? pk.level : 0}")
    hall
  end
  def writeWelcome; drawTextEx(nil, 0, 60, 200, 1, "Congrats! Records Logged!"); end
  def pbStartSceneEntry(*a); end
  # The v21 closing box (each row closed with <br> after its _INTL) and the congratulation it waits on.
  def writeTrainerData
    @sprites = { "messagebox" => Window_AdvancedTextPokemon.new("Name<r>Tester<br>ID No.<r>12345<br>" \
                                                                "Time<r>1h 23m<br>Pokédex<r>10/20<br>") }
    @sprites["msgwindow"] = Window_AdvancedTextPokemon.new
    @sprites["msgwindow"].text = "League champion!\nCongratulations!"
    PokeAccess.say_dialogue("League champion!\nCongratulations!")
  end
end

# A silent clone: same methods, paints nothing. Bound by the spec through HallOfFame.bind, as a profile does.
class Duet_Scene
  def writePokemonData(pk, hall = -1); hall; end
  def writeWelcome; end
  def pbStartSceneEntry(*a); end
end

# A clone with no entry animation and no record number (Fire Ash's team viewer): every draw is the player browsing.
class Challenge_Scene
  def writePokemonData(pk)
    drawTextEx(nil, 0, 0, 200, 1, "#{pk ? pk.name : '?'} Lv. #{pk ? pk.level : 0}")
  end
end

# The v21.1 summary scene the core/party/v21/summary_v21.rb hooks bind to; drawPage takes the egg branch first, as
# the real one does.
class PokemonSummary_Scene
  attr_accessor :pokemon, :party
  def initialize(pk = nil); @pokemon = pk; end
  def pbStartScene(party = nil, partyindex = 0, *a)
    @party = party
    @pokemon = party ? party[partyindex] : @pokemon
    drawPage(1)
  end
  # on_draw, if a spec sets it, runs inside the draw with the page, for a page that opens a screen of its own.
  attr_accessor :on_draw
  def drawPage(page)
    return drawPageOneEgg if @pokemon && (@pokemon.egg? rescue false)
    drawTextEx(nil, 0, 0, 200, 1, "Page #{page}")
    @on_draw.call(page) if @on_draw
    page
  end

  # The egg page: the memo label and the item through the positions batch, the hatch paragraph as free text.
  def drawPageOneEgg
    pbDrawTextPositions(nil, [["TRAINER MEMO", 26, 22], ["Item", 66, 324], ["None", 16, 358]])
    drawFormattedTextEx(nil, 232, 86, 268,
                        "A mysterious Egg obtained in Viridian City. It looks like it will take a long time to hatch.")
    :egg_page
  end
  # The page with the move cursor: its own texts, among them, while a move is being learned, the key Anil's paints
  # (forget_hint), then the move's detail.
  attr_accessor :forget_hint
  def drawSelectedMove(move_to_learn, _selected); drawPageFourSelecting(move_to_learn); end
  def drawPageFourSelecting(move_to_learn)
    texts = [["Movimientos", 14, 6], ["Categoría", 16, 118]]
    texts.push([@forget_hint, 150, 6]) if move_to_learn && @forget_hint
    pbDrawTextPositions(nil, texts)
  end
  def pbMoveSelection; :moves_done; end
  def pbEndScene; end

  # The move-to-forget scene, opened on the first move's detail with its cursor on forget_from (Tectonic opens it on the
  # move to learn, 4); and its loop, which goes over the picks a spec queues as [slot browsed to, answer], -1 for B, and
  # with forget_sheet opens the Pokemon's whole sheet before it answers, as La Base de Sky's action button does.
  attr_accessor :forget_picks, :forget_from, :forget_sheet
  def pbStartForgetScene(party, partyindex, move_to_learn)
    @party = party
    @pokemon = party[partyindex]
    @sprites = { "movesel" => Struct.new(:index).new(@forget_from.to_i) }
    drawSelectedMove(move_to_learn, @pokemon.moves[@forget_from.to_i])
  end
  def pbChooseMoveToForget(move_to_learn)
    at, answer = (@forget_picks || []).shift || [0, 0]
    unless at == @forget_from.to_i
      @sprites["movesel"].index = at
      drawSelectedMove(move_to_learn, @pokemon.moves[at])
    end
    PokemonSummaryScreen.new(PokemonSummary_Scene.new, false, false).pbStartScreen(@party, 0, 3) if @forget_sheet
    answer
  end

  # The action menu takes the command list first and no message; drawSelectedRibbon gets the ribbon id in vanilla,
  # (filter, index, page, maxpage) under the Improved Mementos plugin.
  def pbShowCommands(commands, index = 0); [commands, index]; end
  def drawSelectedRibbon(*args); args; end
  # The per-frame call every one of this scene's loops makes, and the seam a reader uses to see a cursor
  # the game keeps in a local (the EV allocator's).
  def pbUpdate; :updated; end

  # The marking screen, a loop whose locals hold the cursor and the marks; its frames are the spec's marking_loop,
  # run in the scene.
  MARK_HEIGHT = 16
  attr_accessor :marking_loop
  def pbMarking(pokemon); instance_exec(pokemon, &@marking_loop); end
end

# The modern summary's screen, which opens the whole sheet, and its two loops that ask for a move on the move-to-forget
# scene: one to forget for a new move, asked again while the pick is a slot in hm_slots (an HM, refused); one for an item
# to restore (an Ether), asked again on B. The game's messages between the tries are left out.
class PokemonSummaryScreen
  attr_accessor :hm_slots
  def initialize(scene, inbattle = false, allow_learn_moves = true); @scene = scene; @hm_slots = []; end
  def pbStartScreen(party, partyindex, page = 1)
    @scene.pbStartScene(party, partyindex, false, page, false)
    @scene.pbEndScene
  end
  def pbStartForgetScreen(party, partyindex, move_to_learn)
    @scene.pbStartForgetScene(party, partyindex, move_to_learn)
    ret = @scene.pbChooseMoveToForget(move_to_learn)
    ret = @scene.pbChooseMoveToForget(move_to_learn) while ret >= 0 && move_to_learn && @hm_slots.include?(ret)
    ret
  end
  def pbStartChooseMoveScreen(party, partyindex, _message)
    @scene.pbStartForgetScene(party, partyindex, nil)
    ret = @scene.pbChooseMoveToForget(nil)
    ret = @scene.pbChooseMoveToForget(nil) while ret < 0
    ret
  end
end

# The v19+ PC box scene: pbMark runs the spec's marking_loop, and pbMarkingSetArrow moves the arrow over the grid,
# the one place its cursor is not a local. The box cursor readers hook pbUpdateOverlay and pbSelectBoxInternal.
class PokemonStorageScene
  MARK_HEIGHT = 16
  attr_accessor :marking_loop
  def initialize(storage = nil); @storage = storage; end
  def pbMark(selected, heldpoke); instance_exec(selected, heldpoke, &@marking_loop); end
  def pbMarkingSetArrow(arrow, selection); [arrow, selection]; end
  def pbUpdateOverlay(*a); end

  # The party's panel sliding in and out, which v21.1 ends by redrawing the overlay with no slot when none is held.
  def pbShowPartyTab; pbUpdateOverlay(-1); end
  def pbHidePartyTab; pbUpdateOverlay(-1); end
  def pbSelectBoxInternal(*a); end
  # Infinite Fusion's splicers inside the PC: the box cursor armed to fuse, or back to normal.
  def setFusing(on); @fusing = on; end

  # The arrow's move, which the multi-select plugin (Storage System Utilities) follows.
  def pbSetArrow(*_a); :arrow; end

  # La Base de Sky's PC search in its order: the jump to the chosen box, then the frames of the fade, which a spec
  # hands in as on_search_frame.
  attr_accessor :on_search_frame
  def pbSearch(box = 0); pbJumpToBox(box); @on_search_frame.call if @on_search_frame; :searched; end
  def pbJumpToBox(_box); :jumped; end
end

# The opening's controls help: addLabelForScreen compiles each paragraph straight into a bitmap, with no window, so
# the reader collects them there.
class ButtonEventScene
  def addLabelForScreen(number, x, y, width, text); [number, x, y, width, text]; end
  def addImageForScreen(number, x, y, file); [number, x, y, file]; end
  def set_up_screen(number); number; end
end

# The "Hall de la Fama BW" ceremony in the gen-5 style (HallDeLaFama_GEN = 5): the card and the finale are painted
# straight onto bitmaps from these two seams, with no window to read.
HallDeLaFama_REGION = "KANTO"
class HallDeLaFama
  def gen5_pokemon_info(pokemon, party_index); [pokemon, party_index]; end
  def create_gen5_final_windows; :final; end
  def get_play_time_formatted; "3:07"; end
  # Every text window is built hidden unless asked otherwise.
  def create_text_window(text, visible = false)
    w = HallOfFameTextWindow.new(text)
    w.visible = visible
    w
  end
end

# The ceremony's text window, with its own text= and visible=.
class HallOfFameTextWindow
  attr_reader :visible
  def initialize(text); @text = text; @visible = false; end
  def text=(t); @text = t; end
  def visible=(v); @visible = v; end
end

# The "Fotos del equipo" plugin's team photo camera, cut down to its loop: each arrow from $pa_photo_keys pans one
# pbScrollMap(dir, 1) up to the MAX constants, and bumps at the edge.
class PartyPicture
  MAX_HORIZONTAL_MOVEMENT = 4
  MAX_VERTICAL_MOVEMENT = 2
  def main
    cx = 0
    cy = 0
    ($pa_photo_keys || []).each do |k|
      if k == 8
        if cy == MAX_VERTICAL_MOVEMENT then pbSEPlay("Player bump") else pbScrollMap(8, 1); cy += 1 end
      elsif k == 2
        if cy == -MAX_VERTICAL_MOVEMENT then pbSEPlay("Player bump") else pbScrollMap(2, 1); cy -= 1 end
      elsif k == 6
        if cx == MAX_HORIZONTAL_MOVEMENT then pbSEPlay("Player bump") else pbScrollMap(6, 1); cx += 1 end
      elsif k == 4
        if cx == -MAX_HORIZONTAL_MOVEMENT then pbSEPlay("Player bump") else pbScrollMap(4, 1); cx -= 1 end
      end
    end
  end
end
class Game_Map; attr_accessor :display_x, :display_y; end
# Scrolls the display a tile per step like the real one, and clamps it to $pa_display_bounds
# ([min_x, max_x, min_y, max_y]) the way a map that snaps to its edges does.
def pbScrollMap(direction, distance, speed = 4)
  d = distance * 128
  x = ($game_map.display_x || 0) + (direction == 6 ? d : (direction == 4 ? -d : 0))
  y = ($game_map.display_y || 0) + (direction == 2 ? d : (direction == 8 ? -d : 0))
  b = $pa_display_bounds
  if b
    x = [[x, b[0]].max, b[1]].min
    y = [[y, b[2]].max, b[3]].min
  end
  $game_map.display_x = x
  $game_map.display_y = y
end

# $player carries the modern trainer fields the readers use.
class TestPlayer
  attr_accessor :name, :money, :character_name, :trainertype, :outfit, :gender
  def initialize; @name = "Tester"; @money = 1000; @character_name = "trchar"; @trainertype = 0; @outfit = 0; @gender = 0; end
  def public_ID; 12345; end
  def badge_count; 3; end
  def numbadges; 3; end
  def party; []; end
  def pokedex; @dex ||= TestDex.new; end
end
class TestDex
  def owned_count; 50; end
  def seen_count; 80; end
  def owned?(s); true; end
  def seen?(s); true; end
end

$game_player = Game_Player.new
$game_map    = Game_Map.new
$game_temp   = Game_Temp.new
$game_system = Game_System.new
$game_switches = Hash.new(false)
$game_variables = Hash.new(0)
$player = TestPlayer.new
$scene = Scene_Map.new
$stats = Object.new
def $stats.play_time; 3661; end
$PokemonGlobal = Object.new
def $PokemonGlobal.surfing; false; end
def $PokemonGlobal.diving; false; end
def $PokemonGlobal.bridge; 0; end
# The v21 name of the ice-slide flag (sliding before v21), raised while a slide carries the player.
def $PokemonGlobal.ice_sliding; @ice_sliding ? true : false; end
def $PokemonGlobal.ice_sliding=(v); @ice_sliding = v; end

