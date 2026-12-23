module PokeAccess
  # v22 bag (UI::BagVisuals): its list window keeps bare [item, count] pairs, so items are read on the screen's cursor
  # callback and pocket changes on set_pocket.
  module BagV22
    # The focused bag entry as its row and the panels beside it show it: "Item ×qty" (or just the name for unstackable
    # items), its registered icon, that it is being moved, its place, the party members it would work on and, with the
    # machine details shown, the move's; or the close label.
    def self.item_line(vis)
      id = (vis.item rescue nil)
      return with_place(vis, [[PokeAccess::I18n.t(:mn_close_bag), :brief]]) unless id
      data = (GameData::Item.get(id) rescue nil)
      return id.to_s unless data
      bag = PokeAccess.ivar(vis, :@bag)
      name = (data.display_name rescue (data.name rescue id).to_s)
      qty = (data.show_quantity? rescue false) ? (bag.quantity(id) rescue nil) : nil
      name = PokeAccess::I18n.t(:bag_item, :name => name, :qty => qty) if qty && qty > 0
      parts = [[name, :brief]]
      parts.push([PokeAccess::I18n.t(:bag_registered), :medium]) if PokeAccess::Menus.bag_registered_mark?(bag, id)
      parts.push([PokeAccess::I18n.t(:bag_registrable), :medium]) if PokeAccess::Menus.bag_registrable?(bag, id)
      parts.push([PokeAccess::I18n.t(:bag_moving), :brief]) if (vis.switching? rescue false)
      parts.push([effect_text(vis, id), :full])
      parts.push([machine_text(data), :brief]) if details_shown?(vis)
      PokeAccess::Info.set_info(:item, id, PokeAccess::Verbosity.whole { with_place(vis, parts) })
      with_place(vis, parts)
    end

    # A row's parts at the bag reading's level with its place in the pocket, the close row counted, as the bag's slider
    # counts it.
    def self.with_place(vis, parts)
      n = (PokeAccess.sprite(vis, :item_list).itemCount rescue nil)
      place = n ? [[PokeAccess::Verbosity.position(vis.index + 1, n), :brief]] : []
      PokeAccess::Verbosity.line(:bag_item, parts.dup.concat(place))
    end

    # The party members the item would work on, which the bag marks with a row of icons for an item used on a Pokemon,
    # as the game itself asks it; nil for any other item, or where the bag draws no icons.
    def self.effect_text(vis, id)
      return nil if PokeAccess.sprite(vis, :party_icons).nil? || PokeAccess.ivar(vis, :@mode) == :choose_item
      names = on_battlers?(vis, id) ? battler_names(vis, id) : pokemon_names(id)
      return nil if names.nil?
      return PokeAccess::I18n.t(:bag_effect_none) if names.empty?
      PokeAccess::I18n.t(:bag_effect_on, :list => names.join(", "))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the item is one used in battle on a Pokemon in the fight (an X Attack), whose icons the bag draws by the
    # battlers.
    def self.on_battlers?(vis, id)
      PokeAccess.ivar(vis, :@mode) == :battle_choose_item && GameData::Item.get(id).battle_use == 3
    end

    # Whether the battle's bag has not been given its battlers yet: its filter sets the pocket first, so that pocket is
    # said by the loop, with them.
    def self.awaits_battlers?(vis)
      return false unless PokeAccess.ivar(vis, :@access_v22_key).nil?
      PokeAccess.ivar(vis, :@mode) == :battle_choose_item && PokeAccess.ivar(vis, :@battlers).nil?
    end

    # The party members an item works on, or nil for one not used on a Pokemon.
    def self.pokemon_names(id)
      return nil unless pbCanUseItemOnPokemon?(id)
      PokeAccess::Engine.player.party.select { |pk| pk && pbItemHasEffectOnPokemon?(id, pk) }.map { |pk| pk.name }
    end

    # The battlers a battle item works on, by the party members they are, or nil for one not used on a battler.
    def self.battler_names(vis, id)
      return nil unless pbCanUseItemOnBattler?(id)
      party = PokeAccess::Engine.player.party
      out = []
      (PokeAccess.ivar(vis, :@battlers) || []).each_with_index do |b, i|
        out.push(party[i].name) if party[i] && pbItemHasEffectOnBattler?(id, b)
      end
      out
    end

    # Whether the machine details panel is up over the bag's picture.
    def self.details_shown?(vis)
      (PokeAccess.ivar(vis, :@show_move_details) && vis.pocket == :Machines && vis.item) ? true : false
    end

    # The details panel of a machine: its move's type, category, power, accuracy and PP; the row names the move.
    def self.machine_text(data)
      id = data.move
      d = PokeAccess::Data
      pp = d.move_total_pp(id)
      line = PokeAccess::MoveInfo.line("", d.move_type_name(id), d.move_power(id), d.move_accuracy(id), :pp => pp,
                                       :total_pp => pp, :cat => PokeAccess::MoveInfo.category_word(d.move_category(id)))
      line.sub(/\A\. /, "")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The details panel turned on or off with the action button: what it shows, or that it closed.
    def self.details_toggled(vis)
      shown = PokeAccess.ivar(vis, :@show_move_details) ? true : false
      return if shown == (PokeAccess.ivar(vis, :@access_bag_details) ? true : false)
      vis.instance_variable_set(:@access_bag_details, shown)
      text = shown ? machine_text(GameData::Item.get(vis.item)) : PokeAccess::I18n.t(:bag_details_off)
      PokeAccess::V22.mark_entry(vis, item_line(vis))
      PokeAccess.speak(text.to_s, true, :menu)
      PokeAccess::V22.heard(vis)
    end

    # The current pocket's display name.
    def self.pocket_name(vis)
      p = (vis.pocket rescue nil)
      return nil unless p
      (GameData::BagPocket.get(p).name rescue p.to_s)
    end

    # Says the pocket and its focused item in one line, interrupting, and primes the cursor callback's dedup with
    # that item; then what the action button does in this pocket.
    def self.say_pocket(vis)
      line = item_line(vis)
      name = pocket_name(vis)
      parts = []
      parts.push(PokeAccess::I18n.t(:bag_pocket, :name => name)) if name && !name.to_s.empty?
      parts.push(line) if line && !line.to_s.empty?
      return if parts.empty?
      PokeAccess::V22.mark_entry(vis, line)
      PokeAccess.speak(parts.join(". "), true)
      PokeAccess::V22.heard(vis)
      say_action(vis)
    end

    # What the action button does here, as the bag writes it (drawn again to be read, which changes nothing).
    def self.say_action(vis)
      return unless PokeAccess.sprite(vis, :overlay)
      rows = PokeAccess::PaintCapture.sample { vis.refresh_input_indicators }
      PokeAccess::V22.say_action_hint(vis, rows.empty? ? "" : rows[0][0])
    end
  end
