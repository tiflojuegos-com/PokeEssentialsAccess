# Puts a puzzle's map on for the tests of a class that lists the flags its puzzles read in SWITCHES and VARS.
module PuzzleMapHelpers
  # Puts the player on (x, y) of map with nothing placed, those flags and the assist off, and the world read afresh.
  def on_map(map, x, y)
    PokeAccess::Config.puzzle_assist = false
    World.clear_events
    $game_self_switches = {}
    self.class::SWITCHES.each { |s| $game_switches[s] = false }
    self.class::VARS.each { |v| $game_variables[v] = 0 }
    $game_map.map_id = map
    $game_player.x = x
    $game_player.y = y
    PokeAccess::Caches.reset_all
    PokeAccess::World::Mechanics.forget
    World.next_frame
  end

  # Places an event whose page says a text, worked by the action button unless trigger says otherwise; returns it.
  def place(id, x, y, name, trigger = 0, sprite = "")
    page = TestPage.new(:trigger => trigger, :sprite => sprite,
                        :list => [TestCmd.new(101, ["text"]), TestCmd.new(0, [])])
    ev = TestGameEvent.new(:id => id, :x => x, :y => y, :name => name, :pages => [page], :active_page => page)
    $game_map.events[id] = ev
    World.next_frame
    ev
  end
end
