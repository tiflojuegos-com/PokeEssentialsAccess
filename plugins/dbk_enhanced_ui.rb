# [DBK] Enhanced Battle UI, in ten games, on its own or bundled by La Base de Sky: the move-info window, the battler-info
# panel, the ball and battler selectors and the keys that open them; the Deluxe Battle Kit's mechanic toggles are
# dbk_battle.

module PokeAccess
  # The Move Info panel (Battle::Scene#pbUpdateMoveInfoWindow), toggled over the fight menu: the focused move's type,
  # category and figures as the window works them out, and its effectiveness on each foe.
  module DBKMoveInfo
    STATUS_CAT = 2

    # The five states pbDrawTypeEffectiveness paints over each opposing battler, in its own order.
    EFFECT_KEYS = [:mv_eff_unknown, :mv_eff_none, :mv_eff_weak, :mv_eff_super, :mv_eff_neutral]

    # Function codes of Tera Blast and Tera Starstorm, in that order, whose type and category the window works out.
    TERA_CATEGORY = ["CategoryDependsOnHigherDamageTera", "TerapagosCategoryDependsOnHigherDamage"]

    # Whether the window draws the move as terastallized: the battler is, Tera is staged for it, or it is Terapagos in
    # its Stellar Form (elsewhere than Anil and Royal that form comes only with terastallizing).
    def self.terastal?(battler, special, cw)
      return true if (battler.tera? rescue false)
      return true if special == :tera && ((cw.teraType rescue 0).to_i > 0)
      (battler.isSpecies?(:TERAPAGOS) rescue false) && (battler.form rescue 0).to_i == 2
    end

    # The type the window draws for a move: the calculated one, but for the two Tera moves their stored type until
    # terastallized, then the Tera type (Tera Blast) or, on Terapagos, Stellar (Tera Starstorm).
    def self.shown_type(move, battler, terastal)
      fc = (move.function_code rescue nil)
      calc = (move.pbCalcType(battler) rescue nil) || (move.type rescue nil)
      return calc unless TERA_CATEGORY.include?(fc)
      return (move.type rescue nil) unless terastal
      return (battler.tera_type rescue nil) || calc if fc == TERA_CATEGORY[0]
      (battler.isSpecies?(:TERAPAGOS) rescue false) ? :STELLAR : calc
    end

    # The category the window draws for a move: for the Tera moves calcCategory, or the higher attacking stat once
    # terastallized; target-dependent ones against the foe ahead; the rest their own.
    def self.shown_category(move, battler, terastal)
      fc = (move.function_code rescue nil)
      if TERA_CATEGORY.include?(fc)
        return (move.calcCategory rescue nil) unless terastal
        atk, spatk = battler.getOffensiveStats
        return atk > spatk ? 0 : 1
      end
      PokeAccess::MoveInfo.target_category(move, battler) || PokeAccess::MoveInfo.category_of(move)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      PokeAccess::MoveInfo.category_of(move)
    end

    # The spoken stats of battler's move idx, one phrase each, or nil; a staged Z-move or Max Move (cw.mode 2), or a
    # dynamaxed battler's, is read in that form, as the window draws it.
    def self.parts(battler, idx, special = nil, cw = nil, scene = nil)
      move = (battler.moves[idx] rescue nil)
      return nil unless move
      move = (move.clone rescue move)
      begin
        battle = (scene ? scene.instance_variable_get(:@battle) : nil)
        mode = (cw ? (cw.mode rescue 0) : 0)
        if special == :zmove && mode == 2 && move.respond_to?(:convert_zmove)
          move = move.convert_zmove(battler, battle, idx, false)
        elsif ((battler.dynamax? rescue false) || (special == :dynamax && mode == 2)) && move.respond_to?(:convert_dynamax_move)
          move = move.convert_dynamax_move(battler, battle, idx)
        end
      rescue StandardError => e
        PokeAccess.swallowed(e)
      end
      parts = []
      name = PokeAccess.clean((move.name rescue ""))
      parts.push(name) unless name.to_s.empty?
      terastal = terastal?(battler, special, cw)
      t = shown_type(move, battler, terastal)
      tname = t ? (GameData::Type.get(t).name rescue nil) : nil
      parts.push(PokeAccess::I18n.t(:mv_type, :t => tname)) if tname
      cat = PokeAccess::MoveInfo.category_word(shown_category(move, battler, terastal))
      parts.push(cat) if cat
      figures(move).each { |f| parts.push(f) }
      parts.push(bonus) if bonus
      if PokeAccess::Verbosity.keep?(:battle_move, :medium)
        words = flag_words(move)
        parts.push(PokeAccess::I18n.t(:dbk_flags, :list => words.join(", "))) unless words.empty?
      end
      eff = effectiveness(scene, move, t, battler)
      parts.push(eff) if eff
      desc = description
      parts.push(desc) if desc
      parts.empty? ? nil : parts
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The panel's four figures (power, accuracy, priority, effect chance) as spoken lines, from what it painted (the
    # final ones, modifiers applied, each with what its colour says), else the move data with no effect chance. "---" is
    # no power, no miss, no priority or no chance by column, "???" a variable power.
    def self.figures(move)
      p = @painted
      out = []
      unless (move.category rescue STATUS_CAT) == STATUS_CAT
        pw = p ? power_word(p[0]) : PokeAccess::MoveInfo.power_phrase((move.power rescue 0))
        out.push(changed(PokeAccess::I18n.t(:mv_power, :p => pw), 0))
      end
      acc = p ? acc_word(p[1]) : PokeAccess::MoveInfo.accuracy_phrase((move.accuracy rescue 0))
      out.push(changed(PokeAccess::I18n.t(:mv_acc, :a => acc), 1))
      pri = p ? p[2] : ((move.priority rescue 0).to_i == 0 ? "---" : (move.priority rescue 0).to_i.to_s)
      out.push(changed(PokeAccess::I18n.t(:mv_priority, :n => pri), 2)) unless pri.to_s == "---"
      out.push(changed(PokeAccess::I18n.t(:mv_effect, :n => p[3]), 3)) if p && p[3].to_s != "---"
      out
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # A figure's line with what the colour of its column says: green over the move's own (the type bonus included), red
    # under it, and the line alone in the panel's plain white.
    def self.changed(line, column)
      key = (@colours || [])[column]
      key ? PokeAccess::I18n.t(key, :v => line) : line
    end

    # The key for a painted colour: the scene's BASE_RAISED or BASE_LOWERED, else nil.
    def self.colour_key(colour)
      return nil if colour.nil?
      return :dbk_raised if colour == PokeAccess.const_at("Battle::Scene::BASE_RAISED")
      colour == PokeAccess.const_at("Battle::Scene::BASE_LOWERED") ? :dbk_lowered : nil
    end

    def self.power_word(s)
      return PokeAccess::I18n.t(:mv_power_none) if s.to_s == "---"
      return PokeAccess::I18n.t(:mv_power_var) if s.to_s == "???"
      s.to_s
    end

    def self.acc_word(s)
      s.to_s == "---" ? PokeAccess::I18n.t(:mv_acc_perfect) : s.to_s
    end

    # The panel's figures with their colours and its bonus line, caught from its own draw call: its four centred values
    # (older copies centre the power and accuracy labels too and paint no priority), and the left-aligned row after
    # them, its stop dropped. The description comes in a call of its own.
    @painted = nil
    @colours = nil
    @bonus = nil
    @description = nil
    @armed = false

    def self.capture_on; @painted = nil; @colours = nil; @bonus = nil; @description = nil; @armed = true; end
    def self.capture_off; @armed = false; end

    def self.note_draw(rows)
      return unless @armed && rows.is_a?(Array)
      centred = rows.select { |r| r.is_a?(Array) && r[3] == :center }.map { |r| [r[0].to_s.strip, colour_key(r[4])] }
      labels, vals = centred.partition { |v| v[0] =~ /:\z/ }
      vals = [vals[0], vals[1], ["---", nil], vals[2]] if labels.length == 2 && vals.length == 3
      return unless vals.length == 4
      @painted = vals.map { |v| v[0] }
      @colours = vals.map { |v| v[1] }
      last = rows.rindex { |r| r.is_a?(Array) && r[3] == :center }
      after = rows[(last + 1)..-1].select { |r| r.is_a?(Array) && r[3] == :left }
      t = after.empty? ? "" : PokeAccess.clean(after.first[0].to_s).sub(/\.+\z/, "")
      @bonus = t.empty? ? nil : t
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The bonus line the panel painted with its figures, or nil.
    def self.bonus; @bonus; end

    def self.note_description(text); @description = text if @armed; end

    # The move's description as the panel painted it, or nil with none or while descriptions are not said.
    def self.description
      return nil unless PokeAccess::Verbosity.descriptions?
      t = PokeAccess.clean(@description)
      t.empty? ? nil : t
    end

    # The move-property icons (Move Flags) by flag, the same set in every copy.
    FLAG_KEYS = {
      "Contact" => :dbkf_contact, "NoProtect" => :dbkf_noprotect, "NoMirrorMove" => :dbkf_nomirror,
      "TramplesMinimize" => :dbkf_minimize, "HighCriticalHitRate" => :dbkf_crit, "ThawsUser" => :dbkf_thaws,
      "Sound" => :dbkf_sound, "Wind" => :dbkf_wind, "Punching" => :dbkf_punch, "Biting" => :dbkf_bite,
      "Bomb" => :dbkf_bomb, "Pulse" => :dbkf_pulse, "Powder" => :dbkf_powder, "Dance" => :dbkf_dance,
      "Slicing" => :dbkf_slice, "ElectrocuteUser" => :dbkf_electro, "DynamaxMove" => :dbkf_dynamax,
      "ZMove" => :dbkf_zmove
    }

    # The icons pbDrawMoveFlagIcons draws, named in its order and at most nine: the move's flags (a Z or Max Move's
    # by its family, a critical-hit one too) and, aimed at a foe, NoProtect and NoMirrorMove when it lacks
    # CanProtect and CanMirrorMove; a flag with no icon is skipped.
    def self.flag_words(move)
      flags = ((move.flags rescue nil) || []).map { |f| f.to_s }
      if (GameData::Target.get(move.target).targets_foe rescue false)
        flags.push("NoProtect") unless flags.include?("CanProtect")
        flags.push("NoMirrorMove") unless flags.include?("CanMirrorMove")
      end
      words = []
      flags.uniq.each do |f|
        break if words.length > 8
        f = "ZMove" if f.include?("ZMove_")
        f = "DynamaxMove" if f.include?("DynamaxMove_") || f == "GmaxMove"
        f = "HighCriticalHitRate" if f.include?("HighCriticalHitRate_")
        key = FLAG_KEYS[f]
        words.push(PokeAccess::I18n.t(key)) if key
      end
      words
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # How the move lands on each opposing battler, worded from the icon the panel paints over it; nil for a status
    # move, which has no icon.
    # param user the battler whose move it is
    def self.effectiveness(scene, move, type, user = nil)
      battle = (scene ? scene.instance_variable_get(:@battle) : nil)
      return nil unless battle && type && (move.category rescue STATUS_CAT) < STATUS_CAT
      out = []
      (battle.allBattlers rescue []).each do |b|
        next if b.nil? || (b.index rescue 0).even? || (b.fainted? rescue true)
        word = PokeAccess::I18n.t(EFFECT_KEYS[effect_index(b, type, scene, move, user)])
        out.push([PokeAccess.clean((b.name rescue "")), word])
      end
      return nil if out.empty?
      return out[0][1] if out.length == 1
      out.map { |n, e| PokeAccess::I18n.t(:mv_eff_vs, :name => n, :eff => e) }.join(", ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The icon index for one target, classified as pbDrawTypeEffectiveness does, the hidden unknown species included; a
    # game that edited the panel overrides it, with what its draw weighs (scene, move and user).
    def self.effect_index(b, type, _scene = nil, _move = nil, _user = nil)
      return 0 if unknown_species?(b)
      return 3 if (b.tera? rescue false) && type == :STELLAR
      value = Effectiveness.calculate(type, *b.pbTypes(true))
      return 1 if Effectiveness.ineffective?(value)
      return 2 if Effectiveness.not_very_effective?(value)
      return 3 if Effectiveness.super_effective?(value)
      4
    end

    # Whether the panel withholds the effectiveness for this target, in the plugin's order: always for a celestial
    # battler, never with the reveal setting, else until the species is battled or owned.
    def self.unknown_species?(b)
      return true if (b.celestial? rescue false)
      return false if (::Settings::SHOW_TYPE_EFFECTIVENESS_FOR_NEW_SPECIES rescue false)
      sp = (b.displayPokemon.species rescue nil)
      return false if sp.nil?
      ($player.pokedex.battled_count(sp) == 0 && !$player.pokedex.owned?(sp)) rescue false
    end
  end
end

# Arms the capture around the panel's draw; the reading runs after, on the figures it wrote.
PokeAccess::Hooks.around_hook("Battle::Scene", :pbUpdateMoveInfoWindow, :optional => true) do |_s, nxt, _a|
  PokeAccess::DBKMoveInfo.capture_on
  begin; nxt.call; ensure; PokeAccess::DBKMoveInfo.capture_off; end
end

PokeAccess::Hooks.wrap_kernel("pbDrawTextPositions", "dbk_moveinfo_draw", :before) do |args, _r|
  PokeAccess::DBKMoveInfo.note_draw(args[1])
end
PokeAccess::Hooks.wrap_kernel("drawTextEx", "dbk_moveinfo_description", :before) do |args, _r|
  PokeAccess::DBKMoveInfo.note_description(args[5])
end

# Closing the panel lets its dedup slot go, so reopening it on the same move next turn reads again.
PokeAccess::Hooks.before_hook("Battle::Scene", :pbHideInfoUI, :optional => true) do |scene, _a|
  PokeAccess::Cursor.reset(scene, :dbk_moveinfo)
  PokeAccess::BattleScene.panel_shut
end

# The move panel, queued after the fight menu's line with only what that line did not say (BattleScene.unheard);
# keyed on the stats too, as staging a mechanic repaints them under an unmoved cursor.
PokeAccess::Hooks.after_hook("Battle::Scene", :pbUpdateMoveInfoWindow, :optional => true) do |scene, _ret, args|
  battler = args[0]; cw = args[2]
  if PokeAccess.ivar(scene, :@enhancedUIToggle) == :move && battler && cw
    idx = (cw.index rescue nil)
    parts = idx.nil? ? nil : PokeAccess::DBKMoveInfo.parts(battler, idx, args[1], cw, scene)
    if parts && PokeAccess::Cursor.changed?(scene, :dbk_moveinfo, [(battler.index rescue 0), idx, parts])
      fresh = PokeAccess::BattleScene.unheard(battler, idx, parts)
      PokeAccess.speak(PokeAccess.clean(fresh.join(", ")), false) unless fresh.empty?
    end
  else
    PokeAccess::BattleScene.panel_shut
    PokeAccess::Cursor.reset(scene, :dbk_moveinfo)
  end
end

module PokeAccess
  # The Battler Info panel (Battle::Scene#pbUpdateBattlerInfo): left and right between battlers, up and down through
  # their effects ([name, tick, desc] from pbGetDisplayEffects); the summary and the focused effect as they change.
  module DBKBattlerInfo
    # The types the panel paints: a foe's disguise under Illusion, terastallized or not, with the type a move added to
    # it while it is not; the pre-Tera ones once terastallized, else the current ones.
    def self.display_types(battler)
      poke = ((battler.opposes? rescue false) ? (battler.displayPokemon rescue nil) : (battler.pokemon rescue nil))
      illusion = ((battler.effects[PBEffects::Illusion] rescue nil) && !(battler.pbOwnedByPlayer? rescue true))
      if illusion
        list = (poke.types.clone rescue nil) || []
        extra = (battler.tera? rescue false) ? nil : (battler.effects[PBEffects::ExtraType] rescue nil)
        list.push(extra) if extra
        return list
      end
      return ((battler.pbPreTeraTypes rescue nil) || []) if (battler.tera? rescue false)
      (battler.pbTypes(true) rescue nil) || (battler.types rescue nil)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      (battler.types rescue nil)
    end

    # The battler's types as the panel paints them, for both sides, or nil; "unknown" where it paints "???": a species
    # it hides (hides_types?) or a battler left with no typing (Burn Up, Double Shock).
    def self.types(battler)
      return PokeAccess::I18n.t(:pdx_unknown_value) if hides_types?(battler)
      list = display_types(battler)
      return PokeAccess::I18n.t(:pdx_unknown_value) if list.is_a?(Array) && list.empty?
      names = ([list].flatten.compact.uniq.map { |ty| (PokeAccess::Data.type_name(ty) rescue nil) })
      names = names.compact.reject { |s| s.to_s.empty? }
      names.empty? ? nil : PokeAccess::I18n.t(:mv_type, :t => names.join("/"))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the panel hides a battler's types: a species it withholds the effectiveness for
    # (DBKMoveInfo.unknown_species?), but, unless celestial, neither the player's own nor any outside the game's own
    # battles. A game whose copy paints them all says so from its profile.
    def self.hides_types?(battler)
      return false unless PokeAccess::DBKMoveInfo.unknown_species?(battler)
      return true if (battler.celestial? rescue false)
      (battler.battle.internalBattle rescue true) && !(battler.pbOwnedByPlayer? rescue false) ? true : false
    end

    # The summary line for a battler, or nil, withholding what the panel does: ability, item and numeric HP only for
    # the player's own (a foe's HP as Battle.hp_phrase), an unknown level for a raid boss, and the stat stages.
    def self.summary(battler)
      owned = (battler.pbOwnedByPlayer? rescue true)
      parts = identity_parts(battler) + condition_parts(battler, owned) + detail_parts(battler, owned)
      r = parts.reject { |x| x.to_s.empty? }
      r.empty? ? nil : r.join(", ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Who the battler is: name, sex, shiny, a wild one's icons, its trainer and the turn count. Name, sex and shiny mark
    # are those of the Pokemon the panel draws (an Illusion shows the one it imitates), with no sex on a raid boss.
    def self.identity_parts(battler)
      shown = shown_pokemon(battler)
      parts = [PokeAccess.clean(((shown.name rescue nil) || (battler.name rescue "")).to_s)]
      gw = (battler.isRaidBoss? rescue false) ? nil : (PokeAccess::Party.gender_glyph(shown) rescue nil)
      parts.push(gw) if gw
      parts.push(shiny_word(shown)) if (PokeAccess::Party.shiny?(shown) rescue false)
      parts.concat(wild_icons)
      unless (battler.wild? rescue true)
        ow = (battler.battle.pbGetOwnerName(battler.index) rescue nil)
        parts.push(PokeAccess::I18n.t(:dbk_trainer, :name => ow)) if ow && !ow.to_s.empty?
      end
      tn = (battler.battle.turnCount rescue nil)
      parts.push(PokeAccess::I18n.t(:dbk_turn, :n => tn.to_i + 1)) if tn
      parts
    end

    @icon_rows = []

    # Keeps the images the panel has just drawn, as PaintCapture.icon_rows gives them.
    def self.painted(rows); @icon_rows = rows; end

    # The icons the panel draws on a wild battler alone (pbAddWildIconDisplay), in its order. Read as drawn, never from
    # the Pokemon: Automatic Level Scaling gives its scale another meaning (Decades), and asking it can change the level.
    def self.wild_icons
      @icon_rows.map { |path, _x, _y, source_x, _source_y| icon_key(File.basename(path), source_x) }.compact.map do |key|
        PokeAccess::I18n.t(key)
      end
    end

    # The words for one of those icons, nil for any other image: one leaf however many the Pokemon has, the small or the
    # large frame of its size, and its mark.
    def self.icon_key(file, source_x)
      case file
      when "leaf" then :mui_leaf
      when "size_icon" then source_x.to_i == 0 ? :mem_size_small : :mem_size_large
      when "memento_icon" then :mem_mark
      end
    end

    # The word for the shiny star the panel draws: one star for every shiny in the plugin; a copy that draws another
    # for a super shiny overrides this in its profile (royal).
    def self.shiny_word(_pk)
      PokeAccess::I18n.t(:dbk_shiny)
    end

    # The Pokemon the panel draws for a battler: a foe's displayed one, the player's own one.
    def self.shown_pokemon(battler)
      (battler.opposes? rescue false) ? (battler.displayPokemon rescue battler) : (battler.pokemon rescue battler)
    end

    # The level the panel paints: :unknown (a placeholder) on a raid boss, else the battler's own, or nil; a profile
    # whose copy hides it elsewhere overrides this (royal, worldfrontier).
    def self.panel_level(battler)
      (battler.isRaidBoss? rescue false) ? :unknown : (battler.level rescue nil)
    end

    # How the battler stands: level, HP as the panel shows it, types and status.
    def self.condition_parts(battler, owned)
      parts = []
      lvl = panel_level(battler)
      if lvl == :unknown
        parts.push(PokeAccess::I18n.t(:dbk_level_unknown))
      elsif lvl
        parts.push(PokeAccess::I18n.t(:dbk_level, :n => lvl))
      end
      hp = (battler.hp rescue nil); thp = (battler.totalhp rescue nil)
      if hp && thp
        parts.push(owned ? PokeAccess::I18n.t(:dbk_hp, :hp => hp, :tot => thp) :
                   PokeAccess::Battle.hp_phrase(hp, thp, true))
      end
      ty = types(battler)
      parts.push(ty) if ty
      tera = tera_part(battler)
      parts.push(tera) if tera
      st = (battler.status rescue nil)
      if st && st != :NONE
        sn = (GameData::Status.get(st).name rescue nil)
        parts.push(sn) if sn
      end
      parts
    end

    # The Tera type the panel paints beside the types: a terastallized battler's, else one that can terastallize, a
    # foe's only outside the game's own battles; under an Illusion the imitated Pokemon's. nil where none is painted; a
    # copy that never paints a foe's before then overrides this in its profile (worldfrontier).
    def self.tera_part(battler)
      return nil unless battler.respond_to?(:tera_type)
      unless (battler.tera? rescue false)
        return nil unless (battler.pokemon.terastal_able? rescue false)
        return nil if (battler.battle.internalBattle rescue true) && (battler.opposes? rescue false)
      end
      illusion = (battler.effects[PBEffects::Illusion] rescue nil) && (battler.opposes? rescue false)
      type = ((illusion ? battler.displayPokemon : battler).tera_type rescue nil)
      name = type ? PokeAccess::Data.type_name(type) : nil
      name.nil? || name.to_s.empty? ? nil : PokeAccess::I18n.t(:dbk_tera_type, :t => name)
    end

    # What the panel adds for the player's own battlers (ability, item), then the last move used, the stat stages and,
    # for the player's own, the two stats whose names it colours by the nature.
    def self.detail_parts(battler, owned)
      parts = []
      if owned
        ab = (battler.abilityName rescue nil)
        parts.push(PokeAccess::I18n.t(:dbk_ability, :a => ab)) if ab && !ab.to_s.empty?
        it = (battler.itemName rescue nil)
        parts.push(PokeAccess::I18n.t(:dbk_item, :i => it)) if it && !it.to_s.empty?
      end
      last = (battler.lastMoveUsed rescue nil)
      if last
        mv = (GameData::Move.get(last).name rescue nil)
        parts.push(PokeAccess::I18n.t(:dbk_lastmove, :m => mv)) if mv
      end
      st = changes_text(battler)
      parts.push(st.to_s.sub(/\A[.,]\s*/, "")) unless st.to_s.empty?
      nature = owned ? nature_line(battler) : nil
      parts.push(nature.sub(/\.\z/, "")) if nature
      parts
    end

    # The two stats the panel colours by the nature of the player's own battler, or nil. A game whose copy colours none
    # says so from its profile.
    def self.nature_line(battler)
      PokeAccess::Summary.nature_effect_line((battler.pokemon rescue nil))
    end

    # The panel's rows of arrows in the changes wording: the stat stages, then the Crit. Hit row (Focus Energy, three at
    # most); "" with no arrow.
    def self.changes_text(battler)
      line = (PokeAccess::Battle.stat_changes(battler) rescue "").to_s
      crit = [(battler.effects[PBEffects::FocusEnergy] rescue 0).to_i, 3].min
      return line if crit <= 0
      row = "#{PokeAccess::I18n.t(:dbk_crit)} +#{crit}"
      line.empty? ? PokeAccess::I18n.t(:bt_changes, :list => row) : "#{line}, #{row}"
    end

    # The focused effect line ([name, tick, desc]) or nil; the "--" placeholder tick is dropped.
    def self.effect_text(effects, idx)
      e = (effects[idx] rescue nil)
      return nil unless e.is_a?(Array)
      out = []
      out.push(e[0]) if e[0] && !e[0].to_s.empty?
      out.push(e[1]) if e[1] && e[1].to_s != "--" && !e[1].to_s.empty?
      out.push(e[2]) if e[2] && !e[2].to_s.empty?
      out.empty? ? nil : PokeAccess.clean(out.join(". "))
    rescue StandardError => err
      PokeAccess.swallowed(err)
      nil
    end
  end
end

# Opening the panel forgets its dedup keys and the grid's, which live on the battle-long Battle::Scene, so reopening it
# reads again, and so does the grid on the way back.
PokeAccess::Hooks.before_hook("Battle::Scene", :pbOpenBattlerInfo, :optional => true) do |scene, _a|
  PokeAccess::Cursor.reset(scene, :dbk_bsel)
  PokeAccess::Cursor.reset(scene, :dbk_binfo_b)
  PokeAccess::Cursor.reset(scene, :dbk_binfo_e)
end

# Two slots: the battler (its summary, interrupting) and the [battler, effect] pair (the effect line,
# queued behind a fresh summary, interrupting when only the effect moved).
PokeAccess::Hooks.after_hook("Battle::Scene", :pbUpdateBattlerInfo, :optional => true) do |scene, _ret, args|
  battler = args[0]; effects = args[1]; idx_effect = args[2] || 0
  if PokeAccess.ivar(scene, :@enhancedUIToggle) == :battler && battler
    bidx = (battler.index rescue nil)
    new_battler = PokeAccess::Cursor.changed?(scene, :dbk_binfo_b, bidx)
    new_effect = PokeAccess::Cursor.changed?(scene, :dbk_binfo_e, [bidx, idx_effect])
    if new_battler || new_effect
      eff = PokeAccess::DBKBattlerInfo.effect_text(effects, idx_effect)
      if new_battler
        sm = PokeAccess::DBKBattlerInfo.summary(battler)
        PokeAccess.speak(sm, true)
        PokeAccess.speak(eff, false)
      elsif eff && !eff.to_s.empty?
        PokeAccess.speak(eff, true)
      end
    end
  else
    PokeAccess::Cursor.reset(scene, :dbk_binfo_b)
    PokeAccess::Cursor.reset(scene, :dbk_binfo_e)
  end
end

# The panel's images, for the summary: registered after its reader, so that it runs inside it and they are there first.
PokeAccess::Hooks.around_hook("Battle::Scene", :pbUpdateBattlerInfo, :optional => true) do |_s, nxt, _a|
  ret = nil
  PokeAccess::DBKBattlerInfo.painted(PokeAccess::PaintCapture.icon_rows { ret = nxt.call })
  ret
end

module PokeAccess
  # The in-battle selectors, sprite cursors with no command window: the Poke Ball picker and the battler-selection
  # grid, read as the cursor moves (the panel a battler opens is DBKBattlerInfo).
  module DBKSelectors
    # The focused ball line ("name, count") from the [item_id, count] entry, or the Back label.
    # param show_desc true while the panel shows the ball's description (the details key), which is then added
    def self.ball_text(items, index, show_desc = false)
      e = (items[index] rescue nil)
      return nil unless e
      id = e.is_a?(Array) ? e[0] : e
      item = (GameData::Item.try_get(id) rescue nil)
      return PokeAccess::I18n.t(:dbk_back) unless item
      n = e.is_a?(Array) ? e[1] : nil
      line = n ? PokeAccess::I18n.t(:dbk_ball, :name => item.name, :n => n) : item.name.to_s
      return line unless show_desc
      d = (item.description rescue nil)
      (d && !d.to_s.empty?) ? "#{line}. #{PokeAccess.clean(d.to_s)}" : line
    rescue StandardError => err
      PokeAccess.swallowed(err)
      nil
    end

    # A key the selector paints before what it does ("C: Usar", "[Z]: Detalles", "[Espacio]: Usar").
    KEY_ROW = /\A(?:\[[^\]]+\]|[A-Z]+):\s/

    # The keys painted over the selector ([text, ...] rows) as one hint, as the player has them now; nil with none, or
    # while the reading leaves hints out.
    def self.keys_text(rows)
      return nil unless PokeAccess::Verbosity.hints?
      keys = (rows || []).map { |r| PokeAccess.clean(r[0].to_s) }.select { |t| t =~ KEY_ROW }
      keys.empty? ? nil : PokeAccess.sentences(keys.map { |t| PokeAccess::KeyHints.localize(t) })
    end

    # The focused battler line ("name sign, owner's") of the selection grid, laid out as the plugin does: own side,
    # then the other reversed. The sex sign is drawn on every slot but a raid boss's.
    def self.battler_text(scene, idxSide, idxPoke)
      battle = PokeAccess.ivar(scene, :@battle)
      return nil unless battle
      sides = [(battle.allSameSideBattlers rescue []),
               (battle.allOtherSideBattlers.reverse rescue [])]
      b = (sides[idxSide][idxPoke] rescue nil)
      return nil unless b
      pk = PokeAccess::Battle.grid_pokemon(b, idxSide == 0)
      nm = (pk.name rescue (b.name rescue nil))
      return nil unless nm && !nm.to_s.empty?
      sign = (idxSide == 0 || !(b.isRaidBoss? rescue false)) ? PokeAccess::Party.gender_glyph(pk) : nil
      nm = "#{nm} #{sign}" if sign
      owner = (battle.pbGetOwnerFromBattlerIndex(b.index).name rescue nil)
      (owner && !owner.to_s.empty?) ? PokeAccess::I18n.t(:dbk_owner, :name => nm, :owner => owner) : nm.to_s
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The ball lineups the grid draws, the foes' first as they sit on top: one per trainer with a Pokemon still able
    # to fight. nil when it draws none.
    def self.lineups_text(scene)
      battle = PokeAccess.ivar(scene, :@battle)
      return nil unless battle
      trainers = []
      trainers.concat((battle.opponent rescue nil) || [])
      trainers.concat((battle.player rescue nil) || [])
      lines = trainers.map { |tr| lineup(tr) }.compact
      lines.empty? ? nil : lines.join(". ")
    end

    # One trainer's lineup, counted as its NUM_BALLS balls show them: healthy, with a status condition, fainted; an
    # empty slot shows an empty ball and is not counted.
    def self.lineup(tr)
      return nil unless (tr.able_pokemon_count rescue 0).to_i > 0
      party = (tr.party rescue nil) || []
      counts = [0, 0, 0]
      (PokeAccess.const_at("Battle::Scene::NUM_BALLS") || 6).times do |i|
        pk = party[i]
        next unless pk
        counts[!(pk.able? rescue false) ? 2 : ((pk.status rescue :NONE) != :NONE ? 1 : 0)] += 1
      end
      PokeAccess::BattleLineup.text(PokeAccess.clean((tr.name rescue "").to_s), counts)
    end
  end
end

# Poke Ball selector: pbUpdateBallSelection(items, index, showDesc) redraws on each move, read deduped by [index,
# showDesc] (the details key toggles the description in place) and reset when the selector opens, whose first draw is
# followed by the keys it paints, queued.
PokeAccess::Hooks.before_hook("Battle::Scene", :pbSelectBallInfo, :optional => true) do |scene, _a|
  PokeAccess::Cursor.reset(scene, :dbk_ball)
  scene.instance_variable_set(:@access_ball_opening, true)
end
PokeAccess::Hooks.on_paint("Battle::Scene", :pbUpdateBallSelection, :optional => true) do |scene, rows, args|
  PokeAccess::Cursor.announce(scene, :dbk_ball, [args[1], args[2]]) do
    PokeAccess::DBKSelectors.ball_text(args[0], args[1], args[2])
  end
  if PokeAccess.ivar(scene, :@access_ball_opening)
    scene.instance_variable_set(:@access_ball_opening, nil)
    keys = PokeAccess::DBKSelectors.keys_text(rows)
    PokeAccess.speak(keys, false) if keys
  end
end

# Battler selection grid: pbUpdateBattlerSelection(idxSide, idxPoke, select), read deduped by [side, poke] and reset
# on opening, which pbToggleBattleInfo does by drawing the grid before pbSelectBattlerInfo runs. A before hook: with
# select the method runs the panel's modal loop, whose readers must not be guarded. On the grid's opening the ball
# lineups follow the battler, queued: they stay as they are while it runs.
PokeAccess::Hooks.before_hook("Battle::Scene", :pbToggleBattleInfo, :optional => true) do |scene, _a|
  PokeAccess::Cursor.reset(scene, :dbk_bsel)
  scene.instance_variable_set(:@access_grid_opening, true)
end
PokeAccess::Hooks.before_hook("Battle::Scene", :pbSelectBattlerInfo, :optional => true) do |scene, _a|
  PokeAccess::Cursor.reset(scene, :dbk_bsel)
end
PokeAccess::Hooks.before_hook("Battle::Scene", :pbUpdateBattlerSelection, :optional => true) do |scene, args|
  PokeAccess::Cursor.announce(scene, :dbk_bsel, [args[0], args[1]]) do
    PokeAccess::DBKSelectors.battler_text(scene, args[0], args[1])
  end
  opening = PokeAccess.ivar(scene, :@access_grid_opening)
  scene.instance_variable_set(:@access_grid_opening, nil)
  if opening && PokeAccess.ivar(scene, :@enhancedUIToggle) == :battler
    lineups = PokeAccess::DBKSelectors.lineups_text(scene)
    PokeAccess.speak(lineups, false) if lineups
  end
end

module PokeAccess
  # The key prompt beside the command and fight menus (Battle::Scene::EnhancedUIPrompt): the keys it paints after the
  # images of the panels they open (": A", ": S"), said as a key hint once per battle and menu, once that menu shows.
  # A copy that draws its keys into the picture (Anil, Consonancia, Revival, Royal, World Frontier, Grueling Gold) paints
  # none, and its picture's rows are said instead; Royal shows the fight menu's second key on a button of its own.
  module DBKPrompt
    # The panel each row opens, by menu: the battler info, then the ball selector or the move info.
    PANELS = { :command => [:dbk_prompt_info, :dbk_prompt_ball], :fight => [:dbk_prompt_info, :dbk_prompt_move] }

    # The buttons of those rows (JUMPUP, JUMPDOWN), whose key a remap may have moved.
    BUTTONS = [:x, :y]

    # The keys a picture draws on those rows: RPG Maker XP's defaults for the two buttons.
    DRAWN_KEYS = ["A", "S"]

    @pending = nil

    # Holds the hint a prompt has just painted, or else drawn, while key hints are said and unless it gave that menu's
    # already.
    def self.painted(prompt, rows)
      return unless PokeAccess::Verbosity.hints?
      menu = menu_of(prompt)
      return if heard(prompt).include?(menu)
      line = hint(menu, rows) || hint(menu, drawn_rows(prompt))
      @pending = [prompt, menu, line] if line
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The rows of a picture with its keys drawn in, as painted ones would read: both, or the first alone while the
    # background is cut to it (the command box with no ball to throw); none before the prompt has a battler.
    def self.drawn_rows(prompt)
      bg = PokeAccess.ivar(prompt, :@bgSprite)
      pic = PokeAccess.ivar(prompt, :@bgBitmap)
      return [] if bg.nil? || pic.nil? || PokeAccess.ivar(prompt, :@battler).nil?
      keys = bg.src_rect.height < pic.height / 2 ? DRAWN_KEYS[0, 1] : DRAWN_KEYS
      keys.map { |k| [k] }
    end

    # The menu a prompt stands beside: :fight for the fight box, else :command.
    def self.menu_of(prompt)
      fight = PokeAccess.const_at("Battle::Scene::FIGHT_BOX")
      (!fight.nil? && PokeAccess.ivar(prompt, :@window) == fight) ? :fight : :command
    end

    # The menus whose hint a prompt has given; a battle builds a prompt of its own.
    def self.heard(prompt)
      PokeAccess.ivar(prompt, :@access_prompt_heard) || []
    end

    # "Panel: key" for each row, the key as painted after its colon unless a remap moved its button; nil when no row
    # has a key.
    def self.hint(menu, rows)
      parts = []
      (rows || []).each_with_index do |r, i|
        key = PokeAccess.clean(r[0].to_s).sub(/\A:\s*/, "")
        label = PANELS[menu][i]
        next if key.empty? || label.nil?
        parts.push(PokeAccess::I18n.t(:hint_label_key, :label => PokeAccess::I18n.t(label),
                                                       :key => PokeAccess::KeyHints.key(BUTTONS[i], key)))
      end
      parts.empty? ? nil : PokeAccess.sentences(parts)
    end

    # From the frame poller: says the held hint, queued, once its menu shows (after that menu's first line), and
    # marks it given; a prompt disposed with its battle drops it.
    def self.release
      held = @pending
      return unless held
      prompt, menu, line = held
      if (prompt.disposed? rescue true)
        @pending = nil
        return
      end
      return unless menu_up?(prompt, menu)
      @pending = nil
      prompt.instance_variable_set(:@access_prompt_heard, heard(prompt) + [menu])
      PokeAccess.speak(line, false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether the menu's window shows, in the scene of the prompt's battle.
    def self.menu_up?(prompt, menu)
      scene = (PokeAccess.ivar(prompt, :@battle).scene rescue nil)
      win = PokeAccess.sprite(scene, menu == :fight ? "fightWindow" : "commandWindow")
      win ? ((win.visible rescue false) ? true : false) : false
    end
  end
end

# The prompt's keys as its refresh paints or draws them, on each window= and battler= (the menu it stands beside, its
# battler).
PokeAccess::Hooks.on_paint("Battle::Scene::EnhancedUIPrompt", :refresh, :optional => true) do |prompt, rows, _a|
  PokeAccess::DBKPrompt.painted(prompt, rows)
end
PokeAccess::Frame.each_pulse { PokeAccess::DBKPrompt.release }
