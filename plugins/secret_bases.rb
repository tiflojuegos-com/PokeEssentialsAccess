# Secret base decorating ("Secret Bases Remade" and its fork "Granja decorable"): the category and decoration
# lists, PlaceDecoration_Scene's free cursor and the decoration shop; the fork's can_place_here? takes a fourth
# argument. On the map, the spots where a base can be made or entered, events the plugin adds as a map loads.
module PokeAccess
  module SecretBases
    # A category row: its name and how full it is.
    def self.pocket_text(win, i, bag_module)
      count = (bag_module.pocket_count rescue 0)
      return PokeAccess::I18n.t(:pc_cancel) if i >= count
      nm = (bag_module.pocket_names[i] rescue nil)
      return nil if nm.nil? || nm.to_s.empty?
      bag = win.instance_variable_get(:@bag)
      cur = (bag.current_pocket_size(i + 1) rescue nil)
      mx  = (bag.max_pocket_size(i + 1) rescue 0)
      return nm.to_s if cur.nil?
      qty = (mx && mx > 0) ? PokeAccess::I18n.t(:sb_qty, :cur => cur, :max => mx) : cur.to_s
      "#{nm}, #{qty}"
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A decoration row: its name, whether it is already placed in the base and, while descriptions are said, the
    # description the screen's description window shows, which the info key always adds.
    def self.decoration_text(win, i, decoration_class)
      bag    = win.instance_variable_get(:@bag)
      pocket = win.instance_variable_get(:@pocket)
      items  = (bag.pockets[pocket] rescue nil)
      return nil unless items.is_a?(Array)
      return PokeAccess::I18n.t(:pc_cancel) if i >= items.length
      return nil unless items[i]
      data = (decoration_class.get(items[i][0]) rescue nil)
      nm = (data.name rescue nil)
      return nil if nm.nil? || nm.to_s.empty?
      row = (bag.is_placed?(pocket, i) rescue false) ? PokeAccess::I18n.t(:sb_placed, :name => nm) : nm.to_s
      desc = PokeAccess.clean((data.description rescue nil).to_s)
      whole = PokeAccess.sentences([row, desc])
      PokeAccess::Info.set_info(:text, whole, whole)
      PokeAccess::Verbosity.descriptions? ? whole : row
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether a decoration anchored at (ax, ay), its bottom-right tile, is found at the tile (x, y), as the plugin's
    # own find_decorations_at walks a footprint: every row of a tileset piece, only the bottom row of one without a
    # tile offset (an event's sprite).
    def self.covers?(data, ax, ay, x, y)
      size = (data.tile_size rescue nil)
      return false unless size.is_a?(Array) && size.length == 2
      top = (data.tile_offset rescue nil) ? ay.to_i - size[1].to_i + 1 : ay.to_i
      x.between?(ax.to_i - size[0].to_i + 1, ax.to_i) && y.between?(top, ay.to_i)
    end

    # The shop's money window while it shows, said (queued) when its text changes: on opening, and after each purchase
    # or sale; the sale's window only shows around its question.
    def self.money(scene)
      win = PokeAccess.sprite(scene, "moneywindow")
      return unless win && (win.visible rescue false)
      t = PokeAccess.clean_fields((win.text rescue nil).to_s)
      return if t.empty? || t == PokeAccess.ivar(scene, :@access_money)
      scene.instance_variable_set(:@access_money, t)
      PokeAccess.speak(t, false, :menu)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The description the buy list shows beside the focused decoration (the shop adapter's, which the mod's item data
    # does not know): said once per decoration after its row while descriptions are said, and kept for the info key
    # with the name and for Ctrl+T with the row. Selling runs the base's own list, which says its own.
    def self.mart_description(scene)
      return if PokeAccess.ivar(scene, :@subscene)
      item = (PokeAccess.sprite(scene, "itemwindow").item rescue nil)
      return if item.nil? || !PokeAccess::Cursor.changed?(scene, :sb_mart_desc, [item])
      ad = PokeAccess.ivar(scene, :@adapter)
      desc = PokeAccess.clean((ad.getDescription(item) rescue nil).to_s)
      return if desc.empty?
      name = PokeAccess.clean((ad.getDisplayName(item) rescue nil).to_s)
      PokeAccess::Info.set_info(:text, PokeAccess.sentences([name, desc]),
                                PokeAccess.sentences([PokeAccess::Info.row_text, desc]))
      PokeAccess.speak(desc, false, :menu) if PokeAccess::Verbosity.descriptions?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The buy list has redrawn: the line it writes on the row that leaves it, which the frame that moved to that row
    # still shows as the last decoration's.
    def self.mart_redrawn(scene)
      list = PokeAccess.sprite(scene, "itemwindow")
      return if PokeAccess.ivar(scene, :@subscene) || list.nil? || !list.item.nil?
      return unless PokeAccess::Cursor.changed?(scene, :sb_mart_desc, [nil])
      cancel_description((PokeAccess.sprite(scene, "itemtextwindow").text rescue nil))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A shop's frame: its money and the focused piece's description.
    def self.mart_frame(scene)
      money(scene)
      mart_description(scene)
    end

    # The line the description window keeps on the row that leaves a list, which takes the last decoration's place on
    # the info key: said after the row while descriptions are said.
    def self.cancel_description(text)
      desc = PokeAccess.clean(text.to_s)
      PokeAccess::Info.clear_text
      return if desc.empty?
      PokeAccess::Info.set_info(:text, desc, PokeAccess.sentences([PokeAccess::I18n.t(:pc_cancel), desc]))
      PokeAccess.speak(desc, false, :menu) if PokeAccess::Verbosity.descriptions?
    end

    # A decoration list has written its description: said here for the row that leaves the list alone, as a decoration's
    # own row says its own. A list taken up again on that row says the row first.
    def self.described(scene, text)
      list = PokeAccess.sprite(scene, "decorlistwindow")
      return unless list && list.item.nil?
      if PokeAccess::Cursor.pending?(list, :cmd_focus)
        PokeAccess.speak(PokeAccess::Menus.focused_text(list), false, :menu)
        PokeAccess::Menus.mark_read(list)
      end
      cancel_description(text)
    end

    # Out of the two lists' own loops the scene leaves both awake, moving with the arrows, while a message, the decorating
    # screen or the shop's question runs over them: neither is the focus then, so neither is read.
    def self.gate(scene)
      lists = %w[pocketlistwindow decorlistwindow].map { |k| PokeAccess.sprite(scene, k) }
      idle = lists.all? { |w| w && w.active }
      lists.each { |w| PokeAccess.dedicate(w, idle) }
    end

    # Makes one of the two lists say its row again the next time it runs.
    def self.due(scene, window)
      win = PokeAccess.sprite(scene, window)
      PokeAccess::Cursor.reset(win, :cmd_focus) if win
    end

    # The base an event of the map leads to, by the call the plugin gives it as the map loads; nil for any other, the
    # mapper's own empty copies of those events included.
    ENTRANCE = /\bpbSecretBase\(\s*:(\w+)\s*\)/
    def self.base_id(ev)
      return nil unless ev.name.to_s =~ /\ASecretBase\(/
      call = PokeAccess::Locator.script_call_find(ev) { |s| s[ENTRANCE, 1] }
      call ? call.to_sym : nil
    end

    # What an event of a base is said as: a spot where one can be made, the way into one already made, its PC, or its
    # owner by the sheet they wear.
    def self.event_name(ev)
      id = base_id(ev)
      return PokeAccess::I18n.t(open?(id) ? :sb_entrance : :sb_spot) if id
      case ev.name.to_s
      when "SecretPC" then PokeAccess::I18n.t(:loc_pc)
      when "BaseOwner" then PokeAccess::Locator.sprite_trainer_class(ev.character_name.to_s) || PokeAccess::I18n.t(:loc_person)
      end
    end

    # Whether someone's base stands at id now.
    def self.open?(id)
      SecretBaseMethods.is_active_secret_base?(id) ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The names of the placed decorations over a tile, from the base's [id, x, y] entries without calling the
    # plugin's finder (which empties a slot while it searches): the small ones set on top (:decor) first, as removing
    # takes them before what they stand on.
    def self.names_at(base, x, y)
      decos = (base.decorations rescue nil)
      return [] unless decos.is_a?(Array)
      found = []
      decos.each_with_index do |d, i|
        next unless d.is_a?(Array)
        data = (GameData::SecretBaseDecoration.get(d[0]) rescue nil)
        next unless data && covers?(data, d[1], d[2], x, y)
        found.push([(data.permission rescue nil) == :decor ? 0 : 1, i, data.name.to_s])
      end
      found.sort.map { |f| f[2] }
    end

    # One tile of the check, by the copy's own can_place_here? arity (only the fork takes pos); nil if absent.
    def self.tile_ok?(scene, data, x, y, pos)
      m = (scene.method(:can_place_here?) rescue nil)
      return nil if m.nil?
      ((m.arity == 4) ? m.call(data, x, y, pos) : m.call(data, x, y)) ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the whole piece fits at (x, y), tiles walked in the plugin's order: true, false or nil if unknown.
    def self.fits?(scene, data, x, y)
      size = (data.tile_size rescue nil)
      return nil unless size.is_a?(Array) && size.length == 2
      width, height = size[0].to_i, size[1].to_i
      return nil if width < 1 || height < 1
      pos = 0
      ok = true
      (0...height).to_a.reverse.each do |h|
        (0...width).to_a.reverse.each do |w|
          tile = tile_ok?(scene, data, x + w - width + 1, y + h - height + 1, pos)
          return nil if tile.nil?
          ok = false unless tile
          pos += 1
        end
      end
      ok
    end

    # The cursor tile and, carrying a decoration, its name from medium and whether it fits; removing (no @item),
    # what the tile holds. The info key keeps the whole.
    def self.focus(scene)
      x = PokeAccess.ivar(scene, :@cursor_x)
      y = PokeAccess.ivar(scene, :@cursor_y)
      return if x.nil? || y.nil?
      PokeAccess::Cursor.announce(scene, :sb_place, [x, y], true) do
        parts = [[PokeAccess::I18n.t(:mg_rowcol, :row => y.to_i, :col => x.to_i), :brief]]
        item = PokeAccess.ivar(scene, :@item)
        if item
          data = (GameData::SecretBaseDecoration.get(item[0]) rescue nil)
          nm = (data.name rescue nil)
          parts.push([nm.to_s, :medium]) if nm && !nm.to_s.empty?
          ok = fits?(scene, data, x, y)
          parts.push([PokeAccess::I18n.t(ok ? :sb_can_place : :sb_blocked), :brief]) unless ok.nil?
        else
          names = names_at(PokeAccess.ivar(scene, :@base), x.to_i, y.to_i)
          parts.push([names.empty? ? PokeAccess::I18n.t(:sb_nothing) : names.join(", "), :brief])
        end
        PokeAccess::Verbosity.info_line(:map_square, parts)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Menus.def_extractor("Window_BasePocketsList") do |win, i|
  PokeAccess::SecretBases.pocket_text(win, i, SecretBag)
end
PokeAccess::Menus.def_extractor("Window_BaseDecorationsList") do |win, i|
  PokeAccess::SecretBases.decoration_text(win, i, GameData::SecretBaseDecoration)
end
PokeAccess::Menus.def_extractor("Window_BasePocketsListParedSuelo") do |win, i|
  PokeAccess::SecretBases.pocket_text(win, i, SecretBagParedesSuelos)
end
PokeAccess::Menus.def_extractor("Window_BaseDecorationsParedSueloList") do |win, i|
  PokeAccess::SecretBases.decoration_text(win, i, GameData::SecretBaseDecorationParedSuelo)
end

PokeAccess::Hooks.after_hook("PlaceDecoration_Scene", :pbUpdate, :optional => true) do |scene, _r, _a|
  PokeAccess::SecretBases.focus(scene)
end

# A tile refused, or a No, leaves the cursor on it: said again.
PokeAccess::Hooks.around_hook("PlaceDecoration_Scene", :pbSelectTile, :optional => true) do |scene, nxt, _a|
  PokeAccess::MenuReturn.over(lambda { PokeAccess::Cursor.again(scene, :sb_place) }) { nxt.call }
end

# The row that leaves a decoration list has a line of its own.
PokeAccess::Hooks.after_hook("SecretBag_Scene", :pbShowDescription, :optional => true) do |scene, _r, args|
  PokeAccess::SecretBases.described(scene, args[0])
end
PokeAccess::Hooks.after_hook("SecretBagParedSuelo_Scene", :pbShowDescription, :optional => true) do |scene, _r, args|
  PokeAccess::SecretBases.described(scene, args[0])
end

# The two lists keep their windows and cursors for as long as the screen is open. The decorations are due again whenever
# their category's window shows, as a category is chosen or placing, tossing or selling one ends; the categories, as that
# window goes and after the message an empty one gives.
["SecretBag_Scene", "SecretBagParedSuelo_Scene"].each do |cname|
  PokeAccess::Hooks.before_hook(cname, :pbUpdate, :optional => true) { |scene, _a| PokeAccess::SecretBases.gate(scene) }
  PokeAccess::Hooks.before_hook(cname, :pbShowPocket, :optional => true) do |scene, _a|
    PokeAccess::SecretBases.due(scene, "decorlistwindow")
  end
  PokeAccess::Hooks.before_hook(cname, :pbHidePocket, :optional => true) do |scene, _a|
    PokeAccess::SecretBases.due(scene, "pocketlistwindow")
  end
  PokeAccess::Hooks.around_hook(cname, :pbDisplay, :optional => true) do |scene, nxt, _a|
    ret = nxt.call
    PokeAccess::SecretBases.due(scene, "pocketlistwindow")
    ret
  end
end

# Closing a decoration list takes its description off the info key.
["SecretBag_Scene", "SecretBagParedSuelo_Scene"].each do |cname|
  PokeAccess::Hooks.after_hook(cname, :pbEndScene, :optional => true) { |_s, _r, _a| PokeAccess::Info.clear_text }
end

# The decoration shop (SecretBaseMart_Scene) and the fork's copy of it for walls and floors write their prompts in their
# own help window, outside pbMessageDisplay: each is said as shown, a yes/no's question before its choices; the money and
# the focused piece's description are read on their frame update, after the list's own update has read the row. The list
# says its row again as each of them gives it the keys back.
%w[SecretBaseMart_Scene SecretBaseMartParedSuelo_Scene].each do |mart|
  [:pbDisplay, :pbDisplayPaused, :pbConfirm].each do |meth|
    PokeAccess::Hooks.before_hook(mart, meth, :optional => true) { |_s, args| PokeAccess.say_screen_message(args) }
  end
  PokeAccess::Shops.hold_prompts(mart)
  PokeAccess::Hooks.before_hook(mart, :pbChooseBuyItem, :optional => true) do |scene, _a|
    PokeAccess::Shops.row_again(scene)
  end
end
PokeAccess::Hooks.after_hook("SecretBaseMart_Scene", :update, :optional => true) do |scene, _r, _a|
  PokeAccess::SecretBases.mart_frame(scene)
end
PokeAccess::Hooks.after_hook("SecretBaseMartParedSuelo_Scene", :update, :optional => true) do |scene, _r, _a|
  PokeAccess::SecretBases.mart_frame(scene)
end
PokeAccess::Hooks.after_hook("SecretBaseMart_Scene", :pbRefresh, :optional => true) do |scene, _r, _a|
  PokeAccess::SecretBases.mart_redrawn(scene)
end
PokeAccess::Hooks.after_hook("SecretBaseMartParedSuelo_Scene", :pbRefresh, :optional => true) do |scene, _r, _a|
  PokeAccess::SecretBases.mart_redrawn(scene)
end

PokeAccess::Verbosity.define_reading(:map_square, :vb_map_square, :vbh_map_square, :map)

# The spots go in the lists as what they are: a thing to use where a base can be made, a way in once one stands there.
PokeAccess::Locator.register_transfer_script(PokeAccess::SecretBases::ENTRANCE) do |_m|
  PokeAccess.const_at("SecretBaseSettings::SECRET_BASE_MAP")
end
PokeAccess::Locator.register_rule(:name) { |ev| PokeAccess::SecretBases.event_name(ev) }
PokeAccess::Locator.register_rule(:category, :objects) do |ev|
  id = PokeAccess::SecretBases.base_id(ev)
  id && !PokeAccess::SecretBases.open?(id)
end
PokeAccess::Locator.register_rule(:hidden) { |ev| ev.name.to_s == "BaseOwner" && ev.character_name.to_s.empty? }
