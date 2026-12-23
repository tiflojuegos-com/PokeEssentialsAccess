# A place of several rooms and maps, with the assist a step at a time: the info key and the arrival on each map say what comes
# next, and what leads to it from the player's room, a door or the thing itself, is listed as the right way.
module PokeAccess
  class DHWays
    # param rooms the rooms, as [name, map, box, doors]: the box [x0, x1, y0, y1] of its tiles (nil for all the map, the rows
    #   left out for any), the first that holds the player being theirs, and its doors, as {event => room}
    # param goals what there is to do, as {name => [room, event, label, onto]}, the event nil where walking in does it and
    #   onto true for one that runs as it is stepped on
    # param shut the doors that wait for something, as {[room, event] => what}: a switch, or a test
    # param goal the name of what comes next, given the player's room, or nil with nothing to say
    def initialize(rooms, goals, shut = {}, &goal)
      @rooms = rooms
      @goals = goals
      @shut = shut
      @goal = goal
      @leads = {}
    end

    # The event to go to now, with the assist: the goal's in its room, else the door toward it; nil for none. Worked out
    # once a map frame, which asks for every door of the map.
    def step
      frame = PokeAccess::Frame
      return step_now unless frame.running?
      key = [frame.serial, frame.pulses]
      @step = [key, step_now] unless @step && @step[0] == key
      @step[1]
    end

    # What comes next in words, and where its step is listed.
    def hint
      PokeAccess.sentences([PokeAccess::Puzzles.label_of(@goals[goal][2]), PokeAccess::I18n.t(:puzzle_right_way_hint)])
    end

    # Declares the steps on every map of the place, in the profile's definition given.
    # param bare the maps whose mechanisms the core is not to find by itself (mechanic's auto)
    def declare(game, bare = [])
      ways = self
      @rooms.map { |row| row[1] }.uniq.each do |map|
        game.mechanic(:state, map, :part => :way) do
          auto unless bare.include?(map)
          ways.events(map).each do |ev|
            shown = if ways.floor?(map, ev)
                      { :spots => [{ :event => ev, :label => :puzzle_right_way, :assist => true, :onto => true }] }
                    else
                      { :hidden => right_way(ev) }
                    end
            phase lambda { ways.step == ev }, { :quiet => true, :hint => lambda { ways.hint } }.merge!(shown)
          end
        end
      end
    end

    # The events of a map a step can be: its rooms' doors and the goals in them.
    def events(map)
      rooms = @rooms.select { |row| row[1] == map }
      doors = rooms.map { |row| row[3].keys }
      doors.push(goals_on(map).map { |goal| goal[1] }).flatten.compact.uniq.sort
    end

    # Whether an event of a map is a goal that runs as it is stepped on.
    def floor?(map, ev); goals_on(map).any? { |goal| goal[1] == ev && goal[3] }; end

    private

    def step_now
      name = PokeAccess::Puzzles.assist? ? goal : nil
      return nil unless name
      to, event = @goals[name]
      room == to ? event : leads(to)[room]
    end

    # The room the player stands in, or nil out of them all.
    def room
      x = $game_player.x
      y = $game_player.y
      row = @rooms.find { |_name, map, box, _doors| map == $game_map.map_id && (box.nil? || within?(box, x, y)) }
      row && row[0]
    end

    def goals_on(map)
      @goals.values.select { |goal| @rooms.any? { |row| row[0] == goal[0] && row[1] == map } }
    end

    def goal; (here = room) && @goal.call(here); end

    def within?(box, x, y)
      x >= box[0] && x <= box[1] && (box[2].nil? || (y >= box[2] && y <= box[3]))
    end

    # The door of each room on the way to another through the fewest, as {room => event}, by the doors open now.
    def leads(to)
      open = @shut.keys.select { |door| (wait = @shut[door]).respond_to?(:call) ? wait.call : $game_switches[wait] }
      @leads[[to, open]] ||= begin
        out = { to => nil }
        reached = [to]
        until reached.empty?
          near = reached.shift
          @rooms.each do |name, _map, _box, doors|
            next if out.include?(name)
            door = doors.keys.sort.find { |ev| doors[ev] == near && (@shut[[name, ev]].nil? || open.include?([name, ev])) }
            next unless door
            out[name] = door
            reached.push(name)
          end
        end
        out
      end
    end
  end
end
