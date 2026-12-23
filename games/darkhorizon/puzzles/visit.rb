module PokeAccess
  # A part of a map whose rule is said once per visit: the block tells whether the player stands in it.
  class DHVisit
    def initialize(&inside); @inside = inside; end

    # True once the player has stood in it since they came onto the map.
    def been?
      events = $game_map.events
      unless @events.equal?(events)
        @events = events
        @been = false
      end
      @been ||= @inside.call
    end
  end
end
