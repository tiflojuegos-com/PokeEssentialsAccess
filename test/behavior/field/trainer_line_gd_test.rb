# The trainer line with the GameData-era player ($player), and under Soulstones 2, whose card counts the frames played;
# the cases live in trainer_line_cases.rb.
require File.expand_path("trainer_line_cases", File.dirname(__FILE__))

class TrainerLineGdTest < PokeAccessTest
  TrainerLineCases.define(self)

  test "Soulstones 2's play time is its card's, the frames played and not the stats'" do
    with_files("games/soulstones2/constants.rb") do
      with_trainer(trainer, 60) do
        with_frame_count(7500 * Graphics.frame_rate) { assert_equal 7500, PokeAccess::Util.playtime_seconds }
      end
    end
  end
end
