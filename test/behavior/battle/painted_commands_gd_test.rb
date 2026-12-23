# The command buttons of the games on GameData scripts whose picture (cursor_command.png) has other words than core's: each
# button is said as it is painted, by the menu's mode. Royal's, World Frontier's and Consonancia's own words are in their
# profiles' tests, as this pass's profile declares one of them too.
class PaintedCommandsGdTest < PokeAccessTest
  # The v19-v21 CommandMenu: a button by position in a mode.
  Menu = Struct.new(:index, :mode)

  test "Anil paints Atrás for the way back to the first order, and the rest as core says them" do
    assert_equal [:bt_cmd_fight, :bt_cmd_bag, :bt_cmd_pokemon, :bb_back].map { |k| t(k) }, labels(1)
    assert_equal t(:bt_cmd_run), labels(0).last
  end

  test "Relict paints its bag as its pause ring does" do
    with_files("games/relict/key_hints.rb") { assert_equal t(:rel_radial_bag), labels(0)[1] }
  end

  private

  # The four labels of a menu in mode, by position.
  def labels(mode)
    (0..3).map { |i| PokeAccess::BattleScene.command_label(Menu.new(i, mode)) }
  end

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end
end
