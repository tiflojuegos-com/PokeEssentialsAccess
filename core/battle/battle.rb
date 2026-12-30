module PokeAccess
  # Battle reading: command/fight menus, messages, damage, hp, field conditions.
  module Battle
    # Stores the active battle so the hp/field keys can read it.
    def self.set_battle(b); @battle_ref = b; end

    # The active battle set_battle stored, or nil.
    def self.battle; @battle_ref; end

    # Forgets the active battle; called every map frame, gen-6 fights included, so it leaves the in_battle flag to
    # battle_started and battle_ended.
    def self.clear_battle; @battle_ref = nil; end

    # True while a battle runs: from pbBattleAnimation's start until the battle's pbStartBattle returns, per the
    # hooks, as not every gen-6 game sets $game_temp.in_battle and none clears it before what follows the fight.
    def self.in_battle?; @in_battle ? true : false; end

    # Marks battle as started (pbBattleAnimation began); the sonar goes quiet.
    def self.battle_started; @in_battle = true; end

    # Marks battle as ended (its pbStartBattle returned, or pbBattleAnimation did): forgets it, the sonar resumes and
    # the info key lets go of the battle's move and foes, so an evolution after the fight reads as out of battle.
    def self.battle_ended
      @in_battle = false
      @battle_ref = nil
      @field_announced_for = nil
      @commanding = nil
      @contest_balls = nil
      PokeAccess::Info.clear_combat
    end

    # Marks that the command menu is about to (re)open, so its first option read is queued instead of
    # cutting the hp/turn lines just spoken.
    def self.cmd_opening!; @cmd_opening = true; end

    # Returns whether the command menu is opening and clears the flag (so only the first read after an
    # open is queued, and later navigation interrupts normally).
    def self.cmd_opening_consume; v = @cmd_opening; @cmd_opening = false; v; end

    # Builds the stat-stage change suffix for a battler.
    def self.stat_changes(b)
      stages = PokeAccess.ivar(b, :@stages)
      parts = []
      if stages.is_a?(Hash)
        stages.each do |sym, v|
          next if v.nil? || v == 0
          nm = (PokeAccess::Data.stat_name(sym) || sym.to_s)
          parts.push("#{nm} #{v > 0 ? '+' : ''}#{v}")
        end
      elsif stages.is_a?(Array)
        stages.each_index do |s|
          v = stages[s]
          next if v.nil? || v == 0
          nm = (PokeAccess::Data.stat_name(s) || "stat")
          parts.push("#{nm} #{v > 0 ? '+' : ''}#{v}")
        end
      end
      parts.empty? ? "" : PokeAccess::I18n.t(:bt_changes, :list => parts.join(", "))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      ""
    end

    # An hp phrase: a percentage (for a foe or a hide-exact-hp bar) when as_percent, else exact "hp/total".
    def self.hp_phrase(hp, tot, as_percent)
      return PokeAccess::I18n.t(:bt_hp_pct, :n => percent_of(hp, tot)) if as_percent
      PokeAccess::I18n.t(:bt_hp_exact, :hp => hp.to_i, :tot => tot.to_i)
    end

    # Hit points as the percentage of the total that hp_phrase says, rounded up as the boxes that paint one do, so only
    # a fainted battler has 0; 0 with no total.
    def self.percent_of(hp, tot)
      t = tot.to_i
      t > 0 ? (hp.to_i * 100 + t - 1) / t : 0
    end

    # The sex sign the databox draws beside a battler's name, as a " sign" suffix, or ""; displayGender, so Illusion
    # shows the imitated sex. A box that draws otherwise overrides this in its plugin or game profile.
    def self.shown_sex(b)
      s = PokeAccess::Party.sign((b.displayGender rescue (b.gender rescue nil)), (b.name rescue nil))
      s ? " " + s : ""
    end

    # The level a battler's databox draws, or nil where its box draws none; what a box paints in its place
    # ("??") comes back as the word for it.
    def self.shown_level(b)
      b.level
    end

    # The hit points as the battler's box shows them: a percentage for a foe (parity with its bar), exact for
    # the player's own; a box that draws them otherwise overrides this. param hide_exact true for a foe
    def self.shown_hp(b, hide_exact)
      hp_phrase(b.hp, b.totalhp, hide_exact)
    end

    # The types a foe is shown with: the disguise's under Illusion, else its battle types (which a move may change).
    def self.shown_types(b)
      disguise = (b.effects[PBEffects::Illusion] rescue nil)
      return types_of(disguise) if disguise && !(disguise == true)
      list = (b.pbTypes(true) rescue nil) || [(b.type1 rescue nil), (b.type2 rescue nil)].compact
      list = list.uniq.compact
      list.empty? ? types_of((b.pokemon rescue nil)) : list.map { |t| PokeAccess::Data.type_name(t) }.compact
    rescue StandardError => e
      PokeAccess.swallowed(e)
      types_of((b.pokemon rescue nil))
    end

    # The Pokemon a battler-selection grid draws in a slot: the player's own as is, a foe as displayed (Illusion).
    def self.grid_pokemon(b, mine)
      pk = mine ? (b.pokemon rescue nil) : (b.displayPokemon rescue nil)
      pk || b
    end

    # The battler's databox when a databoxStyle battle rule styled it (Deluxe Battle Kit), from the battle's scene
    # (Battle#visuals on v22), or nil for a plain box.
    def self.styled_box(b)
      scene = (b.battle.scene rescue nil) || (b.battle.visuals rescue nil)
      box = scene ? PokeAccess.sprite(scene, "dataBox_#{b.index}") : nil
      box && PokeAccess.ivar(box, :@style) ? box : nil
    end

    # The icons a databox draws beside the name, by a pattern on each file name, and the key of the word each stands
    # for; a profile adds its own with icon_mark.
    ICON_MARKS = [
      [/\A(?:icon_own|battleBoxOwned\d*)\z/i, :dex_caught],
      [/\Ashiny\z/i, :pk_shiny],
      [/\A(?:icon_mega(?:_\w+)?|battleMegaEvoBox)\z/i, :bt_mark_mega],
      [/\A(?:icon_primal(?:_\w+)?|battlePrimal\w*Box)\z/i, :bt_mark_primal]
    ]

    # Registers a databox icon of a game's own: a pattern on its file name and the i18n key of its word.
    def self.icon_mark(pattern, key)
      ICON_MARKS.push([pattern, key])
    end

    # The words for the icons a databox drew, in the order drawn, each once.
    def self.marks_of(icons)
      words = []
      (icons || []).each do |path|
        base = File.basename(path.to_s).sub(/\.png\z/i, "")
        hit = ICON_MARKS.find { |pattern, _key| base =~ pattern }
        words.push(PokeAccess::I18n.t(hit[1])) if hit
      end
      words.uniq
    end

    # Runs a databox's refresh (the block) and keeps on its battler the marks its icons stand for; answers what the
    # refresh answers. Each era's file, or a profile for a box of its own, hooks its databox with it.
    def self.marks_around(box)
      ret = nil
      icons = PokeAccess::PaintCapture.icons { ret = yield }
      note_marks(box, icons)
      ret
    end

    # The words for the icons a battler's box drew; a profile that words one by the battler overrides this.
    def self.drawn_marks(_b, icons); marks_of(icons); end

    # Keeps a databox's marks on its battler; a foe's first marks are said as it enters, queued, from the battle
    # marks reading's medium level. Later changes are left to the battle's own messages.
    def self.note_marks(box, icons)
      b = PokeAccess.ivar(box, :@battler)
      return unless b
      marks = drawn_marks(b, icons)
      pk = (b.pokemon rescue nil)
      entering = !PokeAccess.ivar(b, :@pa_marks_for).equal?(pk)
      marks.unshift(PokeAccess::I18n.t(:bt_mark_boss)) if boss_box?(b, box)
      b.instance_variable_set(:@pa_marks, marks)
      b.instance_variable_set(:@pa_marks_for, pk)
      b.instance_variable_set(:@pa_exp_bar, exp_bar?(box))
      return unless entering && !marks.empty? && (b.index.to_i.odd? rescue false)
      return unless PokeAccess::Verbosity.keep?(:battle_marks, :medium)
      PokeAccess.speak(PokeAccess::I18n.t(:bt_marks_entry, :name => b.name, :marks => marks.join(", ")), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether a battler's databox is the one its game paints for a boss, which its marks then say first: never the stock
    # box; a profile or plugin whose boxes tell a boss apart says when.
    def self.boss_box?(_b, _box); false; end

    # The ivars a databox keeps whether it paints the Exp bar in: up to v18, in v19 and v20, and from v21 on.
    EXP_BAR_FLAGS = [:@showexp, :@showExp, :@show_exp_bar]

    # Whether a databox paints the Exp bar, by its own flag (the player's side only); nil for a box with none of them.
    def self.exp_bar?(box)
      iv = EXP_BAR_FLAGS.find { |f| box.instance_variable_defined?(f) }
      iv ? (box.instance_variable_get(iv) ? true : false) : nil
    end

    # The Exp bar of a battler's databox as the share of its level's Exp it fills, where the box paints one; nil
    # elsewhere, a foe's box among them.
    def self.shown_exp(b)
      PokeAccess.ivar(b, :@pa_exp_bar) == true ? exp_share((b.pokemon rescue nil)) : nil
    end

    # An Exp bar as the share of its level's Exp it fills, or nil where that cannot be told.
    def self.exp_share(pk)
      f = exp_fraction(pk)
      f ? PokeAccess::I18n.t(:bt_exp_bar, :n => [[(f * 100).floor, 0].max, 100].min) : nil
    end

    # The share of its level's Exp a Pokemon has, as its era's bar fills: Pokemon#exp_fraction from v19 on, else the
    # gen-6 box's (exp - this level's start) / (the next level's start - this one's), 0 where they meet (the top level).
    def self.exp_fraction(pk)
      return nil unless pk
      return pk.exp_fraction.to_f if pk.respond_to?(:exp_fraction)
      return nil unless defined?(PBExperience)
      first = PBExperience.pbGetStartExperience(pk.level, pk.growthrate)
      last = PBExperience.pbGetStartExperience(pk.level + 1, pk.growthrate)
      last == first ? 0.0 : (pk.exp - first).to_f / (last - first)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The marks a battler's databox drew, as words; none where it drew none or was never read.
    def self.shown_marks(b)
      PokeAccess.ivar(b, :@pa_marks) || []
    end

    # The types the box of the player's own battler draws, as a phrase in a list; none in the stock box, which draws none:
    # a profile or plugin whose box does overrides it with types_phrase.
    def self.own_types(_b); []; end

    # A battler's types as its box shows them, as a phrase in a list; empty with none to name.
    def self.types_phrase(b)
      types = shown_types(b)
      types.empty? ? [] : [PokeAccess::I18n.t(:bt_type, :t => types.join(" "))]
    end

    # Describes a battler's name, level, hp, status, the Exp bar its box paints, the marks and types it draws and its stat
    # changes; hide_exact reads hp as a percentage.
    def self.battler_state(b, hide_exact = false)
      return nil unless b
      hp = shown_hp(b, hide_exact)
      name = "#{b.name}#{shown_sex(b)}"
      lv = shown_level(b)
      t = if lv
            PokeAccess::I18n.t(:bt_state, :name => name, :level => lv, :hp => hp)
          else
            PokeAccess::I18n.t(:bt_state_nolevel, :name => name, :hp => hp)
          end
      st = shown_status(b)
      t += ", " + st if st
      exp = shown_exp(b)
      t += ", " + exp if exp
      marks = shown_marks(b)
      marks = marks.dup.concat(own_types(b))
      t += ", " + marks.join(", ") if !marks.empty? && PokeAccess::Verbosity.keep?(:battle_marks, :medium)
      t += stat_changes(b)
      t
    end

    # Whether a battler's box draws the icon of a bad poisoning apart from the plain one, as it does from v20 on; v19's
    # compares the status's number with its symbol and always draws the plain one.
    def self.badly_poisoned?(b)
      PokeAccess::Engine.has?(:battle_scene) && (b.status rescue nil) == :POISON && (b.statusCount rescue 0).to_i > 0
    end

    # The status a battler's box draws, as its word, or nil for none; a box that draws more overrides this.
    def self.shown_status(b)
      sv = (b.status rescue nil)
      return PokeAccess::I18n.t(:st_toxic) if badly_poisoned?(b)
      if sv.is_a?(Symbol)
        st = (sv == :NONE ? nil : (PokeAccess::Data.status_name(sv) rescue nil))
        return st.to_s if st && !st.to_s.empty?
      elsif sv && sv != 0
        st = (PokeAccess::Config.status_names[sv] rescue nil)
        return PokeAccess::I18n.t(st) if st
      end
      nil
    end

    # Speaks the state of every active battler on a side: even indices are the player's, odd the foes'; foe true
    # reads the foes, hp as a percentage. In the Safari Zone the player's side is the Safari Balls its box counts, and in a
    # Bug Catching Contest it ends with the balls left. Out of battle it speaks the party's HP (Party.team_hp_line).
    def self.announce_hp(foe)
      return PokeAccess.speak(PokeAccess::Party.team_hp_line, true) unless @battle_ref || in_battle?
      return unless @battle_ref
      return PokeAccess.speak(safari_balls(@battle_ref), true) if !foe && safari?(@battle_ref)
      bs = PokeAccess.expect!("battle.battlers", battlers_of(@battle_ref))
      return unless bs.respond_to?(:each_with_index)
      parts = []
      bs.each_with_index do |b, i|
        next if b.nil?
        next unless (b.pokemon rescue nil)
        next unless (i.odd? == foe)
        s = (battler_state(b, foe) rescue nil)
        parts.push(s) if s
      end
      parts.push(@contest_balls) if @contest_balls && !foe
      PokeAccess.speak(parts.empty? ? PokeAccess::I18n.t(:bt_no_pokemon) : parts.join(". "), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A battle's battlers as its readers go through them, or nil; in the Safari Zone, whose fake battlers all stand
    # for its one wild Pokemon, only the foe's first.
    def self.battlers_of(battle)
      bs = (battle.battlers rescue nil)
      return bs unless bs.respond_to?(:[]) && safari?(battle)
      [nil, bs[1]]
    end

    # The Safari Zone's battle classes: PokeBattle_SafariZone up to v19, SafariBattle from v20 on.
    SAFARI_BATTLES = ["PokeBattle_SafariZone", "SafariBattle"]

    # True for a Safari Zone battle, where the player sends out no Pokemon: its fake battlers are the wild one.
    def self.safari?(battle)
      SAFARI_BATTLES.any? do |name|
        k = PokeAccess.const_at(name)
        k.is_a?(Class) && battle.is_a?(k)
      end
    end

    # The Safari Balls left as the player's box in a Safari Zone battle counts them (the battle's ballcount in the
    # v16-v17 scripts, ballCount in later ones).
    def self.safari_balls(battle)
      n = battle.respond_to?(:ballCount) ? battle.ballCount : (battle.ballcount rescue 0)
      PokeAccess::I18n.t(:safari_balls, :n => n.to_i)
    end

    # Spoken type names of a pokemon, via the engine's data provider.
    def self.types_of(pk)
      return [] unless pk
      (PokeAccess::Data.pokemon_types(pk) || []).uniq
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # Describes every opponent for the command menu and the info key: name, level, types and the marks its box draws.
    def self.foe_info
      bs = @battle_ref && battlers_of(@battle_ref)
      return nil unless bs.respond_to?(:each_with_index)
      parts = []
      bs.each_with_index do |b, i|
        next unless b && i.odd?
        next unless (b.pokemon rescue nil)
        ty = shown_types(b)
        name = "#{b.name}#{shown_sex(b)}"
        lv = shown_level(b)
        line = lv ? PokeAccess::I18n.t(:bt_foe, :name => name, :level => lv) : PokeAccess::I18n.t(:bt_foe_nolevel, :name => name)
        line += ", " + PokeAccess::I18n.t(:bt_type, :t => ty.join(' ')) unless ty.empty?
        marks = shown_marks(b)
        line += ", " + marks.join(", ") unless marks.empty?
        parts.push(line)
      end
      parts.empty? ? nil : parts.join(". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    @last_target = nil

    # The index of the battler choosing a target in gen 6's pbChooseTarget: the one it was called for (kept by its
    # hook), else the fight window's battler; nil when unreadable (the caller then assumes slot 0).
    def self.target_chooser_index(scene)
      kept = PokeAccess.ivar(scene, :@access_target_chooser)
      return kept if kept.is_a?(Integer)
      cw = PokeAccess.sprite(scene, "fightwindow") || PokeAccess.sprite(scene, "fightWindow")
      b = (cw.battler rescue nil)
      (b.index rescue nil)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The side key for a highlighted target: foe for an odd index, self for the chooser (nil = slot 0), else ally.
    def self.target_side_key(index, chooser)
      return :bt_target_foe if index.odd?
      return :bt_target_self if index == (chooser.nil? ? 0 : chooser)
      :bt_target_ally
    end

    # The command menu's window, where its labels live: @window up to v17, @cmdWindow from v19 on.
    def self.command_window(disp)
      PokeAccess.ivar(disp, :@window) || PokeAccess.ivar(disp, :@cmdWindow)
    end

    # Keeps the four command labels of a setTexts call ([message, label0..label3]), which some displays throw away.
    def self.stash_command_texts(disp, value)
      return unless value.is_a?(Array)
      disp.instance_variable_set(:@access_cmd_texts, value[1, 4])
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Keeps whose orders the command menu about to open asks for, until its box is written (say_commanded).
    def self.commanding(scene, index)
      @commanding = [PokeAccess.ivar(scene, :@battle), index]
    end

    # Whether battle is one of a Bug Catching Contest, whose command box counts the balls left ("Sport Balls: 12") in place
    # of its question.
    def self.contest?(battle)
      (battle.respond_to?(:ballCount) || battle.respond_to?(:ballcount)) && !safari?(battle)
    end

    # Says, queued, whose orders the menu asks for where the player's side fields several: the question its box is given
    # ("What will X do?") when it names the battler, else the name, which the databox that bobs shows. In a Bug Catching
    # Contest, the balls the box counts, as they change; the player's HP key says them too.
    # param question the box's text, or nil for a menu without one
    def self.say_commanded(question = nil)
      battle, index = @commanding
      @commanding = nil
      return unless battle
      question = PokeAccess.clean(question.to_s)
      return say_contest_balls(question) if contest?(battle)
      return unless doubles?(battle)
      name = PokeAccess.clean((battle.battlers[index].name rescue nil).to_s)
      return if name.empty?
      PokeAccess.speak(question.include?(name) ? question : name, false, :menu)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Keeps and says, queued, the count of balls a contest's command box paints, when it is not the one last said.
    def self.say_contest_balls(count)
      return if count.empty? || count == @contest_balls
      @contest_balls = count
      PokeAccess.speak(count, false, :menu)
    end

    # Speaks the focused battle command from the command window's list or, for a display that draws buttons
    # (USE_GRAPHICS), the labels stash_command_texts kept; nothing when neither has it.
    def self.read_command(disp, index, interrupt)
      w = command_window(disp)
      cmds = (w ? PokeAccess.ivar(w, :@commands) : nil) || PokeAccess.ivar(disp, :@access_cmd_texts)
      return unless cmds && cmds[index].is_a?(String)
      PokeAccess.speak_clean(painted_command(cmds[index]), interrupt, :menu)
    end

    # The word a command's button paints, by the text its menu was given for it: the one the game's profile declares for
    # that text (Config.command_names), else the text.
    def self.painted_command(text)
      key = PokeAccess::Config.command_names[text]
      key ? PokeAccess::I18n.t(key) : text
    end

    # A screen opened over the battle menu closed: says the focused option of the menu under it, gen 6's fight or command
    # window, whose cursor did not move, and the info key goes back to the foe over the commands.
    def self.back_to_menu(scene)
      fight = PokeAccess.sprite(scene, "fightwindow")
      if fight && fight.visible
        PokeAccess::Cursor.reset(fight, :fight_move)
        return read_fight_move(fight, false)
      end
      menu = PokeAccess.sprite(scene, "commandwindow")
      PokeAccess::Info.set_info(:battle_foe, nil)
      read_command(menu, menu.index, false) if menu
    end

    # Speaks the focused gen-6 fight move once per change, at the battle_move level (fight_parts). An empty slot
    # passes key nil, which Cursor treats as unchanged.
    # param interrupt false for the opening read, which queues behind the hp and turn lines
    def self.read_fight_move(disp, interrupt = true)
      b = PokeAccess.ivar(disp, :@battler)
      idx = PokeAccess.ivar(disp, :@index)
      ok = b && b.moves[idx] && PokeAccess::MoveInfo.real_id?(PokeAccess::MoveInfo.id_of(b.moves[idx]))
      PokeAccess::Cursor.on_change(disp, :fight_move, ok ? idx : nil) do
        m = b.moves[idx]
        ty = (PokeAccess::Data.type_name(fight_type(m, b)) rescue nil)
        nm, ty = PokeAccess::MoveInfo.painted(m, m.name.to_s, ty)
        parts = fight_line(disp, m, b, fight_parts(m, nm, ty, fight_pp(m)))
        PokeAccess.speak_clean(PokeAccess::Verbosity.line(:battle_move, parts, ". "), interrupt, :menu)
        PokeAccess::Info.set_info(:move, m, fight_row(parts))
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The type a gen-6 fight button paints for the battler's move: the move's own; an engine whose buttons paint the
    # type the move will have overrides it from its common.
    def self.fight_type(m, _b)
      m.type
    end

    # A gen-6 fight line's parts as the move's button paints them: core's; an engine whose buttons paint more (a type
    # the field adds, its boost) overrides it from its common.
    def self.fight_line(_disp, _m, _b, parts)
      parts
    end

    # Ctrl+T's row for a gen-6 fight line: none, so Ctrl+T says the move's sheet, which holds all the line says; an
    # engine whose line says more than the sheet (a field's mark) overrides it from its common with the line whole.
    def self.fight_row(_parts)
      nil
    end

    # The PP a fight button paints for a move, or nil for a move with no count: none of its own, or a total of 0 (a
    # Z-move, an ally move), which the buttons paint without one.
    def self.fight_pp(m)
      tot = PokeAccess.attr_of(m, :totalpp, :total_pp)
      return nil unless m.respond_to?(:pp) && tot.to_i > 0
      PokeAccess::I18n.t(:mv_pp, :pp => m.pp, :tot => tot)
    end

    # A fight line's [text, level] parts, from the name and type name the move's button paints and its PP (nil for a
    # move that paints none): brief the name and the PP, medium the type, full the category. The type and the category are
    # kept for the move's sheet (MoveInfo.keep_shown).
    def self.fight_parts(m, name, type_name, pp)
      category = PokeAccess::MoveInfo.category_word(PokeAccess::MoveInfo.category_of(m))
      PokeAccess::MoveInfo.keep_shown(m, type_name, category)
      [[name.to_s, :brief],
       [(type_name && !type_name.to_s.empty?) ? PokeAccess::I18n.t(:mv_type, :t => type_name) : nil, :medium],
       [category, :full],
       [pp, :brief]]
    end

    # levelup_text from the raw pbLevelUp arguments, whose old stats come as hp, atk, def, speed, spatk, spdef in
    # v16-17 and as hp, atk, def, spatk, spdef, speed from v18 on (modern).
    def self.levelup_from_args(a, modern)
      spatk, spdef, speed = modern ? [a[5], a[6], a[7]] : [a[6], a[7], a[5]]
      levelup_text(a[0], a[2], a[3], a[4], spatk, spdef, speed)
    end

    # Whether a side of the battle fields several battlers: the doublebattle flag in gen 6, which holds for both, and
    # pbSideSize from v18 on, whose sides may differ (one against two).
    # param side 0 the player's, 1 the foes'
    def self.doubles?(battle, side = 0)
      d = (battle.doublebattle rescue nil)
      return (d ? true : false) unless d.nil?
      (battle.pbSideSize(side) rescue 1).to_i > 1
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Announces every slot a spread move lights (the non-nil entries of list), once per change.
    def self.announce_targets(scene, list)
      lit = []
      list.each_index { |i| lit.push(i) unless list[i].nil? }
      return if lit.empty?
      return if lit == @last_target
      @last_target = lit
      battle = PokeAccess.ivar(scene, :@battle)
      return unless battle
      chooser = target_chooser_index(scene)
      names = lit.map do |i|
        b = (battle.battlers ? battle.battlers[i] : nil) rescue nil
        nm = (b && (b.pokemon rescue nil)) ? b.name : PokeAccess::I18n.t(:bt_empty_slot)
        "#{nm}, #{PokeAccess::I18n.t(target_side_key(i, chooser))}"
      end
      say_target(scene, names.join(". "))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Announces the battler under the target cursor where either side fields several; a negative index resets, an array
    # is a spread move.
    def self.announce_target(scene, index)
      return announce_targets(scene, index) if index.is_a?(Array)
      if index.nil? || index < 0
        @last_target = nil
        return
      end
      battle = PokeAccess.ivar(scene, :@battle)
      return unless battle
      return unless doubles?(battle) || doubles?(battle, 1)
      return if index == @last_target
      @last_target = index
      b = (battle.battlers ? battle.battlers[index] : nil) rescue nil
      side = PokeAccess::I18n.t(target_side_key(index, target_chooser_index(scene)))
      name = (b && (b.pokemon rescue nil)) ? b.name : PokeAccess::I18n.t(:bt_empty_slot)
      say_target(scene, "#{name}, #{side}")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says a target, on the info keys too while one is being chosen: a scene moves its selection outside a choice as well.
    def self.say_target(scene, line)
      if PokeAccess.ivar(scene, :@access_target_chooser).is_a?(Integer)
        PokeAccess::Info.set_info(:text, line, line)
      end
      PokeAccess.speak(line, true, :menu)
    end

    # Runs a target choice (the block). Cancelled, it goes back to the move menu it was opened from, which from v18 on is
    # shown again as it was: its focused move is said again, queued. Up to v17 the game opens that menu anew.
    def self.choosing_target(scene)
      menu = PokeAccess.sprite(scene, "fightWindow")
      menu = nil unless menu && (menu.visible rescue false)
      ret = yield
      reread_move(menu) if menu && ret.is_a?(Integer) && ret < 0
      ret
    end

    # Says a move menu's focused move again, queued.
    def self.reread_move(menu)
      return PokeAccess::BattleScene.read_menu(menu, false) if PokeAccess::BattleScene.scene_kind?(menu, "FightMenu")
      PokeAccess::Cursor.reset(menu, :fight_move)
      read_fight_move(menu, false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Modern weather and terrain symbols => the i18n keys the gen-6 integer path uses; the last row is the weather of
    # the engine Reborn and Rejuvenation share, named after the moves that set it.
    WEATHER_SYMS = { :Sun => :w_sun, :Rain => :w_rain, :Sandstorm => :w_sandstorm, :Hail => :w_hail,
                     :Snow => :w_snow, :HarshSun => :w_harsh_sun, :HeavyRain => :w_heavy_rain,
                     :StrongWinds => :w_strong_winds, :ShadowSky => :w_shadow_sky,
                     :SUNNYDAY => :w_sun, :RAINDANCE => :w_rain, :SANDSTORM => :w_sandstorm, :HAIL => :w_hail,
                     :STRONGWINDS => :w_strong_winds, :SHADOWSKY => :w_shadow_sky, :Snowstorm => :w_snow }
    TERRAIN_SYMS = { :Electric => :bt_electric, :Grassy => :bt_grassy, :Misty => :bt_misty,
                     :Psychic => :bt_psychic }
    # Modern overworld weathers with no battle weather of their own => i18n key.
    FIELD_WEATHER_SYMS = { :Fog => :w_fog, :Storm => :w_storm, :Blizzard => :w_blizzard }
    # Gen-6 overworld weather (PBFieldWeather) => i18n key; its layout differs from the battle weather's.
    FIELD_WEATHER = { 1 => :w_rain, 2 => :w_storm, 3 => :w_snow, 4 => :w_blizzard,
                      5 => :w_sandstorm, 6 => :w_heavy_rain, 7 => :w_sun }

    # The localized weather name for a weather id, dual-shape: an integer (gen-6) via the config table, or a symbol
    # (modern) via the symbol map, hail as snow where the Gen 9 Pack makes it so, else the game's own name (own_name_of).
    # nil for none/unknown.
    def self.weather_name(wid)
      return nil if wid.nil? || wid == 0 || wid == :None
      snow = wid == :Hail && PokeAccess.const_at("Settings::HAIL_WEATHER_TYPE") == 1
      key = (PokeAccess::Config.weather_names[wid] rescue nil) || WEATHER_SYMS[snow ? :Snow : wid] || FIELD_WEATHER_SYMS[wid]
      key ? PokeAccess::I18n.t(key) : own_name_of(:BattleWeather, wid)
    end

    # The name a GameData kind of the battlefield (:BattleWeather, :BattleTerrain) gives an id the mod has no word for;
    # nil on gen 6 or for an id it lacks.
    def self.own_name_of(kind, id)
      name = (GameData.const_get(kind).get(id).name rescue nil)
      name.nil? || name.to_s.empty? ? nil : PokeAccess.clean(name.to_s)
    end

    # The localized overworld weather name for a symbol (modern) or a PBFieldWeather integer (gen 6); nil for none,
    # which a game may also call :Clear. The game's own name is the last resort, and only when it differs from the id
    # (vanilla's name is the id).
    def self.overworld_weather_name(wid)
      return nil if wid.nil? || wid == 0 || wid == :None || wid == :Clear
      if wid.is_a?(Symbol)
        key = (PokeAccess::Config.field_weather_names[wid] rescue nil) || WEATHER_SYMS[wid] || FIELD_WEATHER_SYMS[wid]
        return PokeAccess::I18n.t(key) if key
        w = (GameData::Weather.get(wid) rescue nil)
        n = (w.name rescue nil)
        n = (w.real_name rescue nil) if n.nil? || n.to_s.empty?
        return n if n && !n.to_s.empty? && n.to_s != wid.to_s
        return wid.to_s
      end
      key = (PokeAccess::Config.field_weather_names[wid] rescue nil) || FIELD_WEATHER[wid]
      key ? PokeAccess::I18n.t(key) : nil
    end

    # The time-of-day key from PBDayNight at the game's own now (pbGetTimeNow), or nil without a clock. Specific bands
    # go before the broad isDay?, and evening before afternoon (the v16 afternoon, 12 to 20, covers evening).
    def self.time_of_day
      return nil unless defined?(PBDayNight)
      now = (pbGetTimeNow rescue Time.now)
      return :tod_morning   if (PBDayNight.isMorning?(now) rescue false)
      return :tod_evening   if (PBDayNight.isEvening?(now) rescue false)
      return :tod_afternoon if (PBDayNight.isAfternoon?(now) rescue false)
      return :tod_night     if (PBDayNight.isNight?(now) rescue false)
      return :tod_day       if (PBDayNight.isDay?(now) rescue false)
      nil
    end

    # Formats a duration in whole seconds as m:ss.
    def self.fmt_mmss(secs)
      s = secs.to_i
      format("%d:%02d", s / 60, s % 60)
    end

    # The seconds left in a Bug Contest, nil without a limit: TIME_ALLOWED against a System.uptime start (v21, scaled,
    # as some mkxp-z count uptime in microseconds) or against a frame_count one (v20; TimerSeconds before it).
    def self.contest_time_left(s)
      if defined?(System) && System.respond_to?(:uptime) && s.respond_to?(:timer_start)
        total = (BugContestState::TIME_ALLOWED rescue 0)
        return nil if total <= 0
        scale = (PokeAccess.uptime_scale || 1.0)
        return [total - (System.uptime - s.timer_start) / scale, 0].max.to_i
      end
      tmr = (s.timer rescue nil)
      return nil if tmr.nil?
      total = (BugContestState::TimerSeconds rescue nil) || (BugContestState::TIME_ALLOWED rescue 0)
      return nil if total <= 0
      fr = (Graphics.frame_rate rescue PokeAccess::FPS.to_i)
      [total - (Graphics.frame_count - tmr) / fr, 0].max.to_i
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The Safari Zone or Bug Contest status for the field key (balls, steps or time left), else the Poke Radar chain
    # (rd[2]); nil when none is running.
    def self.field_event_text
      s = (pbSafariState rescue nil)
      if s && (s.inProgress? rescue false)
        parts = []
        b = (s.ballcount rescue nil); parts.push(PokeAccess::I18n.t(:safari_balls, :n => b)) if b
        st = (s.steps rescue nil); parts.push(PokeAccess::I18n.t(:safari_steps, :n => st)) if st && st > 0
        return parts.empty? ? nil : parts.join(", ")
      end
      c = (pbBugContestState rescue nil)
      if c && (c.inProgress? rescue false)
        parts = []
        b = (c.ballcount rescue nil); parts.push(PokeAccess::I18n.t(:contest_balls, :n => b)) if b
        t = contest_time_left(c); parts.push(PokeAccess::I18n.t(:contest_time, :t => fmt_mmss(t))) if t
        return parts.empty? ? nil : parts.join(", ")
      end
      rd = ($game_temp.poke_radar_data rescue nil) || ($PokemonTemp.pokeradar rescue nil)
      return PokeAccess::I18n.t(:radar_chain, :n => rd[2].to_i) if rd.is_a?(Array) && rd[2] && rd[2].to_i > 0
      nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The game's own clock for the field key, or nil: none in core, where the game's time is the computer's. A profile
    # whose game keeps a clock of its own overrides it.
    def self.clock_text; nil; end

    # Speaks the overworld weather (clear when none), the game's clock if it keeps one, the time of day,
    # field_event_text and a running event timer.
    def self.announce_overworld
      parts = []
      wn = overworld_weather_name(($game_screen.weather_type rescue nil))
      parts.push(wn ? PokeAccess::I18n.t(:bt_weather, :w => wn) : PokeAccess::I18n.t(:ow_clear))
      clock = clock_text
      parts.push(clock) if clock
      tod = time_of_day
      parts.push(PokeAccess::I18n.t(tod)) if tod
      fe = field_event_text
      parts.push(fe) if fe
      timer = PokeAccess::EventTimer.line
      parts.push(timer) if timer
      PokeAccess.speak(parts.join(", "), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Speaks field conditions: weather, terrains, rooms, screens and hazards (or the overworld weather
    # when not in battle).
    def self.announce_field
      return announce_overworld unless @battle_ref
      out = []
      fe = field_effect_name(@battle_ref)
      out.push(PokeAccess::I18n.t(:bt_field_effect, :f => fe)) if fe
      field_weather(out)
      field_terrain(out)
      field_sides(out)
      PokeAccess.speak(out.empty? ? PokeAccess::I18n.t(:bt_no_field) : out.join(", "), true)
    rescue StandardError => e
      PokeAccess.log_once("announce_field", e)
      PokeAccess.speak(PokeAccess::I18n.t(:bt_field_error), true)
    end

    # The name of the battlefield a fork keeps apart from weather and terrain (Fire Ash's fieldEffect, the Reborn
    # engine's field), or nil where the battle has none or it is the plain one.
    def self.field_effect_name(battle)
      fe = (battle.fieldEffect rescue nil)
      n = (fe.nil? || fe == :None) ? nil : (GameData::BattleFieldEffect.try_get(fe).name rescue nil)
      n = cache_field_name(battle) if n.nil? || n.to_s.empty?
      (n.nil? || n.to_s.empty?) ? nil : n.to_s
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The field of the engine Reborn and Rejuvenation share: battle.field.effect, named by the $cache field data;
    # nil for its plain :INDOOR field.
    def self.cache_field_name(battle)
      fe = (battle.field.effect rescue nil)
      return nil if fe.nil? || fe == :INDOOR
      ($cache.FEData[fe].name rescue nil)
    end

    # Says once per battle the battlefield it opens on, which the screen shows only as its backdrop.
    def self.announce_opening_field(battle)
      return if battle.nil? || battle.equal?(@field_announced_for)
      @field_announced_for = battle
      fe = field_effect_name(battle)
      PokeAccess.speak(PokeAccess::I18n.t(:bt_field_effect, :f => fe), false) if fe
    end

    # Appends the current weather. Each field_* section rescues on its own, so a failure drops only that part.
    def self.field_weather(out)
      wid = (@battle_ref.pbWeather rescue (@battle_ref.weather rescue 0))
      wn = weather_name(wid)
      out.push(PokeAccess::I18n.t(:bt_weather, :w => wn)) if wn
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The Reborn engine's terrains, turn counters in the battle's @state effects keyed by symbol.
    RV_TERRAINS = [[:ELECTERRAIN, :bt_electric], [:GRASSY, :bt_grassy], [:MISTY, :bt_misty], [:PSYTERRAIN, :bt_psychic]]

    # Appends trick room / gravity and the active terrain (object-terrain on modern, effect flags on gen-6, the
    # Reborn engine's @state counters).
    def self.field_terrain(out)
      state = PokeAccess.ivar(@battle_ref, :@state)
      return rv_field_terrain(out, state.effects) if state && (state.effects.key?(:ELECTERRAIN) rescue false)
      field = PokeAccess.ivar(@battle_ref, :@field)
      return unless field
      [[:TrickRoom, :bt_trickroom], [:Gravity, :bt_gravity]].each do |k, key|
        c = (field.effects[PBEffects.const_get(k)] rescue 0)
        out.push(PokeAccess::I18n.t(key)) if c && c > 0
      end
      if field.respond_to?(:terrain)
        name = terrain_name((field.terrain rescue nil))
        out.push(name) if name
      else
        gen6_terrains(out, field.effects)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The terrains gen 6 keeps among the field's effects, [PBEffects constant, i18n key].
    GEN6_TERRAINS = [["GrassyTerrain", :bt_grassy], ["MistyTerrain", :bt_misty],
                     ["ElectricTerrain", :bt_electric], ["PsychicTerrain", :bt_psychic]]
    # The PBEffects constant of a terrain, one the game adds included.
    TERRAIN_EFFECT = /\A[A-Z][a-z]+Terrain\z/

    # Gen 6's terrains in play: the mod's words, and one the game adds by the name of the move that lays it.
    def self.gen6_terrains(out, effects)
      on = lambda { |k| (effects[PBEffects.const_get(k)] rescue 0).to_i > 0 }
      GEN6_TERRAINS.each { |k, key| out.push(PokeAccess::I18n.t(key)) if on.call(k) }
      own = PBEffects.constants.map { |c| c.to_s }.select { |c| c =~ TERRAIN_EFFECT && !GEN6_TERRAINS.assoc(c) }
      own.sort.each do |k|
        id = on.call(k) ? PokeAccess::Data.move_id(k.upcase.to_sym) : nil
        name = PokeAccess::MoveInfo.real_id?(id) ? PokeAccess::Data.move_name(id) : nil
        out.push(PokeAccess::I18n.t(:bt_field_effect, :f => name)) unless name.to_s.empty?
      end
    end

    # A terrain of the modern field as said: the mod's word, else the game's own name for one it adds; nil for none.
    def self.terrain_name(id)
      return nil if id.nil? || id == :None
      return PokeAccess::I18n.t(TERRAIN_SYMS[id]) if TERRAIN_SYMS[id]
      own = own_name_of(:BattleTerrain, id)
      own ? PokeAccess::I18n.t(:bt_field_effect, :f => own) : nil
    end

    # The Reborn engine's rooms and terrains: Trick Room on the battle itself, Gravity (negative while permanent) and
    # each terrain in its @state effects.
    def self.rv_field_terrain(out, effects)
      out.push(PokeAccess::I18n.t(:bt_trickroom)) if (@battle_ref.trickroom rescue 0).to_i > 0
      out.push(PokeAccess::I18n.t(:bt_gravity)) if effects[:Gravity].to_i != 0
      RV_TERRAINS.each { |k, key| out.push(PokeAccess::I18n.t(key)) if effects[k].to_i > 0 }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether a side effect is in play: a counter (turns, layers) above zero, or a true boolean (Stealth Rock).
    def self.active_effect?(v)
      return v > 0 if v.is_a?(Numeric)
      v ? true : false
    end

    # The per-side effects in spoken order, [PBEffects constant, i18n key]; an Array, as gen 6's Hash is unordered.
    # The Reborn engine has no PBEffects and keys its side effects by these same names as symbols.
    SIDE_EFFECTS = [[:Reflect, :bt_reflect], [:LightScreen, :bt_lightscreen], [:AuroraVeil, :bt_auroraveil],
                    [:Spikes, :bt_spikes], [:StealthRock, :bt_stealthrock], [:ToxicSpikes, :bt_toxicspikes],
                    [:Tailwind, :bt_tailwind], [:StickyWeb, :bt_stickyweb]]

    # Appends the per-side effects (screens, hazards, tailwind...) for both sides.
    def self.field_sides(out)
      sides = PokeAccess.ivar(@battle_ref, :@sides)
      return unless sides
      side_names = [PokeAccess::I18n.t(:bt_side_yours), PokeAccess::I18n.t(:bt_side_foe)]
      [0, 1].each do |si|
        s = sides[si]; next unless s
        SIDE_EFFECTS.each do |k, key|
          v = defined?(PBEffects) ? (s.effects[PBEffects.const_get(k)] rescue nil) : (s.effects[k] rescue nil)
          next unless active_effect?(v)
          out.push(PokeAccess::I18n.t(:bt_side_effect, :effect => PokeAccess::I18n.t(key), :side => side_names[si]))
        end
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The hp changes one pbHPChanged call reports: (battler, old hp), the Reborn engine's list of [battler, old hp]
    # pairs, whose second argument is an animation flag and is not read, or Rejuvenation's list of battlers beside the
    # list of their old hp.
    def self.hp_changed(first, second)
      return announce_hp_change(first, second) unless first.is_a?(Array)
      return first.each_with_index { |b, i| announce_hp_change(b, second[i]) } if second.is_a?(Array)
      first.each { |pair| announce_hp_change(pair[0], pair[1]) if pair.is_a?(Array) }
    end

    # Speaks what each target of a move's hit lost, from the [battler, old hp, effectiveness] rows v18 and v19 animate
    # it with (pbHitAndHPLossAnimation).
    def self.hits_taken(rows)
      (rows || []).each { |b, old, _effectiveness| announce_hp_change(b, old) unless doll_hit?(b, old) }
    end

    # Whether a hit's row stands for what its battler's Substitute lost, the battler's own hit points left as they were.
    def self.doll_hit?(b, oldhp)
      state = (b.damageState rescue nil)
      state && state.substitute && oldhp == b.hp + state.hpLost ? true : false
    end

    # Speaks the hp delta of a battler when it changes (damage or healing), queued: in hit points on the player's side,
    # and on a foe's, whose box paints only its bar, as the change of the percentage left unless the game paints the
    # figures.
    def self.announce_hp_change(pkmn, oldhp)
      return unless pkmn && oldhp
      diff = (pkmn.hp - oldhp rescue 0)
      return if diff == 0
      foe = (pkmn.index.odd? rescue false)
      vars = { :name => pkmn.name, :verb => PokeAccess::I18n.t(diff < 0 ? :bt_lose : :bt_gain),
               :rest => shown_hp(pkmn, foe), :n => diff.abs }
      return PokeAccess.speak(PokeAccess::I18n.t(:bt_hp_change, vars), false) unless foe && !foe_change_painted?(pkmn)
      PokeAccess.speak(percent_change_text(oldhp, pkmn.hp, pkmn.totalhp, vars), false)
    end

    # A foe's hp change from oldhp to hp as the change of its bar's percentage (percent_of), or as less than 1 percent
    # where the hit points moved and that percentage did not.
    # param vars bt_hp_change's variables (name, verb, rest); its :n is set here
    def self.percent_change_text(oldhp, hp, tot, vars)
      vars[:n] = (percent_of(oldhp, tot) - percent_of(hp, tot)).abs
      PokeAccess::I18n.t(vars[:n] == 0 ? :bt_hp_change_under_pct : :bt_hp_change_pct, vars)
    end

    # Whether the screen paints the hit points the given foe loses or gains: not in core, where a foe's box draws only
    # its bar. A profile whose game paints them (damage numbers over the battler) overrides this.
    def self.foe_change_painted?(_foe)
      false
    end

    # The announce key for a Mega button toggle between available (1) and registered (2), or nil; 0 is hidden, and
    # the button appearing is mega_reveal?'s. on and off are the keys for registered and cancelled.
    def self.mega_key(last, v, on = :bt_mega_on, off = :bt_mega_off)
      return nil unless v == 1 || v == 2
      return nil if last.nil? || last == v || last == 0
      v == 2 ? on : off
    end

    # True when the button has just come up available (the fight menu opening with the mechanic ready).
    def self.mega_reveal?(last, v)
      v == 1 && (last.nil? || last == 0)
    end

    # "Mega Evolution available", or the mechanic the button stands for this turn when it is another one.
    # param mech :mega, :ultra, or a special-action symbol (Z-move, dynamax, tera)
    def self.ready_text(mech)
      return PokeAccess::I18n.t(:bt_mega_ready) if mech.nil? || mech == :mega
      return PokeAccess::I18n.t(:bt_ultra_ready) if mech == :ultra
      name = SPECIAL_NAMES[mech]
      name ? PokeAccess::I18n.t(:bt_special_ready, :name => PokeAccess::I18n.t(name)) : PokeAccess::I18n.t(:bt_special_other_ready)
    end

    # The mechanic the fight menu was opened for (see note_special_action), or nil for plain mega.
    def self.special_action; @special_action; end

    # Spoken names for the battle mechanics the Deluxe Battle Kit puts behind the same fight-menu button.
    SPECIAL_NAMES = { :dynamax => :bt_m_dynamax, :zmove => :bt_m_zmove,
                      :ultra => :bt_m_ultra, :tera => :bt_m_tera }

    # The ZUD plugin's fight-menu button (v19): one @mode toggle, and @chosen_button says which mechanic the
    # press registers, by constants the menu class declares.
    ZUD_BUTTONS = [[:MegaButton, :mega], [:UltraBurstButton, :ultra], [:ZMoveButton, :zmove],
                   [:DynamaxButton, :dynamax]]

    # The mechanic behind a ZUD fight menu's button, or nil where the menu has no such button.
    def self.zud_mechanic(disp)
      c = PokeAccess.ivar(disp, :@chosen_button)
      return nil if c.nil?
      k = disp.class
      ZUD_BUTTONS.each { |const, mech| return mech if k.const_defined?(const) && k.const_get(const) == c }
      nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The announce key (or [key, name]) for a ZUD button toggle: the plain mega and ultra lines, the
    # mechanic's own name for the Z-move and dynamax ones.
    def self.zud_key(mech, last, v)
      return mega_key(last, v, :bt_ultra_on, :bt_ultra_off) if mech == :ultra
      k = mega_key(last, v)
      return k unless k && (mech == :zmove || mech == :dynamax)
      [(v == 2 ? :bt_special_on : :bt_special_off), SPECIAL_NAMES[mech]]
    end

    # Records which mechanic the fight menu was opened for, for the toggle hook; only a Symbol (Deluxe Battle Kit)
    # counts, vanilla passing the boolean megaEvoPossible.
    def self.note_special_action(action)
      @special_action = action.is_a?(Symbol) ? action : nil
    end

    # The announce key, [key, name] pair or nil for a special-action button toggle from mode last to v, named for the
    # mechanic behind it; an unnamed one gets generic wording, not the mega one.
    def self.special_key(last, v)
      k = mega_key(last, v)
      return nil unless k
      return k unless @special_action
      name = SPECIAL_NAMES[@special_action]
      return (v == 2 ? :bt_special_other_on : :bt_special_other_off) unless name
      [(v == 2 ? :bt_special_on : :bt_special_off), name]
    end

    # The per-stat increases on level up: pkmn's new stats against the old ones pbLevelUp received, passed in this
    # order (see levelup_from_args); nil when nothing changed.
    def self.levelup_text(pkmn, ohp, oatk, odef, ospa, ospd, ospe)
      return nil unless pkmn
      parts = []
      [[:totalhp, ohp, :st_hp], [:attack, oatk, :st_atk], [:defense, odef, :st_def],
       [:spatk, ospa, :st_spatk], [:spdef, ospd, :st_spdef], [:speed, ospe, :st_speed]].each do |attr, old, key|
        nv = (pkmn.send(attr) rescue nil)
        next if nv.nil? || old.nil?
        d = nv - old
        parts.push(PokeAccess::I18n.t(:lvl_stat, :stat => PokeAccess::I18n.t(key), :n => d)) if d != 0
      end
      parts.empty? ? nil : parts.join(", ")
    end
  end
end
