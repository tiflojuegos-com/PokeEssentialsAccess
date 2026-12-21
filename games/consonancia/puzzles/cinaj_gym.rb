# Cinaj City's gym (map 175): nine rooms in three rows, joined by doors whose sign the player reads before going through.
# The hall's two doors are open; in every other room the doors up stay locked until its trainer is beaten (each door's
# self switch A), and any of them leads to a room of the row above, up to Norman's room. His badge is switch 6.
module PokeAccess
  module CNCinaj
    MAP = 175
    BADGE = 6
    LEADER = 34
    # Per room: its box (x0, x1, y0, y1), its trainer (none in the hall) and its doors up.
    ROOMS = [
      [[3, 11, 40, 48], nil, [1, 3]],
      [[20, 28, 40, 48], 27, [6, 7]],
      [[37, 46, 40, 48], 28, [9, 10]],
      [[3, 11, 22, 30], 29, [11]],
      [[20, 28, 22, 30], 31, [12, 13]],
      [[37, 46, 22, 30], 32, [14]],
      [[3, 11, 5, 13], 30, [15]],
      [[37, 46, 5, 13], 33, [16]],
      [[20, 28, 5, 13], nil, []]
    ]
    DOORS = ROOMS.map { |_box, _trainer, doors| doors }.flatten

    # The room the player stands in, or nil.
    def self.room
      x = $game_player.x
      y = $game_player.y
      ROOMS.find { |r| b = r[0]; x >= b[0] && x <= b[1] && y >= b[2] && y <= b[3] }
    end

    # True while the assist is on, Norman is not beaten and the player stands in room entry r with its doors up open
    # (open true) or still locked (false).
    def self.room_now?(r, open)
      return false unless PokeAccess::Puzzles.assist? && !$game_switches[BADGE] && room == r
      (r[1].nil? || $game_self_switches[[MAP, r[2][0], "A"]] ? true : false) == open
    end

    # The words of the sign a door's page shows, the first quoted in its messages; nil with none.
    def self.sign(ev)
      @signs ||= {}
      return @signs[ev.id] if @signs.key?(ev.id)
      rev = PokeAccess.ivar(ev, :@event)
      lists = ((rev && rev.pages) || []).map { |pg| pg.list || [] }.flatten
      texts = lists.map { |c| c.code == 101 ? c.parameters[0].to_s : nil }.compact
      found = texts.map { |s| s[/"([^"]+)"/, 1] }.compact.first
      @signs[ev.id] = found
    end
  end
end

PokeAccess::Game.define("consonancia") do
  cinaj = PokeAccess::CNCinaj
  mechanic(:state, cinaj::MAP) do
    auto
    cinaj::DOORS.each do |id|
      name id, lambda { |ev| (s = cinaj.sign(ev)) ? [:cons_cinaj_door, { :sign => s }] : nil }, :when => false
    end
    cinaj::ROOMS.each do |r|
      next if r[2].empty?
      phase lambda { cinaj.room_now?(r, true) }, :quiet => true, :hint => :cons_cinaj_door_hint,
                                                 :hidden => right_way(*r[2])
      next unless r[1]
      phase lambda { cinaj.room_now?(r, false) }, :quiet => true, :hint => :cons_cinaj_trainer_hint,
                                                  :hidden => right_way(r[1])
    end
    phase lambda { PokeAccess::Puzzles.assist? && !$game_switches[cinaj::BADGE] && cinaj.room },
          :quiet => true, :hint => :cons_cinaj_leader_hint, :hidden => right_way(cinaj::LEADER)
    solved(nil, :quiet => true) { $game_switches[cinaj::BADGE] }
  end
end
