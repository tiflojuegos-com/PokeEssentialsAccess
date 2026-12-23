# The rooms of a puzzle that runs over several maps (the Alhambra, Team Talante's base, Hilario's lab): with the puzzle
# assist, the goal as things stand and, listed as the right way, what leads on toward it from the room the player is in.
module PokeAccess
  module IberiaRooms
    # Declares a map's rooms in its mechanic (dsl). rooms: rows of a box in map tiles (nil for the rest of the map) and, goal by
    # goal, the events that lead on from it (nil where the goal is never sought from there); hints: each goal's line; goal: a
    # lambda answering which one is sought now, nil for none.
    def self.declare(dsl, rooms, hints, goal)
      rooms.each do |box, *ways|
        inside = box ? dsl.at(*box) : lambda { true }
        ways.each_with_index do |events, i|
          next if events.nil?
          dsl.phase lambda { PokeAccess::Puzzles.assist? && goal.call == i && inside.call }, :quiet => true,
                    :hint => lambda { line(hints[i]) }, :hidden => dsl.right_way(*events)
        end
      end
    end

    # A goal's line, and where the way on is listed.
    def self.line(hint)
      PokeAccess.sentences([PokeAccess::I18n.t(hint), PokeAccess::I18n.t(:puzzle_right_way_hint)])
    end
  end
end
