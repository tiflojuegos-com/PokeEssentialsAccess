# Revival's scenes that begin as the player steps on an unseen event and move them on the same map to stage it: each
# turns on the game's scene switch ("NOTURBO", which stops the speed key) before it moves anyone. They are scene
# triggers, no ways out: core's own walk stops at the move, ahead of what the scene says. One that goes on to another
# map stays a way out: the three there are lie across the only way on, which the map draws (the plank stairs up to the
# big room of map 107, the gap in the city wall of map 126, the walled avenue of map 127).
module PokeAccess
  module RevivalScenes
    # The switch a scene keeps on while it runs.
    RUNNING = 119
    SWITCHES = 121
    TRANSFER = 201

    # Whether an event is such a scene, kept per page.
    def self.staged?(ev)
      PokeAccess::Locator.verdict(ev, :rv_staged) { staging?(PokeAccess.ivar(ev, :@list)) }
    end

    # How the engine starts such a scene from an event's record, as SceneTriggers.inspect_record answers it, or nil.
    def self.trigger(r)
      return nil unless r.page && (r.trigger == 1 || r.trigger == 2)
      return nil if PokeAccess::World::Events.visible?(r) || !staged?(r.ev)
      PokeAccess::Routes::Effects.fires_on_arrival?(r.ev) ? :onto : :touch
    end

    # Whether a page's list turns the scene switch on ahead of its first transfer and keeps the player on this map.
    def self.staging?(list)
      return false unless list.is_a?(Array)
      moves = list.select { |c| c.code == TRANSFER }
      return false if moves.empty? || !moves.all? { |c| c.parameters[0] == 0 && c.parameters[1] == $game_map.map_id }
      list[0...list.index(moves[0])].any? { |c| turns_on?(c) }
    end

    # Whether a command turns the scene switch on (Control Switches: the first, the last, 0 for on).
    def self.turns_on?(cmd)
      return false unless cmd.code == SWITCHES
      first, last, value = cmd.parameters
      value == 0 && first <= RUNNING && last >= RUNNING
    end
  end
end

PokeAccess::Game.define("revival") do
  override("PokeAccess::Locator", :transfer_event?) do |_locator, original, args|
    original.call && !PokeAccess::RevivalScenes.staged?(args[0])
  end

  override("PokeAccess::SceneTriggers", :inspect_record) do |_triggers, original, args|
    original.call || PokeAccess::RevivalScenes.trigger(args[0])
  end
end
