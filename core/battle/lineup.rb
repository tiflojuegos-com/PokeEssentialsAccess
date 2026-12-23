module PokeAccess
  # The balls a battle draws for each side's party: at the start of a trainer battle, from v18 on also as a single
  # battler is replaced, in Reborn's scene between knockouts and in a few gen-6 scenes as the foe sends out another. Each
  # ball shows a Pokemon healthy, with a status condition or fainted, or is left empty; said as one line per row of balls
  # with the battle message they come with, from the battle lineup reading's medium level. v22 also keeps them over its
  # command menu, for the info key. The Elite Battle DX's own lineup (PartyLineupEBDX) is read by its plugin.
  module BattleLineup
    KINDS = [:ok, :status, :fainted]
    WORDS = [:bt_lineup_ok, :bt_lineup_status, :bt_lineup_fainted]
    LABELS = [:bt_side_yours, :bt_side_foe]
    # The ball constant of each era: v22's Battle::Visuals, Battle::Scene's, v18's scene constants.
    NUM_BALLS = ["Battle::Visuals::NUM_BALLS", "Battle::Scene::NUM_BALLS", "PokeBattle_SceneConstants::NUM_BALLS"]
    # The rows of six balls gen 6's scenes draw: the sprites' names, the side and which of its trainers the row is of.
    # A second trainer's go on the foe's numbers (Insurgence, Zeta and Omicron) or have names of their own (Reborn,
    # Rejuvenation).
    GEN6_ROWS = [["player", 0, 0, 0], ["partner", 0, 0, 1], ["enemy", 0, 1, 0], ["enemy", 6, 1, 1],
                 ["enemypartner", 0, 1, 1]].map do |prefix, first, side, trainer|
      [(first...first + 6).map { |i| "#{prefix}#{i}" }, side, trainer]
    end

    # A lineup as one line, "label: 5 healthy, 1 fainted": counts in KINDS order; nil with none, and the list alone
    # without a label.
    def self.text(label, counts)
      list = (0..2).select { |i| counts[i].to_i > 0 }.map { |i| PokeAccess::I18n.t(WORDS[i], :n => counts[i]) }
      return nil if list.empty?
      return list.join(", ") if label.to_s.empty?
      PokeAccess::I18n.t(:bt_lineup, :name => label, :list => list.join(", "))
    end

    # A side's line from what each of its balls shows (KINDS, nil for an empty one).
    # param side 0 the player's, 1 the foe's
    # param trainer the name of the trainer the balls are of, said in the side's place; nil or empty for the side
    def self.side_line(side, kinds, trainer = nil)
      label = trainer.to_s.empty? ? PokeAccess::I18n.t(LABELS[side.to_i == 0 ? 0 : 1]) : trainer
      text(label, KINDS.map { |k| kinds.select { |x| x == k }.length })
    end

    # What a party member's ball shows: fainted when it cannot fight (an egg either), else with a status condition or
    # healthy.
    def self.kind_of(pk)
      able = (pk.able? rescue nil)
      able = !(PokeAccess::Summary.egg?(pk) || (pk.hp rescue 0).to_i <= 0) if able.nil?
      return :fainted unless able
      s = (pk.status rescue nil)
      s.nil? || s == 0 || s == :NONE ? :ok : :status
    end

    # What a ball shows by its picture (ballfainted, icon_ball_faint, ballstatus, icon_ballagua_status...): nil for an
    # empty one or none.
    def self.kind_by_name(name)
      n = name.to_s
      return nil if n.empty? || n =~ /empty/i
      return :fainted if n =~ /faint/i
      n =~ /status/i ? :status : :ok
    end

    # The balls a lineup animation is set to draw (v18's LineupAppearAnimation, LineupAppear under Battle::Scene and
    # Battle::Visuals), as many as it holds (Tectonic's @ballCount) or its era's constant, each by the party member its
    # own getPartyIndexFromBallIndex picks.
    def self.animation_kinds(anim)
      party = PokeAccess.ivar(anim, :@party) || []
      n = PokeAccess.ivar(anim, :@ballCount) || balls
      (0...n.to_i).map do |i|
        idx = (anim.getPartyIndexFromBallIndex(i) rescue nil)
        pk = idx.is_a?(Integer) && idx >= 0 ? party[idx] : nil
        pk ? kind_of(pk) : nil
      end
    end

    # How many balls each side is drawn with in the running era.
    def self.balls
      NUM_BALLS.map { |c| PokeAccess.const_at(c) }.compact.first || 6
    end

    # The lineups v22 draws over its command menu, the player's always and the foe's against a trainer, as a line; nil for
    # a menu that draws none.
    def self.menu_line(menu)
      return nil unless menu.respond_to?(:draw_player_party_icons, true)
      battle = PokeAccess.ivar(menu, :@battle)
      return nil if battle.nil? || PokeAccess::Battle.safari?(battle)
      sides = (battle.wildBattle? rescue false) ? [0] : [0, 1]
      PokeAccess.sentences(sides.map do |side|
        side_line(side, (battle.pbParty(side)[0, balls] || []).map { |pk| pk ? kind_of(pk) : nil })
      end)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says an animation's side after the next battle message: the start's comes before the challenge, a replacement's
    # before the send-out.
    def self.animation_started(anim)
      return unless PokeAccess::Verbosity.keep?(:battle_lineup, :medium)
      line = side_line(PokeAccess.ivar(anim, :@side), animation_kinds(anim))
      PokeAccess.also_after_next_line(line) if line
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The balls one of which is there while gen 6's scene has a lineup up.
    GEN6_FIRST = %w[player0 enemy0 enemy6]

    # A row's balls, or nil for one not drawn whole or whose balls stay off the screen, as the player's do where the scene
    # slides on the foe's alone.
    def self.shown_row(sprites, names)
      first = sprites[names[0]]
      return nil unless first
      x = (first.x rescue nil)
      return nil unless x.nil? || (x >= 0 && x < Graphics.width)
      balls = names.map { |name| sprites[name] }
      balls.any? { |b| b.nil? } ? nil : balls
    end

    # The name of a side's second trainer in a gen-6 battle, nil where the side has one.
    def self.partner_name(battle, side)
      trainers = side == 0 ? battle.player : battle.opponent
      trainers.is_a?(Array) ? PokeAccess.clean(trainers[1].name.to_s) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Gen 6's balls once they have slid on, queued: each row on screen the first time, and again where the scene makes
    # its balls anew (between knockouts, or as the foe sends out another). A second row with no second trainer to name
    # (Rejuvenation's trainer types that stand for two) is told with the first. Asked on every frame of a battle.
    def self.gen6_frame(scene)
      sprites = PokeAccess.ivar(scene, :@sprites)
      return unless sprites && GEN6_FIRST.any? { |name| sprites[name] }
      return if (scene.inPartyAnimation? rescue false)
      said = PokeAccess.ivar(scene, :@access_lineup) || {}
      rows = []
      GEN6_ROWS.each do |names, side, trainer|
        balls = shown_row(sprites, names)
        next unless balls
        made = balls.map { |b| b.object_id }
        next if said[names[0]] == made
        said[names[0]] = made
        kinds = balls.map { |b| kind_by_name((b.name rescue nil)) }
        partner = trainer == 1 ? partner_name(PokeAccess.ivar(scene, :@battle), side) : nil
        rest = trainer == 1 && partner.nil? && rows.last && rows.last[0] == side
        rest ? rows.last[1].concat(kinds) : rows.push([side, kinds, partner])
      end
      scene.instance_variable_set(:@access_lineup, said)
      return if rows.empty? || !PokeAccess::Verbosity.keep?(:battle_lineup, :medium)
      text = PokeAccess.sentences(rows.map { |row| side_line(*row) }.compact)
      PokeAccess.speak(text, false) unless text.to_s.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end
