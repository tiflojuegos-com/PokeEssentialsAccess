module PokeAccess
  # The pause menu (0194_NewMenu_Scene, NewMenu; the WheelMenu of 0193 is never opened): a row of sprites, each item
  # with the translated label it shows (displayedName), chosen by @index.
  module XenoverseMenu
    # Starts reading a menu that opens.
    def self.open(scene)
      @scene, @opened = scene, true
      PokeAccess::Cursor.reset(scene, :xenoverse_menu)
    end

    # Whether the menu shows the Mystery Gift's key and the key works: the picture stands there before the gifts open.
    def self.gift?(scene)
      sprites = PokeAccess.ivar(scene, :@sprites)
      sprites.is_a?(Hash) && sprites["mg"] && $game_switches[UNLOCKMGSWITCH] ? true : false
    end

    # The key pictured beside the gift.
    def self.gift_hint
      key = PokeAccess::KeyHints.key(:y, "S")
      PokeAccess::I18n.t(:xenoverse_named, :name => key, :text => PokeAccess::I18n.t(:xenoverse_gift))
    end

    # Says the selected item's label while the menu loops.
    def self.poll(scene)
      return unless @scene.equal?(scene) && PokeAccess.ivar(scene, :@looping)
      items = PokeAccess.ivar(scene, :@items)
      index = PokeAccess.ivar(scene, :@index)
      return unless items.is_a?(Array) && index.is_a?(Integer) && index >= 0 && index < items.length
      item = items[index]
      return unless item && item.respond_to?(:displayedName)
      label = item.displayedName
      return unless label.is_a?(String) && !label.empty?
      PokeAccess::Info.set_info(:trainer, nil)
      first = @opened
      spoken = PokeAccess::Cursor.announce(scene, :xenoverse_menu, [index, label], true, false) do
        first && gift?(scene) ? PokeAccess::Verbosity.with_hint(label, gift_hint) : label
      end
      @opened = false if spoken
    end

    # Reads the selected item again when its screen returns to the menu.
    def self.returned(item)
      return unless @scene
      items = PokeAccess.ivar(@scene, :@items)
      index = PokeAccess.ivar(@scene, :@index)
      again if items.is_a?(Array) && index.is_a?(Integer) && index >= 0 && items[index].equal?(item)
    end

    # Reads the selected item again, as what was opened over the menu closes.
    def self.again
      return unless @scene
      PokeAccess::Cursor.reset(@scene, :xenoverse_menu)
      poll(@scene)
    end

    # Forgets the menu as it closes.
    def self.close(scene)
      @scene = nil if @scene.equal?(scene)
    end
  end
end

PokeAccess::Game.define("xenoverse") do
  around("NewMenu", :open) do |scene, call_next, _args|
    PokeAccess::XenoverseMenu.open(scene)
    begin
      call_next.call
    ensure
      PokeAccess::XenoverseMenu.close(scene)
    end
  end
  before("NewMenu", :update) { |scene, _args| PokeAccess::XenoverseMenu.poll(scene) }
  after("NewMenu", :handleInput, :hook_container => true) { |scene, _result, _args| PokeAccess::XenoverseMenu.poll(scene) }
  after("NewMenu_Item", :select, :hook_container => true) { |item, _result, _args| PokeAccess::XenoverseMenu.returned(item) }
  kernel("pbMGH", :after) { |_args, _result| PokeAccess::XenoverseMenu.again }
  before("NewMenu", :close) { |scene, _args| PokeAccess::XenoverseMenu.close(scene) }
end
