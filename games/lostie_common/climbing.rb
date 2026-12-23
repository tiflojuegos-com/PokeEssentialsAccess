# The rock walls the climbing gear scales in Eric Lostie's games (Opalo and Iberia): sprite-less events fired facing them,
# whose climbing page offers the gear and takes the player across with Through on. Core takes that page, once live, as an
# action press; before it, the assisted route takes the wall as a gate that asks for what is missing, landing where the
# climbing page would. Each game declares its maps and what its walls ask for (declare); Pokemon Z's walls take a
# mount instead (its gogoat_walls).
module PokeAccess
  module LostieClimbing
    ASK = /Equipo de Escalada\?/
    # What a wall's live page says: that it could be climbed, that it asks for the badge or that it offers the gear, whose
    # name Iberia splits over two lines on the page that asks for the badge.
    TEXT = /pared rocosa podría escalarse|Equipo de Escalada/
    GEAR = :Escalada
    WALLS = PokeAccess::Routes::ClimbWalls.new(:lo_climb_wall, GEAR) { |ev| climb_of(ev) }

    @needs = []

    # Sets what the game's walls ask for, as [switch, what it stands for: an item symbol or the game's own words].
    def self.needs(list); @needs = list; end

    # Where the event's climbing page takes the player, as a shift, or nil for an event that is no wall.
    def self.climb_of(ev)
      pages = (PokeAccess.ivar(ev, :@event).pages rescue nil)
      return nil unless pages.is_a?(Array)
      page = pages.find { |p| offers?(p.list) }
      return nil if page.nil?
      shift = PokeAccess::Routes::ClimbWalls.shift(page.list)
      shift == [0, 0] ? nil : shift
    end

    # True for a command list that offers the gear.
    def self.offers?(list)
      list.is_a?(Array) && list.any? { |c| c.code == 101 && PokeAccess::Util.utf8(c.parameters[0].to_s) =~ ASK }
    end

    # True once the player has all the walls ask for.
    def self.ready?
      @needs.all? { |switch, _what| $game_switches[switch] }
    end

    # The assisted step past the wall in front of (x,y) facing dir ([dx, dy, d]), the way its climb goes, as a gate on what
    # it asks for; nil once its climbing page is live (core's action press) or off a wall.
    def self.step(x, y, dir, lvl)
      WALLS.step(x, y, dir, lvl) do |ev, shift|
        PokeAccess::Routes::ClimbWalls.along?(shift, dir) && !offers?(PokeAccess.ivar(ev, :@list)) ? shift : nil
      end
    end

    # True for a gate of a wall that asks for the gear: Pokemon Z's, scaled with a mount, go by the same words.
    def self.gate?(gate); gate.is_a?(Hash) && gate[:label] == :lo_climb_wall && gate[:item] == GEAR; end

    # What the walls still ask for, as the game names it, or the gear once nothing is missing.
    def self.clearer
      missing = @needs.reject { |switch, _what| $game_switches[switch] }.map { |_switch, what| what }
      missing = [GEAR] if missing.empty?
      names = missing.map { |what| what.is_a?(Symbol) ? PokeAccess::FieldMoves.item_name(what) : what }
      PokeAccess::FieldMoves.listed(:list_and, names)
    end

    # True for a sprite-less event whose live page speaks of scaling a rock wall, or a wall with no page live yet.
    def self.wall?(ev)
      return false unless ev.character_name.to_s.empty?
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) ? messages(list).any? { |m| m =~ TEXT } : !climb_of(ev).nil?
    end

    # The words of each Show Text (101) of a command list with the lines it goes on with (401), joined by one space as
    # the game's message box joins them.
    def self.messages(list)
      out = []
      list.each do |c|
        next unless [101, 401].include?(c.code)
        text = PokeAccess::Util.utf8(c.parameters[0].to_s)
        if c.code == 101 || out.empty?
          out.push(text)
        else
          out[-1] = "#{out[-1].chomp(" ")} #{text}"
        end
      end
      out
    end

    # Has the assisted routes take the walls of these maps, which ask for needs (see needs).
    def self.declare(profile, maps, list)
      needs(list)
      profile.assisted_step(:maps => maps, :front_tiles => lambda { |x, y| WALLS.at?(x, y) }) do |x, y, dir, lvl|
        step(x, y, dir, lvl)
      end
    end
  end
end

PokeAccess::Game.define("lostie_common") do
  walls = PokeAccess::LostieClimbing
  event_name { |ev| walls.wall?(ev) ? PokeAccess::I18n.t(:lo_climb_wall) : nil }
  override("PokeAccess::FieldMoves", :clear?) do |_m, original, args|
    walls.gate?(args[0]) ? walls.ready? : original.call
  end
  override("PokeAccess::FieldMoves", :clearer) do |_m, original, args|
    walls.gate?(args[0]) ? walls.clearer : original.call
  end
end
