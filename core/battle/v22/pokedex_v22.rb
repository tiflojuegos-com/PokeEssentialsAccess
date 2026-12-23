module PokeAccess
  # v22 Pokedex list (UI::PokedexVisuals): the focused species as "name, caught/seen", the status from medium,
  # "unknown" for an unseen one; the whole row goes to the info key.
  module PokedexListV22
    # The focused row's text, or nil past the last species.
    def self.row(vis)
      sp = (vis.species rescue nil)
      return nil unless sp
      dex = (PokeAccess::Engine.player.pokedex rescue nil)
      name = (GameData::Species.get(sp).name rescue sp.to_s)
      if (dex && dex.owned?(sp) rescue false)
        PokeAccess::Verbosity.info_line(:dex_entry, [[name, :brief], [PokeAccess::I18n.t(:dex_caught), :medium]])
      elsif (dex && dex.seen?(sp) rescue false)
        PokeAccess::Verbosity.info_line(:dex_entry, [[name, :brief], [PokeAccess::I18n.t(:dex_seen), :medium]])
      else
        PokeAccess::Info.set_info(:text, PokeAccess::I18n.t(:dex_unknown))
        PokeAccess::I18n.t(:dex_unknown)
      end
    end

    # Says the focused row and keeps it as the list's last line (V22.on_nav's key), so the cursor callback that
    # follows on the same row stays silent.
    def self.say_row(vis)
      t = row(vis)
      PokeAccess::V22.mark_entry(vis, t)
      PokeAccess.speak(t, true, :menu) if t && !t.to_s.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The list's opening: v22 builds it on its start index and only refreshes, past the cursor callback, so its first
    # loop says the row; nothing once the list has said one.
    def self.opened(vis)
      say_row(vis) if PokeAccess.ivar(vis, :@access_v22_key).nil?
    end
  end

  # v22 Pokedex search (UI::PokedexVisuals#navigate_search), read off its cursor sprite (UI::PokedexSearchCursor) in
  # the words and shape of the older grid (DexSearch): the cursor's indexes are that grid's, 0..6 the filters and 7/8/9
  # the buttons on the main page, -2/-3 OK and Cancel below a filter's page. The values come from the visuals'
  # @filters, the options from the cursor's own list; height and weight are sliders over the visuals' intervals, the
  # max slider's index offset by 100.
  module DexSearchV22
    PAGE_MODES = { :sort_by => 0, :first_letter => 1, :type => 2, :height => 3, :weight => 4, :color => 5,
                   :shape => 6 }
    FILTER_KEYS = [[:sort_by], [:first_letter], [:type1, :type2], [:min_height, :max_height],
                   [:min_weight, :max_weight], [:color], [:shape]]
    MAX_SLIDER = 100

    # Starts reading the search of these visuals, its dedup slots forgotten so it opens on its first row again.
    def self.open(vis)
      @vis = vis
      [:dex_search, :dex_search_param].each { |slot| PokeAccess::Cursor.reset(vis, slot) }
    end

    def self.close
      @vis = nil
    end

    # Whether these visuals' search is the one open.
    def self.open?(vis)
      !@vis.nil? && @vis.equal?(vis)
    end

    # A filter's page opening: its option slot forgotten, as each page opens on a fixed cell, and the main page's row to
    # be said again as the cursor goes back to it.
    def self.page_opened(vis)
      PokeAccess::Cursor.reset(vis, :dex_search_param)
      PokeAccess::DexSearch.sub_list_closed(vis)
    end

    # Voices the cell the cursor was just put on, on the main page or a filter's; nothing outside an open search.
    def self.moved(cursor, idx)
      vis = @vis
      return unless vis && idx.is_a?(Integer)
      page = PokeAccess.ivar(cursor, :@page)
      return PokeAccess::DexSearch.say_row(vis, idx, field_value(vis, idx)) if page == :search
      mode = PAGE_MODES[page]
      PokeAccess::DexSearch.say_option(vis, mode, idx, option_text(vis, cursor, mode, idx)) if mode
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A filter's page painted again under a cursor that stays, as an option is chosen or let go: its cell, if it changed.
    # The page and the cursor differ while one opens or closes.
    def self.repainted(vis)
      return unless open?(vis)
      cursor = PokeAccess.sprite(vis, :search_cursor)
      page = PokeAccess.ivar(vis, :@page)
      return unless cursor && PAGE_MODES.key?(page) && PokeAccess.ivar(cursor, :@page) == page
      moved(cursor, PokeAccess.ivar(cursor, :@index))
    end

    # One filter value as the page paints it: the order's text, the letter, a type, colour or shape by its name.
    def self.value_text(vis, mode, value)
      return nil if value.nil?
      text = case mode
             when PAGE_MODES[:sort_by] then (vis.order_texts[value] rescue nil)
             when PAGE_MODES[:type] then PokeAccess::Data.type_name(value)
             when PAGE_MODES[:color] then (GameData::BodyColor.get(value).name rescue nil)
             when PAGE_MODES[:shape] then (GameData::BodyShape.get(value).name rescue nil)
             else value.to_s.upcase
             end
      text.nil? ? nil : PokeAccess.clean(text.to_s)
    end

    # A height or weight stop as the page paints it, in the units its Translation asks the system for.
    def self.measure(mode, tenths)
      PokeAccess::DexSearch.measure(mode, tenths, (::Translation.imperial_measurements? rescue false), 0.45359)
    end

    # The height or weight page's slider stops, in tenths.
    def self.intervals(vis, mode)
      vis.class.const_get(mode == PAGE_MODES[:height] ? :HEIGHT_INTERVALS : :WEIGHT_INTERVALS)
    end

    # A main page row's value in words, the unset word for a filter left blank; nil on a button.
    def self.field_value(vis, i)
      filters = PokeAccess.ivar(vis, :@filters)
      keys = i >= 0 ? FILTER_KEYS[i] : nil
      return nil unless keys && filters.is_a?(Hash)
      return range_text(vis, i, filters[keys[0]], filters[keys[1]]) if PokeAccess::DexSearch::MEASURE_TOPS.key?(i)
      vals = keys.map { |k| value_text(vis, i, filters[k]) }.compact.reject { |v| v.empty? }
      vals.empty? ? PokeAccess::I18n.t(:dxs_unset) : vals.join(" - ")
    end

    # A height or weight range as the two limits the page paints, an unset one at its slider's end; the unset word
    # when neither is set.
    def self.range_text(vis, mode, lo, hi)
      return PokeAccess::I18n.t(:dxs_unset) if lo.nil? && hi.nil?
      stops = intervals(vis, mode)
      "#{measure(mode, lo || stops.first)} - #{measure(mode, hi || stops.last)}"
    end

    # The option under a filter page's cursor: OK or Cancel below, a slider's stop (its far end lets the limit go),
    # the blank cell past the options that clears the filter, or the option by name, these two with whether they are the
    # chosen one.
    def self.option_text(vis, cursor, mode, i)
      return PokeAccess::I18n.t(PokeAccess::DexSearch.below_key(mode, i)) if i < 0
      return slider_text(vis, mode, i) if PokeAccess::DexSearch::MEASURE_TOPS.key?(mode)
      opts = (cursor.options rescue nil)
      return nil unless opts.is_a?(Array)
      value = i < opts.length ? opts[i] : nil
      text = value.nil? ? PokeAccess::I18n.t(:dxs_unset) : value_text(vis, mode, value)
      return text if text.nil? || !chosen?(vis, mode, value)
      "#{text}, #{PokeAccess::I18n.t(:dxs_chosen)}"
    end

    # Whether a filter's page draws a value's button as chosen; the blank one's (nil) counts while no value is set.
    def self.chosen?(vis, mode, value)
      filters = PokeAccess.ivar(vis, :@filters)
      return false unless filters.is_a?(Hash)
      set = FILTER_KEYS[mode].map { |k| filters[k] }.compact
      value.nil? ? set.empty? : set.include?(value)
    end

    # A slider stop after the limit it sets: the min slider's first and the max slider's last let that limit go, as the
    # page clears them.
    def self.slider_text(vis, mode, i)
      stops = intervals(vis, mode)
      max = i >= MAX_SLIDER
      at = max ? i - MAX_SLIDER : i
      return nil if stops[at].nil?
      free = at == (max ? stops.length - 1 : 0)
      value = free ? PokeAccess::I18n.t(:dxs_no_limit) : measure(mode, stops[at])
      "#{PokeAccess::DexSearch.limit_word(max ? 1 : 0)}#{value}"
    end

  end
