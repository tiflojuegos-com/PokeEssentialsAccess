# The Grandeur Club's Mayhem Challenge (map 214, from row 51 down): forty rooms joined by corridors, a trainer in each. A
# step into a corridor shuts its gate and every other (switch 673, a tile drawn on each event) until the next room's trainer
# is beaten. Five rooms give a key (variable 72), the five variable 69 drew on entering; with the five, the six entrances
# have no gate and let the player out. ROOMS holds where each room's trainer stands, by the number the corridors write in
# variable 70; variable 71 is each room's trainer and 68 the ones already beaten.
module PokeAccess
  module FireAshMayhem
    MAP = 214
    TOP = 51
    ENTRANCES = [61, 65, 66, 69, 71, 72]
    FORKS = [64, 70, 92]
    CORRIDORS = [63, 67] | (73..91).to_a | (93..114).to_a
    ROOMS = [[129, 76], [66, 87], [15, 86], [84, 59], [26, 138], [6, 73], [62, 73], [97, 120], [103, 59], [129, 103],
             [102, 72], [23, 73], [62, 101], [55, 56], [103, 103], [60, 140], [80, 140], [148, 89], [24, 101], [83, 101],
             [168, 89], [103, 89], [140, 121], [41, 73], [44, 120], [41, 86], [129, 89], [148, 59], [6, 125], [142, 140],
             [8, 56], [84, 72], [102, 140], [44, 101], [149, 103], [62, 120], [116, 125], [34, 56], [6, 101], [84, 87]]
    # The key rooms of the last two draws; draw n of the first eight gives the five rooms from (n - 1) * 5 on.
    DRAWN = { 9 => [26, 33, 15, 5, 13], 10 => [12, 1, 20, 17, 29] }

    # Whether the player walks the challenge, the only thing on those rows.
    def self.inside?
      $game_map.map_id == MAP && $game_player.y >= TOP
    end

    # Whether every gate is shut.
    def self.shut?; $game_switches[673] ? true : false; end

    # The keys held.
    def self.keys; $game_variables[72].to_i; end

    # Whether a room gives a key this time and its trainer is still to be beaten.
    def self.key_room?(room)
      return false unless inside? && keys < 5
      draw = $game_variables[69].to_i
      return false unless (DRAWN[draw] || []).include?(room) || (draw.between?(1, 8) && room / 5 == draw - 1)
      trainer = ($game_variables[71] || [])[room]
      !($game_variables[68] || []).include?(trainer)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end
  end
end

PokeAccess::Game.define("fireash") do
  mayhem = PokeAccess::FireAshMayhem
  inside = lambda { |_ev| mayhem.inside? }
  gate = lambda { |open| lambda { |_ev| mayhem.shut? ? :fa_mayhem_gate : open } }
  way = lambda { |_ev| mayhem.shut? && mayhem.keys < 5 ? :fa_mayhem_gate : :fa_mayhem_entrance }
  held = lambda { mayhem.keys > 0 ? PokeAccess::I18n.t(:fa_mayhem_keys, :n => mayhem.keys) : nil }
  mechanic(:state, 214) do
    name mayhem::CORRIDORS, gate.call(:fa_mayhem_corridor), :when => inside
    name mayhem::FORKS, gate.call(:fa_mayhem_fork), :when => inside
    name mayhem::ENTRANCES, way, :when => inside
    watch :switch => 673, :label => :fa_mayhem_gates, :on => :fa_mayhem_shut, :off => :fa_mayhem_open
    mayhem::ROOMS.each_with_index do |point, room|
      spot :at => point, :label => :fa_mayhem_key_room, :assist => true, :when => lambda { mayhem.key_room?(room) }
    end
    active { mayhem.inside? }
    phase lambda { mayhem.inside? && mayhem.keys < 5 }, :quiet => true, :title => held, :hint => :fa_mayhem_hint
    phase lambda { mayhem.inside? && mayhem.keys >= 5 }, :quiet => true, :title => held, :hint => :fa_mayhem_out_hint,
          :hidden => right_way(*mayhem::ENTRANCES)
    arrival_hint lambda { mayhem.inside? ? :fa_mayhem_rule : nil }
  end
end
