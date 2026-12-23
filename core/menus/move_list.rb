module PokeAccess
  # Hand-drawn move lists (@pokemon, @moves, a "commands" sprite holding the cursor), shared by the relearners and
  # plugin screens of that shape: the focused move and its spoken detail.
  module MoveList
    # The row under the cursor, its index and how many the list has, or nil.
    def self.focused_row(scene)
      moves = PokeAccess.ivar(scene, :@moves)
      idx = (PokeAccess.sprite(scene, "commands").index rescue nil)
      return nil unless moves.is_a?(Array) && idx && idx >= 0 && idx < moves.length
      [moves[idx], idx, moves.length]
    end

    # The move id under the cursor, unwrapping BetterMoveRelearner's [id, tag] pairs, or nil.
    def self.focused_id(scene)
      row = focused_row(scene)
      row && row[0].is_a?(Array) ? row[0][0] : (row && row[0])
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The tag a row paints beside its move (BetterMoveRelearner's "MT" on a machine move), or "" for a plain row.
    def self.focused_tag(scene)
      row = focused_row(scene)
      row && row[0].is_a?(Array) ? PokeAccess.clean(row[0][1].to_s) : ""
    rescue StandardError => e
      PokeAccess.swallowed(e)
      ""
    end

    # A move's line with its row's place in the list after its name ("Placaje, 3 de 7. ..."), while positions are said;
    # the line as it is when it does not open with that name.
    def self.placed(line, name, idx, count)
      name = name.to_s
      return line if line.nil? || name.empty? || line[0, name.length] != name
      PokeAccess::Verbosity.list_entry(name, idx + 1, count) + line[name.length..-1]
    end

    # What a screen that teaches moves paints of its Pokemon above the list: the species its icon shows and its types;
    # nil with no Pokemon.
    def self.pokemon_head(scene)
      pk = PokeAccess.ivar(scene, :@pokemon)
      return nil if pk.nil?
      types = PokeAccess::Data.pokemon_types(pk)
      parts = [(PokeAccess::Data.species_name(pk.species) rescue nil).to_s]
      parts.push(PokeAccess::I18n.t(:pc_types, :t => types.join(" "))) unless types.empty?
      t = parts.reject { |p| p.empty? }.join(", ")
      t.empty? ? nil : t
    end

    # A line of the scene led by its Pokemon (pokemon_head) the first time, and again when what that says changes.
    def self.led(scene, line)
      head = line && pokemon_head(scene)
      head && PokeAccess::Cursor.changed?(scene, :relearn_pokemon, head) ? "#{head}. #{line}" : line
    end

    # Speaks the focused move's detail at the learn move reading's level, with its row's place after the name and its
    # tag in front from medium, led once per scene by its title where a profile gives one and by its Pokemon; the info
    # key keeps the move whole. A list with no Pokemon reads the move's own data. Power is the figure first names where
    # the reader gives one, else the game's (SummaryGameData.display_figure), else the plain one. It cuts in, or queues
    # behind a line said for it (Menus.queue_next_read).
    def self.detail(scene, first = nil)
      pk = PokeAccess.ivar(scene, :@pokemon)
      id = focused_id(scene)
      return unless id
      d = (GameData::Move.get(id) rescue nil)
      return unless d
      nm = (d.name rescue PokeAccess::I18n.t(:info_move))
      ty = (GameData::Type.get((d.display_type(pk) rescue d.type)).name rescue nil)
      pw = PokeAccess::SummaryGameData.display_figure(d, [pk], first)
      pw = PokeAccess.attr_of(d, :power, :base_damage) if pw.nil?
      pw = pw.to_i if pw
      acc = (d.display_accuracy(pk) rescue (d.accuracy rescue nil))
      acc = acc.to_i if acc
      tot = PokeAccess.attr_of(d, :total_pp, :totalpp)
      desc = (d.description rescue "")
      cat = PokeAccess::MoveInfo.category_word((d.display_category(pk) rescue (d.category rescue nil)))
      opts = { :cat => cat, :pp => tot, :total_pp => tot, :desc => desc }
      tag = focused_tag(scene)
      full = PokeAccess::MoveInfo.line(nm.to_s, ty, pw, acc, opts)
      PokeAccess::Info.set_info(:text, tag.empty? ? full : "#{tag}. #{full}")
      line = PokeAccess::MoveInfo.leveled(:learn_move, nm.to_s, ty, pw, acc, opts)
      line = placed(line, nm, *focused_row(scene)[1, 2])
      line = "#{tag}. #{line}" unless tag.empty? || !PokeAccess::Verbosity.keep?(:learn_move, :medium)
      line = led(scene, line)
      head = title(scene)
      line = "#{head}. #{line}" if head && !head.empty? && PokeAccess::Cursor.changed?(scene, :move_list_title, head)
      PokeAccess.speak(line, !PokeAccess::Menus.read_queued?(scene))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The list's choice loop taking the keys: from the second time on, back from a declined question, which draws
    # nothing, the focused move again, queued. first as detail takes it.
    def self.choosing(scene, first = nil)
      again = PokeAccess.ivar(scene, :@access_move_list_asked)
      scene.instance_variable_set(:@access_move_list_asked, true)
      return unless again
      PokeAccess::Menus.queue_next_read(scene)
      detail(scene, first)
    end

    # The list's painted title, said ahead of its first move, or nil: core reads none, a profile overrides it.
    def self.title(_scene)
      nil
    end
  end
end
