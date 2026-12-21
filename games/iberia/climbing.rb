# Iberia's rock walls, sprite-less events on sixteen maps fired facing them: a first page says the wall could be
# climbed, one on switch 176 (set as Torrente hands over the Equipo de Escalada) asks for Barcelona's badge, and one on
# 176 and 155 (the fourth badge, the Medalla Seny) offers the gear and jumps the player across with Through on. Core
# takes that last page as an action press; before it, the assisted route takes the wall as a gate that asks for what
# is missing, landing where the climbing page's jumps would.
module PokeAccess
  module IberiaClimbing
    MAPS = [4, 9, 32, 37, 39, 97, 111, 135, 160, 212, 237, 239, 241, 255, 260, 262]
    ASK = /Equipo de Escalada\?/
    GEAR_SWITCH = 176
    BADGE_SWITCH = 155
    GEAR = :Escalada
    BADGE = "Medalla Seny"

    # The map's walls by tile key, each [event, the [dx, dy] its climb moves the player]; kept until the events change.
    def self.walls
      gen = (PokeAccess::World::Events.gen rescue 0)
      mid = ($game_map.map_id rescue 0)
      return @walls if @walls && @mid == mid && @gen == gen
      @mid = mid
      @gen = gen
      @walls = {}
      ($game_map.events rescue {}).each_value do |ev|
        jump = climb_of(ev)
        @walls[PokeAccess::Routes.pkey(ev.x, ev.y)] = [ev, jump] if jump
      end
      @walls
    end

    # True if (x,y) holds a wall.
    def self.at?(x, y); walls.key?(PokeAccess::Routes.pkey(x, y)); end

    # The sum of the jumps the event's climbing page makes the player take, or nil for an event that is no wall.
    def self.climb_of(ev)
      pages = (PokeAccess.ivar(ev, :@event).pages rescue nil)
      return nil unless pages.is_a?(Array)
      page = pages.find { |p| p.list.is_a?(Array) && p.list.any? { |c| c.code == 101 && c.parameters[0].to_s =~ ASK } }
      return nil if page.nil?
      jumps = []
      page.list.each do |c|
        next unless c.code == 209 && c.parameters[0] == -1
        c.parameters[1].list.each { |m| jumps.push(m.parameters) if m.code == 14 }
      end
      dx = jumps.inject(0) { |sum, j| sum + j[0] }
      dy = jumps.inject(0) { |sum, j| sum + j[1] }
      dx == 0 && dy == 0 ? nil : [dx, dy]
    end

    # True once the game's climbing page is live: the gear given and the badge won.
    def self.ready?
      $game_switches[GEAR_SWITCH] && $game_switches[BADGE_SWITCH] ? true : false
    end

    # The assisted step past the wall in front of (x,y) facing dir ([dx, dy, d]), the way its jumps go, as a gate on the
    # gear and the badge; nil once the climbing page is live (core's action press) or off a wall.
    def self.step(x, y, dir, lvl)
      return nil if ready?
      wall = walls[PokeAccess::Routes.pkey(x + dir[0], y + dir[1])]
      return nil if wall.nil?
      jump = wall[1]
      return nil unless [jump[0] <=> 0, jump[1] <=> 0] == [dir[0], dir[1]]
      l = PokeAccess::World::Probe.landing(x + jump[0], y + jump[1])
      return nil if l.nil?
      ev = wall[0]
      gate = { :kind => :field, :label => :ib_climb_wall, :item => GEAR, :ev => ev, :x => ev.x, :y => ev.y }
      PokeAccess::Routes::Moves::Step.new(l[0], l[1], lvl, 1, gate)
    end

    # True for a gate of a wall.
    def self.gate?(gate); gate.is_a?(Hash) && gate[:label] == :ib_climb_wall; end

    # What the wall still asks for, as the game names it: the gear unless given, the badge unless won.
    def self.clearer
      parts = []
      parts.push(PokeAccess::FieldMoves.item_name(GEAR)) unless $game_switches[GEAR_SWITCH]
      parts.push(BADGE) unless $game_switches[BADGE_SWITCH]
      parts.push(PokeAccess::FieldMoves.item_name(GEAR)) if parts.empty?
      PokeAccess::FieldMoves.listed(:list_and, parts)
    end
  end
end

PokeAccess::Game.define("iberia") do
  walls = PokeAccess::IberiaClimbing
  assisted_step(:maps => walls::MAPS, :front_tiles => lambda { |x, y| walls.at?(x, y) }) do |x, y, dir, lvl|
    walls.step(x, y, dir, lvl)
  end
  override("PokeAccess::FieldMoves", :clear?) do |_m, original, args|
    walls.gate?(args[0]) ? walls.ready? : original.call
  end
  override("PokeAccess::FieldMoves", :clearer) do |_m, original, args|
    walls.gate?(args[0]) ? walls.clearer : original.call
  end
end
