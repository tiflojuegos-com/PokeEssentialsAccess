# The trainer line of the gen-6 player ($Trainer), whose Pokedex counts are its own, and under Reminiscencia, whose
# profile says its coins and heart scales instead of money and badges, and the play time of the games whose card counts
# it their own way; the shared cases are in trainer_line_cases.rb.
require File.expand_path("trainer_line_cases", File.dirname(__FILE__))

class TrainerLineTest < PokeAccessTest
  TrainerLineCases.define(self)

  test "a gen-6 trainer holding the Pokedex but missing either of its counts says no Pokedex" do
    { "seen" => [12, nil], "owned" => [nil, 30] }.each do |missing, dex|
      with_trainer(trainer(:dex => dex)) do
        assert_equal sentences("Rojo", money(1500), badges(4), playtime(2, 5)), PokeAccess::Info.trainer_info,
                     "no #{missing} count"
      end
    end
  end

  test "under Reminiscencia the line says its coins and heart scales in place of money and badges" do
    with_reminiscencia do
      with_bag(:COIN => 37, :HEARTSCALE => 4) do
        with_trainer(trainer) do
          assert_equal sentences("Rojo", t(:rem_coins, :n => 37), t(:rem_scales, :n => 4), playtime(2, 5)),
                       PokeAccess::Info.trainer_info
        end
      end
    end
  end

  test "the play time counts forty frames a second in the games whose card does, whatever the speed-up makes of the rate" do
    %w[insurgence sevii soulstones1].each do |game|
      with_files("games/#{game}/constants.rb") do
        at_rate(120) { with_frame_count(7500 * 40) { assert_equal 7500, PokeAccess::Util.playtime_seconds, game } }
      end
    end
  end

  test "the play time follows the frame rate in the games whose card does" do
    at_rate(120) { with_frame_count(7500 * 120) { assert_equal 7500, PokeAccess::Util.playtime_seconds } }
  end

  test "Uranium's play time is the save's own and the real time since it was loaded, and none before that" do
    with_files("games/uranium/trainer_card.rb") do
      with_clock(7500, Time.now.to_i - 600) { assert_in_delta 8100, PokeAccess::Util.playtime_seconds, 5 }
      with_clock(nil, nil) { assert_nil PokeAccess::Util.playtime_seconds }
    end
  end

  test "under Reminiscencia money is spoken as coins" do
    with_reminiscencia do
      assert_equal t(:rem_coins, :n => 1500), PokeAccess::Info.trainer_part(:money, trainer)
    end
  end

  private

  # Runs the block with the game drawing that many frames a second, its own rate put back after.
  def at_rate(rate)
    was = Graphics.method(:frame_rate)
    Graphics.define_singleton_method(:frame_rate) { rate }
    yield
  ensure
    Graphics.define_singleton_method(:frame_rate, was)
  end

  # Runs the block with the seconds Uranium's save keeps and the moment it was loaded, its own put back after.
  def with_clock(total, loaded)
    was = [$totalPlayTime, $loadTime]
    $totalPlayTime, $loadTime = total, loaded
    yield
  ensure
    $totalPlayTime, $loadTime = was
  end

  # Runs the block with Reminiscencia's constants.rb evaluated.
  def with_reminiscencia(&blk)
    with_files("games/reminiscencia/constants.rb") do
      PokeAccess::Locator.clear_verdicts
      blk.call
    end
  ensure
    PokeAccess::Locator.clear_verdicts
  end

  # Runs the block with a bag holding the given quantities, the game's bag put back after.
  def with_bag(counts)
    was = $PokemonBag
    bag = Object.new
    bag.define_singleton_method(:pbQuantity) { |item| counts[item] || 0 }
    $PokemonBag = bag
    yield
  ensure
    $PokemonBag = was
  end
end
