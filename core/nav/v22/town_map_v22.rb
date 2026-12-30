module PokeAccess
  # v22 town map (UI::TownMapVisuals), said as the v21 map is (RegionMap): the square under the cursor with its detail,
  # fly mark, the player, the roaming Pokemon drawn there and its marks; the help its input icons paint on a switch of
  # fly mode or zoom, whose zoomed panel adds the detail and the marks one by one; and the panel where the player marks a
  # point. J/K/L/I jump through its fly points by TownMap's :v22 provider, whose cursor this reads.
  module TownMapV22
    # The point under the cursor, or on the square at, as the screen reads it (get_point_data), or nil off every point or
    # one a switch hides.
    def self.point(vis, at = [])
      pd = (vis.send(:get_point_data, *at) rescue nil)
      pd.is_a?(Hash) ? pd : nil
    end

    # The focused point's name, or that on the square at, as refresh_map_name paints it, or nil where it paints none.
    def self.name_at(vis, at = [])
      raw = (point(vis, at) || {})[:real_name]
      return nil unless raw
      painted((pbGetMessageFromHash(MessageTypes::REGION_LOCATION_NAMES, raw) rescue raw))
    end

    # The focused point's description as the details panel paints it, or nil where it has none.
    def self.details(vis)
      raw = (point(vis) || {})[:real_description]
      return nil unless raw
      painted((pbGetMessageFromHash(MessageTypes::REGION_LOCATION_DESCRIPTIONS, raw) rescue raw))
    end

    # A town map text with \PN as the player's name and \v[n] as game variable n's value, as the screen paints it,
    # cleaned; nil when nothing is left.
    def self.painted(text)
      t = text.to_s
      t = (t.gsub(/\\PN/, (PokeAccess::Engine.player.name rescue "")) rescue t)
      t = (t.gsub(/\\v\[(\d+)\]/) { $game_variables[$1.to_i].to_s } rescue t)
      t = PokeAccess.clean(t)
      t.empty? ? nil : t
    end

    # Whether the screen is choosing where to fly: opened for Fly, or switched to it from the menu.
    def self.fly_mode?(vis)
      PokeAccess.ivar(vis, :@mode) == :fly || PokeAccess.ivar(vis, :@sub_mode) == :fly
    end

    # Whether the screen offers flying to the square: in fly mode, a point its fly list holds.
    def self.fly_here?(vis, x, y)
      fly_mode?(vis) && (PokeAccess.ivar(vis, :@fly_coords) || []).include?([x, y])
    end

    # Whether the map is zoomed in on its details panel.
    def self.zoomed?(vis)
      vis.zoomed? ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Whether the player's head is drawn on the square.
    def self.player_square?(vis, x, y)
      head = PokeAccess.sprite(vis, :player)
      return false unless head && (head.visible rescue false)
      pins = PokeAccess.ivar(vis, :@pins_pos)
      pins.is_a?(Hash) && pins[:player] == [x, y]
    end

    # Whether one of the region's map extras, drawn on the map overlay, covers part of the square.
    def self.extra_here?(vis, x, y)
      sprite = PokeAccess.sprite(vis, :map_overlay)
      data = PokeAccess.ivar(vis, :@map_data)
      return false unless sprite && data
      w, h = data.point_size
      PokeAccess::RegionMap.painted_in?(sprite.bitmap, data.margins[0] + x * w, data.margins[1] + y * h, w, h)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # The roaming Pokemon the map draws (initialize_pins, a pin for each one loose with a picture of its own), as
    # [name, square x, square y]; one whose area is an even number of squares across lies between two, a half in it.
    def self.roamers(vis)
      pins = PokeAccess.ivar(vis, :@pins_pos)
      return [] unless pins.is_a?(Hash)
      found = pins.map { |key, pos| key.to_s =~ /\Aroamer_(\d+)\z/ ? [$1.to_i, pos] : nil }.compact
      found.sort_by { |i, _pos| i }.map do |i, pos|
        name = PokeAccess::Data.species_name(::Settings::ROAMING_SPECIES[i][:species])
        name ? [name, pos[0], pos[1]] : nil
      end.compact
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # The names of the roaming Pokemon drawn on the square, or half on it.
    def self.roamers_at(vis, x, y)
      roamers(vis).select { |_name, px, py| (px - x).abs <= 0.5 && (py - y).abs <= 0.5 }.map { |name, _px, _py| name }
    end

    # Says, queued, the roaming Pokemon the map draws, each at its place, in sight as the map opens or its region changes.
    def self.say_roamers(vis)
      list = roamers(vis).map do |name, px, py|
        x, y = px.floor, py.floor
        place = name_at(vis, [x, y]) || PokeAccess::I18n.t(:brm_square, :x => x, :y => y)
        PokeAccess::I18n.t(:rmap_roamer, :name => name, :place => place)
      end
      PokeAccess.speak(PokeAccess::I18n.t(:rmap_roamers, :list => list.join(", ")), false) unless list.empty?
    end

    # The marks the player set on the square, a mark number per slot (0 for an empty slot), or nil where it has none.
    def self.marks(vis, x, y)
      list = ($PokemonGlobal.townMapMarkings[vis.region] rescue nil)
      found = (list || []).find { |m| m && m[0] == x && m[1] == y }
      slots = found ? found[2] : nil
      (slots && slots.any? { |v| v != 0 }) ? slots : nil
    end

    # A mark of the markings panel by its number in the row of marks, 0 for none.
    def self.mark_name(n)
      n.to_i > 0 ? PokeAccess::I18n.t(:tm22_mark_icon, :n => n) : PokeAccess::I18n.t(:tm22_mark_none)
    end

    # The square's line, as RegionMap's: its place or its coordinates, the detail where descriptions are said or the
    # zoomed panel shows it, the fly mark, the player, a revealed area, the roaming Pokemon there, and that it is marked
    # (the marks one by one in the zoomed panel).
    def self.square_text(vis, x, y, detail = details(vis))
      zoomed = zoomed?(vis)
      parts = [name_at(vis) || PokeAccess::I18n.t(:brm_square, :x => x, :y => y)]
      parts.push(detail) if zoomed || PokeAccess::Verbosity.descriptions?
      parts.compact!
      parts.push(PokeAccess::I18n.t(:brm_fly)) if fly_here?(vis, x, y)
      parts.push(PokeAccess::I18n.t(:rmap_you)) if player_square?(vis, x, y)
      parts.push(PokeAccess::I18n.t(:rmap_extra)) if extra_here?(vis, x, y)
      parts.concat(roamers_at(vis, x, y))
      slots = marks(vis, x, y)
      parts.push(zoomed ? marks_text(slots) : PokeAccess::I18n.t(:tm22_marked)) if slots
      parts.join(", ")
    end

    # The marks set on a square, named in slot order.
    def self.marks_text(slots)
      names = slots.reject { |v| v == 0 }.map { |v| mark_name(v) }
      PokeAccess::I18n.t(:tm22_marks, :list => names.join(", "))
    end

    # Says the square under the cursor once the map is up, when it, its region, its fly mark, its marks or the zoom
    # change: a move interrupts, the same square queues; keeps its detail for the info key. Silent while the region is
    # being switched, which says the square once it is done.
    def self.announce(vis)
      return unless PokeAccess.ivar(vis, :@access_tm_open)
      return if PokeAccess.ivar(vis, :@access_tm_switching)
      here = PokeAccess::TownMap.cursor(vis)
      return unless here
      x, y = here
      first = PokeAccess.ivar(vis, :@access_first_sq).nil?
      vis.instance_variable_set(:@access_first_sq, [x, y]) if first
      was = PokeAccess::Cursor.current(vis, :region_map)
      slots = marks(vis, x, y)
      region = PokeAccess.ivar(vis, :@region)
      key = [x, y, fly_here?(vis, x, y), slots ? slots.dup : nil, zoomed?(vis), region]
      t = PokeAccess::Cursor.on_change(vis, :region_map, key) do
        detail = details(vis)
        line = square_text(vis, x, y, detail)
        row = line
        if detail && !zoomed?(vis) && !PokeAccess::Verbosity.descriptions?
          row = PokeAccess::Verbosity.whole { square_text(vis, x, y, detail) }
        end
        PokeAccess::Info.set_info(:text, detail, row)
        line
      end
      return if t.nil?
      same = was.is_a?(Array) && was[0, 2] == [x, y] && was.last == region
      PokeAccess.speak(t, !first && !same)
    end

    # As the map fades in: takes the jump keys and reads the opening square and the roaming Pokemon drawn, queued, then,
    # while key hints are said, the help its input icons painted as it was built.
    def self.opened(vis)
      PokeAccess::RegionMap.forget(vis)
      PokeAccess::TownMap.opened(vis)
      vis.instance_variable_set(:@access_tm_open, true)
      announce(vis)
      say_roamers(vis)
      help = PokeAccess.ivar(vis, :@access_tm_help)
      PokeAccess.speak(help, false) if help && PokeAccess::Verbosity.hints?
    end

    # As the map is disposed: gives the jump keys back and forgets the square and its detail.
    def self.closed(vis)
      vis.instance_variable_set(:@access_tm_open, nil)
      PokeAccess::RegionMap.forget(vis)
      PokeAccess::TownMap.closed(vis)
    end

    # After the input icons are painted: as the map is built, keeps their help for the opening; once it is up, on a
    # switch of fly mode or zoom, says it, cutting in, then the square as the switch leaves it.
    # param painted the [input, text] pairs the icons were drawn with
    def self.helpers_painted(vis, painted)
      state = [fly_mode?(vis), zoomed?(vis)]
      was = PokeAccess.ivar(vis, :@access_tm_state)
      vis.instance_variable_set(:@access_tm_state, state)
      return if was == state
      help = help_text(painted)
      return vis.instance_variable_set(:@access_tm_help, help) unless PokeAccess.ivar(vis, :@access_tm_open)
      PokeAccess.speak(help, true) if help
      announce(vis)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The painted input icons as words, "button: action" for each, or nil where none was drawn.
    def self.help_text(painted)
      rows = []
      (painted || []).each do |input, text|
        t = PokeAccess.clean(text.to_s)
        next if t.empty?
        button = button_name(input)
        rows.push(button ? "#{button}: #{t}" : t)
      end
      rows.empty? ? nil : rows.join(", ")
    end

    # The name the mod's remap gives the game button an input icon stands for, or nil for one it does not list.
    def self.button_name(input)
      row = PokeAccess::Remap::BUTTONS.find { |r| (::Input.const_get(r[1]) rescue nil) == input }
      row ? PokeAccess::I18n.t(row[2]) : nil
    end

    # As the markings panel opens: its first line will name the place, and the map forgets the square said, so it says
    # it again once the panel closes.
    def self.marking_opened(vis)
      vis.instance_variable_set(:@access_tm_marking, true)
      PokeAccess::Cursor.reset(vis, :region_map)
    end

    # Says the markings panel's cursor, cutting in: a slot and the mark in it or, choosing a new mark, the one under
    # the cursor; the first line after the panel opens leads with the place it marks.
    def self.marking_moved(vis)
      line = marking_line(vis)
      if PokeAccess.ivar(vis, :@access_tm_marking)
        vis.instance_variable_set(:@access_tm_marking, nil)
        x, y = PokeAccess::TownMap.cursor(vis)
        place = name_at(vis) || PokeAccess::I18n.t(:brm_square, :x => x, :y => y)
        line = "#{PokeAccess::I18n.t(:tm22_marking_title, :place => place)}, #{line}"
      end
      PokeAccess.speak(line, true)
    end

    # The markings panel's cursor as words: the mark picked in the row of marks, else the slot and its mark.
    def self.marking_line(vis)
      pick = PokeAccess.ivar(vis, :@marking_new_index).to_i
      return mark_name(pick) if pick >= 0
      i = PokeAccess.ivar(vis, :@marking_index).to_i
      PokeAccess::I18n.t(:tm22_mark_slot, :n => i + 1, :mark => mark_name(PokeAccess.ivar(vis, :@markings)[2][i]))
    end

    # The screen's own loops over the map, which hold the jump keys while they run (@access_tm_panel): the markings
    # panel and the menus it opens (its screen menu, the region choice, Fly's confirmation).
    PANEL_LOOPS = [:navigate_markings, :show_menu, :show_choice_message, :show_confirm_message]

    # Binds the readers to the screen; every hook is optional, and nothing binds where UI::TownMapVisuals is absent.
    def self.bind
      PokeAccess::Hooks.after_hook("UI::TownMapVisuals", :refresh_on_cursor_move, :optional => true) do |vis, _r, _a|
        announce(vis)
      end
      PokeAccess::Hooks.after_hook("UI::TownMapVisuals", :fade_in, :hook_container => true,
                                   :optional => true) { |vis, _r, _a| opened(vis) }
      PokeAccess::Hooks.before_hook("UI::TownMapVisuals", :dispose, :optional => true) { |vis, _a| closed(vis) }
      PokeAccess::Hooks.before_hook("UI::TownMapVisuals", :draw_input_icon, :optional => true) do |vis, args|
        drawn = PokeAccess.ivar(vis, :@access_tm_drawn)
        drawn.push([args[2], args[3]]) if drawn
      end
      PokeAccess::Hooks.around_hook("UI::TownMapVisuals", :refresh_input_helpers, :optional => true) do |vis, nxt, _a|
        vis.instance_variable_set(:@access_tm_drawn, [])
        begin
          nxt.call
        ensure
          drawn = PokeAccess.ivar(vis, :@access_tm_drawn)
          vis.instance_variable_set(:@access_tm_drawn, nil)
          helpers_painted(vis, drawn)
        end
      end
      PokeAccess::Hooks.around_hook("UI::TownMapVisuals", :set_region, :optional => true) do |vis, nxt, _a|
        vis.instance_variable_set(:@access_tm_switching, true)
        was = PokeAccess.ivar(vis, :@region)
        begin
          ret = nxt.call
        ensure
          vis.instance_variable_set(:@access_tm_switching, nil)
        end
        begin
          announce(vis)
          say_roamers(vis) unless PokeAccess.ivar(vis, :@region) == was
        rescue StandardError => e
          PokeAccess.swallowed(e)
        end
        ret
      end
      PANEL_LOOPS.each do |meth|
        PokeAccess::Hooks.around_hook("UI::TownMapVisuals", meth, :optional => true) do |vis, nxt, _a|
          begin
            marking_opened(vis) if meth == :navigate_markings
          rescue StandardError => e
            PokeAccess.swallowed(e)
          end
          held = PokeAccess.ivar(vis, :@access_tm_panel)
          vis.instance_variable_set(:@access_tm_panel, true)
          begin
            nxt.call
          ensure
            vis.instance_variable_set(:@access_tm_panel, held)
          end
        end
      end
      PokeAccess::Hooks.after_hook("UI::TownMapVisuals", :refresh_markings_cursor, :optional => true) do |vis, _r, _a|
        marking_moved(vis)
      end
    end
  end
end

PokeAccess::TownMapV22.bind
