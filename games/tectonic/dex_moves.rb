# Tectonic's move and species screens: the move tutors' list (MoveLearner_Scene), the MoveDex (its list, search grid
# and entry pages), the MasterDex's search grid, entry pages (the types of every species, the area map's places) and
# move lists, and the DexNav's grid of the map's species and the search it leaves over the map.
module PokeAccess
  module Tectonic
    # A move's spoken line from its id, at a reading's level, with the sheet whole on the info key: name (with the
    # marks its list paints on it), type, category, power, accuracy, PP, description, tag, priority and target, as the
    # game's move panels show them; with no reading, the whole sheet. A known move (a battler's) gives the PP it has
    # left over its own total, as the battle panel paints them.
    def self.move_line(id, reading, marks = nil, known = nil)
      d = (GameData::Move.get(id) rescue nil)
      return nil unless d
      nm = marks ? "#{d.name}, #{marks}" : d.name.to_s
      ty = (GameData::Type.get(d.type).name rescue nil)
      pw = PokeAccess.attr_of(d, :base_damage, :power)
      acc = PokeAccess.attr_of(d, :accuracy)
      tot = known ? PokeAccess.attr_of(known, :total_pp) : PokeAccess.attr_of(d, :total_pp, :totalpp)
      left = known ? PokeAccess.attr_of(known, :pp) : tot
      opts = { :cat => PokeAccess::MoveInfo.category_word(d.category), :pp => left, :total_pp => tot,
               :desc => PokeAccess.clean(d.description.to_s) }
      whole = PokeAccess.sentences([PokeAccess::MoveInfo.line(nm, ty, pw, acc, opts)].concat(panel_rest(d)))
      PokeAccess::Info.set_info(:text, whole)
      return whole if reading.nil?
      PokeAccess.sentences([PokeAccess::MoveInfo.leveled(reading, nm, ty, pw, acc, opts)].concat(panel_rest(d, reading)))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The panel's tag, priority and target rows as painted, each after its label; at a reading, a priority of 0,
    # which the panel paints faded, is left out, and the target is said from full.
    def self.panel_rest(d, reading = nil)
      out = []
      tag = PokeAccess.attr_of(d, :tagLabel)
      out.push("#{intl('TAG')}: #{tag}") if tag && !tag.to_s.empty?
      pri = PokeAccess.attr_of(d, :priorityLabel)
      out.push("#{intl('PRIORITY')}: #{pri}") if pri && (reading.nil? || pri.to_s != "0")
      aim = reading.nil? || PokeAccess::Verbosity.keep?(reading, :full)
      target = aim ? (GameData::Target.get(d.target).get_targeting_label rescue nil) : nil
      out.push("#{intl('TARGET')}: #{target}") if target && !target.to_s.empty?
      out
    end

    # A line a core reader made for a move (the summary's detail, the info key's sheet), followed by the panel's tag,
    # priority and target (panel_rest) at its reading.
    def self.with_panel(line, id, reading = nil)
      d = line && id ? (GameData::Move.get(id) rescue nil) : nil
      d ? PokeAccess.sentences([line].concat(panel_rest(d, reading))) : line
    end

    # What a move list paints on a move's name, in words: bold for a type of the species (an adaptive FLEX move
    # always), italics for a type only an evolution of it has, a gold outline for a signature move; nil for none.
    # With no species (the MoveDex), only the outline.
    def self.move_marks(id, species = nil)
      d = (GameData::Move.get(id) rescue nil)
      return nil unless d
      out = []
      if species
        damaging = d.category != 2
        if d.type == :FLEX || (damaging && [species.type1, species.type2].include?(d.type))
          out.push(PokeAccess::I18n.t(:tec_move_stab))
        elsif damaging && (isAnyEvolutionOfType(species, d.type) rescue false)
          out.push(PokeAccess::I18n.t(:tec_move_stab_evo))
        end
      end
      out.push(PokeAccess::I18n.t(:tec_move_signature)) if (d.is_signature? rescue false)
      out.empty? ? nil : out.join(", ")
    end
  end

  # The move tutors' list (MoveLearner_Scene, redrawn by pbDrawMoveList): three tabs of moves by category, the
  # focused move's sheet at the learn move reading with its name's marks, the tab named when it changes; its command
  # window is dedicated.
  module TecLearner
    TABS = %w[Physical Special Status]

    def self.drawn(scene)
      PokeAccess.dedicate(PokeAccess.sprite(scene, "commands"))
      tab = PokeAccess.ivar_i(scene, :@tabSelected)
      moves = PokeAccess.ivar(scene, :@moves)
      list = moves.is_a?(Array) ? moves[tab] : nil
      return unless list.is_a?(Array)
      idx = (PokeAccess.sprite(scene, "commands").index rescue 0).to_i
      first = PokeAccess::Cursor.pending?(scene, :tec_learner)
      return unless PokeAccess::Cursor.changed?(scene, :tec_learner, [tab, idx, list.length])
      head = PokeAccess::Cursor.changed?(scene, :tec_learner_tab, tab) ? PokeAccess::Tectonic.intl(TABS[tab] || "") : nil
      line = list.empty? ? PokeAccess::Tectonic.intl("None") : learn_line(scene, list[idx])
      line = [line, PokeAccess::Verbosity.position(idx + 1, list.length)].compact.join(", ") unless list.empty?
      PokeAccess.speak(PokeAccess.sentences([head, line]), !first)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A move of the list with the marks its name is painted with for the Pokemon learning it.
    def self.learn_line(scene, id)
      pk = PokeAccess.ivar(scene, :@pokemon)
      sp = pk ? (pk.species_data rescue nil) : nil
      PokeAccess::Tectonic.move_line(id, :learn_move, PokeAccess::Tectonic.move_marks(id, sp))
    end
  end

  # The MoveDex (MoveDex_Scene): the list at each redraw (pbRefresh), its title and count said when the list changes;
  # the search grid by updateSearchCursor; the entry's pages (MoveDex_Entry_Scene#drawPage) as painted.
  module TecMoveDex
    SEARCH = %w[Name Type Category Text Filters Sorts]
    DEX_SEARCH = %w[Name Types Abilities Moves Evolution Tribe Available Matchups Stats] + ["Stat Sort", "Filters", "Sorts"]
    # The search key as the headers of the MoveDex and the MasterDex paint it, over the whole list and over results.
    SEARCH_HINTS = ["ACTION/Z to search.", "ACTION/Z to search further."]

    # The focused move, on every redraw: the list only redraws as it opens, as the cursor moves, and back on it from an
    # entry, a search or a sort. The title, count and search key lead when the list is another one. The redraw that
    # closes the screen, its cursor at -1, says nothing.
    def self.refreshed(scene)
      list = PokeAccess.ivar(scene, :@moveList)
      return unless list.is_a?(Array)
      off = PokeAccess.ivar_i(scene, :@scroll)
      return if off < 0
      first = PokeAccess::Cursor.changed?(scene, :tec_mdx, true)
      t = PokeAccess::Tectonic
      shown = [list.length, PokeAccess.ivar(scene, :@searchResults) ? true : false]
      head = PokeAccess::Cursor.changed?(scene, :tec_mdx_head, shown) ? "#{t.intl('MoveDex')} (#{list.length})" : nil
      entry = list[off]
      line = entry.is_a?(Hash) ? t.move_line(entry[:move], :learn_move, t.move_marks(entry[:move])) : t.intl("None")
      hint = head && PokeAccess::Verbosity.hints? ? search_hint(scene) : nil
      PokeAccess.speak(PokeAccess.sentences([head, line, hint]), !first)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The search key the list's header paints, further searching once results are shown.
    def self.search_hint(scene)
      PokeAccess::Tectonic.intl(SEARCH_HINTS[PokeAccess.ivar(scene, :@searchResults) ? 1 : 0])
    end

    # Whether a painted text is the search key.
    def self.search_hint?(text)
      SEARCH_HINTS.any? { |hint| PokeAccess::Tectonic.intl(hint) == text.to_s }
    end

    # A search grid's focused button, the grid's title queued ahead of the first.
    def self.search_cursor(scene, labels, index)
      label = labels[index.to_i]
      return unless label
      scene.instance_variable_set(:@tec_search_at, index.to_i)
      first = PokeAccess::Cursor.pending?(scene, :tec_dex_search)
      return unless PokeAccess::Cursor.changed?(scene, :tec_dex_search, index)
      PokeAccess.speak(PokeAccess::Tectonic.intl("Choose a Search"), false) if first
      PokeAccess.speak(search_entry(labels, index), !first)
    end

    # A search grid's button with its place in the grid.
    def self.search_entry(labels, index)
      PokeAccess::Verbosity.list_entry(PokeAccess::Tectonic.intl(labels[index.to_i]), index.to_i + 1, labels.length)
    end

    # Back on the grid from a search that changed nothing (cancelled, or no match): the button the cursor stayed on.
    def self.search_back(scene, labels)
      at = PokeAccess.ivar(scene, :@tec_search_at)
      PokeAccess.speak(search_entry(labels, at), true) if at && labels[at]
    end

    # The species under the cursor of an entry's learners page (pbScrollSpeciesList): its name, the level it learns
    # the move at (E, on evolving), whether it is in the party or caught, and its place in its column.
    def self.learner(scene)
      lists = PokeAccess.ivar(scene, :@currentSpeciesList)
      col = PokeAccess.ivar_i(scene, :@columnSelected)
      list = lists.is_a?(Array) ? lists[col] : nil
      return nil unless list.is_a?(Array)
      row = PokeAccess.ivar_i(scene, :@scroll)
      e = list[row]
      return nil if e.nil?
      sp = e.is_a?(Array) ? e[0] : e
      parts = [PokeAccess::Data.species_name(sp).to_s]
      if e.is_a?(Array) && e.length > 1
        parts.push(e[1].to_i == 0 ? PokeAccess::I18n.t(:tec_evo_move) : PokeAccess::I18n.t(:tec_level, :n => e[1]))
      end
      party = PokeAccess.ivar(scene, :@partyPokemonSpecies)
      owned = PokeAccess.ivar(scene, :@ownedPokemonSpecies)
      if party.respond_to?(:include?) && party.include?(sp)
        parts.push(PokeAccess::I18n.t(:tec_in_party))
      elsif owned.respond_to?(:include?) && owned.include?(sp)
        parts.push(PokeAccess::I18n.t(:dex_caught))
      end
      PokeAccess::Verbosity.list_entry(parts.join(", "), row + 1, list.length)
    end

    # An entry page as painted (the matchup page with its type lists, TecMatchups), said when the move or the page
    # changes; the info key keeps what each redraw paints, scrolled or not.
    def self.entry_page(scene, rows)
      lines = PokeAccess::PaintCapture.lines(rows)
      line = PokeAccess::TecMatchups.move_page(scene, lines) || PokeAccess.sentences(PokeAccess::KeyHints.gate(lines))
      PokeAccess::Info.set_info(:text, line)
      key = [PokeAccess.ivar(scene, :@index), PokeAccess.ivar(scene, :@page)]
      first = PokeAccess::Cursor.pending?(scene, :tec_mdx_entry)
      return unless PokeAccess::Cursor.changed?(scene, :tec_mdx_entry, key)
      PokeAccess.speak(line, !first)
    end
  end

  # The cursor over a MoveDex entry's learners while its loop runs (pbScrollSpeciesList): the species it starts on and
  # each it moves to. Leaving, which takes it back to the top as the loop ends, says nothing.
  module TecMoveDexLearners
    SLOT = :tec_mdx_learner
    @scene = nil

    def self.watch(scene)
      @scene = scene
      PokeAccess::Cursor.reset(self, SLOT)
    end

    def self.unwatch
      @scene = nil
      PokeAccess::Cursor.reset(self, SLOT)
    end

    def self.poll
      s = @scene
      return unless s
      key = [PokeAccess.ivar(s, :@columnSelected), PokeAccess.ivar(s, :@scroll)]
      PokeAccess::Cursor.announce(self, SLOT, key) { TecMoveDex.learner(s) }
    end
  end

  # A MoveDex entry's details while they are scrolled (pbScrollDetailsList), from the top the page was said at: the
  # lines each step brings into view.
  module TecMoveDexDetails
    @scene = nil

    def self.watch(scene)
      @scene = scene
      @top = 0
    end

    def self.unwatch; @scene = nil; end

    def self.poll
      s = @scene
      return unless s
      top = PokeAccess.ivar_i(s, :@scroll)
      return if top == @top
      fresh = brought(PokeAccess.ivar(s, :@moveDetailsText), PokeAccess.ivar_i(s, :@detailLinesToShow), @top, top)
      @top = top
      PokeAccess.speak(PokeAccess.sentences(fresh), true)
    end

    # The lines on screen from top that were not on it from was; the page paints one more than its count.
    def self.brought(lines, count, was, top)
      shown = (top..(top + count)).reject { |i| i >= was && i <= was + count }
      shown.map { |i| lines[i] }.compact.map { |l| PokeAccess.clean(l) }
    end
  end

  # The MasterDex entry's move lists (PokemonPokedexInfo_Scene#pbScroll): the learnset by level, or the moves it can
  # learn otherwise in three tabs by category; the focused move with its level (E, on evolving), and the tab when it changes.
  module TecDexMoves
    SLOT = :tec_dex_moves
    @scene = nil
    @opening = false

    def self.line(scene)
      lists = PokeAccess.ivar(scene, :@scrollableLists)
      h = PokeAccess.ivar_i(scene, :@horizontalScroll)
      list = lists.is_a?(Array) ? lists[h] : nil
      return nil unless list.is_a?(Array)
      tab = lists.length > 1 && PokeAccess::Cursor.changed?(scene, :tec_dex_moves_tab, h) ? TecLearner::TABS[h] : nil
      tab = tab ? PokeAccess::Tectonic.intl(tab) : nil
      return PokeAccess.sentences([tab, PokeAccess::Tectonic.intl("None")]) if list.empty?
      e = list[PokeAccess.ivar_i(scene, :@scroll)]
      return nil if e.nil?
      level = nil
      if e.is_a?(Array)
        level = e[0].to_i == 0 ? PokeAccess::I18n.t(:tec_evo_move) : PokeAccess::I18n.t(:tec_level, :n => e[0])
        e = e[1]
      end
      t = PokeAccess::Tectonic
      sp = PokeAccess.ivar(scene, :@species)
      sp = (GameData::Species.get_species_form(sp, PokeAccess.ivar(scene, :@form)) rescue nil)
      PokeAccess.sentences([tab, level, t.move_line(e, :learn_move, t.move_marks(e, sp))])
    end

    def self.watch(scene)
      @scene = scene
      @opening = true
      PokeAccess::Cursor.reset(self, SLOT)
      PokeAccess::Cursor.reset(scene, :tec_dex_moves_tab)
    end

    # Whether a move list is being scrolled, whose redraws say the move and not the whole page again.
    def self.active?
      !@scene.nil?
    end

    def self.unwatch
      @scene = nil
      PokeAccess::Cursor.reset(self, SLOT)
    end

    # Says the focused move when the tab, the cursor or the move under it changes (a new sort keeps the cursor).
    def self.poll
      s = @scene
      return unless s
      h = PokeAccess.ivar(s, :@horizontalScroll)
      i = PokeAccess.ivar(s, :@scroll)
      list = (PokeAccess.ivar(s, :@scrollableLists)[h.to_i] rescue nil)
      key = [h, i, list.is_a?(Array) && i.is_a?(Integer) ? list[i] : nil]
      said = PokeAccess::Cursor.announce(self, SLOT, key, !@opening) { line(s) }
      @opening = false if said
    end
  end

  # The MasterDex entry's area page with its map up (drawAreaMapVisual): the town map squares it lights, where the
  # species is met, as the places they name.
  module TecDexArea
    # The page's lit squares, as drawAreaMapVisual finds them: each map whose encounters hold the species, at the town
    # map position its own or a parent map's metadata gives, over its town map size; a point a switch hides left out.
    def self.places(scene)
      species = PokeAccess.ivar(scene, :@species)
      region = PokeAccess.ivar(scene, :@region)
      points = (PokeAccess.ivar(scene, :@mapdata)[region][2] rescue nil) || []
      squares = []
      GameData::Encounter.each_of_version($PokemonGlobal.encounter_version) do |enc|
        next unless pbFindEncounter(enc.types, species)
        pos = (getDisplayedPositionOfGameMap(enc.map) rescue nil)
        next if !pos || pos[0] != region
        next if points.any? { |l| l[0] == pos[1] && l[1] == pos[2] && l[7] && !$game_switches[l[7]] }
        size = (GameData::MapMetadata.try_get(enc.map).town_map_size rescue nil)
        if size && size[0] && size[0] > 0
          w = size[0]
          h = (size[1].length * 1.0 / w).ceil
          w.times { |i| h.times { |j| squares.push([pos[1] + i, pos[2] + j]) if size[1][i + j * w, 1].to_i > 0 } }
        else
          squares.push([pos[1], pos[2]])
        end
      end
      PokeAccess::DexEntry.places_at(points, squares.uniq)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # Whether drawPage's page is the area page with its map up.
    def self.map_up?(scene, page)
      page == (PokemonPokedexInfo_Scene::AREA_PAGE_ID rescue 9) && PokeAccess.ivar(scene, :@showAreaMap) ? true : false
    end
  end

  # The DexNav (NewDexNav#openMainDexNavScreen): the map's encounter groups, six species to a row, the cursor at
  # @navigationRow and @navigationColumn; a species is said by name once seen, with its caught and starred marks
  # and, on entering a group, the group's name and whether it is complete. The search it starts leaves a window over
  # the map (DexNav_SearchOverlay) with what it found, until that Pokemon is met or the map changes.
  module TecDexNav
    SLOT = :tec_dexnav
    @scene = nil
    @opening = false
    @back = false

    # The rows as the loop flattens them: [group index, the group's slice of species icons].
    def self.rows(scene)
      size = (PokeAccess.const_at("DEXNAV_ROW_MAX_SIZE") || 6).to_i
      groups = PokeAccess.ivar(scene, :@pkmnsprites)
      out = []
      return out unless groups.is_a?(Array)
      groups.each_with_index { |g, gi| g.each_slice(size) { |slice| out.push([gi, slice]) } }
      out
    end

    def self.line(scene)
      all = rows(scene)
      r = all[PokeAccess.ivar_i(scene, :@navigationRow)]
      return nil unless r
      col = PokeAccess.ivar_i(scene, :@navigationColumn)
      sprite = r[1][col]
      return nil unless sprite
      sp = sprite.species
      dex = $Trainer.pokedex
      parts = []
      if dex.seen?(sp)
        parts.push(species_label(sprite, all))
        parts.push(PokeAccess::I18n.t(:dex_caught)) if dex.owned?(sp)
        parts.push(PokeAccess::I18n.t(:tec_starred)) if ($PokemonGlobal.speciesStarred?(sp) rescue false)
      else
        parts.push(PokeAccess::Tectonic.intl("Unknown"))
      end
      line = PokeAccess::Verbosity.list_entry(parts.join(", "), col + 1, r[1].length)
      return line unless PokeAccess::Cursor.changed?(scene, :tec_dexnav_group, r[0])
      labels = PokeAccess.ivar(scene, :@encounterlabels) || []
      done = (PokeAccess.ivar(scene, :@encounterTypesCompletion).values[r[0]] rescue nil)
      group = [labels[r[0]].to_s, done ? PokeAccess::I18n.t(:tec_done) : nil].compact.join(", ")
      PokeAccess.sentences([group, line])
    end

    # A species as its icon shows it, by its form too where the grid holds the species in several.
    def self.species_label(sprite, all)
      several = all.any? { |_gi, icons| icons.any? { |i| i.species == sprite.species && i.form != sprite.form } }
      data = GameData::Species.get_species_form(sprite.species, sprite.form)
      PokeAccess::EncounterList.species_label(data.id, several)
    end

    # The pause menu opens the DexNav inside a fade, so its own messages count as returns from its loop.
    def self.watch(scene)
      @scene = scene
      @opening = true
      @back = false
      PokeAccess::MenuReturn.reset_nesting
      PokeAccess::Cursor.reset(self, SLOT)
      PokeAccess::Cursor.reset(scene, :tec_dexnav_group)
    end

    def self.unwatch
      @scene = nil
      PokeAccess::Cursor.reset(self, SLOT)
    end

    # The species' command menu has closed: its species is said again once the grid's own loop goes on (looped), as the
    # MasterDex may open first, or a search close the grid.
    def self.returned
      @back = true if @scene
    end

    # A turn of the grid's loop, back on it from its command menu or what that opened: the focused species again.
    def self.looped
      return unless @back
      @back = false
      PokeAccess::Cursor.reset(self, SLOT)
      poll
    end

    # What the search's window shows while one runs: the Pokemon, by its form where that is not the first, its ability,
    # the item it holds or that it has none, and its egg move; nil with no search.
    def self.search_line(overlay)
      return nil unless overlay && searchActive?
      rows = PokeAccess.sprite(overlay, "search").text.to_s.split("\n")
      rows[0] = PokeAccess::EncounterList.species_label($PokemonTemp.currentDexSearch[0].id)
      PokeAccess.sentences(rows.map { |r| PokeAccess.clean(r) })
    end

    # One frame: the focused species when it moves, the screen's title queued ahead of the first.
    def self.poll
      s = @scene
      return unless s
      key = [PokeAccess.ivar(s, :@navigationRow), PokeAccess.ivar(s, :@navigationColumn)]
      if @opening && PokeAccess::Cursor.pending?(self, SLOT)
        PokeAccess.speak(PokeAccess::Tectonic.intl("DexNav: {1}", ($game_map.name rescue "")), false)
      end
      said = PokeAccess::Cursor.announce(self, SLOT, key, !@opening) { line(s) }
      @opening = false if said
    end
  end

  # The matchup pages, whose type lists are icons: the MasterDex's defensive and offensive pages (drawPageMatchups,
  # drawPageMatchups2) and the MoveDex's (drawTypeMatchupsPage). Each list is computed as its page computes it and
  # said after its painted label, the x4 and x0.25 types marked as the defensive page emphasises them.
  module TecMatchups
    DEFENSE = ["Weak:", "Resist:", "Immune:"]
    ATTACK = ["Super:", "Not Very:", "No Effect:"]

    # The types the pages list, in the game's order, pseudo types left out.
    def self.types
      out = []
      GameData::Type.each { |t| out.push(t) unless t.pseudo_type }
      out
    end

    # A page's three lists by the effectiveness the block gives each type: those hit hard, those hit poorly and those
    # not affected; with emphasis (the defensive page), the x4 and x0.25 ones first and marked.
    def self.groups(emphasis)
      e = ::Effectiveness
      hits = [[], [], [], [], []]
      types.each do |t|
        v = yield(t)
        slot = if e.ineffective?(v) then 4
               elsif emphasis && e.barely_effective?(v) then 2
               elsif e.not_very_effective?(v) then 3
               elsif emphasis && e.hyper_effective?(v) then 0
               elsif e.super_effective?(v) then 1
               end
        hits[slot].push(t) if slot
      end
      strong = marked(hits[0], :tec_type_x4).concat(hits[1].map { |t| t.name })
      poor = marked(hits[2], :tec_type_quarter).concat(hits[3].map { |t| t.name })
      [strong, poor, hits[4].map { |t| t.name }]
    end

    # Types' names with the mark of their multiplier.
    def self.marked(list, key)
      list.map { |t| PokeAccess::I18n.t(key, :type => t.name) }
    end

    # The entry's shown form, @species at @form, as the MasterDex pages take it.
    def self.form(scene)
      GameData::Species.get_species_form(PokeAccess.ivar(scene, :@species), PokeAccess.ivar(scene, :@form))
    end

    # The defensive page's lists: each attacking type against both of the form's types.
    def self.defense(scene)
      sp = form(scene)
      groups(true) { |t| ::Effectiveness.calculate(t.id, [sp.type1, sp.type2]) }
    end

    # The offensive page's lists: the better of the form's two types against each type.
    def self.attack(scene)
      sp = form(scene)
      groups(false) { |t| [::Effectiveness.calculate_one(sp.type1, t.id), ::Effectiveness.calculate_one(sp.type2, t.id)].max }
    end

    # The MoveDex page's lists for the entry's move, by its battle move's own effectiveness; nil for a status move.
    def self.move(scene)
      md = PokeAccess.ivar(scene, :@moveData)
      obj = PokeAccess.ivar(scene, :@battleMoveObject)
      return nil if md.nil? || obj.nil? || md.status?
      groups(false) { |t| obj.pbCalcTypeModSingle(md.type, t.id)**3 }
    end

    # Whether painted lines carry a page's labels.
    def self.labelled?(lines, labels)
      [labels[0], labels[-1]].all? do |l|
        h = PokeAccess::Tectonic.intl(l)
        lines.any? { |x| x.to_s.include?(h) }
      end
    end

    # A page's text from its painted lines: those before its labels, then each label with its types or None; nil
    # without lists.
    def self.text(lines, labels, lists)
      return nil if lists.nil?
      heads = labels.map { |l| PokeAccess::Tectonic.intl(l) }
      cut = nil
      lines.each_with_index { |l, i| cut ||= i if l.to_s.include?(heads[0]) }
      none = PokeAccess::Tectonic.intl("None")
      parts = lines[0, cut || 0].map { |l| PokeAccess.clean(l) }
      heads.each_with_index { |h, i| parts.push("#{h} #{lists[i].empty? ? none : lists[i].join(', ')}") }
      PokeAccess.sentences(parts)
    end

    # The MasterDex entry page's text when it is a matchup page, from the rows it painted; nil for any other page.
    def self.dex_page(scene, rows)
      rows = Array(rows)
      return text(rows, DEFENSE, defense(scene)) if labelled?(rows, DEFENSE)
      return text(rows, ATTACK, attack(scene)) if labelled?(rows, ATTACK)
      nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The MoveDex entry page's text when it is the matchup page, from its painted lines; nil otherwise.
    def self.move_page(scene, lines)
      labelled?(lines, ATTACK) ? text(lines, ATTACK, move(scene)) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end

  # The MasterDex entry's own cursors: the evolutions list (pbScrollEvolutions, @evolutionIndex over @evolutionsArray)
  # and the forms chooser (pbChooseForm, over @available by @gender and @form). While one runs, each redraw says the
  # focused entry and its place instead of the whole page.
  module TecDexCursor
    # Runs a cursor's loop (kind :evolutions or :forms) with its entries said.
    def self.during(scene, kind)
      @scene = scene
      @kind = kind
      yield
    ensure
      @scene = nil
      @kind = nil
    end

    # The focused entry's line while a cursor of the scene runs, else nil.
    def self.line(scene)
      return nil unless @scene && @scene.equal?(scene)
      @kind == :evolutions ? evolution(scene) : form_line(scene)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The evolution under the cursor as the page paints it (name, how, the species it goes through) with its place.
    def self.evolution(scene)
      list = PokeAccess.ivar(scene, :@evolutionsArray)
      i = PokeAccess.ivar(scene, :@evolutionIndex)
      return nil unless list.is_a?(Array) && i.is_a?(Integer) && list[i]
      sp, how, param = list[i]
      form = PokeAccess.ivar(scene, :@form)
      name = GameData::Species.get_species_form(sp, form).name
      line = PokeAccess::Tectonic.intl("<b>{1}</b> {2}", name, scene.send(:describeEvolutionMethod, how, param))
      via = through(scene, list[i], form)
      line = "#{line} #{PokeAccess::Tectonic.intl('(through {1})', via)}" if via
      PokeAccess.sentences([PokeAccess.clean(line), PokeAccess::Verbosity.position(i + 1, list.length)])
    end

    # The species an evolution comes through when it is not the entry's own (drawPageEvolution), else nil.
    def self.through(scene, entry, form)
      sp = GameData::Species.get_species_form(PokeAccess.ivar(scene, :@species), form)
      return nil if sp.get_prevolutions.include?(entry)
      from = nil
      scene.send(:getEvolutionsRecursive, sp).each { |f, evos| from = f if from.nil? && evos.include?(entry) }
      from.nil? || from == sp.species ? nil : GameData::Species.get(from).name
    end

    # The form the chooser shows (the @available entry of @gender and @form) by its painted name, with its place.
    def self.form_line(scene)
      list = PokeAccess.ivar(scene, :@available)
      return nil unless list.is_a?(Array)
      g = PokeAccess.ivar(scene, :@gender)
      f = PokeAccess.ivar(scene, :@form)
      i = nil
      list.each_with_index { |a, n| i ||= n if a[1] == g && a[2] == f }
      return nil if i.nil?
      name = list[i][0].to_s
      name = GameData::Species.get(PokeAccess.ivar(scene, :@species)).name if name.empty?
      PokeAccess.sentences([name, PokeAccess::Verbosity.position(i + 1, list.length)])
    end
  end
