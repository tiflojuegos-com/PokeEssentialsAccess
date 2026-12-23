# The grid variant of the Pokedex search, painted on the overlay with a bare cursor sprite; the redraws pass the
# cursor index:
#   pbRefreshDexSearch(params, index): the main grid; index 0..6 the filters (order, name, type, height, weight,
#     colour, shape), 7/8/9 the Clear / Search / Cancel buttons.
#   pbRefreshDexSearchParam(mode, cmds, sel, index): one filter's value picker; mode is the 0..6 field, cmds the
#     option list, a negative index a cell below the options (-1 the blank that clears the filter, or a height or
#     weight slider let go to its end, -2 OK, -3 Cancel), sel the options chosen.
module PokeAccess
  module DexSearch
    FIELDS = [:dxs_order, :dxs_name, :dxs_type, :dxs_height, :dxs_weight, :dxs_color, :dxs_shape]
    BUTTONS = { 7 => :dxs_clear, 8 => :dxs_search, 9 => :dxs_cancel }

    # The spoken label of one of the seven filters, or of a button row.
    def self.field_label(idx)
      return PokeAccess::I18n.t(BUTTONS[idx]) if BUTTONS[idx]
      key = FIELDS[idx]
      key ? PokeAccess::I18n.t(key) : nil
    end

    # The params slots each grid row paints (type, height and weight take two: two types, a range's min and max), and
    # the list each value comes from.
    SLOTS = [[0], [1], [2, 3], [4, 5], [6, 7], [8], [9]]
    LISTS = [:@orderCommands, :@nameCommands, :@typeCommands, :@heightCommands,
             :@weightCommands, :@colorCommands, :@shapeCommands]

    # The filters whose options the gen-6 lists keep as bare numbers: the types, and the shapes drawn as icons.
    TYPE = 2
    SHAPE = 6

    HEIGHT = 3

    # The height and weight filters, with the limit the screen paints for an unset maximum (99.9 m, 999.9 kg): both
    # lists keep tenths, in every era. The same limits where it paints feet and pounds (99 feet in inches, 9999 pounds
    # in tenths).
    MEASURE_TOPS = { HEIGHT => 999, 4 => 9999 }
    IMPERIAL_TOPS = { HEIGHT => 99 * 12, 4 => 99_990 }

    # A height as the screen paints it on a system set to the United States, feet and inches.
    FEET = /\A\d+'\d\d''\z/

    # A sub-screen's cells below its options: -1 the blank that clears the filter, -2 OK, -3 Cancel.
    BELOW = { -1 => :dxs_unset, -2 => :dxs_ok, -3 => :dxs_cancel }

    # The word for a sub-screen cell below the options: on a height or weight slider -1 lets that limit go (the
    # screen paints 0.0 or its top there), elsewhere the BELOW cell, Cancel from -3 down.
    def self.below_key(mode, i)
      return :dxs_no_limit if i == -1 && MEASURE_TOPS.key?(mode)
      BELOW[i] || :dxs_cancel
    end

    # A command-list entry as text: a GameData object's name (its to_s is a dump), else the raw value.
    def self.option_text(item)
      return nil if item.nil?
      n = (item.name rescue nil)
      return PokeAccess.clean(n.to_s) if n && !n.to_s.empty?
      PokeAccess.clean(item.to_s)
    end

    # A filter's option as the screen shows it: a height or weight as the metres or kilograms it paints, a type the
    # list keeps as a number by its name, a shape kept as a number by its place among the shapes, else the entry's text.
    # param mode the filter, as its FIELDS index
    def self.value_text(mode, list, i)
      item = list[i]
      return nil if item.nil?
      return measure(mode, item) if MEASURE_TOPS.key?(mode) && item.is_a?(Numeric)
      return PokeAccess::Data.type_name(item) if mode == TYPE && item.is_a?(Integer)
      return PokeAccess::I18n.t(:list_pos, :i => i + 1, :n => list.length) if mode == SHAPE && item.is_a?(Integer)
      option_text(item)
    end

    # Keeps whether the main page paints its heights in feet, and so its weights in pounds, by the system's country.
    def self.note_units(rows)
      @imperial = rows.any? { |r| r[0].to_s =~ FEET }
    end

    # A height or weight in tenths as the screen paints it: one decimal, or in feet and inches or pounds.
    # param pound what the screen divides a weight by, up to v21.1 the figure it divides heights by
    def self.measure(mode, tenths, imperial = @imperial, pound = 0.254)
      return sprintf("%.1f", tenths / 10.0) unless imperial
      n = tenths >= MEASURE_TOPS[mode] ? IMPERIAL_TOPS[mode] : (tenths / (mode == HEIGHT ? 0.254 : pound)).round
      return PokeAccess::I18n.t(:dxs_pounds, :w => sprintf("%.1f", n / 10.0), :n => n / 10.0) unless mode == HEIGHT
      t = PokeAccess::I18n
      t.t(:dxs_feet_inches, :f => t.t(:dxs_feet, :n => n / 12), :i => t.t(:dxs_inches, :n => n % 12))
    end

    # A height or weight range as the two limits the screen paints: an unset minimum is 0.0, an unset maximum the
    # screen's top; the unset word when neither is set.
    def self.range_text(idx, list, lo, hi)
      return PokeAccess::I18n.t(:dxs_unset) if lo < 0 && hi < 0
      top = MEASURE_TOPS[idx]
      low = lo < 0 ? 0 : (lo >= list.length ? top : list[lo])
      high = hi < 0 ? top : (hi >= list.length ? 0 : list[hi])
      "#{measure(idx, low)} - #{measure(idx, high)}"
    end

    # A filter's current value in words, or the unset word (a slot of -1 means no filter); nil on bad input.
    def self.field_value(scene, idx, params)
      return nil unless params.is_a?(Array) && idx >= 0 && idx < FIELDS.length
      slots = SLOTS[idx]
      list = PokeAccess.ivar(scene, LISTS[idx])
      if MEASURE_TOPS.key?(idx) && list.is_a?(Array) && !list.empty?
        lo, hi = slots.map { |s| params[s].nil? ? -1 : params[s].to_i }
        return range_text(idx, list, lo, hi)
      end
      vals = slots.map do |s|
        v = params[s]
        next nil if v.nil? || v.to_i < 0
        (list.is_a?(Array) && list[v.to_i]) ? value_text(idx, list, v.to_i) : PokeAccess::I18n.t(:dxs_set)
      end
      vals = vals.compact.reject { |v| v.to_s.empty? }
      vals.empty? ? PokeAccess::I18n.t(:dxs_unset) : vals.join(" - ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says a main grid row, deduped on [index, value]: the filter and its value, or the button; nothing for an index
    # that names neither. Every era's grid speaks its rows through here.
    def self.say_row(holder, i, val)
      label = field_label(i)
      return if label.nil?
      PokeAccess::Cursor.announce(holder, :dex_search, [i, val], cuts_in?(holder)) do
        val ? "#{label}, #{val}" : label
      end
    end

    # Says a filter sub-screen's option after the filter's name, deduped on [filter, index, option]; nothing without one.
    def self.say_option(holder, mode, i, opt)
      return if opt.nil? || opt.to_s.empty?
      title = FIELDS[mode.to_i] ? PokeAccess::I18n.t(FIELDS[mode.to_i]) : nil
      PokeAccess::Cursor.announce(holder, :dex_search_param, [mode, i, opt.to_s], true) do
        title ? "#{title}, #{opt}" : opt.to_s
      end
    end

    # Voices the focused row of the main search grid: the filter and its current value, or the button.
    def self.main(scene, params, idx)
      i = idx.to_i
      say_row(scene, i, field_value(scene, i, params))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A repaint of a filter's sub-screen, kept for the moves after it: says the focused option. A slider's cursor learns
    # which limit it is on only after the repaint, so once open its moves say the cell instead.
    # param sel the options chosen so far, edited in place by the screen
    def self.param(scene, mode, cmds, idx, sel = nil)
      opening = @param.nil? || @param[1].to_i != mode.to_i
      @param = [scene, mode, cmds, sel]
      cursor = PokeAccess.sprite(scene, "searchcursor")
      return if cursor && !opening && MEASURE_TOPS.key?(mode.to_i)
      say_cell(cursor, idx)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Voices a cell of the sub-screen last painted, after the filter's name: the limit a slider's cell sets and its
    # value (past the list the painted end: the top for the minimum, 0.0 for the maximum), or the option and whether it
    # is the chosen one; a negative index is a cell below the options (below_key).
    def self.say_cell(cursor, idx)
      scene, mode, cmds, sel = @param
      mode = mode.to_i
      i = idx.to_i
      limit = MEASURE_TOPS.key?(mode) && i >= -1 ? PokeAccess.ivar(cursor, :@minmax) : nil
      opt = if i < 0
              PokeAccess::I18n.t(below_key(mode, i))
            elsif cmds.is_a?(Array) && cmds[i]
              value_text(mode, cmds, i)
            elsif limit
              measure(mode, limit == 1 ? 0 : MEASURE_TOPS[mode])
            end
      return if opt.nil? || opt.to_s.empty?
      opt = "#{limit_word(limit)}#{opt}"
      opt = "#{opt}, #{PokeAccess::I18n.t(:dxs_chosen)}" if chosen?(mode, i, sel)
      say_option(scene, mode, i, opt)
    end

    # Which of a height or weight's two limits a slider sets (1 the maximum, 0 the minimum) as words ahead of its value;
    # empty where the cursor does not tell.
    def self.limit_word(minmax)
      key = { 0 => :dxs_min, 1 => :dxs_max }[minmax]
      key ? "#{PokeAccess::I18n.t(key)}, " : ""
    end

    # Whether the screen marks an option as chosen: the blank one while no filter is set. A slider marks none.
    def self.chosen?(mode, i, sel)
      return false if MEASURE_TOPS.key?(mode) || i < -1 || !sel.is_a?(Array) || sel.empty?
      i < 0 ? sel.all? { |v| v.to_i < 0 } : sel.include?(i)
    end

    # The cursor moved without a repaint: in mode -1, the main grid, the focus with the last repaint's params (edited
    # in place); in a filter's sub-screen, its option from the list its last repaint showed.
    def self.moved(sprite, idx)
      mode = PokeAccess.ivar_i(sprite, :@mode, -1)
      if mode == -1
        return unless @scene && @params
        return main(@scene, @params, idx)
      end
      return unless @param && @param[1].to_i == mode
      say_cell(sprite, idx)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.after_hook("PokedexSearchSelectionSprite", :index=, :optional => true) do |sprite, _r, args|
  PokeAccess::DexSearch.moved(sprite, args[0])
end
PokeAccess::Hooks.after_hook("PokemonPokedex_Scene", :pbRefreshDexSearchParam) do |scene, _r, args|
  PokeAccess::DexSearch.param(scene, args[0], args[1], args[3], args[2])
end
