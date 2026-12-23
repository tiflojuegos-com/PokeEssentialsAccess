# The grapple, first thrown in the Combretum mines and then in Angard, the secret cave and the waterfall's: with the
# AGARRAR item (switch 99 lights the anchor rocks, "Roca N"), a touch tile before a gap, walked onto facing the rock
# across, throws the player over it. The routes already take those throws while the item is in the bag. The lit rocks
# are named for all; with the puzzle assist, each throw tile and the way it throws, while the item is in the bag. The
# throws of old Angard ask for no item.
module PokeAccess
  module AwakeningGrapple
    CAVE_HALL = { 6 => 6, 7 => 4, 8 => 4, 9 => 6 }
    CAVE_WELL = { 11 => 6, 12 => 6, 13 => 4, 14 => 4, 15 => 2, 16 => 2, 17 => 8, 18 => 8 }
    # map => { touch event => the facing it throws toward }
    THROWS = { 131 => { 14 => 6, 15 => 6, 16 => 4, 17 => 4 },
               133 => { 4 => 6, 7 => 4, 17 => 6, 18 => 4, 19 => 2, 20 => 2, 21 => 8, 22 => 8 },
               134 => { 9 => 6, 10 => 4, 11 => 4, 12 => 6, 13 => 2, 14 => 8, 17 => 6, 18 => 4 },
               136 => { 13 => 6, 14 => 4, 15 => 4, 16 => 6, 17 => 2, 18 => 8 },
               137 => { 9 => 6, 10 => 4, 11 => 4, 12 => 6 }, 266 => { 18 => 6, 21 => 4 },
               349 => CAVE_HALL, 351 => CAVE_WELL, 411 => { 6 => 2, 7 => 8 }, 453 => CAVE_HALL, 455 => CAVE_WELL }
    # The throws that ask for no item.
    FREE = { 426 => { 2 => 4, 4 => 6, 6 => 6, 7 => 4, 12 => 8, 13 => 2 }, 437 => { 7 => 6, 8 => 4 } }

    # The anchor rocks, by their name or, where the editor gave them none, by map and event.
    ROCK = /\ARoca (?:\d+|der|izq)\z/
    NAMELESS_ROCKS = { 411 => [8, 9] }

    # True while the grapple is in the bag.
    def self.held?; (PokeAccess::World::Flags.bag(:AGARRAR).to_i > 0 rescue false); end

    # The line of a throw tile: the way it throws.
    def self.line(dir)
      lambda { |_ev| [:awk_hook_throw, { :dir => PokeAccess::Puzzles.face_name(dir) }] }
    end
  end
end

PokeAccess::Game.define("awakening") do
  grapple = PokeAccess::AwakeningGrapple
  grapple::THROWS.dup.merge!(grapple::FREE).each do |map, throws|
    free = grapple::FREE.key?(map)
    mechanic(:state, map, :part => :grapple) do
      auto
      name(grapple::NAMELESS_ROCKS[map] || grapple::ROCK, :awk_hook_rock, :when => lambda { |ev| !ev.character_name.to_s.empty? })
      throws.each do |ev, dir|
        name ev, grapple.line(dir), :assist => true, :when => lambda { |_ev| free || grapple.held? }
      end
    end
  end
end