end

# Item navigation (fires in both the normal and choose-item loops).
PokeAccess::V22.on_nav("UI::BagVisuals") { |vis| PokeAccess::BagV22.item_line(vis) }

# A pocket change (set_pocket, which skips the nav callback), and the opening, whose initialize sets the pocket without
# set_pocket and never calls the nav callback: the pocket and its focused item. The opening is said as its first loop
# starts, past the filter a caller sets after building it (its set_pocket says the filtered pocket), and only if
# nothing has said them yet (the sell screen's price box does on its first paint). A later loop says the entry a
# toss, a use, a sort or a move left under the cursor, with its price where the bag is selling.
if PokeAccess::Engine.has?("UI::BagVisuals")
  PokeAccess::Hooks.after_hook("UI::BagVisuals", :set_pocket) do |vis, _ret, _args|
    PokeAccess::BagV22.say_pocket(vis) unless PokeAccess::BagV22.awaits_battlers?(vis)
  end
  [:navigate, :navigate_choose_item].each do |loop_method|
    PokeAccess::Hooks.before_hook("UI::BagVisuals", loop_method, :optional => true) do |vis, _args|
      next PokeAccess::BagV22.say_pocket(vis) if PokeAccess.ivar(vis, :@access_v22_key).nil?
      line = PokeAccess::BagV22.item_line(vis)
      next if line.to_s.empty? || PokeAccess::V22.still_heard?(vis, line)
      PokeAccess::V22.mark_entry(vis, line)
      PokeAccess.speak(line, false, :menu)
      PokeAccess::V22.heard(vis)
      PokeAccess::MartV22.say_sell_price(vis, true)
    end
  end

  # The machine details panel, and the mode in which picking an item moves it.
  PokeAccess::Hooks.after_hook("UI::BagVisuals", :refresh_move_details, :optional => true) do |vis, _ret, _args|
    PokeAccess::BagV22.details_toggled(vis)
  end
  PokeAccess::V22.on_mode("UI::BagVisuals", :rearrange_items => :bag_mode_sort)
end
