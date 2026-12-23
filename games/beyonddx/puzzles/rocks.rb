module PokeAccess
  # A room of boulders (RockRoom) as Beyond DX has them: the place to push from is listed with the way to push, and the room
  # starts again by the first way out the player can walk to.
  class BdxRocks < RockRoom
    # param exits the tile of the exit each of the room's ways out leads to, as [[x, y], ...], where it is not the same
    def initialize(room, exits = nil, open = nil, &test)
      super(room, open, lambda { again }, &test)
      @out = room[:out]
      @exits = exits || @out
    end

    def spot
      super.merge!(:label => lambda { [:bdx_push_spot, { :dir => PokeAccess::Puzzles.face_name(asked.dir) }] })
    end

    private

    # The push the hint asks for, or nil.
    def asked; (a = @room.answer) && a.push; end

    # The floor is read before the test is asked, which may go by the ground at hand.
    def live?; PokeAccess::Puzzles.assist? && !@room.ready? ? @live = false : super; end

    def again
      ground = @room.ground([$game_player.x, $game_player.y])
      x, y = @exits[@out.index { |tile| ground[tile] } || 0]
      [:ins_o2_tower_again, { :x => x, :y => y }]
    end
  end
end
