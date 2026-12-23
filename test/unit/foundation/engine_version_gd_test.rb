# Engine.version on a GameData game: the version constant it has, else the one its battle scene's name dates it to.
class EngineVersionGdTest < PokeAccessTest
  Engine = PokeAccess::Engine

  test "reads the version a GameData game declares, else dates it by its battle scene, renamed in Essentials 20" do
    assert_equal 21.1, version(:Essentials => Module.new { const_set(:VERSION, "21.1") })
    renamed = Module.new { const_set(:Scene, Class.new) }
    assert_equal [20.0, 19.0], [version(:Battle => renamed), version(:PokeBattle_Scene => Class.new)]
  end

  private

  # The version read with no constant of these names but the given ones; the engine's own come back after.
  def version(consts)
    names = [:Essentials, :ESSENTIALS_VERSION, :Battle, :PokeBattle_Scene]
    saved = {}
    names.each { |n| saved[n] = Object.send(:remove_const, n) if Object.const_defined?(n, false) }
    consts.each { |n, value| Object.const_set(n, value) }
    was = Engine.instance_variable_get(:@version)
    Engine.instance_variable_set(:@version, nil)
    Engine.version
  ensure
    Engine.instance_variable_set(:@version, was)
    names.each { |n| Object.send(:remove_const, n) if Object.const_defined?(n, false) }
    saved.each { |n, value| Object.const_set(n, value) }
  end
end
