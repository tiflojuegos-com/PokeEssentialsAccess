module PokeAccess
  # The bag (0225_NewBag, NewBagScreen): a grid of icons over @curPocket with the cursor at @index, and its own boxes for
  # messages, Yes/No, quantity and commands, all painted on sprites of @s.
  module XenoverseBag
    # Starts reading a bag that opens.
    def self.open(scene)
      @scene, @modal, @pocket = scene, nil, nil
      PokeAccess::Cursor.reset(scene, :xenoverse_bag)
      poll(scene)
    end

    # Keeps the name drawItemInfo paints for the selected item (a machine's with its move).
    def self.capture_name(scene, rows)
      items = PokeAccess.ivar(scene, :@curPocket)
      index = PokeAccess.ivar(scene, :@index)
      return unless items.is_a?(Array) && index.is_a?(Integer) && index >= 0 && items[index].is_a?(Array)
      text = PokeAccess::PaintCapture.text(PokeAccess::PaintCapture.laid_out(rows))
      scene.instance_variable_set(:@access_xenoverse_bag_name, [items[index][0], text]) unless text.empty?
    end

    # Says the pocket when it changes and the item under the cursor with its quantity (painted on every item, key items
    # and machines too), registered and moving marks.
    def self.poll(scene)
      return unless @scene.equal?(scene) && !@modal
      names = PokeAccess.ivar(scene, :@pocketNames)
      pocket = PokeAccess.ivar(scene, :@curPocketIndex)
      items = PokeAccess.ivar(scene, :@curPocket)
      index = PokeAccess.ivar(scene, :@index)
      return unless names.is_a?(Array) && pocket.is_a?(Integer) && pocket >= 0 && pocket < names.length && items.is_a?(Array)
      label = names[pocket]
      return unless label.is_a?(String) && !label.empty?
      row = index.is_a?(Integer) && index >= 0 ? items[index] : nil
      return unless items.empty? || (row.is_a?(Array) && row.length >= 2 && row[1].is_a?(Numeric))
      registered = row && PokeAccess::Menus.bag_registered?(PokeAccess.ivar(scene, :@bag), row[0])
      moving = !!PokeAccess.ivar(scene, :@switching)
      key = [pocket, index, row && row.dup, registered, moving]
      return if PokeAccess::Cursor.current(scene, :xenoverse_bag) == key
      PokeAccess::Cursor.announce(scene, :xenoverse_bag, key, true, false) do
        prefix = @pocket == pocket ? nil : PokeAccess::I18n.t(:bag_pocket, :name => label)
        prefix = PokeAccess::I18n.t(:xenoverse_sorted) if @sorted
        @pocket, @sorted = pocket, nil
        line = row_text(scene, items, index, row, registered, moving)
        previous = PokeAccess::KeyHints.key(:l, "Q")
        following = PokeAccess::KeyHints.key(:r, "W")
        PokeAccess::Info.add_to_row(PokeAccess::I18n.t(:xenoverse_bag_pocket_controls,
          :previous => previous, :next => following), :xenoverse_bag_pockets)
        PokeAccess::Info.add_to_row(bar_keys(scene), :xenoverse_bag_order)
        PokeAccess.sentences([prefix, line].compact)
      end
    end

    # The lower bar's Order and Sort with the keys pictured beside them.
    def self.bar_keys(scene)
      bar = PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "lowerbar"))
      PokeAccess::XenoversePainted.hint([[bar[0], :a, "Z"], [bar[1], :alt, "Alt"]])
    end

    # Has the next line say first that the pocket was put in order, though its row may be the same.
    def self.sorting(scene)
      return unless @scene.equal?(scene)
      @sorted = true
      PokeAccess::Cursor.reset(scene, :xenoverse_bag)
    end

    # The selected row's line, published for the info key; the pocket's emptiness when it has no item.
    def self.row_text(scene, items, index, row, registered, moving)
      if items.empty?
        text = PokeAccess::I18n.t(:xenoverse_bag_empty)
        PokeAccess::Info.set_info(:text, text, text)
        return text
      end
      id, quantity = row
      painted = PokeAccess.ivar(scene, :@access_xenoverse_bag_name)
      name = painted && painted[0] == id ? painted[1] : PokeAccess::Data.item_name(id).to_s
      parts = [[PokeAccess::I18n.t(:bag_item, :name => name, :qty => quantity), :brief]]
      parts.push([PokeAccess::I18n.t(:bag_registered), :medium]) if registered
      parts.push([PokeAccess::I18n.t(:bag_moving), :brief]) if moving
      PokeAccess::Info.set_info(:item, id, PokeAccess::Verbosity.whole { PokeAccess::Menus.bag_line(parts, index, items.length) })
      PokeAccess::Menus.bag_line(parts, index, items.length)
    end

    # Runs one of the bag's boxes (kind: its method), saying its text first; the bag is read again once it returns. T goes
    # on with the item under the commands and the yes or no (Info.asked_over), and says any other text.
    def self.modal(scene, kind, args, &box)
      previous = @modal
      text = PokeAccess.clean(args[0].to_s)
      @modal = { :scene => scene, :kind => kind, :commands => args[1], :quantity => nil, :text => text }
      PokeAccess.say_dialogue(text) unless text.empty?
      return PokeAccess::Info.asked_over(text, &box) if [:pbShowCommands, :pbConfirm].include?(kind)
      PokeAccess::Info.while_shown(text, &box)
    ensure
      PokeAccess::Cursor.reset(@modal, :xenoverse_bag_modal) if @modal
      @modal = previous
      PokeAccess::Cursor.reset(scene, :xenoverse_bag) if @scene.equal?(scene) && !@modal
    end

    # Keeps what a box paints: the quantity ("x005") on qtbg, the Yes and No labels on their buttons.
    def self.capture_modal_paint(args)
      return unless @modal && args[1].is_a?(Array)
      sprites = PokeAccess.ivar(@modal[:scene], :@s)
      return unless sprites.is_a?(Hash)
      row = args[1][0]
      text = row.is_a?(Array) ? row[0].to_s : ''
      if @modal[:kind] == :pbChooseNumber
        sprite = sprites['qtbg']
        return unless sprite && args[0].equal?(sprite.bitmap)
        @modal[:quantity] = $1.to_i if text =~ /\Ax(\d+)\z/
      elsif @modal[:kind] == :pbConfirm
        ['yes', 'no'].each do |key|
          sprite = sprites[key]
          @modal[key] = PokeAccess.clean(text) if sprite && args[0].equal?(sprite.bitmap)
        end
      end
    end

    # Says the box's selection: the command at @cmdid, the brighter of Yes and No, or the painted quantity.
    def self.modal_poll
      modal = @modal
      return unless modal && @scene.equal?(modal[:scene])
      scene, kind = modal[:scene], modal[:kind]
      key, text = nil, nil
      if kind == :pbShowCommands
        index = PokeAccess.ivar(scene, :@cmdid)
        commands = modal[:commands]
        return unless commands.is_a?(Array) && index.is_a?(Integer) && index >= 0 && index < commands.length
        key, text = index, commands[index]
      elsif kind == :pbConfirm
        sprites = PokeAccess.ivar(scene, :@s)
        yes, no = sprites.is_a?(Hash) ? [sprites['yes'], sprites['no']] : [nil, nil]
        return unless yes && no && !yes.disposed? && !no.disposed?
        return unless [yes.opacity, no.opacity].max >= 250 && yes.opacity != no.opacity
        key = yes.opacity > no.opacity
        text = modal[key ? 'yes' : 'no']
      elsif kind == :pbChooseNumber
        key = modal[:quantity]
        text = PokeAccess::I18n.t(:xenoverse_quantity, :n => key) unless key.nil?
      end
      return unless text.is_a?(String) && !text.empty?
      PokeAccess::Cursor.announce(modal, :xenoverse_bag_modal, key, true, false) do
        if kind == :pbChooseNumber
          asked = PokeAccess.sentences([modal[:text], text])
          PokeAccess::Info.set_info(:text, asked, asked)
        else
          PokeAccess::Info.option(text)
        end
        text
      end
    end

    # Forgets the bag as it closes, with what it left on the info key: its row and the pocket keys that go with it.
    def self.close(scene)
      return unless @scene.equal?(scene)
      PokeAccess::Info.set_info(nil, nil)
      PokeAccess::Cursor.reset(@modal, :xenoverse_bag_modal) if @modal
      @scene, @modal, @pocket = nil, nil, nil
    end
  end
