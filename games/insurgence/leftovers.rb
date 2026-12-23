module PokeAccess
  # Exits and hidden grottos the mappers left behind in maps copied from another: none has a sheet, and all stand walled
  # in or out in the void around the rooms, where no way into the map leads, the game's real exits standing elsewhere.
  module InsurgenceLeftovers
    # The events left behind, by map.
    EVENTS = {
      82 => [7, 8], 120 => [4, 8], 125 => [2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16, 17, 18], 191 => [2],
      276 => [15], 287 => [48, 71, 77], 303 => [6], 383 => [1], 424 => [27], 474 => [2], 480 => [1], 499 => [1],
      520 => [1], 546 => [1], 547 => [1], 559 => [2, 4], 575 => [3], 576 => [3], 577 => [3], 641 => [8], 650 => [17],
      655 => [2], 659 => [4, 5, 8], 660 => [1], 665 => [17], 666 => [2, 3], 668 => [3], 669 => [3], 670 => [3],
      672 => [2], 681 => [2], 688 => [1, 2, 3, 4, 5], 691 => [2, 3], 703 => [2, 3], 738 => [2], 739 => [1, 2],
      740 => [1, 2, 3], 741 => [1, 2, 3], 742 => [1, 2, 3], 743 => [1, 2, 3, 4], 744 => [1, 2, 3, 4, 5], 751 => [1],
      752 => [1], 754 => [1], 757 => [1], 758 => [1], 759 => [3], 762 => [2], 768 => [1], 784 => [17], 793 => [1, 3],
      798 => [2], 805 => [3]
    }

    # Whether an event of the player's map is one of them.
    def self.include?(ev)
      ids = EVENTS[($game_map.map_id rescue 0)]
      ids && ids.include?(ev.id) ? true : false
    end
  end
end

PokeAccess::Game.define("insurgence") do
  event_hidden { |ev| PokeAccess::InsurgenceLeftovers.include?(ev) }
end
