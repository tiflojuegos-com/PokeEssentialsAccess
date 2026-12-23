# Sario Town's gate (map 222, after the League): five pillars (events 31 and 33 to 36) each take their stone, counted by
# variable 188, and the fifth opens the hole (event 32, switch 796). It leads three ways, marked done by switches 797 to 799:
# to Cellance with the Ballance Crystal in the bag and another Pokemon at the front, then, with Cellance at the front, to
# Solaran from 12:00 to 12:59 and to Lunaro from 0:00 to 0:59 (switches 773 and 774, PBDayNight). The hint is for the ways
# still open.
PokeAccess::Game.define("solarlight") do
  mechanic(:state, 222) do
    auto
    [[31, :solar_sario_earth], [33, :solar_sario_core], [34, :solar_sario_sea], [35, :solar_sario_volt],
     [36, :solar_sario_wind]].each do |id, kind|
      name id, lambda { |_ev| [:solar_sario_pillar, { :stone => PokeAccess::I18n.t(kind) }] }
    end
    name 32, :solar_sario_hole
    count :solar_sario_stones, :var => 188, :of => 5, :reset => ""
    ways_left = lambda do
      next :solar_sario_hint unless $game_switches[797]
      next :solar_sario_h_both unless $game_switches[798] || $game_switches[799]
      $game_switches[798] ? :solar_sario_h_midnight : :solar_sario_h_midday
    end
    phase lambda { $game_switches[796] }, :quiet => true, :hint => ways_left
    solved { $game_switches[797] && $game_switches[798] && $game_switches[799] }
  end
end
