# Both Infinite Fusion games' own clock (games/infinitefusion_common/game_clock.rb): the field key says its hour and the
# day of the week as the sign over the menu writes them, not the computer's time.
class IfGameClockGdTest < PokeAccessTest
  Harness.evaluate("games/infinitefusion_common/game_clock.rb")

  test "the clock's line is the game's hour and day of the week, as its sign writes them" do
    now = lambda { Time.local(2000, 1, 3, 15, 11) }
    line = GameFunctions.with(:pbGetTimeNow => now, :getDayOfTheWeekName => lambda { "Wednesday" }) do
      PokeAccess::Battle.clock_text
    end
    assert_equal "03:11 PM, Wednesday", line
  end
end
