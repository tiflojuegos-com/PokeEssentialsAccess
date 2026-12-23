# Amatree's gym as a room of boulders whose walls change: one left on its own tile lights some rows of torches and puts others
# out, one taken off it turns them back, and no boulder ever crosses a row, lit or not. The way to the leader is played
# forward through all of them, boulder after boulder, in the order it is given.
module PokeAccess
  class UraniumTorches < PokeAccess::Puzzles::Boulders
    TORCH = /\AFire\z/
    # The most boulders set or taken off in a way, and the tiles looked at to take one to its tile.
    STEPS = 16
    LOOKS = 6000
    DOWN = PokeAccess::Routes::DIRS.index { |dir| dir[2] == 2 }

    # param homes [[boulder, its switch, its tile], ...], each boulder by its event
    def initialize(opts, homes)
      super(opts)
      @homes = homes
    end

    def forget
      super
      @torches = @searches = @ways = nil
    end

    # How to go on toward the leader as an order has it: [:goal, boulder, the next push toward its tile], [:off, boulder, the
    # push that takes it off] or [:open]; nil where the order does not end beside the leader. Kept for as long as the
    # boulders and the ground at hand are the same.
    # param order its name, for what is kept; the block answers, from which boulders stand on their tile ({id => true}), the
    # next one and whether it goes on its tile, or nil with none left
    def way(order)
      return nil unless settle
      @ways ||= {}
      key = [order, @state]
      @ways[key] = played { |on| yield(on) } unless @ways.key?(key)
      @ways[key]
    end

    # The push at hand that takes a boulder off its tile: down, from where one push takes it back, or else any other.
    def off(id)
      push = settle && off_now(@search, @now[0], @now[1], @ids.index(id))
      push && push_of(@now[0][push[0]], push[1], 1)
    end

    private

    # The way from the boulders as they stand, each one set or taken off with the torches of that moment.
    def played
      rocks, from = @now
      first = nil
      STEPS.times do
        on = {}
        @homes.each { |id, _sw, tile| on[id] = true if rocks[@ids.index(id)] == @floor.at(*tile) }
        search, shut = searched(on)
        search.pushes(rocks, from, 0)
        return first || [:open] if @goal.aim.keys.any? { |t| search.near?(t) }
        id, put = yield(on)
        return nil unless id
        push, rocks, from = moved(search, shut, rocks, from, @ids.index(id), put && @homes.assoc(id)[2])
        return nil unless push
        first ||= [put ? :goal : :off, id, push_of(*push)]
      end
      nil
    end

    # A boulder taken to a tile, or off its own with none: [its first push, the boulders and the player then]; nil where it
    # cannot be.
    def moved(search, shut, rocks, from, i, tile)
      return (push = off_now(search, rocks, from, i)) && rolled([rocks[i], push[1], 1], rocks) unless tile
      goal = PokeAccess::Puzzles::BoulderSearch::Roll.new(@floor, shut, @stuck, i, [[@floor.at(*tile), nil]])
      first = nil
      until (push = search.plan(goal, rocks, from, 0, LOOKS)) == :there
        return nil unless push.is_a?(Array)
        first ||= push
        _push, rocks, from = rolled(push, rocks)
      end
      [first, rocks, from]
    end

    # A push made once: [it, the boulders and the player then].
    def rolled(push, rocks)
      at = push[0] * 4 + push[1]
      [push, rocks.map { |t| t == push[0] ? @floor.rolls[at] : t }, @floor.behind[at]]
    end

    # A push of a boulder at hand, down before any other, as [its place in the list, the way].
    def off_now(search, rocks, from, i)
      search.pushes(rocks, from, 0).select { |j, _k, _from| j == i }.sort_by { |_j, k, _from| k == DOWN ? -1 : k }[0]
    end

    # The search over the floor with the torches those boulders on their tiles light, and the tiles closed then.
    def searched(on)
      @searches ||= {}
      @searches[on.keys.sort] ||= begin
        links = PokeAccess::World::Mechanics::Links
        flags = @homes.inject({}) { |out, (id, sw, _tile)| out.merge!([:switch, sw] => on[id] ? true : false) }
        shut = {}
        @shut.each_key { |t| shut[t] = true unless torches[t] }
        torches.each do |t, ev|
          page = links.live_page(ev, flags)
          shut[t] = true if page && !page.graphic.character_name.to_s.empty?
        end
        [PokeAccess::Puzzles::BoulderSearch.new(@floor, shut, @stuck, {}), shut]
      end
    end

    # The torches by the tile they stand on.
    def torches
      @torches ||= PokeAccess::World::Events.records.inject({}) do |out, r|
        t = r.name.to_s =~ TORCH ? @floor.at(r.x, r.y) : nil
        t ? out.merge!(t => r.ev) : out
      end
    end
  end
end