end

PokeAccess::V22.on_nav("UI::PokedexVisuals") { |vis| PokeAccess::PokedexListV22.row(vis) }
if PokeAccess::Engine.has?("UI::PokedexVisuals#navigate")
  PokeAccess::Hooks.before_hook("UI::PokedexVisuals", :navigate) do |vis, _a|
    PokeAccess::PokedexListV22.opened(vis)
  end
end

# The v22 search: around its loop (an after-hook would mute what it drives), each filter page's opening, every cursor
# placement, a page's repaint as an option is chosen, and the "no match" message the visuals show themselves, past
# UI::BaseScreen.
if PokeAccess::Engine.has?("UI::PokedexSearchCursor")
  PokeAccess::Hooks.around_hook("UI::PokedexVisuals", :navigate_search, :optional => true) do |vis, nxt, _a|
    PokeAccess::DexSearchV22.open(vis)
    ret = begin
      nxt.call
    ensure
      PokeAccess::DexSearchV22.close
    end
    PokeAccess::PokedexListV22.say_row(vis)
    ret
  end
  PokeAccess::Hooks.before_hook("UI::PokedexVisuals", :navigate_sub_search, :optional => true) do |vis, _a|
    PokeAccess::DexSearchV22.page_opened(vis)
  end
  PokeAccess::Hooks.after_hook("UI::PokedexSearchCursor", :index=) do |cursor, _r, args|
    PokeAccess::DexSearchV22.moved(cursor, args[0])
  end
  PokeAccess::Hooks.after_hook("UI::PokedexVisuals", :refresh, :optional => true) do |vis, _r, _a|
    PokeAccess::DexSearchV22.repainted(vis)
  end
  PokeAccess::Hooks.before_hook("UI::PokedexVisuals", :show_message, :optional => true) do |vis, args|
    PokeAccess.say_screen_message(args) if PokeAccess::DexSearchV22.open?(vis)
  end
