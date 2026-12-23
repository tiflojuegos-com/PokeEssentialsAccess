# Ferros Rock's Shadow Factory (maps 93 to 98): three key card items open its doors, each door testing the bag. Card 1 is in
# a chest (map 95, event 48), card 2 on the entrance hall's floor (map 94, event 40) and card 3 is Markus's after a battle
# (map 97, event 34), whose door is not on the way to the end. The doors only say they are locked; the assist adds which card
# each takes and the way to what comes next. Switch 105 (the factory done) is raised by the last boss's event on map 98.
module PokeAccess
  module DHFactory
    CARDS = [:KEY_FACTORY_1, :KEY_FACTORY_2, :KEY_FACTORY_3]
    DOORS = { 93 => { 15 => 2 }, 94 => { 20 => 2 }, 95 => { 37 => 2, 38 => 1, 39 => 1 }, 97 => { 19 => 2, 28 => 3, 29 => 2 } }

    ROOMS = [
      [:west_rooms, 93, [0, 13], { 12 => :lobby, 15 => :west_hall }],
      [:lobby, 93, [19, 36], { 9 => :west_rooms, 10 => :east_rooms, 20 => :north_rooms }],
      [:north_rooms, 93, [41, 53], { 6 => :lobby, 18 => :past_card }],
      [:east_rooms, 93, [57, 71], { 11 => :entrance, 14 => :lobby }],
      [:entrance, 93, [76, 90], { 13 => :east_rooms, 17 => :first_hall }],
      [:west_hall, 94, [0, 22], { 20 => :west_rooms, 26 => :hall }],
      [:hall, 94, [27, 52], { 18 => :west_hall, 21 => :lab }],
      [:first_hall, 94, [59, 90], { 14 => :chest, 16 => :entrance, 22 => :before_card }],
      [:past_card, 95, [0, 37], { 27 => :north_rooms, 31 => :offices, 32 => :lab, 36 => :small_room, 39 => :before_card }],
      [:before_card, 95, [42, 63], { 29 => :first_hall, 37 => :lab, 38 => :past_card }],
      [:chest, 95, [68, 89], { 28 => :first_hall }],
      [:small_room, 96, [0, 14], { 23 => :past_card }],
      [:offices, 96, [18, 36], { 24 => :past_card }],
      [:third_door, 96, [41, 57], { 25 => :lab }],
      [:lab, 97, [0, 58], { 18 => :past_card, 19 => :before_card, 24 => :hall, 28 => :third_door, 29 => :lab_end }],
      [:lab_end, 97, [61, 72], { 20 => :lab, 27 => :last_room }],
      [:last_room, 98, nil, { 14 => :lab_end }]
    ]
    GOALS = { :one => [:chest, 48, :dh_pz_fac_h1], :two => [:hall, 40, :dh_pz_fac_h2], :three => [:lab, 34, :dh_pz_fac_h3],
              :last => [:last_room, nil, :dh_pz_fac_h_final] }

    # The doors that take a card and the one opened from its other side, as the steps' plan asks for them (DHWays).
    def self.shut
      ROOMS.inject({ [:east_rooms, 14] => 97 }) do |out, (name, map, _box, doors)|
        (DOORS[map] || {}).each { |ev, n| out[[name, ev]] = lambda { has?(n) } if doors.include?(ev) }
        out
      end
    end

    # True when the bag holds card n.
    def self.has?(n)
      ($bag.has?(CARDS[n - 1]) rescue false) ? true : false
    end

    # The cards in the bag, as numbers.
    def self.held
      [1, 2, 3].select { |n| has?(n) }
    end

    # A door's name: with the assist, the card it takes.
    def self.door(map, ev)
      PokeAccess::Puzzles.assist? ? [:dh_pz_fac_door_card, { :n => DOORS[map][ev.id] }] : :dh_pz_fac_door
    end

    # The info key's line: the cards held.
    def self.info
      list = held.empty? ? PokeAccess::I18n.t(:dh_pz_none) : held.join(", ")
      [:dh_pz_fac_info, { :list => list }]
    end

    # What comes next (GOALS): the first card, the second and the last room, the third card on the way from its room on.
    def self.goal(room)
      return nil if $game_switches[105]
      return has?(1) ? :two : :one unless has?(2)
      room == :lab && !has?(3) ? :three : :last
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  factory = PokeAccess::DHFactory
  PokeAccess::DHWays.new(factory::ROOMS, factory::GOALS, factory.shut) { |room| factory.goal(room) }.declare(self)

  PokeAccess::DHFactory::DOORS.each do |map, doors|
    mechanic(:state, map) do
      auto
      name doors.keys, lambda { |ev| PokeAccess::DHFactory.door(map, ev) }
      name 40, :dh_pz_fac_card_item, :when => lambda { |_ev| !$game_self_switches[[94, 40, "A"]] } if map == 94
      info { PokeAccess::I18n.t(*PokeAccess::DHFactory.info) }
      solved { $game_switches[105] }
    end
  end
end
