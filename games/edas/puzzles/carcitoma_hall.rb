# Edas' hall of Carcitoma (map 98): a seal of chaos shuts the door to the north, held by the four fairies locked in the four
# rooms round the hall. Each one freed adds to variable 55 and changes the seal's colour, and with the fourth it breaks. Two
# unseen events beside it shut the rest of the doorway and say the same. The fairy of the hall tells of the other four as the
# player comes in (switch 166), so their count is for anyone from then on.
module PokeAccess
  module EdasCarcitomaHall
    MAP = 98
    FREED = 55
    FAIRIES = 4
    TOLD = 166
    SEAL = [9, 26, 27]
    COLORS = [:rbrf_color_purple, :rbrf_color_green, :rbrf_color_blue, :rbrf_color_red]

    # How many fairies are free.
    def self.freed
      [[$game_variables[FREED].to_i, 0].max, FAIRIES].min
    end

    # The seal with the colour it is drawn in, or nil once broken.
    def self.seal_name
      return nil if freed == FAIRIES
      "#{PokeAccess::I18n.t(:edas_ev_seal)}, #{PokeAccess::I18n.t(COLORS[freed])}"
    end
  end
end

PokeAccess::Game.define("edas") do
  hall = PokeAccess::EdasCarcitomaHall
  mechanic(:state, hall::MAP) do
    auto
    name hall::SEAL, lambda { |_ev| hall.seal_name }, :grouped => true, :when => lambda { |_ev| hall.freed < hall::FAIRIES }
    count :edas_hall_fairies, :var => hall::FREED, :of => hall::FAIRIES, :announce => false, :reset => false
    active { $game_switches[hall::TOLD] && hall.freed < hall::FAIRIES }
  end
end
