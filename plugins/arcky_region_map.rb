module PokeAccess
  # Arcky's Region Map: the extended preview's progress page, encounter tables and species grid, the map mode with what
  # it marks on each square (quests, berries, roaming Pokemon, rematches), the location preview and the keys it paints.
  module ArckyRegionMap
    # A species of the grid (the cell is updateSpeciesInfo's first argument) as its icon shows it: the name the bottom
    # bar paints with it caught, seen or, for a silhouette (Decades), unknown, or unknown alone for the "?" of one never
    # met. Keyed on all of it (a new list restarts at 0), with the panel's detail on the info key; turning the panel's
    # page (its second argument) says that page.
    # param rows what the panel painted, as PaintCapture.take_pairs gives it
    def self.species(scene, index, page = 0, rows = [])
      list = PokeAccess.ivar(scene, :@list)
      i = index.to_i
      return unless list.is_a?(Array) && i >= 0 && i < list.length
      icon = (PokeAccess.ivar(scene, :@encSprites) || [])[i]
      state = icon_state(icon)
      unnamed = icon && icon.species.nil?
      name = unnamed ? "" : bar_name(scene) || species_name(list[i])
      return if name.nil?
      @cell = [i + 1, list.length]
      detail = unnamed ? nil : page_detail(scene, list[i], page, rows)
      moved = PokeAccess::Cursor.on_change(scene, :arcky_species, [i, name, state]) do
        entry = PokeAccess::EncounterList.phrase(name, state)
        entry = "#{name} #{entry}" if state == :dex_unknown && !name.empty?
        PokeAccess::Verbosity.list_entry(entry, i + 1, list.length)
      end
      turned = PokeAccess::Cursor.changed?(scene, :arcky_species_page, page)
      return if moved.nil? && !turned
      PokeAccess::Info.set_info(:text, detail)
      PokeAccess.speak(moved, true) if moved
      PokeAccess.speak(detail, moved.nil?) if detail && (page.to_i > 0 || moved.nil?)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # What an icon of the grid says of its species: unknown where it shows none or its black silhouette, seen where it is
    # greyed, caught in colour; nil without an icon.
    def self.icon_state(icon)
      return nil if icon.nil?
      return :dex_unknown if icon.species.nil?
      tint = icon.color
      return :dex_unknown if tint && tint.alpha.to_i > 0 && [tint.red, tint.green, tint.blue].all? { |c| c.to_i == 0 }
      tone = icon.tone
      tone && tone.gray.to_i >= 255 ? :dex_seen : :dex_caught
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The name at the bottom bar's top, which the grid gives the species with its form, or nil.
    def self.bar_name(scene)
      t = PokeAccess.clean(PokeAccess.ivar(PokeAccess.sprite(scene, "mapbottom"), :@mapname).to_s)
      t.empty? ? nil : t
    end

    # The panel's page for a species: its encounter data, or on the second page the counts it paints.
    def self.page_detail(scene, species, page, rows)
      page.to_i > 0 ? counts(rows) : panel_detail(scene, species)
    end

    # The panel's second page, a table (seen, caught and defeated by here, everywhere and all its forms), as each row
    # with its figures after the head of their column; nil when it painted none.
    def self.counts(rows)
      placed = rows.select { |r| r[2].is_a?(Numeric) && r[3].is_a?(Numeric) && !PokeAccess.clean(r[0]).empty? }
      ys = placed.map { |r| r[3] }.uniq.sort
      return nil if ys.length < 2
      heads = placed.select { |r| r[3] == ys[0] }
      lines = ys[1..-1].map do |y|
        cells = placed.select { |r| r[3] == y }.sort_by { |r| r[2] }
        figures = cells[1..-1].map do |c|
          head = heads.find { |h| h[2] == c[2] }
          head ? "#{PokeAccess.clean(head[0])} #{PokeAccess.clean(c[0])}" : PokeAccess.clean(c[0])
        end
        PokeAccess::I18n.t(:chr_value, :name => PokeAccess.clean(cells[0][0]), :value => figures.join(", "))
      end
      PokeAccess.sentences(lines)
    end

    # An encounter table drawn over the preview: its page and type as the bottom bar writes them, then its species as
    # their icons show them. The table drawn anew under the grid's cursor is left to the grid.
    def self.table(scene)
      box = PokeAccess.ivar(scene, :@extendedBox)
      return if box && (box.isSubTwo rescue false)
      PokeAccess::Cursor.reset(scene, :arcky_species)
      PokeAccess::Cursor.reset(scene, :arcky_species_page)
      @cell = nil
      bar = PokeAccess.sprite(scene, "mapbottom")
      kind = PokeAccess.clean(PokeAccess.ivar(bar, :@mapdetails).to_s)
      list = PokeAccess.ivar(scene, :@list)
      return if kind.empty? || !list.is_a?(Array)
      entries = shown_species(scene, list)
      page = PokeAccess.clean(PokeAccess.ivar(bar, :@maplocation).to_s)
      whole = PokeAccess.sentences([bar_name(scene), page, PokeAccess::EncounterList.summary(kind, entries, true)])
      PokeAccess::Info.set_info(:text, whole)
      PokeAccess.speak(PokeAccess.sentences([page, PokeAccess::EncounterList.summary(kind, entries)]), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The species whose icons the table shows, as [name, state].
    def self.shown_species(scene, list)
      icons = PokeAccess.ivar(scene, :@encSprites) || []
      out = []
      icons.each_with_index do |icon, i|
        next if icon.nil? || list[i].nil?
        out.push([PokeAccess::EncounterList.species_label(list[i]), icon_state(icon)])
      end
      out
    end

    # Marks the place the bottom bar is about to write for the grid's cell ("Species 3/12") as heard, since the cell's
    # line says it.
    def self.place_bar(text)
      return if @cell.nil?
      t = PokeAccess.clean(text.to_s)
      PokeAccess::Cursor.changed?(nil, :regionmap, t) if t =~ /\A\D*#{@cell[0]}\s*\/\s*#{@cell[1]}\z/
    end

    # The panel's detail (type, catch rate, chance per level band) from the focused encounter table's species entry.
    def self.panel_detail(scene, species)
      table = PokeAccess.ivar(scene, :@tableData)
      idx = PokeAccess.ivar(scene, :@tableIndex)
      entry = (table.values[idx][species] rescue nil) if table.respond_to?(:values) && idx
      return nil unless entry.is_a?(Hash)
      parts = []
      parts.push(PokeAccess::I18n.t(:arm_type, :t => entry[:type])) if entry[:type]
      parts.push(PokeAccess::I18n.t(:arm_catch, :n => entry[:catchRate])) if entry[:catchRate]
      bands = encounter_bands(entry[:entries])
      parts.push(PokeAccess::I18n.t(:arm_rate, :list => bands)) unless bands.nil? || bands.empty?
      parts.empty? ? nil : parts.join(". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A chance as the plugin prints it: a whole-number Float without its decimal (12.0 as 12).
    def self.pct(n)
      (n.is_a?(Float) && n.to_i == n) ? n.to_i : n
    end

    # "Nv. 3 a 7, 20 percent" per band, collapsing a band whose bounds match into a single level.
    def self.encounter_bands(entries)
      return nil unless entries.is_a?(Array)
      out = []
      entries.each do |data|
        lo = (data[:level][:min] rescue nil)
        hi = (data[:level][:max] rescue nil)
        next if lo.nil?
        band = (lo == hi) ? lo.to_s : PokeAccess::I18n.t(:arm_band, :lo => lo, :hi => hi)
        out.push(PokeAccess::I18n.t(:arm_chance, :band => band, :pct => pct(data[:chance])))
      end
      out.join(", ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says the map's mode when it changes: the painted text that is one of the plugin's mode names.
    def self.mode(scene, rows)
      names = mode_names(scene)
      t = Array(rows).map { |r| PokeAccess.clean(r.to_s) }.reverse.find { |r| names.include?(r) }
      return if t.nil? || !PokeAccess::Cursor.changed?(scene, :arcky_mode, t)
      PokeAccess.speak(PokeAccess::I18n.t(:arm_mode, :m => t), false)
    end

    # The names the corner can show, from the table of modes the plugin builds before painting one.
    def self.mode_names(scene)
      info = PokeAccess.ivar(scene, :@modeInfo)
      return [] unless info.respond_to?(:values)
      info.values.map { |d| PokeAccess.clean((d[:text] rescue nil).to_s) }.reject { |s| s.empty? }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # The mode name the map's loop paints by itself in the mode's corner ("Zoom Mode"), outside the plugin's mode switch.
    def self.corner_note(bitmap, rows)
      scene = PokeAccess::TownMap.open_scene
      corner = scene ? PokeAccess.sprite(scene, "modeName") : nil
      return unless corner && rows.is_a?(Array) && bitmap.equal?(corner.bitmap)
      t = PokeAccess.clean((rows[0] || [])[0].to_s)
      return if t.empty? || mode_names(scene).include?(t) || !PokeAccess::Cursor.changed?(scene, :arcky_mode, t)
      PokeAccess.speak(PokeAccess::I18n.t(:arm_mode, :m => t), false)
    end

    # What the bar's top right writes of the square under the cursor in the map's mode (a quest, the berries planted
    # there, a roaming Pokemon, a trainer up for a rematch), queued behind the square's place, the berries with the
    # state their icon shows, and with the square on Ctrl+T. The plugin turns several names in one spot: each is said once
    # per visit to the square. The name a card writes there is the card's, whose paragraphs follow it (card_note).
    def self.marked(name)
      return @card_named = true if @card
      scene = PokeAccess::TownMap.open_scene
      return if scene.nil?
      at = [:@mode, :@mapX, :@mapY].map { |iv| PokeAccess.ivar(scene, iv) }
      seen = PokeAccess.ivar(scene, :@access_arcky_marks)
      seen = [at, []] unless seen && seen[0] == at
      scene.instance_variable_set(:@access_arcky_marks, seen)
      t = PokeAccess.clean(name.to_s)
      fresh = !t.empty? && !seen[1].assoc(t)
      if fresh
        state = at[0] == 3 ? berry_state(scene) : nil
        seen[1].push([t, state ? "#{t}, #{state}" : t])
      end
      PokeAccess::Info.drop_from_row(:arcky_marks)
      PokeAccess::Info.add_to_row(seen[1].map { |_name, line| line }.join(", "), :arcky_marks)
      PokeAccess.speak(seen[1].last[1], false) if fresh
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # What the berry icon of the square under the cursor tells, by the plugin's name for it.
    BERRY_STATES = { :ReadyToPick => :berry_ready, :HasPests => :berry_pests, :NeedsWater => :berry_dry,
                     :HasWeeds => :berry_weeds }

    # The state the square's berry icon shows, or nil for the plain one.
    def self.berry_state(scene)
      icons = PokeAccess.ivar(scene, :@berryIcons)
      return nil unless icons.respond_to?(:keys)
      x = PokeAccess.ivar(scene, :@mapX)
      y = PokeAccess.ivar(scene, :@mapY)
      x, y = scene.adjustPosX(x), scene.adjustPosY(y) if scene.respond_to?(:adjustPosX)
      at = [PokeAccess.ivar(scene, :@region), x, y]
      here = icons.keys.find { |k| k[0, 3] == at }
      kind = here ? (::Settings::BERRIES_ON_MAP_SHOW_PRIORITY[icons[here]] rescue nil) : nil
      BERRY_STATES[kind] ? PokeAccess::I18n.t(BERRY_STATES[kind]) : nil
    end

    # The squares the map's mode marks with its icons, as [x, y]: quests, berries, roaming Pokemon or rematches; in the
    # other modes, where the player can fly.
    def self.marked_squares(scene)
      case PokeAccess.ivar(scene, :@mode)
      when 2
        shown = (PokeAccess.ivar(scene, :@questMap) || []).select { |q| q && q[3] && (q[4].nil? || $game_switches[q[4]]) }
        shown.map { |q| [scene.adjustPosX(q[1], true, q[0]), scene.adjustPosY(q[2], true, q[0])] }
      when 3
        (PokeAccess.ivar(scene, :@berryIcons) || {}).keys.map do |k|
          [scene.adjustPosX(k[1], true, k[0]), scene.adjustPosY(k[2], true, k[0])]
        end
      when 4
        places = ($PokemonGlobal.roamPosition || {}).to_a.select { |r| scene.getActiveRoaming(r) }
        places = places.map { |r| (scene.getRoamingTownMapPos(r) rescue nil) }.compact
        places.map { |p| [scene.adjustPosX(p[1], true), scene.adjustPosY(p[2], true)] }
      when 5 then (PokeAccess.ivar(scene, :@trainerData) || []).map { |t| [t[:mapX], t[:mapY]] }
      else scene.getFlyLocations.map { |l| [l[:x], l[:y]] }
      end
    end

    # The sprites the plugin lays on its map (the player's head, the fly icons), apart from the screen's own; nil on
    # another map.
    def self.map_sprites(scene)
      sprites = PokeAccess.ivar(scene, :@spritesMap)
      sprites.is_a?(Hash) ? sprites : nil
    end

    # Whether the map shows the player's head: drawn on its own region alone, and hidden where a region is set so.
    def self.head_shown?(scene)
      head = map_sprites(scene)["player"]
      head && head.visible ? true : false
    end

    # Whether the fly mode paints the icon of a place the player can fly to over the square: one icon stands for all the
    # squares of its place, and a greyed one ("mapFlyDis") for a place out of reach.
    def self.fly_icon?(scene, x, y)
      return false unless PokeAccess.ivar(scene, :@mode) == 1
      icons = (PokeAccess.ivar(scene, :@mapInfo) || {}).values.map { |place| place[:flyicons] || [] }.flatten
      icons.any? { |i| i && i[:name] == "mapFly" && i[:originalpos].any? { |sq| sq[:x] == x && sq[:y] == y } }
    end

    # Whether the cursor is on that square: the plugin also asks for the place of the player's square, as it opens.
    def self.under_cursor?(scene, x, y)
      [PokeAccess.ivar(scene, :@mapX), PokeAccess.ivar(scene, :@mapY)] == [x, y]
    end

    # Whether the scene is the plugin's map, open on a square and not zoomed.
    def self.jumpable?(scene)
      scene.respond_to?(:getFlyLocations) && scene.respond_to?(:adjustPosX) &&
        !PokeAccess.ivar(scene, :@mapX).nil? && [nil, 1].include?(PokeAccess.ivar(scene, :@zoomLevel))
    end

    # Puts the cursor on a square as the plugin's own lists do (canActivateQuickFly), closing first the preview an arrow
    # press would close.
    def self.move_cursor(scene, x, y)
      box = PokeAccess.ivar(scene, :@previewBox)
      if box && (box.isShown rescue false)
        box.hideIt
        scene.hidePreviewBox
      end
      scene.instance_variable_set(:@mapX, x)
      scene.instance_variable_set(:@mapY, y)
      behind = ARMSettings::RegionMapBehindUI
      cursor = PokeAccess.sprite(scene, "cursor")
      cursor.x = 8 + x * ARMSettings::SquareWidth - (behind ? scene.class::UIBorderWidth : 0)
      cursor.y = 24 + y * ARMSettings::SquareHeight - (behind ? scene.class::UIBorderHeight : 0)
      scene.centerMapOnCursor
      scene.updateMapRange if scene.respond_to?(:updateMapRange)
    end

    # Starts collecting a quest's or a square's berries' card (showQuestInformation, showBerryInformation).
    def self.card_start
      @card = []
      @card_named = false
    end

    # Collects a paragraph the card lays out with getFormattedText, once the bar has its name: before it comes the list of
    # a square with several, whose question is laid out the same way.
    def self.card_note(text)
      return unless @card && @card_named
      t = PokeAccess.clean(text.to_s)
      @card.push(t) unless t.empty?
    end

    # Says the card the plugin built, if any, under the name the bar gives it, cutting in; the info key keeps it.
    def self.card_end(scene)
      rows = @card || []
      @card = nil
      return if rows.empty?
      name = PokeAccess.clean(PokeAccess.ivar(PokeAccess.sprite(scene, "mapbottom"), :@previewName).to_s)
      line = PokeAccess.sentences([name].concat(rows).reject { |r| r.empty? })
      PokeAccess::Info.set_info(:text, line)
      @card_up = true
      PokeAccess.speak(line, true)
    end

    # The box of the card said last goes away: the info keys go back to the square, as after the extended preview.
    def self.card_closed(scene)
      box = PokeAccess.ivar(scene, :@previewBox)
      return if !@card_up || box.nil? || box.isShown || box.isUpdated
      @card_up = false
      page_closed(scene)
    end

    # The actions the map's key box turns in its corner, each said with its key the first time it is offered since the
    # map opened, queued, while key hints are said.
    def self.actions(scene)
      acts = PokeAccess.ivar(scene, :@prevAvActions)
      return if !acts.is_a?(Array) || acts.equal?(@acts)
      @acts = acts
      told = PokeAccess.ivar(scene, :@access_arcky_told) || []
      fresh = acts.map { |a| action_line(scene, a) }.compact.reject { |l| told.include?(l) }
      scene.instance_variable_set(:@access_arcky_told, told.concat(fresh))
      return if fresh.empty? || !PokeAccess::Verbosity.hints?
      PokeAccess.speak(PokeAccess.sentences(fresh.map { |l| PokeAccess::KeyHints.localize(l) }), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # An action of the key box as it paints it ("Z: Change Mode"), or nil for one without key or words.
    def self.action_line(scene, action)
      return nil unless action[:button] && scene.respond_to?(:convertButtonToString)
      key = PokeAccess.clean(scene.convertButtonToString(action[:button]).to_s)
      text = PokeAccess.clean(action[:text].to_s)
      key.empty? || text.empty? ? nil : "#{key}: #{text}"
    end

    # The frames a changed places list waits for its row to be read before what it says of itself.
    LIST_WAIT = 2

    # The places list opened over its question: what its message window says then is the question, already said.
    def self.list_opened(msgwindow)
      @list_text = window_text(msgwindow)
      @found = nil
      @list_due = nil
    end

    # The list was searched or sorted anew: how many places the search left, as the window it opens counts them, and the
    # question where it now tells another order, held until the row has been read.
    def self.list_changed(msgwindow)
      count = $resultWindow.equal?(@found) ? nil : window_text($resultWindow)
      @found = $resultWindow
      text = window_text(msgwindow)
      order = text == @list_text ? nil : PokeAccess::KeyHints.localize(text, nil, true)
      @list_text = text
      line = PokeAccess.sentences([count, order].reject { |l| l.to_s.empty? })
      @list_due = line.empty? ? nil : [LIST_WAIT, line]
    end

    # A frame of the open list: says what it held once its wait is over, queued.
    def self.list_frame
      return unless @list_due
      @list_due[0] -= 1
      return if @list_due[0] > 0
      line = @list_due[1]
      @list_due = nil
      PokeAccess.speak(line, false)
    end

    # What a message window shows, clean, or "" without one.
    def self.window_text(win)
      win ? PokeAccess.clean((win.text rescue "").to_s) : ""
    end

    @recalling = false

    # Runs the search's text field, where Ctrl brings back the terms typed before.
    def self.typing_term
      @recalling = true
      yield
    ensure
      @recalling = false
    end

    # A term brought back into the search's field.
    def self.term_recalled(text)
      PokeAccess.speak(text.to_s, true) if @recalling && !text.to_s.strip.empty?
    end

    # The directions of the preview panel, by the icon each exit is painted after.
    DIRECTIONS = { "north" => :dir_n, "northEast" => :dir_ne, "east" => :dir_e, "southEast" => :dir_se,
                   "south" => :dir_s, "southWest" => :dir_so, "west" => :dir_o, "northWest" => :dir_no }

    # Starts collecting the location preview (getLocationInfo), painted with the plugin's own drawText; built with
    # the panel closed, it is an opening, said even if it repeats the last one.
    def self.preview_start(scene)
      @preview = []
      PokeAccess::Cursor.reset(scene, :arcky_preview) if preview_closed?(scene)
    end

    # Whether the preview panel is closed (the plugin's PreviewState at :hidden).
    def self.preview_closed?(scene)
      box = PokeAccess.ivar(scene, :@previewBox)
      box ? ((box.isHidden rescue false) ? true : false) : false
    end

    # Collects one text the panel paints, each exit's direction icon said as its word.
    def self.preview_note(text)
      return unless @preview
      t = text.to_s.gsub(/<icon=(\w+)>/) do
        k = DIRECTIONS[$1]
        k ? "#{PokeAccess::I18n.t(k)}: " : ""
      end
      t = PokeAccess.clean(t.gsub(/\s{2,}/, ". "))
      @preview.push(t) unless t.empty? || @preview.include?(t)
    end

    # Says the built panel when it says something new (the plugin rebuilds it on every move while open).
    def self.preview_end(scene)
      rows = @preview || []
      @preview = nil
      line = rows.map { |r| r =~ /[.!?]\z/ ? r : "#{r}." }.join(" ")
      return if line.empty? || !PokeAccess::Cursor.changed?(scene, :arcky_preview, line)
      PokeAccess.speak(line, true)
    end

    # Starts collecting the progress page drawDataMain paints on its own bitmap. A page drawn while hidden (an opening)
    # or over the encounter table (back from it) is said even if it repeats the last one.
    def self.page_start(scene)
      text = PokeAccess.sprite(scene, "extendedText")
      box = PokeAccess.ivar(scene, :@extendedBox)
      shown = text ? ((text.visible rescue false) ? true : false) : false
      main = box ? ((box.isMain rescue true) ? true : false) : true
      PokeAccess::Cursor.reset(scene, :arcky_page) unless shown && main
      @page = [(text ? (text.bitmap rescue nil) : nil), []]
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Collects the texts one pbDrawTextPositions call paints on the page's bitmap; the bottom bar, repainted three
    # times along with it (the first time with the place it showed before), has its own bitmap and reader.
    def self.page_note(bitmap, rows)
      return unless @page && @page[0] && bitmap.equal?(@page[0]) && rows.is_a?(Array)
      rows.each { |r| @page[1].push(r[0].to_s) if r.is_a?(Array) }
    end

    # While a page is drawn, marks the name it writes to the bottom bar as heard for the bar's own reader, since the
    # page says it.
    def self.page_bar(text)
      return unless @page
      t = PokeAccess.clean(text.to_s)
      PokeAccess::Cursor.changed?(nil, :regionname, t) unless t.empty?
    end

    # Says the drawn page when it says something new, interrupting, and keeps it for the info key.
    def self.page_end(scene)
      rows = @page ? @page[1] : []
      @page = nil
      line = page_text(scene, rows)
      return if line.empty? || !PokeAccess::Cursor.changed?(scene, :arcky_page, line)
      PokeAccess::Info.set_info(:text, line)
      PokeAccess.speak(line, true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Gives the info key back to the square under the cursor as the preview closes: the plugin then reads that square
    # again (showAndUpdateMapInfo), and core keeps a square's detail only when the square changes.
    def self.page_closed(scene)
      PokeAccess::RegionMap.remember_details(scene, PokeAccess.ivar(scene, :@mapX), PokeAccess.ivar(scene, :@mapY))
    end

    # The page as sentences: the map's name as the bottom bar shows it, then each box the page parts with a blank row
    # (encounters, trainers, items), its rows joined and a row ending in a colon run into the next.
    def self.page_text(scene, rows)
      name = PokeAccess.clean(PokeAccess.ivar(PokeAccess.sprite(scene, "mapbottom"), :@mapname).to_s)
      boxes = [[]]
      rows.each do |r|
        t = PokeAccess.clean(r)
        t.empty? ? boxes.push([]) : boxes.last.push(t)
      end
      PokeAccess.sentences([name] + boxes.map { |b| PokeAccess::PaintCapture.pair_labels(b).join(", ") })
    end

    # The area page drawn again by itself, by a filter or another region: what it painted is kept for its reader.
    def self.area_drawn(rows)
      PokeAccess::PokedexInfoV21.painted = PokeAccess::PaintCapture.text(rows.map { |r| r[0] })
      PokeAccess::PokedexInfoV21.painted_rows = PokeAccess::PaintCapture.laid_out(rows)
    end

    # The places lit for the encounter type under the cursor of the area page's filter, queued behind its name.
    def self.filter_previewed(scene)
      places = PokeAccess::PokedexInfoV21.area_places(scene)
      PokeAccess.speak(PokeAccess::I18n.t(:pdx_places, :list => places.join(", ")), false) unless places.empty?
    end

    # A filter was picked or the region changed: says the area page when it shows something else, queued.
    def self.area_changed(scene)
      t = PokeAccess::PokedexInfoV21.page_text(scene, 2)
      return if t.nil? || t.empty? || !PokeAccess::Cursor.changed?(scene, :pdx_page, t)
      PokeAccess.speak(t, false)
    end

    # The species name, through the shared data layer so the reader does not care which era resolves it.
    def self.species_name(sp)
      return nil if sp.nil?
      n = (PokeAccess::Data.species_name(sp) rescue nil)
      (n && !n.to_s.empty?) ? PokeAccess.clean(n.to_s) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.before_hook("PokemonRegionMap_Scene", :updateSpeciesInfo, :optional => true) do |_scene, _args|
  PokeAccess::PaintCapture.arm(:arcky_species)
end
PokeAccess::Hooks.after_hook("PokemonRegionMap_Scene", :updateSpeciesInfo, :optional => true) do |scene, _r, args|
  rows = PokeAccess::PaintCapture.take_pairs(:arcky_species)
  PokeAccess::ArckyRegionMap.species(scene, args[0], args[1] || 0, rows)
end
PokeAccess::Hooks.after_hook("PokemonRegionMap_Scene", :drawEncTable, :optional => true) do |scene, _r, _a|
  PokeAccess::ArckyRegionMap.table(scene)
end
PokeAccess::Hooks.before_hook("MapBottomSprite", :maplocation=, :optional => true) do |_bar, args|
  PokeAccess::ArckyRegionMap.place_bar(args[0])
end

# What the map's mode marks on the square, the cards of a quest and of a square's berries, and the key box's actions.
PokeAccess::Hooks.before_hook("MapBottomSprite", :previewName=, :optional => true) do |_bar, args|
  PokeAccess::ArckyRegionMap.marked(Array(args[0])[0])
end
[:showQuestInformation, :showBerryInformation].each do |meth|
  PokeAccess::Hooks.around_hook("PokemonRegionMap_Scene", meth, :optional => true) do |scene, nxt, _a|
    PokeAccess::ArckyRegionMap.card_start
    begin
      nxt.call
    ensure
      PokeAccess::ArckyRegionMap.card_end(scene)
    end
  end
end
PokeAccess::Hooks.after_hook("PokemonRegionMap_Scene", :hidePreviewBox, :optional => true, :hook_container => true) do |scene, _r, _a|
  PokeAccess::ArckyRegionMap.card_closed(scene)
end
PokeAccess::Hooks.wrap_global("getFormattedText", "arcky_card", :before) do |args, _r|
  PokeAccess::ArckyRegionMap.card_note(args[5])
end
PokeAccess::Frame.each_pulse do
  scene = PokeAccess::TownMap.open_scene
  PokeAccess::ArckyRegionMap.actions(scene) if scene
end

# Core's line for a square, with the player's head and the fly icons where the plugin draws them, and none for a square
# the cursor is not on.
PokeAccess::Hooks.override(PokeAccess::RegionMap, :head_drawn?) do |_m, original, args|
  PokeAccess::ArckyRegionMap.map_sprites(args[0]) ? PokeAccess::ArckyRegionMap.head_shown?(args[0]) : original.call
end
PokeAccess::Hooks.override(PokeAccess::RegionMap, :fly_here?) do |_m, original, args|
  PokeAccess::ArckyRegionMap.map_sprites(args[0]) ? PokeAccess::ArckyRegionMap.fly_icon?(*args) : original.call
end
PokeAccess::Hooks.override(PokeAccess::RegionMap, :announce) do |_m, original, args|
  scene, _name, x, y = args
  original.call if PokeAccess::ArckyRegionMap.map_sprites(scene).nil? || PokeAccess::ArckyRegionMap.under_cursor?(scene, x, y)
end

# The plugin's lists move the map's cursor along with their own: the row alone is said, and the square once it is picked.
PokeAccess::Hooks.around_hook("PokemonRegionMap_Scene", :showCommandsMap, :optional => true) do |_scene, nxt, args|
  PokeAccess::ArckyRegionMap.list_opened(args[0])
  PokeAccess::RegionMap.building { nxt.call }
end

# The places list searched by a word or sorted: its rows are read by the command window, the rest by the list's own
# windows (a container, as it updates that command window).
PokeAccess::Hooks.after_hook("PokemonRegionMap_Scene", :updateCmdWindowMap, :optional => true, :hook_container => true) do |_scene, _r, args|
  PokeAccess::ArckyRegionMap.list_changed(args[1])
end
PokeAccess::Frame.each_pulse { PokeAccess::ArckyRegionMap.list_frame }
PokeAccess::Hooks.around_hook("PokemonRegionMap_Scene", :freeTextMap, :optional => true) do |_scene, nxt, _a|
  PokeAccess::ArckyRegionMap.typing_term { nxt.call }
end
PokeAccess::Hooks.after_hook("Window_TextEntry", :text=, :optional => true) do |_win, _r, args|
  PokeAccess::ArckyRegionMap.term_recalled(args[0])
end

# J/K/L/I go between the squares the map's mode marks, while the map is at its own size, the one its lists move it at.
PokeAccess::TownMap.register(
  :arcky,
  lambda { |s| PokeAccess::ArckyRegionMap.jumpable?(s) },
  lambda { |s| [PokeAccess.ivar(s, :@mapX), PokeAccess.ivar(s, :@mapY)] },
  lambda { |s, x, y| PokeAccess::ArckyRegionMap.move_cursor(s, x, y) },
  lambda { |s| PokeAccess::ArckyRegionMap.marked_squares(s) },
  lambda { |s| PokeAccess::ArckyRegionMap.marked_squares(s) }
)
PokeAccess::Hooks.override(PokeAccess::TownMap, :none_key) do |_m, original, args|
  scene = args[0]
  marking = scene.respond_to?(:getFlyLocations) && [2, 3, 4, 5].include?(PokeAccess.ivar(scene, :@mode))
  marking ? :arm_no_mark : original.call
end

# The panel's detail leaves the info key when the screen closes.
PokeAccess::Hooks.after_hook("PokemonRegionMap_Scene", :pbEndScene, :optional => true) do |_s, _r, _a|
  PokeAccess::Info.clear_text
end

PokeAccess::Hooks.around_hook("PokemonRegionMap_Scene", :mapModeSwitchInfo, :optional => true) do |scene, nxt, _a|
  PokeAccess::PaintCapture.arm(:arcky_mode)
  begin
    nxt.call
  ensure
    PokeAccess::ArckyRegionMap.mode(scene, PokeAccess::PaintCapture.take(:arcky_mode, :positions))
  end
end

PokeAccess::Hooks.around_hook("PokemonRegionMap_Scene", :getLocationInfo, :optional => true) do |scene, nxt, _a|
  PokeAccess::ArckyRegionMap.preview_start(scene)
  begin
    nxt.call
  ensure
    PokeAccess::ArckyRegionMap.preview_end(scene)
  end
end
PokeAccess::Hooks.before_hook("PokemonRegionMap_Scene", :drawText, :optional => true) do |_scene, args|
  PokeAccess::ArckyRegionMap.preview_note(args[5])
end

# The extended preview's progress page (drawDataMain): drawn as USE opens it over the location preview, again on left
# and right, and back from its encounter table; closing the preview (hideExtendedPreview) gives the info key back to
# the square.
PokeAccess::Hooks.around_hook("PokemonRegionMap_Scene", :drawDataMain, :optional => true) do |scene, nxt, _a|
  PokeAccess::ArckyRegionMap.page_start(scene)
  begin
    nxt.call
  ensure
    PokeAccess::ArckyRegionMap.page_end(scene)
  end
end
PokeAccess::Hooks.after_hook("PokemonRegionMap_Scene", :hideExtendedPreview, :optional => true) do |scene, _r, _a|
  PokeAccess::ArckyRegionMap.page_closed(scene)
end
PokeAccess::Hooks.wrap_kernel("pbDrawTextPositions", "arcky_page_draw", :before) do |args, _r|
  PokeAccess::ArckyRegionMap.page_note(args[0], args[1])
  PokeAccess::ArckyRegionMap.corner_note(args[0], args[1])
end
PokeAccess::Hooks.before_hook("MapBottomSprite", :mapname=, :optional => true) do |_bar, args|
  PokeAccess::ArckyRegionMap.page_bar(args[0])
end

# The Pokedex's area page from release 3.3 on: a menu filters its squares by place or by encounter type, showing each as
# the cursor passes over it, and a key changes the region. Containers, as the menus run in them.
PokeAccess::Hooks.on_paint("PokemonPokedexInfo_Scene", :drawPageArea, :optional => true) do |_scene, rows, _args|
  PokeAccess::ArckyRegionMap.area_drawn(rows)
end
PokeAccess::Hooks.after_hook("PokemonPokedexInfo_Scene", :handleEncTypeChoice, :optional => true) do |scene, _r, _a|
  PokeAccess::ArckyRegionMap.filter_previewed(scene)
end
PokeAccess::Hooks.after_hook("PokemonPokedexInfo_Scene", :showLocFilterMenu, :optional => true, :hook_container => true) do |scene, _r, _a|
  PokeAccess::ArckyRegionMap.area_changed(scene)
end
PokeAccess::Hooks.after_hook("PokemonPokedexInfo_Scene", :showEncTypeFilterMenu, :optional => true, :hook_container => true) do |scene, _r, _a|
  PokeAccess::ArckyRegionMap.area_changed(scene)
end
PokeAccess::Hooks.after_hook("PokemonPokedexInfo_Scene", :switchAreaRegion, :optional => true, :hook_container => true) do |scene, _r, _a|
  PokeAccess::ArckyRegionMap.area_changed(scene)
end

# The plugin asks and lists in a message of its own; a No to a flight, or a list left, leaves the cursor on its square,
# said again.
PokeAccess::MenuReturn.bare("PokemonRegionMap_Scene", :messageMap, :optional => true)
PokeAccess::Hooks.around_hook("PokemonRegionMap_Scene", :pbMapScene, :optional => true) do |scene, nxt, _a|
  PokeAccess::MenuReturn.over(lambda { PokeAccess::Cursor.again(scene, :region_map) }) { nxt.call }
end
