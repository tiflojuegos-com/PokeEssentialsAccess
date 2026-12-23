# A screen that publishes a line for the info key says where it goes (Info.clear_text, clear_info_on, focus_reader's :close,
# set_info(nil, nil) to forget everything it left, or Info.kept to give the key back as it was), or is listed here with why it need not: a line left behind is what a screen's parent menu would then answer with.

class InfoCloseTest < PokeAccessTest
  ROOT = File.expand_path("../..", File.dirname(__FILE__))
  PUBLISHES = /Info\.set_info\(:text|\binfo_line\(/
  CLOSES = /clear_text|clear_info_on|:close\s*=>|set_info\(nil,\s*nil\)|Info\.kept/
  # Battle screens: the next menu replaces the line, and the battle's end forgets it (Info.clear_combat).
  IN_BATTLE = %w[games/rejuvenation/fight_menu.rb games/rv_common/inspect_rv.rb games/soulstones2/raid_cheer.rb games/vitro/battle_bag.rb
                 games/beyonddx/battle_bag.rb games/pokemon_z/battle_bag.rb games/uranium/battle_bag.rb
                 plugins/bes_battle_info.rb plugins/bes_move_info.rb plugins/ebdx.rb plugins/ebs_ui.rb
                 games/tectonic/battle.rb games/awakening/battle_info.rb]
  # Panels over the map with no method that closes them: the map takes the key back on its next frame (Locator.refresh_info).
  OVER_THE_MAP = %w[games/infinitefusion_hoenn/contests.rb games/infinitefusion_hoenn/starters.rb
                    games/perseida/raid.rb games/perseida/tutorials.rb games/reminiscencia/blessings.rb
                    games/reminiscencia/picker.rb
                    games/worldfrontier/pwt.rb
                    plugins/fl_wall_clock.rb]
  # Pages and rows of a stock screen, whose close core declares.
  CORE_CLOSES = %w[games/beyonddx/screens.rb games/infinitefusion_common/contest_face.rb
                   games/infinitefusion_common/option_screens.rb games/perseida/summary.rb
                   games/reminiscencia/summary_extra.rb
                   games/rv_common/dex_forms_rv.rb
                   games/rv_common/summary_rv.rb games/uranium/options.rb games/vitro/creature_mart.rb games/vitro/summary.rb
                   games/worldfrontier/shops.rb plugins/ev_allocator.rb plugins/improved_mementos.rb]
  # Layers over another plugin's screen, whose reader declares its close (encounter_list_ui's pbEndScene).
  OVER_A_READER = %w[plugins/buscasalvaje.rb]
  # Lines kept for screens the profiles choose, each of which declares the screen's close.
  FOR_A_PROFILE = %w[games/rv_common/own_voice_rv.rb]
  EXCUSED = IN_BATTLE + OVER_THE_MAP + CORE_CLOSES + OVER_A_READER + FOR_A_PROFILE

  test "every file that publishes a line says where it goes, or why it need not" do
    assert_equal [], unclosed(sources) - EXCUSED
  end

  test "excuses no file that no longer needs it" do
    assert_equal [], EXCUSED - unclosed(sources)
  end

  test "reports a file that publishes a line with nothing to forget it, and none that declares how" do
    tree = { "a.rb" => "PokeAccess::Info.set_info(:text, line)\n",
             "b.rb" => "PokeAccess::Info.set_info(:text, line)\nclear_info_on(\"X\", :dispose)\n",
             "c.rb" => "PokeAccess::Info.set_info(:text, line)\nPokeAccess::Info.clear_text\n",
             "d.rb" => "PokeAccess::Info.set_info(:text, line)\nfocus_reader(\"X\", :close => :dispose) { |i| i }\n",
             "e.rb" => "PokeAccess::Info.set_info(:map, nil)\n",
             "f.rb" => "PokeAccess::Verbosity.info_line(:quest, parts)\n",
             "g.rb" => "PokeAccess::Info.kept { PokeAccess::Info.set_info(:text, line) }\n" }
    assert_equal ["a.rb", "f.rb"], unclosed(tree)
  end

  # The source of every file of the profiles and plugins, by its path from the root.
  def sources
    out = {}
    %w[games plugins].each do |top|
      Dir.glob(File.join(ROOT, top, "**", "*.rb")).each { |f| out[f[(ROOT.length + 1)..-1]] = File.read(f) }
    end
    out
  end

  # The paths that publish a line and declare no way to forget it.
  def unclosed(tree)
    tree.select { |_path, src| src =~ PUBLISHES && src !~ CLOSES }.map { |path, _src| path }.sort
  end
end