end

module PokeAccess
  # v22 Pokedex entry detail (UI::PokedexEntryVisuals): the page in @page (:info, :area, :forms) for the species
  # shown, read on each page, species or region change.
  module PokedexEntryV22
    # The spoken text for the focused page of the focused species.
    def self.body(vis)
      data = PokeAccess.ivar(vis, :@species_data)
      sp   = PokeAccess.ivar(vis, :@species)
      return nil unless data || sp
      name = (data ? (data.name rescue sp.to_s) : (GameData::Species.get(sp).name rescue sp.to_s))
      case PokeAccess.ivar(vis, :@page)
      when :area then area_text(vis, name)
      when :forms then forms_text(vis, name, data)
      else info_text(vis, name, data)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The forms page: the form it shows, by the name painted under it, and whether it is the shiny one, whose star it
    # paints beside.
    def self.forms_text(vis, name, data)
      label, _gender, _form, shiny = (PokeAccess.ivar(vis, :@viewable_forms) || [])[PokeAccess.ivar_i(vis, :@form_index)]
      label ||= (data.form_name rescue nil)
      return PokeAccess::I18n.t(:pdx_forms, :name => name) if label.to_s.empty?
      line = PokeAccess::I18n.t(:pdx_form, :name => name, :f => label)
      shiny ? "#{line}, #{PokeAccess::I18n.t(:pk_shiny)}" : line
    end

    # The area page in the v21 page's words: the region when the page paints it (several unlocked), the zone line and
    # "Area unknown" when the region lights nothing, then the town map's names for the squares it lights.
    def self.area_text(vis, name)
      region = PokeAccess.ivar(vis, :@region)
      maps = ((PokeAccess.ivar(vis, :@encounter_maps) || [])[region] rescue nil) || []
      regions = PokeAccess.ivar(vis, :@unlocked_regions) || []
      town = PokeAccess.ivar(vis, :@town_map_data)
      head = PokeAccess::Util.join_parts([regions.length > 1 ? (town.name rescue nil) : nil,
                                          PokeAccess::I18n.t(:pdx_zone, :name => name),
                                          maps.empty? ? (_INTL("Area unknown") rescue nil) : nil])
      places = area_places(town, maps)
      places.empty? ? head : "#{head}. #{PokeAccess::I18n.t(:pdx_places, :list => places.join(', '))}"
    end

    # The town map's names for the squares the encounter maps light, top row first as the v21 page reads them.
    # param maps the region's [map id, [[x, y], ...]] entries
    def self.area_places(town, maps)
      squares = []
      maps.each { |m| squares.concat(m[1] || []) }
      squares = squares.uniq.sort_by { |x, y| [y, x] }
      points = ((town.points rescue nil) || []).map { |pt| [pt[:position][0], pt[:position][1], pt[:real_name]] }
      PokeAccess::DexEntry.places_at(points, squares)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # The info page: dex number, name, and (if owned) category, types, height, weight and the entry text.
    def self.info_text(vis, name, data)
      owned = (vis.send(:owned_species?) rescue (vis.send(:owned?) rescue false))
      num   = dex_number(vis)
      parts = [[num ? PokeAccess::I18n.t(:pdx_number, :n => num, :name => name) : name, :brief]]
      if owned && data
        cat = (data.category rescue nil); parts.push([PokeAccess::I18n.t(:pdx_category, :cat => cat), :medium]) if cat && !cat.to_s.empty?
        types = ((data.types rescue nil) || []).map { |t| (GameData::Type.get(t).name rescue t.to_s) }
        parts.push([PokeAccess::I18n.t(:pdx_type, :t => types.join(" ")), :medium]) unless types.empty?
        h = (data.height rescue 0).to_i;  parts.push([PokeAccess::I18n.t(:pdx_height, :h => PokeAccess::Pokedex.fmt_dec(h), :n => h / 10.0), :full]) if h > 0
        w = (data.weight rescue 0).to_i;  parts.push([PokeAccess::I18n.t(:pdx_weight, :w => PokeAccess::Pokedex.fmt_dec(w), :n => w / 10.0), :full]) if w > 0
        desc = (data.pokedex_entry rescue nil); parts.push([desc.to_s, :full]) if desc && !desc.to_s.empty?
      else
        parts.push([PokeAccess::I18n.t(:pdx_not_caught), :brief])
      end
      PokeAccess::Verbosity.info_line(:dex_page, parts, ". ")
    end

    # The regional dex number shown for the current entry, or nil.
    def self.dex_number(vis)
      dex = PokeAccess.ivar(vis, :@dex)
      i   = (vis.index rescue nil)
      return nil unless dex.is_a?(Array) && i && dex[i]
      n = dex[i].is_a?(Array) ? dex[i][0] : nil
      (n && n > 0) ? n : nil
    end

    # Speaks the focused page, deduped by [page, species index, region, form shown] so an in-place redraw stays silent.
    def self.speak(vis)
      page = PokeAccess.ivar(vis, :@page)
      form = page == :forms ? PokeAccess.ivar(vis, :@form_index) : nil
      key = [page, (vis.index rescue nil), PokeAccess.ivar(vis, :@region), form]
      PokeAccess::Cursor.announce(vis, :dex_page, key) { body(vis) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

if PokeAccess::Engine.has?("UI::PokedexEntryVisuals")
  [:go_to_next_page, :go_to_previous_page, :set_dex_index, :set_species].each do |m|
    PokeAccess::Hooks.after_hook("UI::PokedexEntryVisuals", m) do |vis, _ret, _args|
      PokeAccess::PokedexEntryV22.speak(vis)
    end
  end
  # Each form the forms page is moved to.
  PokeAccess::Hooks.after_hook("UI::PokedexEntryVisuals", :refresh_shown_form, :optional => true) do |vis, _ret, _args|
    PokeAccess::PokedexEntryV22.speak(vis)
  end
  # The region chooser runs its own choice loop, so the original runs unguarded.
  PokeAccess::Hooks.after_hook("UI::PokedexEntryVisuals", :choose_region, :optional => true,
                               :hook_container => true) do |vis, _ret, _args|
    PokeAccess::PokedexEntryV22.speak(vis)
  end
end
# Closing the list forgets what it and its entries published for the info key.
PokeAccess::Hooks.clear_info_on("UI::PokedexVisuals", :dispose)
