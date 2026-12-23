# The V.G.C.R.'s laboratory (map 153), behind the door that asks for its key (event 57): seven floor plates each flip the
# colour switches painted on them, over and over, and the lasers read one colour each, some shut while it is lit. Their
# editor names tell another colour than the one drawn. LASERS and PLATES hold the colours drawn.
module PokeAccess
  module RejuvVgcrLab
    COLORS = [[1558, :rj_madelis_red], [1559, :rj_madelis_blue], [1560, :rj_madelis_green], [1561, :rj_madelis_yellow],
              [2092, :rjv_purple]]
    LASERS = { :rjv_laser_red => [37, 40, 42, 47, 55, 62], :rjv_laser_blue => [45, 48, 49, 50],
               :rjv_laser_green => [44, 53, 59, 64], :rjv_laser_yellow => [39, 54], :rjv_laser_purple => [81] }
    PLATES = { 35 => :rj_madelis_plate_red, 36 => :rj_madelis_plate_red_yellow, 43 => :rjv_plate_blue,
               51 => :rjv_plate_red_blue_green, 61 => :rj_madelis_plate_red_yellow, 66 => :rjv_plate_red_green,
               80 => :rjv_plate_purple }
    ROOM = [29, 66, 43, 64]

    # A plate's name: its painted colours, or grey after an odd number of steps on it.
    def self.plate(ev)
      $game_self_switches[[153, ev.id, "A"]] ? :rj_madelis_plate_grey : PLATES[ev.id]
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  lab = PokeAccess::RejuvVgcrLab
  mechanic(:state, 153, :part => :door) do
    auto
    name 57, :rjv_locked_door, :when => lambda { |_ev| !$game_self_switches[[153, 57, "A"]] }
  end
  mechanic(:state, 153, :part => :lasers) do
    auto
    active(&at(*lab::ROOM))
    lab::COLORS.each { |sw, word| watch :switch => sw, :label => word, :on => :rj_madelis_lit, :off => :rj_madelis_unlit }
    lab::LASERS.each { |label, ids| name ids, label }
    name lab::PLATES.keys, lambda { |ev| lab.plate(ev) }
    hint :rjv_lab_hint
  end
end
