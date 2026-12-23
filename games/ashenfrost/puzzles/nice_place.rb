# Suspiciously Nice Place (map 773, Case Twenty): variable 347 counts the basement's finds, the present box behind
# boulders (EV14, pbPushThisBoulder, no field move asked; the door EV4 puts them back) and Truffles' scene (EV15,
# 44,34). At 2 Ramira's call (EV16) goes to Map557 and sets 3; the owner (EV12) is asked about the place (self switch
# A) and the box (B), setting 4.
module PokeAccess
  module AshenNicePlace
    MAP = 773
    FINDS = 347
    BOX = 14
    TRUFFLES = 15
    TRUFFLES_AT = [44, 34]
    OWNER = 12
    # The basement's first row, and the last column of its west half, whose door the east one does not share.
    BASEMENT = 29
    WEST = 35

    # The finds variable's value.
    def self.finds
      $game_variables[FINDS].to_i
    end

    # Whether an event of the house has run its page once: its self switch A.
    def self.found?(id)
      $game_self_switches[[MAP, id, "A"]] ? true : false
    end

    # The find of the half of the basement the player is in, or nil upstairs.
    def self.at_hand
      return nil if $game_player.y < BASEMENT
      $game_player.x <= WEST ? BOX : TRUFFLES
    end

    # The assist's line: how to get to the find at hand, else what is left of them and by which door, then the owner's two
    # questions.
    def self.hint
      v = finds
      return nil if v >= 4
      return :afd_nice_owner if v >= 3
      here = at_hand
      return here == BOX ? :afd_nice_box : :afd_nice_truffles if here && !found?(here)
      left = []
      left.push(PokeAccess::I18n.t(:afd_nice_item_box)) unless found?(BOX)
      left.push(PokeAccess::I18n.t(:afd_nice_item_truffles)) unless found?(TRUFFLES)
      left.empty? ? nil : [:afd_nice_left, { :list => left.join("; ") }]
    end

    # What the owner's right option sets: the place first, then the box; nil before the call or once both are asked.
    def self.question
      return nil unless finds == 3
      return { :self => "A" } unless $game_self_switches[[MAP, OWNER, "A"]]
      $game_self_switches[[MAP, OWNER, "B"]] ? nil : { :self => "B" }
    end
  end
end

PokeAccess::Game.define("ashenfrost") do
  nice = PokeAccess::AshenNicePlace
  push_script(/strengthUsed\s*=\s*true[\s\S]*pbPushThisBoulder/)

  mechanic(:state, nice::MAP, :part => :afd_nice) do
    auto
    spot :at => nice::TRUFFLES_AT, :label => :afd_nice_truffles_spot, :onto => true, :assist => true,
         :when => lambda { nice.finds < 2 && !nice.found?(nice::TRUFFLES) }
    right_choice nice::OWNER, :takes => lambda { nice.question }
    hint lambda { nice.hint }
    active { nice.finds < 4 }
    solved(nil, :quiet => true) { nice.finds >= 4 }
  end
end
