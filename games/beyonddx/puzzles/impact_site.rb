# Impact Site (map 307): a rock at (15, 12) is Deoxys (event 1). Spoken to, it runs off and variable 73 counts the
# phases; it stays only if spoken to again after exactly 3 steps, then 7, then 8 (variable 75, the steps since
# variable 74 kept the step count), the shortest walks to where it stops. Any other count puts it back as the rock
# (73 back at 0). After the eighth step it fights (its self switch C).
module PokeAccess
  module BdxImpactSite
    MAP = 307
    DEOXYS = 1
    PHASE = 73
    SINCE = 74
    STEPS = { 1 => 3, 2 => 7, 3 => 8 }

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
  end
end

PokeAccess::Game.define("beyonddx") do
  site = PokeAccess::BdxImpactSite
  mechanic(:state, site::MAP) do
    auto
    watch :var => site::PHASE, :label => :bdx_deoxys,
          :words => { 0 => :bdx_deoxys_rock, 1 => :bdx_deoxys_away, 2 => :bdx_deoxys_away, 3 => :bdx_deoxys_away }
    phase lambda { PokeAccess::Puzzles.assist? && !site.fought? && $game_variables[site::PHASE] == 0 }, :quiet => true,
          :hint => :bdx_deoxys_hint_start
    site::STEPS.each do |phase, steps|
      phase lambda { PokeAccess::Puzzles.assist? && !site.fought? && $game_variables[site::PHASE] == phase },
            :quiet => true, :hint => [:bdx_deoxys_hint, { :n => steps }],
            :progress => { :label => :bdx_deoxys_steps, :value => lambda { site.taken }, :of => steps }
    end
    solved(nil, :quiet => true) { site.fought? }
  end
end
