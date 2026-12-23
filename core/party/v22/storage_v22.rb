module PokeAccess
  # v22 PC storage (UI::PokemonStorageVisuals), read on set_index. index: -1 box name, -2 party button, -3
  # close, 0+ a slot; box: -1 the party panel, else a box number.
  module StorageV22
    # The line for the focused cursor position, kept for the info key and Ctrl+T: a stored Pokemon, or a row with none of
    # its own (a control, an empty slot, what putting down the one in hand does), over which that one is on the pane.
    def self.line(vis)
      idx = (vis.index rescue nil)
      return nil if idx.nil?
      box = (vis.box rescue nil)
      in_box = box.is_a?(Integer) && box >= 0
      held = ((vis.holding_pokemon? ? vis.pokemon : nil) rescue nil)
      pk = idx < 0 ? nil : ((in_box ? storage(vis)[box, idx] : storage(vis).party[idx]) rescue nil)
      return stored_line(vis, pk, place(idx, in_box)) if pk && held.nil?
      text = idx < 0 ? control(vis, idx, in_box, box) : with_item(vis, slot_text(pk, held, place(idx, in_box)))
      held ? held_row(vis, held, text) : PokeAccess::Party.plain_row(text)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A control: the box row, Back in the party panel (-2), or a button.
    def self.control(vis, idx, in_box, box)
      return PokeAccess::I18n.t(:pc_back) if idx == -2 && !in_box
      return PokeAccess::Party.box_row((storage(vis)[box].name rescue "")) if idx == -1
      button(vis, idx)
    end

    # Where a slot of the box is, by row and column; "" in the party panel.
    def self.place(idx, in_box)
      cols = PokeAccess::Party.box_columns
      in_box ? PokeAccess::I18n.t(:pc_pos, :row => idx / cols + 1, :col => idx % cols + 1) : ""
    end

    # A stored Pokemon as the side pane shows it, set for the info key.
    def self.stored_line(vis, pk, pos)
      variants = PokeAccess::Marking.panel_variants(vis)
      whole = PokeAccess::Verbosity.whole { PokeAccess::Party.pc_line(pk, pos, variants, false) }
      PokeAccess::Info.set_info(:pokemon, pk, whole)
      with_item(vis, PokeAccess::Party.pc_line(pk, pos, variants, false))
    end

    # An empty slot, or with a Pokemon in hand, what putting it there does.
    def self.slot_text(pk, held, pos)
      return PokeAccess::I18n.t(:pc_empty) + pos unless held
      return PokeAccess::I18n.t(:pc_place, :held => held.name) + pos unless pk
      where = PokeAccess::Verbosity.keep?(:pc_slot, :medium) ? pos : ""
      PokeAccess::I18n.t(:pc_swap, :name => pk.name, :held => held.name) + where
    end

    # A slot's line with the item in hand after it.
    def self.with_item(vis, text)
      item = held_item(vis)
      [text, item && PokeAccess::I18n.t(:pc_holding_item, :item => item)].compact.join(". ")
    end

    # A row said while a Pokemon is in hand, which the side pane shows wherever the cursor is: the info key reads that one
    # and Ctrl+T the row.
    def self.held_row(vis, held, text)
      variants = PokeAccess::Marking.panel_variants(vis)
      PokeAccess::Info.set_info(:text, PokeAccess::Verbosity.whole { PokeAccess::Party.pc_line(held, "", variants, false) }, text)
      text
    end

    def self.storage(vis); PokeAccess.ivar(vis, :@storage); end

    # The item in hand, picked up in the mode that switches items, by name; nil with none.
    def self.held_item(vis)
      id = (vis.holding_item? ? vis.item : nil)
      id ? PokeAccess::Data.item_name(id) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A button under the box, as painted ("Party: 3", "Exit"), drawn again to be read, which changes nothing.
    def self.button(vis, idx)
      rows = PokeAccess::PaintCapture.sample { vis.refresh_buttons }.select { |r| r[2].is_a?(Numeric) }
      row = idx == -2 ? rows.min_by { |r| r[2] } : rows.max_by { |r| r[2] }
      painted = row ? PokeAccess.clean(row[0]) : ""
      painted.empty? ? PokeAccess::I18n.t(idx == -2 ? :pc_team : :pc_close) : painted
    rescue StandardError => e
      PokeAccess.swallowed(e)
      PokeAccess::I18n.t(idx == -2 ? :pc_team : :pc_close)
    end

    # The name of the box on screen, as its row says it, or nil in the party panel.
    def self.box_title(vis)
      name = (storage(vis)[(vis.box rescue nil)].name rescue nil)
      name.nil? || name.to_s.empty? ? nil : PokeAccess::Party.box_name(name)
    end

    # The line after a box change, led by the box name (boxes page from any slot, whose line alone can repeat
    # the old box's); the box row, which starts with the name, is said as it is.
    def self.box_line(vis)
      here = line(vis)
      head = box_title(vis)
      return here if head.nil?
      return head if here.nil? || here.to_s.empty?
      here.index(head) == 0 ? here : "#{head}. #{here}"
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# The cursor's moves, and the slot under it as the loop starts: on opening led by the box's name, and later what a pick
# up, a swap, a drop or a menu left there.
PokeAccess::V22.on_nav("UI::PokemonStorageVisuals", :set_index, :looped => true) { |vis| PokeAccess::StorageV22.line(vis) }
# Taking a Pokemon out or storing one from its menu moves the cursor by itself, there and back: muted by these hooks.
# blocks-on-purpose: it holds the hand's and the panel's animations alone.
PokeAccess::Hooks.after_hook("UI::PokemonStorageVisuals", :withdraw_pokemon, :optional => true) { }
# blocks-on-purpose: the same animations, the other way.
PokeAccess::Hooks.after_hook("UI::PokemonStorageVisuals", :store_pokemon, :optional => true) { }
PokeAccess::V22.on_loop("UI::PokemonStorageVisuals", [:navigate], lambda { |vis| PokeAccess::StorageV22.box_title(vis) }) do |vis|
  PokeAccess::StorageV22.line(vis)
end
# Paging boxes calls go_to_next_box/go_to_previous_box without set_index, so they are read through box_line.
# blocks-on-purpose: both hold a slide animation, and @storage.currentBox is set after it.
PokeAccess::V22.on_nav("UI::PokemonStorageVisuals", :go_to_next_box) { |vis| PokeAccess::StorageV22.box_line(vis) }
PokeAccess::V22.on_nav("UI::PokemonStorageVisuals", :go_to_previous_box) { |vis| PokeAccess::StorageV22.box_line(vis) }
# The two modes of the screen's menu, in which the cursor changes colour and the confirm button picks up at once.
PokeAccess::V22.on_mode("UI::PokemonStorageVisuals", :rearrange_pokemon => :pc_mode_quick, :rearrange_items => :pc_mode_items)
