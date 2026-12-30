# Every method the mod hooks by name is one some class of a surveyed game (arity_census.txt) or of a reference copy
# (reference_census.txt) has, whatever class it is hooked on there: a misspelt one binds nothing. The ones the censuses
# cannot see are listed with where they are.
require File.expand_path("reader_sites", File.dirname(__FILE__))
require File.expand_path("pending_names", File.dirname(__FILE__))

class HookedMethodsTest < PokeAccessTest
  DIR = File.dirname(__FILE__)
  KNOWN = {
    "EAMSprite#fade" => "Xenoverse, EAM_Sprite.rb",
    "FameChecker::RuntimeHandler#messageDisplay" => "Ashen Frost, Fame Checker/init.rb",
    "PokeBattle_Scene#tkShowFloatingText" => "Vitro, Floating Text.rb",
    "PokemonSummary_Scene#iv" => "no hook: the kind beside pbDisplayIVRating in plugins/bw_summary.rb",
    "PokemonTrainerCardSceneGBC#changeIndexParty" => "Rejuvenation, RejuvCustomScripts.rb",
    "PokemonTrainerCardSceneGBC#drawSummaryHeader" => "Rejuvenation, RejuvCustomScripts.rb",
    "ScreenChooseFileSave#movePanel" => "Fire Ash, Multiple save (v.19), Multiple_save_file.rb",
    "TrainerAbility#pbLevelUpLvlUpdate" => "Dark Horizon, TrainerAbilities_LevelUp.rb",
    "TrainerAbility#pbLevelUpSelection" => "Dark Horizon, TrainerAbilities_LevelUp.rb",
    "TrainerAbility#pbLevelUpUpdate" => "Dark Horizon, TrainerAbilities_LevelUp.rb",
    "TrainerAbility#pbTrainerAbilityChoiceUpdateLevelUp" => "Dark Horizon, TrainerAbilities_LevelUp.rb",
    "UI::MiningGameCursor#set_position" => "Essentials 22",
    "UI::MiningGameCursor#set_tool" => "Essentials 22",
    "UI::SlotMachine#change_score" => "Essentials 22",
    "UI::SlotMachine#start_spinning" => "Essentials 22",
    "UI::SlotMachineReel#stop_spinning" => "Essentials 22",
    "UI::TownMapVisuals#draw_input_icon" => "Essentials 22"
  }.freeze

  test "every method hooked is one some source defines, or is listed with where it is" do
    pairs = ReaderSites.hooked_pairs
    assert_operator pairs.length, :>, 1_500, "the scan found the hooked methods"
    left = strange(pairs, defined, KNOWN).reject { |line| PendingNames.include?(:hook, line[/\A\S+/]) }
    assert_equal [], left, "nor listed in test/static/pending.txt"
  end

  test "keeps no entry for a method that is no longer hooked or that a census has by now" do
    assert_equal [], KNOWN.keys - strange(ReaderSites.hooked_pairs, defined, {}).map { |line| line[/\A\S+/] }
  end

  test "reports a misspelt method with the file that hooks it, and takes one another class has" do
    pairs = { "A_Scene#pbStartScen" => ["games/x/a.rb"], "A_Scene#pbEndScene" => ["games/x/a.rb"], "B#odd" => ["core/b.rb"] }
    assert_equal ["A_Scene#pbStartScen (games/x/a.rb)"], strange(pairs, { "pbEndScene" => true }, { "B#odd" => "there" })
  end

  private

  # The names of the methods the censuses list, on any class.
  def defined
    arity = File.readlines(File.join(DIR, "arity_census.txt"), :encoding => "UTF-8").map { |l| l[/\A\S+#(\S+) = /, 1] }
    reference = File.readlines(File.join(DIR, "reference_census.txt"), :encoding => "UTF-8").map { |l| l[/\Amethod:\S+#(\S+) = /, 1] }
    (arity + reference).compact.to_h { |name| [name, true] }
  end

  def strange(pairs, names, known)
    pairs.reject { |pair, _| names[pair[/#(.*)/, 1]] || known.key?(pair) }.map { |pair, sites| "#{pair} (#{[sites].flatten.first})" }.sort
  end
end
