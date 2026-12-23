# Gold Cuff Temple, after the game. Phoenix Iota (map 647): the statue at 38,21 (event 1) takes a code typed in, read
# lower case, once the man of Nyasa Town who examines photographs has seen the Omega one (switch 182). Incipio A (map 529):
# eighteen statues (events 22 to 39), fifteen of which fight once the plate their page looks for is in the bag, add one
# each to variable 95; at 18 the way to Arceus opens. Frigida Z (map 528): sixteen holes drawn in the ice by the map
# (events 3 to 18) send the player back to the entrance, 36,104.
module PokeAccess
  module ZOGoldCuff
    STATUE_MAP = 647
    CODE_STATUE = 1
    CODE = "eternal"
    PHOTO_SEEN = 182
    INCIPIO = 529
    STATUES = (22..39).to_a
    BEATEN = 95
    FRIGIDA = 528
    HOLES = (3..18).to_a

    # True while a statue of Incipio A has not been beaten.
    def self.standing?(ev)
      !$game_self_switches[[INCIPIO, ev.id, "A"]]
    end

    # What the assist says on using the statue of the code: the code, or what it waits for before it takes one.
    def self.code_line
      $game_switches[PHOTO_SEEN] ? [:puzzle_answer, { :a => CODE }] : :zo_iota_photo
    end

    # The plate the page of statue ev looks for in the bag, as a line, while it is not there; nil for one that asks none.
    def self.plate_line(ev)
      asked = (PokeAccess.ivar(ev, :@list) || []).map { |c| c.code == 111 ? c.parameters[1].to_s[/PBItems::(\w+)/, 1] : nil }
      plate = asked.compact[0]
      return nil unless plate && PBItems.const_defined?(plate)
      id = PBItems.const_get(plate)
      PokeAccess::Engine.bag_quantity(id).to_i > 0 ? nil : [:zo_incipio_plate, { :item => PokeAccess::Data.item_name(id) }]
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  gc = PokeAccess::ZOGoldCuff
  mechanic(:state, gc::STATUE_MAP) do
    auto
    on_use gc::CODE_STATUE, lambda { |_ev| gc.code_line }, :assist => true
  end
  mechanic(:state, gc::INCIPIO) do
    auto
    name gc::STATUES, :zo_incipio_statue, :when => lambda { |ev| gc.standing?(ev) }
    count :zo_incipio_beaten, :var => gc::BEATEN, :of => gc::STATUES.length, :assist => true
    on_use gc::STATUES, lambda { |ev| gc.plate_line(ev) }, :assist => true
    solved(nil, :quiet => true) { $game_variables[gc::BEATEN].to_i >= gc::STATUES.length }
  end
  mechanic(:state, gc::FRIGIDA) do
    auto
    name gc::HOLES, :zo_ice_hole
    avoid gc::HOLES
    sent_back :loc_teleport_back, :events => gc::HOLES
  end
end
