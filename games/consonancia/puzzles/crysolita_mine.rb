# The Crysolita Mine's lower floor (map 217), where the fuse Yakon asks for on map 216 lies (event 26): four carts that
# carry the player along their rails when used facing them, three levers that switch the rails (events 5 to 7, self
# switch A) and a floor tile (event 18, 42 to 44 by 76, on the only way to the first cart) that sends every cart home.
# With the assist, the next move from the player's ground, as TO_FUSE and BACK give it: per ground, boxes of its tiles
# and the move, taken when each cart named stands where it says with its self switches so; worked out from every state
# the carts, levers and fuse can be in, re-entering by the lift included, each move the fewest to the fuse and back.
module PokeAccess
  module CNMine
    MAP = 217
    FUSE = 26
    DONE = [216, 32, "A"]
    TO_FUSE = [
      [[[18, 36, 67, 80], [11, 17, 68, 80], [10, 10, 70, 80], [6, 9, 74, 80], [5, 5, 75, 80]], [:cart, 1, [20, 67], 8],
        [{ :ev => 1, :at => [20, 66], :on => %w[A B], :off => %w[C] }]],
      [[[18, 36, 67, 80], [11, 17, 68, 80], [10, 10, 70, 80], [6, 9, 74, 80], [5, 5, 75, 80]],
        [:lever, 5, [5, 75], 8]],
      [[[9, 41, 41, 66], [7, 8, 42, 73]], [:cart, 2, [12, 41], 6]],
      [[[10, 23, 10, 34], [8, 9, 11, 40]], [:cart, 3, [16, 14], 2],
        [{ :ev => 3, :at => [16, 15], :on => %w[A B], :off => %w[C] }]],
      [[[10, 23, 10, 34], [8, 9, 11, 40]], [:lever, 7, [11, 10], 8]],
      [[[18, 44, 35, 39]], [:cart, 2, [19, 37], 2], [{ :ev => 2, :at => [19, 38], :on => %w[A B], :off => %w[C] }]],
      [[[18, 44, 35, 39]], [:lever, 6, [19, 35], 8]],
      [[[34, 77, 5, 30], [33, 33, 6, 34], [25, 32, 7, 34], [24, 24, 10, 34]], [:fuse]],
      [[[37, 77, 67, 70], [43, 51, 71, 73], [42, 42, 72, 75], [43, 50, 74, 75]], [:cart, 1, [43, 67], 8]],
      [[[42, 77, 31, 34], [45, 77, 35, 66], [42, 44, 40, 66]], [:cart, 3, [43, 31], 8]],
      [[[42, 42, 76, 80]], [:cart, 1, [43, 67], 8]],
      [[[43, 43, 76, 76]], [:cart, 1, [43, 67], 8]],
      [[[52, 77, 71, 75], [51, 51, 74, 80], [47, 50, 76, 80], [52, 62, 76, 80], [43, 46, 77, 80]],
        [:cart, 1, [43, 67], 8]],
      [[[44, 46, 76, 76]], [:cart, 1, [43, 67], 8]],
      [[[63, 77, 76, 80]], [:cart, 4, [64, 77], 6]],
    ]
    BACK = [
      [[[18, 36, 67, 80], [11, 17, 68, 80], [10, 10, 70, 80], [6, 9, 74, 80], [5, 5, 75, 80]], [:cart, 1, [20, 67], 8],
        [{ :ev => 1, :at => [20, 66], :on => %w[A], :off => %w[B C] }]],
      [[[18, 36, 67, 80], [11, 17, 68, 80], [10, 10, 70, 80], [6, 9, 74, 80], [5, 5, 75, 80]],
        [:lever, 5, [5, 75], 8]],
      [[[9, 41, 41, 66], [7, 8, 42, 73]], [:cart, 1, [12, 51], 6]],
      [[[10, 23, 10, 34], [8, 9, 11, 40]], [:cart, 3, [16, 14], 2],
        [{ :ev => 3, :at => [16, 15], :on => %w[A B], :off => %w[C] }]],
      [[[10, 23, 10, 34], [8, 9, 11, 40]], [:lever, 7, [11, 10], 8]],
      [[[18, 44, 35, 39]], [:cart, 2, [19, 37], 2]],
      [[[34, 77, 5, 30], [33, 33, 6, 34], [25, 32, 7, 34], [24, 24, 10, 34]], [:cart, 4, [49, 9], 6]],
      [[[37, 77, 67, 70], [43, 51, 71, 73], [42, 42, 72, 75], [43, 50, 74, 75]], [:lift]],
      [[[42, 77, 31, 34], [45, 77, 35, 66], [42, 44, 40, 66]], [:cart, 3, [43, 31], 8]],
      [[[42, 42, 76, 80]], [:lift]],
      [[[43, 43, 76, 76]], [:lift]],
      [[[52, 77, 71, 75], [51, 51, 74, 80], [47, 50, 76, 80], [52, 62, 76, 80], [43, 46, 77, 80]], [:lift]],
      [[[44, 46, 76, 76]], [:lift]],
      [[[63, 77, 76, 80]], [:lift]],
    ]

    # True when an event of the mine stands where condition c says, with its self switches on and off as listed.
    def self.holds?(c)
      ev = $game_map.events[c[:ev]]
      return false unless ev
      return false if c[:at] && [ev.x, ev.y] != c[:at]
      on = (c[:on] || []).all? { |l| $game_self_switches[[MAP, c[:ev], l]] }
      on && (c[:off] || []).all? { |l| !$game_self_switches[[MAP, c[:ev], l]] }
    end

    # The next move from the player's tile, toward the fuse or, once it is taken, back to the lift; nil off the plan.
    def self.move
      list = $game_self_switches[[MAP, FUSE, "A"]] ? BACK : TO_FUSE
      x = $game_player.x
      y = $game_player.y
      list.each do |boxes, act, conds|
        next unless boxes.any? { |b| x >= b[0] && x <= b[1] && y >= b[2] && y <= b[3] }
        return act if (conds || []).all? { |c| holds?(c) }
      end
      nil
    end

    # The next move as one word: cart, lever and its event (lever5), fuse or lift.
    def self.key
      act = move
      return nil unless act
      act[0] == :lever ? "lever#{act[1]}" : act[0].to_s
    end

    # The tile to board the next cart from, while the next move is one.
    def self.board_tile
      act = move
      act && act[0] == :cart ? act[2] : nil
    end

    # True while the assist is on, Yakon has no fuse yet and the next move is k.
    def self.now?(k)
      PokeAccess::Puzzles.assist? && !$game_self_switches[DONE] && key == k
    end

    # The assist's line for the next move.
    def self.hint
      act = move
      return nil unless act
      case act[0]
      when :cart then [:cons_mine_cart, { :dir => PokeAccess::Puzzles.face_name(act[3]) }]
      when :lever then :cons_mine_lever
      when :fuse then [:cons_mine_fuse, { :item => PokeAccess::Data.item_name(:FUSE).to_s }]
      else :cons_mine_lift
      end
    end
  end
end

PokeAccess::Game.define("consonancia") do
  mine = PokeAccess::CNMine
  mechanic(:state, mine::MAP) do
    auto
    name [1, 2, 3, 4], :cons_mine_cart_name, :numbered => true
    spot :at => lambda { mine.board_tile }, :label => :cons_mine_board, :onto => true, :assist => true,
         :when => lambda { mine.now?("cart") }
    phase lambda { mine.now?("cart") }, :quiet => true, :hint => lambda { mine.hint }
    { "lever5" => 5, "lever6" => 6, "lever7" => 7, "fuse" => mine::FUSE, "lift" => 8 }.each do |k, id|
      phase lambda { mine.now?(k) }, :quiet => true, :hint => lambda { mine.hint }, :hidden => right_way(id)
    end
  end
end
