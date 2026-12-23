# Pesadilla del Circo (maps 380, 374 and 407): the portal of the ritual room opens once its three Morpeko (switches 670,
# 671 and 669, counted by var 224) have been sent there. 671's waits behind three locked doors in a row, each opened by a
# key on the floor of the room before it (680 to 682) that shows only as a glint on arriving. How many have gone is told;
# with the assist, each part of the maps lists its one way on, first to 670's, then 671's, then 669's, then the room.
PokeAccess::Game.define("pokemon_z") do
  on = lambda { |id| $game_switches[id] }
  third = lambda { !on.call(670) }
  keys = lambda { on.call(670) && !on.call(671) }
  first = lambda { on.call(670) && on.call(671) && !on.call(669) }
  all = lambda { [669, 670, 671].all? { |id| on.call(id) } }
  some = lambda { !all.call }
  any = lambda { true }
  morpeko, key, way = :z_circus_morpeko_here, :z_circus_key_here, :z_circus_way
  { 380 => [[at(3, 10, 43, 54), any, 5, way], [at(27, 50, 37, 54), any, 19, way], [at(68, 72, 37, 42), any, 14, way],
            [at(58, 73, 37, 54), any, 13, way], [at(28, 36, 4, 18), first, 37, morpeko], [at(28, 36, 4, 18), any, 16, way],
            [at(28, 36, 19, 24), any, 17, way], [at(3, 20, 6, 23), first, 15, way], [at(3, 20, 6, 23), all, 27, way],
            [at(3, 20, 6, 23), any, 18, way], [at(48, 69, 5, 20), third, 33, way], [at(48, 69, 5, 20), keys, 31, way],
            [at(48, 69, 5, 20), any, 22, way], [at(3, 9, 40, 42), some, 5, way], [at(3, 17, 31, 42), all, 29, way],
            [at(3, 17, 31, 42), any, 28, way]],
    374 => [[at(21, 36, 6, 11), third, 16, morpeko], [at(21, 36, 6, 11), any, 6, way], [at(19, 26, 24, 34), keys, 11, way],
            [at(19, 26, 24, 34), any, 5, way], [at(2, 10, 24, 34), any, 3, way], [at(35, 43, 24, 34), any, 7, way],
            [at(2, 13, 5, 15), any, 24, way], [at(50, 71, 5, 19), lambda { on.call(671) }, 10, way],
            [at(50, 71, 5, 19), lambda { on.call(682) }, 28, way], [at(50, 71, 5, 19), lambda { on.call(681) }, 27, way],
            [at(50, 71, 5, 19), lambda { on.call(680) }, 25, way], [at(50, 71, 5, 19), any, 18, way]],
    407 => [[at(45, 57, 7, 18), all, 19, :z_circus_portal], [at(45, 57, 7, 18), any, 1, way], [at(19, 20, 4, 6), any, 2, way],
            [at(2, 24, 4, 11), lambda { !on.call(680) }, 12, key], [at(2, 24, 4, 11), any, 11, way],
            [at(28, 37, 4, 11), lambda { !on.call(681) }, 15, key], [at(28, 37, 4, 11), any, 14, way],
            [at(28, 37, 19, 25), lambda { !on.call(682) }, 16, key], [at(28, 37, 19, 25), any, 5, way],
            [at(15, 24, 18, 25), lambda { !on.call(671) }, 18, morpeko], [at(15, 24, 18, 25), any, 4, way],
            [at(2, 11, 18, 25), any, 3, way]] }.each do |map, steps|
    mechanic(:state, map) do
      active { !$game_switches[735] }
      count :z_circus_morpekos, :var => 224, :of => 3, :hide_zero => true
      steps.each do |zone, stage, event, hint|
        phase lambda { zone.call && stage.call }, :quiet => true, :hint => hint, :hidden => right_way(event)
      end
    end
  end
end
