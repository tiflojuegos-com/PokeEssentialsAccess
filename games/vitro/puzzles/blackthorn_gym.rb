# Vitro's gym of Blackthorn (map 86), beside rock_holes: the boulder (event 12) that falls into the hole at (28, 12) fills the gap
# the left room hops across, and with it the way to Debora. The six boulders are listed; with the assist, that one is tracked
# until its hole or the one at (37, 15) is filled; beating Lola (event 30) fills the second too.
PokeAccess::Game.define("vitro") do
  mechanic(:state, 86, :part => :carry) do
    name(/\ABoulder\z/, :vitro_blackthorn_rock,
         :when => lambda { |_ev| !PokeAccess::Puzzles.assist? && !$game_switches[11] })
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[89] && !$game_switches[90] },
          :title => :vitro_blackthorn_title, :quiet => true, :hint => :vitro_blackthorn_hint,
          :track => { :event => 12, :label => :vitro_blackthorn_rock, :goal => [28, 12, 28, 12], :goal_label => :vitro_blackthorn_hole }
    solved { $game_switches[11] }
  end
end
