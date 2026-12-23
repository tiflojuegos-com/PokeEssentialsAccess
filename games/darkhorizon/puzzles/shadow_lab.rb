# Veilstone Isle's Shadow Lab (maps 99 to 106): doors that want the key card and a code, the codes being switches the doors
# read by themselves. The card is the one Randall drops (map 102, event 56, switch 143); code 1 is the paper of map 103
# (event 29, switch 139) and wants the card; code 2 is overheard in map 104's corridor (event 42, switch 140); code 3 is
# Orville's (map 104, event 47, switch 141); code 4 is the notebook of the worker the door of code 3 lets out (map 99,
# event 119, switch 142), and the door at the far end of map 105 (event 18) and its laser (event 26) take it.
# The doors read only their code switch, never the card, which only the paper wants. The central zone (map 99) opens with
# code 1, and from it map 100 and map 105 lead to the sensor corridor of map 104 (code 2), which opens Orville's room
# (code 3), whose door lets into the worker's room (code 4); the far door is reached from the entrance room.
module PokeAccess
  module DHShadowLab
    CODES = { 1 => 139, 2 => 140, 3 => 141, 4 => 142 }
    DOORS = { 101 => { 43 => 1 }, 102 => { 52 => 3 }, 104 => { 25 => 2 }, 105 => { 18 => 4 } }

    ROOMS = [
      [:worker, 99, [0, 15], { 44 => :randall_hall }],
      [:tiles, 99, [67, 77, 12, 21], { 41 => :lift, 43 => :entrance }],
      [:central, 99, [20, 78], { 40 => :central_east, 41 => :lift, 43 => :entrance }],
      [:central_east, 99, [83, 109], { 42 => :central }],
      [:lift, 100, nil, { 18 => :central, 19 => :crossing }],
      [:west_end, 101, [0, 20], { 41 => :west_rooms }],
      [:west_rooms, 101, [25, 40], { 37 => :west_passage, 39 => :randall_way, 40 => :west_end }],
      [:west_passage, 101, [44, 56], { 31 => :west_rooms, 36 => :entrance }],
      [:entrance, 101, [61, 85], { 30 => :west_passage, 34 => :east_passage, 42 => :north_way, 43 => :central, 44 => :far_hall }],
      [:east_passage, 101, [90, 102], { 32 => :entrance, 35 => :east_rooms }],
      [:east_rooms, 101, [107, 119], { 33 => :east_passage, 38 => :paper_way }],
      [:randall_way, 102, [0, 8], { 22 => :west_rooms, 30 => :randall_hall }],
      [:randall_hall, 102, [13, 31], { 29 => :randall_way, 31 => :randall, 32 => :middle, 52 => :worker }],
      [:randall, 102, [36, 48], { 28 => :randall_hall }],
      [:middle, 102, [53, 65], { 33 => :north_hall, 34 => :randall_hall }],
      [:north_way, 102, [70, 78], { 21 => :entrance, 37 => :north_hall }],
      [:north_hall, 102, [83, 108],
       { 35 => :middle, 36 => :north_way, 38 => :archive, 39 => :archive, 40 => :annex, 42 => :crossing, 43 => :orville_hall }],
      [:paper_way, 102, [113, 121], { 20 => :east_rooms, 23 => :paper_hall }],
      [:archive, 103, [0, 24], { 16 => :north_hall, 17 => :north_hall }],
      [:annex, 103, [29, 41], { 13 => :north_hall, 15 => :paper_hall }],
      [:paper_hall, 103, [46, 60], { 10 => :paper_way, 11 => :paper, 14 => :annex }],
      [:paper, 103, [65, 77], { 12 => :paper_hall }],
      [:orville_hall, 104, [0, 13], { 25 => :orville, 27 => :north_hall }],
      [:orville, 104, [19, 29], { 24 => :orville_hall }],
      [:sensor_way, 104, [35, 48], { 26 => :sensor, 28 => :crossing }],
      [:sensor, 104, [53, 79], { 23 => :sensor_way }],
      [:crossing, 105, [0, 21], { 20 => :lift, 21 => :north_hall, 22 => :sensor_way }],
      [:far_hall, 105, [26, 42], { 18 => :last_room, 19 => :entrance }],
      [:last_room, 106, nil, { 9 => :far_hall }]
    ]
    SHUT = { [:entrance, 43] => 139, [:central, 41] => 146, [:tiles, 41] => 146, [:orville_hall, 25] => 140,
             [:randall_hall, 52] => 141, [:far_hall, 18] => 142, [:north_hall, 42] => 144 }
    GOALS = {
      :randall => [:randall, 55, :dh_pz_lab_h_card], :card => [:randall, 56, :dh_pz_lab_h_dropped],
      :code1 => [:paper, 29, :dh_pz_lab_h_code1], :floor => [:central, 66, :dh_pz_lab_h_floor, true],
      :code2 => [:sensor, 42, :dh_pz_lab_h_code2, true], :code3 => [:orville, 47, :dh_pz_lab_h_code3],
      :code4 => [:worker, nil, :dh_pz_lab_h_code4], :far => [:last_room, nil, :dh_pz_lab_h_end]
    }

    # The codes known, as numbers.
    def self.known
      CODES.keys.sort.select { |n| $game_switches[CODES[n]] }
    end

    # A door's name: with the assist, the code it takes.
    def self.door(map, ev)
      PokeAccess::Puzzles.assist? ? [:dh_pz_lab_door_code, { :n => DOORS[map][ev.id] }] : :dh_pz_lab_door
    end

    # The info key's line: whether the key card is held and, with the assist, the codes known (the game never numbers them).
    def self.info
      t = PokeAccess::I18n
      card = t.t($game_switches[143] ? :dh_pz_yes : :dh_pz_no)
      return t.t(:dh_pz_lab_card, :card => card) unless PokeAccess::Puzzles.assist?
      codes = known.empty? ? t.t(:dh_pz_none) : known.join(", ")
      t.t(:dh_pz_lab_info, :card => card, :codes => codes)
    end

    # What comes next (GOALS). The doors force one order: the card for the paper, the paper for the central zone, that zone
    # and its floor of tiles for the sensor, the sensor for Orville, Orville for the worker's notebook, then the far door.
    # Within that floor its own hint goes on (lab_floor.rb).
    def self.goal(room)
      return nil if $game_switches[138]
      return $game_self_switches[[102, 56, "A"]] ? :card : :randall unless $game_switches[143]
      return :code1 unless $game_switches[CODES[1]]
      return room == :tiles ? nil : :floor unless $game_switches[146]
      [2, 3, 4].each { |n| return "code#{n}".to_sym unless $game_switches[CODES[n]] }
      :far
    end

    # What a code door leads to, said with the assist as the door is used.
    def self.leads(map, ev)
      "dh_x_lab_leads#{DOORS[map][ev.id]}".to_sym
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  lab = PokeAccess::DHShadowLab
  PokeAccess::DHWays.new(lab::ROOMS, lab::GOALS, lab::SHUT) { |room| lab.goal(room) }.declare(self)

  [99, 100, 101, 102, 103, 104, 105, 106].each do |map|
    mechanic(:state, map) do
      auto
      doors = PokeAccess::DHShadowLab::DOORS[map]
      name doors.keys, lambda { |ev| PokeAccess::DHShadowLab.door(map, ev) } if doors
      on_use doors.keys, lambda { |ev| PokeAccess::DHShadowLab.leads(map, ev) }, :assist => true if doors
      name 29, :dh_pz_lab_paper, :when => lambda { |_ev| !$game_switches[139] } if map == 103
      name 26, :dh_pz_laser, :when => lambda { |_ev| !$game_switches[142] } if map == 105
      spot :event => 42, :label => :dh_pz_lab_code2_spot, :assist => true, :when => lambda { !$game_switches[140] } if map == 104
      active { !$game_switches[138] && !PokeAccess::DHTileFloor.here? }
      info { PokeAccess::DHShadowLab.info }
    end
  end
end
