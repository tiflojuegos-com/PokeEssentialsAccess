module PokeAccess
  # Insurgence's secret bases (173_Secret_Base_Code.rb): each thing the player buys and places takes one of the base's
  # first hundred events, which hold no commands (Game_Event#start runs runSBEvent for them), and $game_variables[78]
  # says what each holds. Named by the game's own name for it; an event nothing was placed on is left out.
  module InsurgenceSecretBase
    # The variable with the base's things, and the switch on in the player's own base.
    THINGS = 78
    OWN = 47
    # The events things are placed on.
    SLOTS = 1..100
    # The game's kinds of thing: who works in the base, decoration, and floor tiles that move whoever steps on them.
    PEOPLE = 0
    KINDS = [PEOPLE, 1, 2]
    # A reward the game's lists leave out.
    TROPHY = "Nuzlocke Trophy"
    # The way each floor tile sends whoever steps on it, until something stops them, and the tiles that trade places
    # with the first other one of their connection (runSBEvent).
    SLIDES = { "Movement Tile (Up)" => 8, "Movement Tile (Down)" => 2, "Movement Tile (Left)" => 4,
               "Movement Tile (Right)" => 6 }
    TELEPORTER = /\ATeleporter \(\d\)\z/

    # Whether an event is one of a base's places.
    def self.slot?(ev)
      SLOTS.include?(ev.id) && here?
    end

    # What a place holds, as [name, kind], or nil for an empty one: its number is kept in another column in someone
    # else's base.
    def self.held(ev)
      row = ($game_variables[THINGS] || [])[ev.id]
      return nil unless row.is_a?(Array)
      catalog[$game_switches[OWN] ? row[1] : row[2]]
    end

    # The event and name of the floor tile on (x, y) that moves whoever steps on it, or nil.
    def self.mover_at(x, y)
      PokeAccess::World::Events.anchored(x, y).each do |r|
        next unless SLOTS.include?(r.id) && (thing = held($game_map.events[r.id]))
        return [r.id, thing[0]] if SLIDES.key?(thing[0]) || thing[0] =~ TELEPORTER
      end
      nil
    end

    # Where a step arriving on (x, y) ends, as [x, y]: along each movement tile until something stops the player and on
    # from the tile there, and at a teleporter's other end; nil off those tiles, false where they never let go.
    def self.carry(x, y)
      mover = mover_at(x, y)
      return nil unless mover
      hops = 0
      while mover
        hops += 1
        return false if hops > PokeAccess::Routes::Moves::ARRIVAL_CAP
        d = SLIDES[mover[1]]
        return other_end(mover) || [x, y] unless d
        nx, ny = slide(x, y, d)
        break if nx == x && ny == y
        x, y = nx, ny
        mover = mover_at(x, y)
      end
      [x, y]
    end

    # The last tile a step going d from (x, y) gets to before something stops it.
    def self.slide(x, y, d)
      dd = PokeAccess::DIR_DELTA[d]
      while PokeAccess::World::Probe.step?(x, y, d)
        x += dd[0]
        y += dd[1]
      end
      [x, y]
    end

    # The place of the first other teleporter of a mover's connection, or nil when it is the only one.
    def self.other_end(mover)
      id = SLOTS.find { |i| i != mover[0] && (ev = $game_map.events[i]) && (thing = held(ev)) && thing[0] == mover[1] }
      ev = id && $game_map.events[id]
      ev && [ev.x, ev.y]
    end

    # Whether the player is in a secret base.
    def self.here?
      Kernel.getAllSBMaps.include?($game_map.map_id)
    end

    # Every thing the game sells, as number => [name, kind].
    def self.catalog
      @catalog ||= KINDS.inject({ Kernel.getNumberForUpgrade(TROPHY) => [TROPHY, 1] }) do |all, kind|
        Kernel.getStringsOfType(kind).each { |name| all[Kernel.getNumberForUpgrade(name)] = [name, kind] }
        all
      end
    end
  end
end

PokeAccess::Game.define("insurgence") do
  base = PokeAccess::InsurgenceSecretBase
  event_name { |ev| base.slot?(ev) && (thing = base.held(ev)) ? thing[0] : nil }
  event_category(:people) { |ev| base.slot?(ev) && (thing = base.held(ev)) && thing[1] == base::PEOPLE }
  event_category(:objects) { |ev| base.slot?(ev) && (thing = base.held(ev)) && thing[1] != base::PEOPLE }
  event_hidden { |ev| base.slot?(ev) && base.held(ev).nil? }
  terrain_rule(:maps => lambda { Kernel.getAllSBMaps }) { |x, y, _d| base.carry(x, y) }
end
