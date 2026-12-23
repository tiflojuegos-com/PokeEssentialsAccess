# Impact Site (map 307): a rock at (15, 12) is Deoxys (event 1). Spoken to, it runs off and variable 73 counts the
# phases; it stays only if spoken to again after exactly 3 steps, then 7, then 8 (the player's step count less variable
# 74, which keeps what it was). Any other count puts it back as the rock (73 back at 0). After the eighth step it fights
# (its self switch C). The counts can only be met from some sides: the rock spoken to from below or from the left, then
# Deoxys from (12, 13), from (19, 13) or (18, 14), and from (15, 9) or (16, 8). STANDS holds, for each phase, a tile to
# speak to it from that the next one can be reached from, and STEPS the count, the shortest walk between them.
module PokeAccess
  module BdxImpactSite
    MAP = 307
    DEOXYS = 1
    PHASE = 73
    SINCE = 74
    STEPS = { 1 => 3, 2 => 7, 3 => 8 }
    STANDS = { 0 => [15, 13], 1 => [12, 13], 2 => [19, 13], 3 => [15, 9] }
    WATCH = { :var => PHASE, :label => :bdx_deoxys,
              :words => { 0 => :bdx_deoxys_rock, 1 => :bdx_deoxys_away, 2 => :bdx_deoxys_away, 3 => :bdx_deoxys_away } }

    # Where Deoxys is; nil until it has run off once, as until then a rock is all there is to see.
    def self.standing
      phase = $game_variables[PHASE]
      phase == 0 && $game_variables[SINCE] == 0 ? nil : PokeAccess::Puzzles.flag_phrase(WATCH, phase)
    end

    # The steps the player has taken since Deoxys last ran off.
    def self.taken
      $PokemonGlobal.stepcount - $game_variables[SINCE]
    rescue StandardError => e
      PokeAccess.swallowed(e)
      0
    end

    # True once Deoxys has been fought.
    def self.fought?
      $game_self_switches[[MAP, DEOXYS, "C"]] ? true : false
    end

    # True while the steps left to a phase's count can still end on its tile: as many as the way there, or an even number
    # more.
    def self.in_time?(phase)
      x, y = STANDS[phase]
      spare = STEPS[phase] - taken - ($game_player.x - x).abs - ($game_player.y - y).abs
      spare >= 0 && spare % 2 == 0
    end

    # The assist's hint for a phase: where to speak to Deoxys from and in how many steps more, or that the count is lost.
    def self.hint(phase)
      return :bdx_deoxys_lost unless in_time?(phase)
      x, y = STANDS[phase]
      [:bdx_deoxys_hint, { :n => STEPS[phase] - taken, :x => x, :y => y }]
    end
  end
end

PokeAccess::Game.define("beyonddx") do
  site = PokeAccess::BdxImpactSite
  mechanic(:state, site::MAP) do
    auto
    watch site::WATCH
    info { site.standing }
    phase lambda { PokeAccess::Puzzles.assist? && !site.fought? && $game_variables[site::PHASE] == 0 }, :quiet => true,
          :hint => :bdx_deoxys_hint_start,
          :spots => [{ :at => site::STANDS[0], :label => :bdx_deoxys_stand, :onto => true, :assist => true }]
    site::STEPS.each do |phase, steps|
      phase lambda { PokeAccess::Puzzles.assist? && !site.fought? && $game_variables[site::PHASE] == phase },
            :quiet => true, :hint => lambda { site.hint(phase) },
            :spots => [{ :at => site::STANDS[phase], :label => :bdx_deoxys_stand, :onto => true, :assist => true,
                         :when => lambda { site.in_time?(phase) } }],
            :progress => { :label => :bdx_deoxys_steps, :value => lambda { site.taken }, :of => steps }
    end
    solved(nil, :quiet => true) { site.fought? }
  end
end
