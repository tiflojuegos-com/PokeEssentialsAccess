# Novo Gym (map 62): the thirsty guide (event 25) blocks the only way on from the hall until he is given a Fresh Water
# (his self switch A); past him a maze leads to Eko. Four blue pads teleport within the gym: 4 and 7, which Marie and
# Dexter guard until beaten without a flaw, lead past the maze, and 5 and 12 lead back to the hall. The badge is
# switch 5.
module PokeAccess
  module TecNovoGym
    MAP = 62
    GUIDE = 25
    BADGE = 5
    PADS = { 4 => :tec_novo_pad_on, 7 => :tec_novo_pad_on, 5 => :tec_novo_pad_back, 12 => :tec_novo_pad_back }

    # True while the badge is not won.
    def self.open?
      !$game_switches[BADGE]
    end

    # True while the guide still sits in the way.
    def self.blocked?
      open? && !$game_self_switches[[MAP, GUIDE, "A"]]
    end

    # A pad's name: a teleporter and, with the puzzle assist, where it leads.
    def self.pad_label(ev)
      PokeAccess::Puzzles.assist? ? PADS[ev.id] : :tec_novo_pad
    end
  end
end

PokeAccess::Game.define("tectonic") do
  gym = PokeAccess::TecNovoGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::PADS.keys, lambda { |ev| gym.pad_label(ev) }
    phase lambda { gym.blocked? }, :quiet => true, :hint => :tec_novo_water_hint
    phase lambda { gym.open? }, :quiet => true, :hint => :tec_novo_pads_hint
    solved { $game_switches[gym::BADGE] }
  end
end