end

module PokeAccess
  # The MasterDex entry's abilities page (drawPageAbilities): a signature ability's name is painted in gold with an
  # outline, said after the name as painted.
  module TecDexAbilities
    def self.marked(scene, text)
      return text if text.nil?
      sp = PokeAccess.ivar(scene, :@species)
      form = (GameData::Species.get_species_form(sp, PokeAccess.ivar(scene, :@form)) rescue nil)
      out = text.to_s
      ((form.abilities rescue nil) || []).each do |id|
        ab = (GameData::Ability.get(id) rescue nil)
        next unless ab && (ab.is_signature? rescue false)
        name = ab.name.to_s
        out = out.sub(name, "#{name}, #{PokeAccess::I18n.t(:tec_ability_signature)}") unless name.empty?
      end
      out
    end
  end
end

PokeAccess::SceneWatcher.wire("NewDexNav", :openMainDexNavScreen, PokeAccess::TecDexNav)
PokeAccess::SceneWatcher.wire("PokemonPokedexInfo_Scene", :pbScroll, PokeAccess::TecDexMoves)
PokeAccess::SceneWatcher.wire("MoveDex_Entry_Scene", :pbScrollSpeciesList, PokeAccess::TecMoveDexLearners)
PokeAccess::SceneWatcher.wire("MoveDex_Entry_Scene", :pbScrollDetailsList, PokeAccess::TecMoveDexDetails)
PokeAccess::MenuReturn.on_return { PokeAccess::TecDexNav.returned }
PokeAccess::Info.map_owner(:tec_dexnav) do
  line = PokeAccess::TecDexNav.search_line($search_overlay)
  line ? [line] : nil
