module PokeAccess
  # Spoken content for the modern battle menus (command, fight, target), shared by v19-v22, and the battle scene's
  # namespace, which v22 renamed; the v21 and v22 files own the hooks that call it.
  module BattleScene
    # Menu mode => the i18n keys of its four command labels, by position, for the v19-v21 CommandMenu (no @texts or
    # #command): 0-2 regular battles, 3 the Safari Zone, 4 the Bug Contest, 5-8 the Deluxe Battle Kit's.
    CMD_MODES = { 0 => [:bt_cmd_fight, :bt_cmd_bag, :bt_cmd_pokemon, :bt_cmd_run],
                  1 => [:bt_cmd_fight, :bt_cmd_bag, :bt_cmd_pokemon, :pc_cancel],
                  2 => [:bt_cmd_fight, :bt_cmd_bag, :bt_cmd_pokemon, :bt_cmd_call],
                  3 => [:bt_cmd_ball, :bt_cmd_bait, :bt_cmd_rock, :bt_cmd_run],
                  4 => [:bt_cmd_fight, :bt_cmd_ball, :bt_cmd_pokemon, :bt_cmd_run],
                  5 => [:bt_cmd_fight, :bt_cmd_bag, :bt_cmd_pokemon, :bt_cmd_cheer],
                  6 => [:bt_cmd_fight, :bt_cmd_launch, :bt_cmd_pokemon, :bt_cmd_run],
                  7 => [:bt_cmd_fight, :bt_cmd_launch, :bt_cmd_pokemon, :pc_cancel],
                  8 => [:bt_cmd_fight, :bt_cmd_launch, :bt_cmd_pokemon, :bt_cmd_call] }
    # v22 command symbol (menu.command) => i18n key; that menu is reorderable, so it is read by symbol.
    CMD_SYMS = { :fight => :bt_cmd_fight, :fight2 => :bt_cmd_fight, :bag => :bt_cmd_bag,
                 :pokemon => :bt_cmd_pokemon, :run => :bt_cmd_run, :call => :bt_cmd_call,
                 :cancel => :pc_cancel, :shift => :bt_cmd_shift,
                 :throw_ball => :bt_cmd_ball, :throw_ball_contest => :bt_cmd_ball,
                 :throw_bait => :bt_cmd_bait, :throw_rock => :bt_cmd_rock }

    # The battle scene's namespace, resolved once: Battle::Visuals, as v22 renamed it, where defined, else
    # Battle::Scene (v19-v21.1 and the Sky fork); a hook under it binds nothing on an engine with neither.
    def self.namespace
      @namespace ||= PokeAccess.const_at("Battle::Visuals") ? "Battle::Visuals" : "Battle::Scene"
    end

    # The name of the battle scene's class inner (a menu, the databox), or of the scene itself without one.
    def self.scene_name(inner = nil)
      inner ? "#{namespace}::#{inner}" : namespace
    end

    # True when obj is an instance of the battle scene's class inner ("CommandMenu", "FightMenu", "TargetMenu").
    def self.scene_kind?(obj, inner)
      k = PokeAccess.const_at(scene_name(inner))
      k.is_a?(Module) && obj.is_a?(k) ? true : false
    end

    # A battle menu's cursor set through index=: reads the option it lands on. On v22 a target menu opening also sets
    # it, so the update_input hook's dedup ivar is synced and that hook reads only real navigation.
    def self.index_set(menu)
      menu.instance_variable_set(:@access_tgt_idx, (menu.index rescue nil)) if scene_kind?(menu, "TargetMenu")
      read_menu(menu)
    end

    # The fight menu's special-action button set to mode v: says the mechanic on or off, by the name noted for it, then
    # the renamed focused move again, queued.
    def self.mechanic_mode(menu, v)
      return unless scene_kind?(menu, "FightMenu")
      k = PokeAccess::Battle.special_key(menu.instance_variable_get(:@access_mega), v)
      menu.instance_variable_set(:@access_mega, v) if v.is_a?(Integer)
      if k.is_a?(Array)
        PokeAccess.speak(PokeAccess::I18n.t(k[0], :name => PokeAccess::I18n.t(k[1])), true)
      elsif k
        PokeAccess.speak(PokeAccess::I18n.t(k), true)
      end
      read_menu(menu, false) if k
    end

    # The shift button (triple battles) coming up available on a fight menu, 0 to 1: said, queued.
    def self.shift_mode(menu, v)
      PokeAccess.speak(PokeAccess::I18n.t(:bt_shift), false) if v == 1 && menu.instance_variable_get(:@access_shift) != 1
      menu.instance_variable_set(:@access_shift, v)
    end

    # Reads the focused option of a command, fight or target menu, and hands the info key the foe, move or text.
    # param interrupt false on open, so the read does not cut the hp and turn lines
    def self.read_menu(menu, interrupt = true)
      t = nil; foe = false; move = nil
      if scene_kind?(menu, "CommandMenu")
        t = command_label(menu); foe = true
      elsif scene_kind?(menu, "FightMenu")
        move = fight_move(menu)
        t = move_text(move, (menu.battler rescue nil)) if move
      elsif scene_kind?(menu, "TargetMenu")
        t = target_label(menu)
      end
      if t && !t.to_s.empty?
        if foe
          balls = PokeAccess::BattleLineup.menu_line(menu)
          if balls
            PokeAccess::Info.set_info(:text, PokeAccess.sentences([PokeAccess::Battle.foe_info, balls]))
          else
            PokeAccess::Info.set_info(:battle_foe, nil)
          end
        elsif move
          PokeAccess::Info.set_info(:move, move)
          @fight_line = [(menu.battler.index rescue nil), (menu.index rescue nil), t.split(". ")]
        else
          PokeAccess::Info.set_info(:text, t)
        end
        PokeAccess.speak(t, interrupt, :menu)
      end
    rescue StandardError => e
      PokeAccess.log_once("battlescene_read", e)
    end

    # The focused command's label: the menu's own @texts (as setTexts filled them, plugin buttons included), else the
    # v22 command symbol, else the v19-v21 label for the menu mode.
    def self.command_label(menu)
      idx = (menu.index rescue 0)
      texts = PokeAccess.ivar(menu, :@texts)
      return PokeAccess.clean(texts[idx]) if texts.is_a?(Array) && idx && texts[idx] && !texts[idx].to_s.empty?
      sym = (menu.command rescue nil)
      return command_word(CMD_SYMS[sym] || sym.to_s) if sym.is_a?(Symbol)
      mode = (menu.mode rescue 0)
      labels = CMD_MODES[mode] || CMD_MODES[0]
      command_word((idx && labels[idx]) || :bt_cmd_run)
    end

    # The word a command's button paints, by the key of core's word for it: the one the game's profile declares in its
    # place (Config.command_names), else core's.
    def self.command_word(key)
      PokeAccess::I18n.t(PokeAccess::Config.command_names[key] || key)
    end

    # The move object under the fight cursor.
    def self.fight_move(menu)
      b = (menu.battler rescue nil)
      return nil unless b
      idx = (menu.index rescue 0)
      (b.moves[idx] rescue nil)
    end

    # The phrases of a move panel's line (parts) not yet heard for the move in slot idx of battler: the fight line
    # counts as heard, a repaint says only what changed, and the first line since panel_shut says everything.
    def self.unheard(battler, idx, parts)
      opening = @panel_shut != false
      @panel_shut = false
      key = [(battler.index rescue nil), idx]
      f = @fight_line
      line = (f && f[0, 2] == key) ? f : nil
      h = @heard
      if opening || h.nil? || h[1] != key || !h[0].equal?(line)
        h = @heard = [line, key, (opening || line.nil?) ? [] : line[2].dup]
      end
      fresh = parts.reject { |p| h[2].include?(p) }
      h[2].concat(fresh)
      fresh
    end

    # The move panel went away, hidden or repainted while off: its next line opens it again.
    def self.panel_shut; @panel_shut = true; end

    # Runs a modern scene's pbChooseTarget (the block) for the battler choosing: kept while it runs, for the side its
    # targets are said with, the choice as Battle.choosing_target runs it. What the info keys said comes back after it.
    def self.choosing_target(scene, index, &choice)
      @chooser = index
      PokeAccess::Battle.choosing_target(scene) { PokeAccess::Info.kept(&choice) }
    ensure
      @chooser = nil
    end

    # The focused target, or every one the menu lights for a move with no single target (mode 1), each by its name in
    # @texts ("" for a position with no battler) and its side; a position that cannot be chosen, by its number.
    def self.target_label(menu)
      texts = PokeAccess.ivar(menu, :@texts) || []
      idx = (menu.index rescue 0)
      lit = PokeAccess.ivar(menu, :@mode) == 1 ? (0...texts.length).reject { |i| texts[i].nil? } : [idx]
      return (idx ? PokeAccess::I18n.t(:bt_target_n, :n => idx + 1) : nil) if lit == [idx] && (idx.nil? || texts[idx].nil?)
      lit.map do |i|
        name = PokeAccess.clean(texts[i].to_s)
        name = PokeAccess::I18n.t(:bt_empty_slot) if name.empty?
        "#{name}, #{PokeAccess::I18n.t(PokeAccess::Battle.target_side_key(i, @chooser))}"
      end.join(". ")
    end

    # The category the fight menu shows for this user: target_category, else display_category, else its own. A fork
    # whose menu draws the icon from display_category alone overrides this in its profile.
    def self.fight_category(move, battler)
      c = battler ? PokeAccess::MoveInfo.target_category(move, battler) : nil
      c = (move.display_category(battler) rescue nil) if battler && !c.is_a?(Integer)
      c.is_a?(Integer) ? c : PokeAccess::MoveInfo.category_of(move)
    end

    # The type the fight menu shows for this user: display_type, else the move's own; a plugin that paints another
    # overrides this.
    # param battler the user, or nil for none
    def self.fight_type(move, battler)
      (battler ? move.display_type(battler) : move.type) rescue (move.type rescue nil)
    end

    # Describes a battle move at the battle_move level: name, type, category, power (power from v21, baseDamage
    # before; none if neither), accuracy and pp; the type and the category are kept for the move's sheet
    # (MoveInfo.keep_shown). battler (may be nil) gives the in-battle type.
    def self.move_text(move, battler)
      return nil unless move
      nm = (move.name rescue nil); nm = PokeAccess::I18n.t(:info_move) if nm.nil? || nm.to_s.empty?
      ty = (GameData::Type.get(fight_type(move, battler)).name rescue nil)
      pp = (move.pp rescue nil); tot = (move.total_pp rescue nil)
      cat = PokeAccess::MoveInfo.category_word(fight_category(move, battler))
      PokeAccess::MoveInfo.keep_shown(move, ty, cat)
      PokeAccess::MoveInfo.leveled(:battle_move, nm.to_s, ty, PokeAccess.attr_of(move, :power, :baseDamage),
                                   (move.accuracy rescue 0), :cat => cat, :pp => pp, :total_pp => tot)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      (move.name rescue PokeAccess::I18n.t(:info_move))
    end

    # The text a v18/v19 ability splash is about to show, or nil for the battler's own ability: a String passed in
    # (Fire Ash, Infinite Fusion), else the name the bar kept, else the fusion's second ability when asked for it.
    def self.splash_ability(scene, args)
      return args[1] if args[1].is_a?(String)
      return args[2] if args[2].is_a?(String)
      battler = args[0]
      second = args[1] == true
      side = (battler.index rescue 0).to_i % 2
      bar = PokeAccess.sprite(scene, second ? "ability2Bar_#{side}" : "abilityBar_#{side}")
      kept = bar ? PokeAccess.ivar(bar, :@ability_name) : nil
      return kept if kept.is_a?(String) && !kept.empty?
      second ? (battler.ability2Name rescue nil) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The ability splash line: the battler and its ability, or shown when the splash shows a String instead.
    def self.ability_text(battler, shown = nil)
      return nil unless battler
      nm = (battler.pbThis rescue nil)
      ab = shown.is_a?(String) ? shown : (battler.abilityName rescue nil)
      return nil if ab.nil? || ab.to_s.empty?
      PokeAccess::I18n.t(:bt_ability, :name => nm, :ability => ab)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # An ability strip has finished sliding in (the Elite Battle System's showAbilityMessage, in the games that copied
    # it): holds its line, the Pokemon and the ability it paints, for the battle's next line.
    # param shown what the strip paints in the ability's place, or nil
    def self.hold_strip(battler, shown = nil)
      flush_strip
      pk = (battler.pokemon rescue nil)
      ability = pk ? PokeAccess.clean((shown || PokeAccess::Data.ability_name(battler.ability)).to_s) : ""
      return if ability.empty?
      name = PokeAccess.clean(pk.name.to_s)
      @strip = [PokeAccess::I18n.t(:bt_ability, :name => pk.name, :ability => ability), ability, name]
      @strip_wait = STRIP_WAIT
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says the held strip, queued: ahead of the battle line that follows, unless that line names both the ability and
    # the Pokemon itself.
    # param line the battle line about to be said, or nil
    def self.flush_strip(line = nil)
      held = @strip
      @strip = nil
      return unless held
      text = PokeAccess.clean(line.to_s)
      PokeAccess.speak(held[0], false) unless text.include?(held[1]) && text.include?(held[2])
    end

    # One frame with a strip held: says it once the wait is over, for a line that never came.
    def self.strip_frame
      return unless @strip
      @strip_wait -= 1
      flush_strip if @strip_wait <= 0
    end

    # Drops the held strip.
    def self.forget_strip
      @strip = nil
    end

    # Frames a held strip waits for its line: the battle often plays the ability's animation in between.
    STRIP_WAIT = 120
  end
end
