# Nuclear Plant Zeta (maps 189 to 192): variable 126 counts the power coming back. The south levers (events 14, 16 and 15,
# green, red and blue) must be pulled in that order and then the circuit breaker (25); a wrong order discharges the team
# and puts the levers back. Then the east (map 191, event 4, adds 2) and west (map 192, event 19, adds 1) levers take it to 7,
# which with a POWERCELL opens the north door (map 190, event 6). The story's end sets it to 8 and 9 (map 193).
module PokeAccess
  module UraniumZetaLevers
    # Whether a south lever was pulled out of turn: it stays down, and only the breaker puts the levers back.
    def self.stuck?
      down = [14, 15, 16].select { |id| $game_self_switches[[189, id, "A"]] }.length
      $game_variables[126].to_i < 4 && down > $game_variables[126].to_i
    end

    # Whether a lever is drawn pulled down: a south one by its self switch, the breaker, the east (4) and the west (19) by
    # the power back.
    def self.down?(id)
      power = $game_variables[126].to_i
      case id
      when 25 then power >= 4
      when 4 then power >= 6
      when 19 then power == 5 || power >= 7
      else $game_self_switches[[189, id, "A"]] ? true : false
      end
    end

    # A lever's name, with its place once down.
    def self.label(id, name)
      down?(id) ? [:ura_rp_lever_down, { :lever => PokeAccess::I18n.t(name) }] : name
    end
  end

  # The outer yard (map 190): its boulders shut the way from the south door to the tile in front of the north door (24, 14),
  # and those in the east the one to an item ball (event 21).
  module UraniumZetaPatio
    def self.rocks
      @rocks ||= PokeAccess::RockRoom.new({ :goal => [[24, 14]], :out => [[24, 36]] }, :ura_po_zeta_patio_open,
                                          :ura_po_zeta_patio_again) { $game_variables[126].to_i < 8 }
    end

    # What to do next for the north door and, while the ball is there and no boulder shuts the player in, for the ball.
    def self.hint; PokeAccess.sentences([rocks.line, ball]); end

    def self.ball
      now = rocks.room.answer
      return nil if now.nil? || now.state == :lost || $game_self_switches[[190, 21, "A"]]
      push = rocks.room.opening([30, 20])
      return nil if push == :there
      return PokeAccess::I18n.t(:ura_po_zeta_patio_ball_shut) unless push
      PokeAccess::RockRoom.push_words(push, :ura_po_zeta_patio_ball)
    end
  end
end

PokeAccess::Game.define("uranium") do
  west = { :box => [0, 8, 21, 42], :entry => [4, 41], :goal => [[3, 22]], :out => [[4, 42]] }
  levers = PokeAccess::UraniumZetaLevers
  arbokite = lambda { $game_self_switches[[192, 13, "A"]] }

  mechanic(:state, 189, :part => :levers) do
    auto
    name 14, lambda { levers.label(14, :ura_pz_zeta_lever_green) }
    name 16, lambda { levers.label(16, :ura_pz_zeta_lever_red) }
    name 15, lambda { levers.label(15, :ura_pz_zeta_lever_blue) }
    name 25, lambda { levers.down?(25) ? :ura_pz_zeta_breaker_off : :ura_pz_zeta_breaker }
    arrival_hint :ura_pz_zeta_rule
    solved(nil) { $game_variables[126].to_i >= 4 }
  end

  mechanic(:state, 191, :part => :levers) do
    auto
    name 4, lambda { levers.label(4, :ura_pz_zeta_east) }
  end

  mechanic(:state, 192, :part => :levers) do
    auto
    name 19, lambda { levers.label(19, :ura_pz_zeta_west) }
  end

  mechanic(:state, 190, :part => :levers) do
    auto
    name 6, :ura_pz_zeta_door
  end

  mechanic(:state, [189, 190, 191, 192], :part => :power) do
    auto
    phase lambda { levers.stuck? }, :quiet => true, :hint => :ura_pz_zeta_hint_stuck
    phase lambda { $game_variables[126].to_i < 4 }, :quiet => true, :hint => :ura_pz_zeta_hint_south
    phase lambda { $game_variables[126].to_i == 4 }, :quiet => true, :hint => :ura_pz_zeta_hint_sectors
    phase lambda { $game_variables[126].to_i == 5 }, :quiet => true, :hint => :ura_pz_zeta_hint_east
    phase lambda { $game_variables[126].to_i == 6 }, :quiet => true, :hint => :ura_pz_zeta_hint_west
    phase lambda { $game_variables[126].to_i == 7 }, :quiet => true,
          :hint => lambda { [:ura_pz_zeta_hint_door, { :item => PokeAccess::Data.item_name(:POWERCELL) }] }
  end

  mechanic(:state, 192, :part => :boulders) do
    auto
    arrival_hint :ura_po_zeta_west_rule, :once => true
    solved(nil, :quiet => true) { arbokite.call }
    rocks = PokeAccess::RockRoom.new(west, :ura_po_zeta_west_open, :ura_po_zeta_west_again) { !arbokite.call }
    spot rocks.spot
    phase(*rocks.phase)
    hint rocks.hint
  end

  mechanic(:state, 190, :part => :boulders) do
    auto
    arrival_hint :ura_po_zeta_patio_rule, :once => true
    solved(nil, :quiet => true) { $game_variables[126].to_i >= 8 }
    spot PokeAccess::UraniumZetaPatio.rocks.spot
    live, opts = PokeAccess::UraniumZetaPatio.rocks.phase
    phase live, opts.dup.merge!(:hint => lambda { PokeAccess::UraniumZetaPatio.hint })
    hint lambda { PokeAccess::UraniumZetaPatio.hint }
  end
end