end

PokeAccess::Game.define("tectonic") do
  after("MoveLearner_Scene", :pbDrawMoveList) { |scene, _r, _a| PokeAccess::TecLearner.drawn(scene) }
  clear_info_on("MoveLearner_Scene")

  after("MoveDex_Scene", :pbRefresh) { |scene, _r, _a| PokeAccess::TecMoveDex.refreshed(scene) }
  clear_info_on("MoveDex_Scene")
  before("MoveDex_Scene", :pbDexSearch) { |scene, _a| PokeAccess::Cursor.reset(scene, :tec_dex_search) }
  after("MoveDex_Scene", :updateSearchCursor) do |scene, _r, args|
    PokeAccess::TecMoveDex.search_cursor(scene, PokeAccess::TecMoveDex::SEARCH, args[0])
  end
  around("MoveDex_Scene", :acceptSearchResults2) do |scene, nxt, _a|
    changed = nxt.call
    PokeAccess::TecMoveDex.search_back(scene, PokeAccess::TecMoveDex::SEARCH) unless changed
    changed
  end
  on_paint("MoveDex_Entry_Scene", :drawPage) { |scene, rows, _a| PokeAccess::TecMoveDex.entry_page(scene, rows) }
  clear_info_on("MoveDex_Entry_Scene")

  after("NewDexNav", :updateNavArrow) { |_scene, _r, _a| PokeAccess::TecDexNav.looped }
  after("DexNav_SearchOverlay", :drawSearchOverlay) do |overlay, _r, _a|
    line = PokeAccess::TecDexNav.search_line(overlay)
    PokeAccess.speak(line, false) if line
  end

  override("PokeAccess::InfoWindow", :dex_hint?) do |_mod, original, args|
    original.call || PokeAccess::TecMoveDex.search_hint?(args[0])
  end
  before("PokemonPokedex_Scene", :pbDexSearch) { |scene, _a| PokeAccess::Cursor.reset(scene, :tec_dex_search) }
  after("PokemonPokedex_Scene", :updateSearch2Cursor) do |scene, _r, args|
    PokeAccess::TecMoveDex.search_cursor(scene, PokeAccess::TecMoveDex::DEX_SEARCH, args[0])
  end
  around("PokemonPokedex_Scene", :acceptSearchResults2) do |scene, nxt, _a|
    changed = nxt.call
    PokeAccess::TecMoveDex.search_back(scene, PokeAccess::TecMoveDex::DEX_SEARCH) unless changed
    changed
  end

  override("PokeAccess::PokedexInfoV21", :read) do |_mod, original, _a|
    PokeAccess::TecDexMoves.active? ? nil : original.call
  end

  override("PokeAccess::PokedexInfoV21", :page_id) do |_mod, original, args|
    next original.call unless args[0].respond_to?(:pageTitles)
    next :page_info if args[1] == 1
    PokeAccess::TecDexArea.map_up?(args[0], args[1]) ? :page_area : :page_other
  end

  override("PokeAccess::PokedexInfoV21", :area_places) do |_mod, original, args|
    args[0].respond_to?(:pageTitles) ? PokeAccess::TecDexArea.places(args[0]) : original.call
  end

  override("PokeAccess::PokedexInfoV21", :shown_types) do |_mod, original, args|
    next original.call unless args[0].respond_to?(:pageTitles)
    types = [(args[1].type1 rescue nil), (args[1].type2 rescue nil)].compact.uniq
    types.map { |t| (PokeAccess::Data.type_name(t) rescue nil) }.compact
  end

  override("PokeAccess::PokedexInfoV21", :page_text) do |mod, original, args|
    next original.call unless args[0].respond_to?(:pageTitles)
    t = PokeAccess::TecDexCursor.line(args[0]) || PokeAccess::TecMatchups.dex_page(args[0], mod.painted_rows)
    t = original.call if t.nil?
    args[1] == 2 ? PokeAccess::TecDexAbilities.marked(args[0], t) : t
  end
  around("PokemonPokedexInfo_Scene", :pbScrollEvolutions) do |scene, nxt, _a|
    PokeAccess::TecDexCursor.during(scene, :evolutions) { nxt.call }
  end
  around("PokemonPokedexInfo_Scene", :pbChooseForm) do |scene, nxt, _a|
    PokeAccess::TecDexCursor.during(scene, :forms) { nxt.call }
  end
end
