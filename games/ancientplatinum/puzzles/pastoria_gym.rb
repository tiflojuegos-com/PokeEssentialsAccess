# Pastoria Gym (map 163): rooms over water joined by platforms of three by three tiles, used with the action button
# standing on them. Var 102 counts the gym's trainers beaten, one each in their dialogue: Jacky and Walter in the
# entrance room, Damian, Erick and Samson past it. At 2 the platforms between the entrance and the great room appear
# (events 2 and 3), at 5 the one to Crasher Wake's room (event 4, its tiles 22 to 24 by 9 to 11), and the one back from
# his room (event 11) with it, which works when stepped on. His badge is switch 6. A sailor past the water of the great
# room is no part of it.
module PokeAccess
  module APPastoriaGym
    MAP = 163
    BADGE = 6
    BEATEN = 102
    FIRST = 2
    ALL = 5
    WAKE_PLATFORM = [22, 24, 9, 11]
    PLATFORMS = [2, 3, 4, 11]
    ENTRANCE = [9, 21, 19, 27]
    WAKE_ROOM = [19, 27, 0, 7]
    # How far from the player a tile still shows on screen, across and down.
    SIGHT = [7, 5]

    # The line for var 102 reaching value: a platform appearing where the player can see it, else nothing.
    def self.appeared(value)
      return :ap_pastoria_platform_up if value == FIRST
      value == ALL && in_sight?(WAKE_PLATFORM) ? :ap_pastoria_platform_up : nil
    end

    # True when a tile of the box x0..x1 by y0..y1 shows on screen.
    def self.in_sight?(box)
      x0, x1, y0, y1 = box
      me = $game_player
      dx = me.x < x0 ? x0 - me.x : (me.x > x1 ? me.x - x1 : 0)
      dy = me.y < y0 ? y0 - me.y : (me.y > y1 ? me.y - y1 : 0)
      dx <= SIGHT[0] && dy <= SIGHT[1]
    end

    # The trainers beaten.
    def self.beaten
      $game_variables[BEATEN].to_i
    end

    # A platform's name, with where the one it leads to is.
    def self.platform(ev)
      "#{PokeAccess::I18n.t(:ap_platform)}, #{PokeAccess::Locator.passage_name(ev)}"
    end

    # True while the puzzle assist is on and Crasher Wake is not beaten.
    def self.open?
      PokeAccess::Puzzles.assist? && !$game_switches[BADGE]
    end
  end
end

PokeAccess::Game.define("ancientplatinum") do
  gym = PokeAccess::APPastoriaGym
  mechanic(:state, gym::MAP) do
    auto
    name gym::PLATFORMS, lambda { |ev| gym.platform(ev) }, :when => lambda { |ev| ev.tile_id.to_i > 0 }
    watch :var => gym::BEATEN, :say => lambda { gym.appeared(gym.beaten) }
    count :ap_trainers_beaten, :var => gym::BEATEN, :of => gym::ALL, :assist => true
    phase lambda { gym.open? && gym.beaten < gym::FIRST }, :quiet => true, :hint => :ap_pastoria_hint_first
    entrance = at(*gym::ENTRANCE)
    wake_room = at(*gym::WAKE_ROOM)
    phase lambda { gym.open? && entrance.call }, :quiet => true, :hint => :ap_pastoria_hint_cross, :hidden => right_way(2)
    phase lambda { gym.open? && gym.beaten < gym::ALL }, :quiet => true, :hint => :ap_pastoria_hint_rest
    phase lambda { gym.open? && !wake_room.call }, :quiet => true, :hint => :ap_pastoria_hint_wake, :hidden => right_way(4)
    arrival_hint :ap_pastoria_rule
    solved { $game_switches[gym::BADGE] }
  end
end