end

PokeAccess::Game.define("xenoverse") do
  after("NewBagScreen", :pbStartScene, :hook_container => true) { |scene, _result, _args| PokeAccess::XenoverseBag.open(scene) }
  on_paint("NewBagScreen", :drawItemInfo) { |scene, rows, _args| PokeAccess::XenoverseBag.capture_name(scene, rows) }
  after("NewBagScreen", :update, :hook_container => true) { |scene, _result, _args| PokeAccess::XenoverseBag.poll(scene) }
  after("NewBagScreen", :updatePocket, :hook_container => true) { |scene, _result, _args| PokeAccess::XenoverseBag.poll(scene) }
  after("NewBagScreen", :pbChangeSelection, :hook_container => true) { |scene, _result, _args| PokeAccess::XenoverseBag.poll(scene) }
  after("NewBagScreen", :pbRefresh, :hook_container => true) { |scene, _result, _args| PokeAccess::XenoverseBag.poll(scene) }
  before("NewBagScreen", :setPocket) { |scene, _args| PokeAccess::XenoverseBag.sorting(scene) }
  [:pbDisplay, :pbConfirm, :pbChooseNumber, :pbShowCommands].each do |method|
    around("NewBagScreen", method) do |scene, call_next, args|
      PokeAccess::XenoverseBag.modal(scene, method, args) { call_next.call }
    end
  end
  before("NewBagScreen", :pbEndScene) { |scene, _args| PokeAccess::XenoverseBag.close(scene) }
  kernel("pbDrawTextPositions", :after) { |args, _result| PokeAccess::XenoverseBag.capture_modal_paint(args) }
  poll_each_frame { PokeAccess::XenoverseBag.modal_poll }
end
