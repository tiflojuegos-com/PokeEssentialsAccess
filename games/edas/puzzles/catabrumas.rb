# Edas' Catabrumas (map 128): four torches far apart are lit in an order only their event names carry, one to each corner of
# the room. Variable 72 counts the right ones and lights the four torches of the middle in turn, far from the ones lit, so the
# count is the assist's; a torch out of turn puts them all out, which the game says. All four lay the platform north of the
# middle, to Lóbrego's hall.
module PokeAccess
  module EdasCatabrumas
    MAP = 128
    ORDER = 72
    TORCHES = [[7, :dir_se], [6, :dir_ne], [5, :dir_no], [8, :dir_so]]
    CENTER = [3, 2, 1, 4]

    # How many torches stand lit in turn.
    def self.lit
      [[$game_variables[ORDER].to_i, 0].max, TORCHES.length].min
    end

    # A torch's name in the lists, lit or out as it is drawn.
    def self.torch_name(id)
      TORCHES.index(TORCHES.assoc(id)) < lit ? :edas_cata_torch_lit : :edas_cata_torch_out
    end

    # A torch of the middle's name, lit once as many stand lit in turn as its place asks.
    def self.center_name(id)
      CENTER.index(id) < lit ? :edas_cata_center_lit : :edas_cata_center_out
    end

    # The assist's line for torch i: the corner it stands in.
    def self.next_line(i)
      what = PokeAccess::I18n.t(:edas_cata_torch_at, :dir => PokeAccess::I18n.t(TORCHES[i][1]))
      PokeAccess::I18n.t(:edas_next, :what => what)
    end
  end
end

PokeAccess::Game.define("edas") do
  cata = PokeAccess::EdasCatabrumas
  mechanic(:state, cata::MAP) do
    auto
    name cata::TORCHES.map { |id, _dir| id }, lambda { |ev| cata.torch_name(ev.id) }
    name cata::CENTER, lambda { |ev| cata.center_name(ev.id) }, :when => false
    count :edas_cata_lit, :var => cata::ORDER, :of => cata::TORCHES.length, :hide_zero => true, :assist => true, :reset => false
    arrival_hint :edas_cata_rule
    solved { cata.lit == cata::TORCHES.length }
    cata::TORCHES.each_with_index do |(id, _dir), i|
      phase lambda { cata.lit == i }, :hint => lambda { cata.next_line(i) }, :hidden => right_way(id)
    end
  end
end

# The halls before that room. In the first (map 112) two walls close the way north, each opened by a torch in a side room
# that only the Eye of Truth shows, as it shows the floor that leads there: variable 70 is 1 with the east one lit and 2 with
# the west one. Its power comes from the light orbs, before the gem is Ambar's, and the dark one takes it. Past them (map
# 127), three Munna the eye shows drop a chest once beaten (variable 71).
module PokeAccess
  module EdasCatabrumasHalls
    HALL = 112
    WALLS = 70
    TORCHES = [3, 15]
    LIGHT_ORBS = [1, 83, 102, 133]
    DARK_ORB = 10
    DEPTHS = 127
    BEATEN = 71
    GEM = 231
    MUNNA = [24, 38, 40]

    # Whether the eye shows an event now.
    def self.shown?(ev)
      PokeAccess::World::Lens.reaches?(ev)
    end

    # A hidden torch's name while the eye shows it, lit or out by its self switch.
    def self.torch_name(ev)
      return nil unless shown?(ev)
      $game_self_switches[[HALL, ev.id, "A"]] ? :edas_cata_torch_lit : :edas_cata_torch_out
    end

    # How many walls stand open.
    def self.open
      [[$game_variables[WALLS].to_i, 0].max, TORCHES.length].min
    end
  end
end

PokeAccess::Game.define("edas") do
  halls = PokeAccess::EdasCatabrumasHalls
  mechanic(:state, halls::HALL) do
    auto
    name halls::LIGHT_ORBS, :edas_cata_orb_light
    name halls::DARK_ORB, :edas_cata_orb_dark
    name halls::TORCHES, lambda { |ev| halls.torch_name(ev) }, :when => lambda { |ev| halls.shown?(ev) }
    count :edas_cata_walls, :var => halls::WALLS, :of => halls::TORCHES.length, :hide_zero => true, :assist => true,
                            :reset => false
    solved { halls.open == halls::TORCHES.length }
    [:edas_cata_hint_east, :edas_cata_hint_west].each_with_index do |hint, i|
      phase lambda { halls.open == i }, :hint => hint, :hidden => right_way(halls::TORCHES[i])
    end
  end

  mechanic(:state, halls::DEPTHS) do
    auto
    name 14, :edas_cata_orb_light
    count :edas_cata_munna, :var => halls::BEATEN, :of => halls::MUNNA.length, :hide_zero => true, :assist => true,
                            :reset => false
    solved { $game_variables[halls::BEATEN].to_i >= halls::MUNNA.length }
    phase lambda { $game_switches[halls::GEM] }, :hint => :edas_cata_hint_munna
  end
end
