# Hoenn's edited copy of the TDW Pokemon Contests plugin: the talent round's narration and move choice, the hearts, the
# stars, the applause, the crowd's votes and the results, which the screens show only as icons and bars. The summary's
# contest face is the common's (contest_face.rb).
module PokeAccess
  module IF2Contests
    APPLAUSE_MAX = 5
    INTRO_POINTS_PER_HEART = 40

    # What the talent round's move button says beyond its name, from its colour: a combo (purple) over a repeat of
    # the last move (grey), as the button is drawn.
    def self.flag(pk, data)
      return PokeAccess::I18n.t(:if2_ct_combo) if (pk.checkContestCombos(data) rescue false)
      last = (pk.c_lastmove rescue nil)
      return nil unless last
      (last.name rescue nil) == data.name ? PokeAccess::I18n.t(:if2_ct_repeat) : nil
    end

    # The talent round's focused move: its place, its button's mark, then category, hearts and description at the
    # battle move reading's level; the info key keeps it whole.
    def self.choice_line(pk, data, idx, count)
      parts = [[PokeAccess::Verbosity.list_entry(data.name.to_s, idx + 1, count), :brief]]
      mark = flag(pk, data)
      parts.push([mark, :brief]) if mark
      parts.concat(PokeAccess::ContestFace.detail_parts(data))
      desc = PokeAccess::ContestFace.description_part(data)
      parts.push(desc) if desc
      PokeAccess::Verbosity.info_line(:battle_move, parts, ". ")
    end

    # Speaks the talent round's focused move once per change; the first of a round is queued after the round's
    # question.
    def self.choice(scene, data)
      pk = (PokeAccess.ivar(scene, :@contest).playerPokemon rescue nil)
      idx = PokeAccess.ivar(scene, :@selection)
      return unless pk && data && idx.is_a?(Integer)
      count = (pk.numMoves rescue nil) || (pk.moves.compact.length rescue 1)
      PokeAccess::Cursor.announce(scene, :if2_ct_move, idx, true, false) { choice_line(pk, data, idx, count) }
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A contestant's hearts this round, said when a heart change moved them.
    def self.hearts(pkmn, before)
      now = (pkmn.c_round_hearts rescue nil)
      return if now.nil? || now == before
      PokeAccess.speak(PokeAccess::I18n.t(:if2_ct_hearts, :name => PokeAccess.clean(pkmn.name.to_s), :n => now.to_i),
                       false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Says a contestant's stars once its panel is painted with another count than the one it showed.
    def self.stars(scene, pkmn)
      shown = PokeAccess.ivar(scene, :@access_ct_stars) || {}
      scene.instance_variable_set(:@access_ct_stars, shown)
      n = pkmn.c_spirit.to_i
      before = shown[pkmn.object_id]
      shown[pkmn.object_id] = n
      return if before.nil? || before == n
      PokeAccess.speak("#{PokeAccess.clean(pkmn.name.to_s)}, #{PokeAccess::I18n.t(:if_ho_ct_stars, :n => n)}", false)
    end

    # The applause meter's level, said when it changes.
    def self.applause(scene)
      e = (PokeAccess.ivar(scene, :@contest).crowdEnergy rescue nil)
      return unless e.is_a?(Integer)
      PokeAccess::Cursor.announce(scene, :if2_ct_applause, e, false) do
        PokeAccess::I18n.t(:if2_ct_applause, :n => e, :max => APPLAUSE_MAX)
      end
    end

    # The round's contestants in the order the panel lists them.
    def self.roster(scene)
      order = (PokeAccess.ivar(scene, :@contest).roundOrder rescue nil)
      order.is_a?(Array) ? order.compact : []
    end

    # The round's running order, said as the round opens, each contestant with what its panel already shows.
    def self.order(scene)
      rows = roster(scene).map { |p| standing(p) }
      return if rows.empty?
      list = rows.map { |row| row.join(", ") }.join(rows.all? { |row| row.length == 1 } ? ", " : "; ")
      PokeAccess.speak(PokeAccess::I18n.t(:if2_ct_order, :list => list), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A contestant's name and the marks its panel keeps from the rounds before: its condition stars, the face of one
    # that sits this round out and the sign of a combo the Judge waits for.
    def self.standing(pkmn)
      t = PokeAccess::I18n
      row = [PokeAccess.clean(pkmn.name.to_s)]
      stars = (pkmn.c_spirit rescue 0).to_i
      row.push(t.t(:if_ho_ct_stars, :n => stars)) if stars > 0
      row.push(t.t(:if_ho_ct_resting)) if (pkmn.c_nomoremoves || pkmn.c_missturn rescue false)
      row.push(t.t(:if_ho_ct_awaited)) if (pkmn.c_hasattention rescue false)
      row
    end

    # Every contestant's heart total once the round's meters settle, in the panel's order.
    def self.totals(scene)
      list = roster(scene).map { |p| "#{PokeAccess.clean(p.name.to_s)} #{(p.c_total_hearts rescue 0).to_i}" }
      PokeAccess.speak(PokeAccess::I18n.t(:if2_ct_totals, :list => list.join(", ")), false) unless list.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The hearts the crowd showed a contestant in the introduction round: the votes it scored, capped by the
    # crowd there is to show them.
    def self.crowd(contest, pokemon)
      hearts = (pokemon.c_intro_score rescue 0).to_i / INTRO_POINTS_PER_HEART
      crowd = PokeAccess.ivar(contest, :@crowdNPCs)
      hearts = [hearts, crowd.length].min if crowd.is_a?(Array)
      PokeAccess.speak(PokeAccess::I18n.t(:if2_ct_crowd, :name => PokeAccess.clean(pokemon.name.to_s), :n => hearts),
                       false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The results screen's four rows, top to bottom: the three rivals, then the player.
    def self.entrants(scene)
      c = PokeAccess.ivar(scene, :@contest)
      [c.pokemonOne, c.pokemonTwo, c.pokemonThree, c.playerPokemon].compact
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # A round's bars as each contestant's score, in the rows' order; kind :intro or :talent.
    def self.scores(scene, kind)
      list = entrants(scene).map do |p|
        n = (kind == :intro ? p.c_intro_score : p.c_total_hearts).to_i
        PokeAccess::I18n.t(:if2_ct_score, :name => PokeAccess.clean(p.name.to_s), :n => n)
      end
      PokeAccess.speak(list.join(", "), false) unless list.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The places the result icons mark, first to last, each with its total; a tie the game's own tie-break leaves
    # (whose icons it stacks on the upper row) is ranked by row, upper first.
    def self.places(scene)
      rows = []
      entrants(scene).each_with_index { |p, i| rows.push([p, i, (p.c_total_score rescue 0).to_i]) }
      ranked = rows.sort_by { |r| [-r[2], r[1]] }
      list = []
      ranked.each_with_index do |r, pos|
        list.push(PokeAccess::I18n.t(:if2_ct_place, :pos => pos + 1, :name => PokeAccess.clean(r[0].name.to_s),
                                     :n => r[2]))
      end
      PokeAccess.speak(list.join(". "), false) unless list.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# The talent round: every narration line goes through the plugin's own message box, which the dialogue reader
# never sees; the round opens with its running order, and each round's move choice starts afresh.
PokeAccess::Game.define("infinitefusion_hoenn") do
  kernel("pbMessageDisplayContest", :before) do |args, _r|
    t = args[1]
    PokeAccess.say_dialogue(t) if t.is_a?(String) && !t.empty?
  end

  before("PokemonContestTalent_Scene", :pbStartRound) { |s, _a| PokeAccess::IF2Contests.order(s) }
  before("PokemonContestTalent_Scene", :pbChooseMove) { |s, _a| PokeAccess::Cursor.reset(s, :if2_ct_move) }
  after("PokemonContestTalent_Scene", :pbMoveShowDetails) { |s, _r, a| PokeAccess::IF2Contests.choice(s, a[0]) }
end

# The icons and bars: a contestant's hearts and stars as each change lands, the applause level, the round's totals once
# the meters settle, the crowd's votes in the introduction, and the results' bars and places. The meters slide in a loop
# of their own that ends by itself, and the totals are final only once it returns, so it runs as a container.
PokeAccess::Game.define("infinitefusion_hoenn") do
  around("PokemonContestTalent_Scene", :pbApplyHeartsChange) do |_s, nxt, args|
    before = (args[0].c_round_hearts rescue nil)
    r = nxt.call
    PokeAccess::IF2Contests.hearts(args[0], before)
    r
  end
  after("PokemonContestTalent_Scene", :pbUpdateContestantInfo) { |s, _r, args| PokeAccess::IF2Contests.stars(s, args[0]) }
  after("PokemonContestTalent_Scene", :updateApplauseMeter) { |s, _r, _a| PokeAccess::IF2Contests.applause(s) }
  after("PokemonContestTalent_Scene", :pbDrawContestantHeartMeters, :hook_container => true) do |s, _r, _a|
    PokeAccess::IF2Contests.totals(s)
  end
  after("PokemonContest", :showCrowdHearts) { |c, _r, a| PokeAccess::IF2Contests.crowd(c, a[0]) }
  after("PokemonContestResults_Scene", :pbShowIntroRoundBars) { |s, _r, _a| PokeAccess::IF2Contests.scores(s, :intro) }
  after("PokemonContestResults_Scene", :pbShowTalentRoundBars) { |s, _r, _a| PokeAccess::IF2Contests.scores(s, :talent) }
  after("PokemonContestResults_Scene", :pbShowPlaces) { |s, _r, _a| PokeAccess::IF2Contests.places(s) }
end
