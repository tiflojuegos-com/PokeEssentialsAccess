# Revival's counters (games/revival/counters.rb), with the profile loaded whole in a process of its own: the nurse a
# sighted player sees behind the counter does nothing, and the unseen event on the counter in front of her answers as
# "Enfermera Joy" (Revival 36:2 and 36:7); she is named for it, and one with such an event beside her but no counter
# between keeps her own name.
class RevivalCountersGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    # An event a sighted player may not see: its page's opacity.
    class CounterEvent < TestGameEvent
      attr_accessor :opacity
      def initialize(opts = {})
        super
        @opacity = opts.fetch(:opacity, 255)
      end
    end

    def counter_event(id, x, y, name, sprite, list, opacity = 255)
      page = TestPage.new(:trigger => 0, :sprite => sprite, :list => list + [TestCmd.new(0, [])])
      ev = CounterEvent.new(:id => id, :x => x, :y => y, :name => name, :pages => [page], :opacity => opacity)
      $game_map.events[id] = ev
      World.next_frame
      ev
    end
  RUBY

  PLAY = <<-'RUBY'
    $game_map.define_singleton_method(:counter?) { |x, y| [x, y] == [7, 6] }
    nurse = counter_event(2, 7, 5, "enf", "enfermerajoy", [])
    counter_event(7, 7, 6, "EV007", "ABOMASNOW",
                  [TestCmd.new(101, ["<b>Enfermera Joy:</b> ¡Bienvenido al Centro Pokémon!"])], 0)
    lone = counter_event(3, 3, 3, "Marisol", "cocinerojohto", [])
    counter_event(8, 3, 4, "EV008", "ABOMASNOW", [TestCmd.new(101, ["<b>Enfermera Joy:</b> Hola."])], 0)
    probe(:names) { [nurse, lone].map { |ev| PokeAccess::Locator.target_name(ev) } }
  RUBY

  profile("revival", WORLD, PLAY, "gamedata")

  test "the nurse behind the counter is named for the unseen event on it; one with no counter keeps her own name" do
    assert_equal ["Enfermera Joy", "Marisol"], played(:names)
  end
end
