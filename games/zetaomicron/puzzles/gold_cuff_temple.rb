# Gold Cuff Temple, after the game. Phoenix Iota (map 647): the statue at 38,21 (event 1) takes a code typed in, read
# lower case, once the old man has looked at the photos (switch 182). Incipio A (map 529): eighteen statues (events 22
# to 39) each fight once the plate they ask for is in the bag, adding one to variable 95; at 18 the way to Arceus opens.
# Frigida Z (map 528): sixteen tiles with no graphic (events 3 to 18) send the player back to the entrance, 36,104.
module PokeAccess
  module ZOGoldCuff
    STATUE_MAP = 647
    CODE_STATUE = 1
    CODE = "eternal"
    INCIPIO = 529
    STATUES = (22..39).to_a
    BEATEN = 95
    FRIGIDA = 528
    PITFALLS = (3..18).to_a

    # True while a statue of Incipio A has not been beaten.
    def self.standing?(ev)
      !$game_self_switches[[INCIPIO, ev.id, "A"]]
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  gc = PokeAccess::ZOGoldCuff
  mechanic(:state, gc::STATUE_MAP) do
    auto
    answer gc::CODE_STATUE, gc::CODE
  end
  mechanic(:state, gc::INCIPIO) do
    auto
    name gc::STATUES, :zo_incipio_statue, :when => lambda { |ev| gc.standing?(ev) }
    count :zo_incipio_beaten, :var => gc::BEATEN, :of => gc::STATUES.length, :assist => true
    solved(nil, :quiet => true) { $game_variables[gc::BEATEN].to_i >= gc::STATUES.length }
  end
  mechanic(:state, gc::FRIGIDA) do
    auto
    name gc::PITFALLS, :zo_frigida_pitfall, :assist => true
    avoid gc::PITFALLS, :assist => true
    sent_back :loc_teleport_back, :events => gc::PITFALLS
  end
end
