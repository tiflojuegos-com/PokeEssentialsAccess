module PokeAccess
  # v22 options screen (UI::OptionsVisualsList, v22's and Sky's backport, whose entries are option hashes): the
  # focused option's name and value on navigation and on left/right, deduped on [index, value], the value by
  # option[:type] as draw_option_values paints it.
  module OptionsV22
    # The spoken value of the focused option, by type, or nil when there is none to read.
    def self.value_text(win, i, o)
      type = (o[:type] rescue nil)
      params = (o[:parameters] rescue nil)
      if type == :control
        vals = PokeAccess.ivar(win, :@values)
        v = (vals.is_a?(Array) ? vals[i] : nil)
        return nil unless v.is_a?(Array)
        return v.map { |k| k ? (Input.input_name(k) rescue k.to_s) : "---" }.join(", ")
      end
      return multiselect_text(win, i, params) if type == :multiselect
      if type == :number_type
        painted = (PokeAccess.ivar(win, :@access_painted) || {})[i]
        return painted if painted
      end
      cur = (o[:get_proc].call rescue nil)
      return nil if cur.nil? || cur.is_a?(Array) || cur.is_a?(Hash)
      if type == :toggle
        return params[cur].to_s if params.is_a?(Array) && params.length >= 2 && params[cur]
        return PokeAccess::I18n.t(cur == 0 ? :val_on : :val_off)
      end
      if params.is_a?(Array) && cur.is_a?(Integer) && cur >= 0 && cur < params.length && params[cur].is_a?(String)
        return params[cur].to_s
      end
      cur.to_s
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Sky's multiselect option (a row of items, each ticked or not, browsed with left and right): the item under its
    # cursor and whether it is ticked, from the list's own value ({:cursor, :selections}), or nil.
    # param params the option's items, or a Hash holding them under :items
    def self.multiselect_text(win, i, params)
      v = (PokeAccess.ivar(win, :@values) || [])[i]
      return nil unless v.is_a?(Hash)
      items = params.is_a?(Hash) ? params[:items] : params
      item = items.is_a?(Array) ? items[v[:cursor].to_i] : nil
      return nil unless item.is_a?(String)
      ticked = (v[:selections] || []).include?(v[:cursor])
      "#{item}, #{PokeAccess::I18n.t(ticked ? :mk_on : :mk_off)}"
    end

    # "name: value" for the focused option, or just the name when there is no simple value.
    def self.line(win)
      opts = PokeAccess.ivar(win, :@options)
      i = (win.index rescue nil)
      return nil unless opts.is_a?(Array) && i && i >= 0 && opts[i]
      name = (opts[i][:name] rescue nil).to_s
      return nil if name.empty?
      v = value_text(win, i, opts[i])
      v ? "#{PokeAccess.clean(name)}: #{PokeAccess.clean(v.to_s)}" : PokeAccess.clean(name)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Speaks the active page's tab once per page: the name its handler gives (the block answers it for a page, a proc
    # or a string), with its place among the pages.
    def self.announce_tab(vis, pages, active)
      return unless pages.is_a?(Array) && active
      PokeAccess::Cursor.announce(vis, :opt_tab, active, true) do
        nm = yield(active)
        nm = (nm.respond_to?(:call) ? nm.call : nm).to_s
        pos = pages.index(active)
        if nm.empty?
          nil
        elsif pos
          PokeAccess::Verbosity.list_entry(PokeAccess::I18n.t(:opt_tab_name, :name => PokeAccess.clean(nm)), pos + 1,
                                           pages.length)
        else
          PokeAccess.clean(nm)
        end
      end
    end

    # Speaks the focused option when its index or value changes.
    def self.poll(win)
      opts = PokeAccess.ivar(win, :@options)
      i = (win.index rescue nil)
      o = (opts.is_a?(Array) && i && i >= 0) ? opts[i] : nil
      key = [i, (o ? value_text(win, i, o) : nil)]
      return unless PokeAccess::Cursor.changed?(win, :opt_val, key)
      t = line(win)
      PokeAccess.speak(t, true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# A :number_type value is painted as words ("Type 3/8") while the option holds a bare index: the paint is kept
# per row, for the options list it was painted from, and read instead.
PokeAccess::Hooks.around_hook("UI::OptionsVisualsList", :draw_option_values, :optional => true) do |win, nxt, args|
  opts = PokeAccess.ivar(win, :@options)
  o = opts.is_a?(Array) ? opts[args[0].to_i] : nil
  if o.is_a?(Hash) && o[:type] == :number_type
    ret = nil
    rows = PokeAccess::PaintCapture.shadow_sample { ret = nxt.call }
    painted = PokeAccess.ivar(win, :@access_painted_for) == opts.object_id ? PokeAccess.ivar(win, :@access_painted) : nil
    painted ||= {}
    painted[args[0].to_i] = PokeAccess.clean(rows.join(" ")) unless rows.empty?
    win.instance_variable_set(:@access_painted, painted)
    win.instance_variable_set(:@access_painted_for, opts.object_id)
    ret
  else
    nxt.call
  end
end if PokeAccess::Engine.has?("UI::OptionsVisualsList")

# Polled per frame on the options list, only where the class exists; a frame hook, since the list repaints inside
# its update and a guarded hook would skip the value capture above.
PokeAccess::Hooks.frame_hook("UI::OptionsVisualsList", :update) do |win, _a|
  PokeAccess::OptionsV22.poll(win)
end if PokeAccess::Engine.has?("UI::OptionsVisualsList")

# The page tabs (index -1). Sky paints its bars (the main one and a submenu's) through draw_page_tabs, its pages named
# by PageHandlers; v22 repaints its one bar in refresh_page_tabs, on opening and on every page change, its pages named
# by PAGE_HANDLERS. Only one of the two binds, so a page is never said twice.
if PokeAccess::Engine.has?("UI::OptionsVisuals#draw_page_tabs")
  PokeAccess::Hooks.after_hook("UI::OptionsVisuals", :draw_page_tabs) do |vis, _r, args|
    PokeAccess::OptionsV22.announce_tab(vis, args[0], args[2]) do |page|
      h = (PageHandlers.call(PokeAccess.ivar(vis, :@menu), page) rescue nil)
      h.is_a?(Hash) ? h[:name] : nil
    end
  end
elsif PokeAccess::Engine.has?("UI::OptionsVisuals")
  PokeAccess::Hooks.after_hook("UI::OptionsVisuals", :refresh_page_tabs, :optional => true) do |vis, _r, _a|
    PokeAccess::OptionsV22.announce_tab(vis, (vis.all_pages rescue nil), PokeAccess.ivar(vis, :@page)) do |page|
      (vis.class::PAGE_HANDLERS[page][:name] rescue nil)
    end
  end
end

# The option's description in the speech box, stored for the info key on every selection change.
PokeAccess::Hooks.after_hook("UI::OptionsVisuals", :refresh_selected_option, :optional => true) do |vis, _r, _a|
  box = (PokeAccess.ivar(vis, :@sprites) || {})[:speech_box]
  t = (box.text rescue nil)
  PokeAccess::Info.set_info(:text, (t.nil? || t.to_s.strip.empty?) ? nil : PokeAccess::KeyHints.localize(PokeAccess.clean(t.to_s), nil, true))
end
