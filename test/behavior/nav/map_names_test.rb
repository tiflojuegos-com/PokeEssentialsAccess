# On gen-6 a map is named as its sign paints it: from the game's message table, in the language chosen and with the
# player's name in it, the player's own name for the map first and the MapInfos one where the table gives none.
class MapNamesTest < PokeAccessTest
  Loc = PokeAccess::Locator
  SPANISH = { 35 => "Ciudad Cuarza", 22 => "Casa de \\PN" }
  ENGLISH = { 35 => "Quartz City", 22 => "\\PN's House" }

  test "names a map in the language the game's table is in, and by MapInfos where the table has none" do
    painted_by(SPANISH) { assert_equal ["Ciudad Cuarza", "Mapa 40"], [Loc.map_name(35), Loc.map_name(40)] }
    painted_by(ENGLISH) { assert_equal ["Quartz City", "Mapa 40"], [Loc.map_name(35), Loc.map_name(40)] }
  end

  test "says the player's name where the sign paints it, the game's text left as it was" do
    painted_by(ENGLISH) { assert_equal "#{PokeAccess::Engine.player.name}'s House", Loc.map_name(22) }
    assert_equal "\\PN's House", ENGLISH[22]
  end

  test "keeps the player's own name for a map before the sign's" do
    painted_by(ENGLISH) do
      PokeAccess::MapNames.set(35, "Mi ciudad")
      begin
        assert_equal "Mi ciudad", Loc.map_name(35)
      ensure
        PokeAccess::MapNames.delete(35)
      end
    end
  end

  test "keeps to MapInfos on an engine whose signs paint those it has loaded" do
    data = PokeAccess::Data.singleton_class
    original = PokeAccess::Data.method(:optional)
    infos = { 35 => Struct.new(:name).new("Ametrine City") }
    data.send(:define_method, :optional) { |name, *args| name == :map_infos ? infos : original.call(name, *args) }
    painted_by(ENGLISH) { assert_nil Loc.given_map_name(35) }
  ensure
    data.send(:define_method, :optional, original)
  end

  private

  # Runs the block with the game's message table naming the maps given, and the names kept from it forgotten after.
  def painted_by(names)
    MessageTypes.const_set(:MapNames, 21) unless (had = MessageTypes.const_defined?(:MapNames))
    Loc.clear_targets
    GameFunctions.with(:pbGetMessage => lambda { |type, id| type == MessageTypes::MapNames ? names[id].to_s : "" }) { yield }
  ensure
    MessageTypes.send(:remove_const, :MapNames) unless had
    Loc.clear_targets
  end
end
