module PokeAccess
  # The balls a battle draws for each side's party: at the start of a trainer battle, from v18 on also as a single
  # battler is replaced, and in Reborn's scene between knockouts. Each ball shows a Pokemon healthy, with a status
  # condition or fainted, or is left empty; said as one line per side with the battle message they come with, from the
  # battle lineup reading's medium level. The Elite Battle DX's own lineup (PartyLineupEBDX) is not read.
  module BattleLineup
    KINDS = [:ok, :status, :fainted]
    WORDS = [:bt_lineup_ok, :bt_lineup_status, :bt_lineup_fainted]
    LABELS = [:bt_side_yours, :bt_side_foe]
    # The ball constant of each era: v22's Battle::Visuals, Battle::Scene's, v18's scene constants.
    NUM_BALLS = ["Battle::Visuals::NUM_BALLS", "Battle::Scene::NUM_BALLS", "PokeBattle_SceneConstants::NUM_BALLS"]
    # The names gen 6's scene gives its balls, the player's and the foe's, numbered from 0, and how many each side has.
    GEN6_BALLS = %w[player enemy]
    GEN6_COUNT = 6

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
    def self.side_line(side, kinds)
      text(PokeAccess::I18n.t(LABELS[side.to_i == 0 ? 0 : 1]), KINDS.map { |k| kinds.select { |x| x == k }.length })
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
      n = PokeAccess.ivar(anim, :@ballCount) || NUM_BALLS.map { |c| PokeAccess.const_at(c) }.compact.first || 6
      (0...n.to_i).map do |i|
        idx = (anim.getPartyIndexFromBallIndex(i) rescue nil)
        pk = idx.is_a?(Integer) && idx >= 0 ? party[idx] : nil
        pk ? kind_of(pk) : nil
      end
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

    # Gen 6's balls as the scene draws them, queued as they slide on during a message: each side once all its balls
    # are made, and again where the scene makes them anew (Reborn's lineup between knockouts).
    def self.gen6_frame(scene)
      sprites = PokeAccess.ivar(scene, :@sprites) || {}
      said = PokeAccess.ivar(scene, :@access_lineup) || {}
      lines = []
      GEN6_BALLS.each_with_index do |prefix, side|
        balls = (0...GEN6_COUNT).map { |i| sprites["#{prefix}#{i}"] }
        next if balls.any? { |b| b.nil? }
        made = balls.map { |b| b.object_id }
        next if said[side] == made
        said[side] = made
        lines.push(side_line(side, balls.map { |b| kind_by_name((b.name rescue nil)) }))
      end
      scene.instance_variable_set(:@access_lineup, said)
      return if lines.empty? || !PokeAccess::Verbosity.keep?(:battle_lineup, :medium)
      text = PokeAccess.sentences(lines.compact)
      PokeAccess.speak(text, false) unless text.to_s.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end
