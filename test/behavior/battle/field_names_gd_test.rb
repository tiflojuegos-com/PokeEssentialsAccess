# Battle.weather_name and Battle.terrain_name on the GameData era: hail is snow where the Gen 9 Pack's setting makes it so,
# and a weather or terrain a game adds is said by the game's own name.
class FieldNamesGdTest < PokeAccessTest
  # A GameData kind with the names given by id.
  Entry = Struct.new(:name)

  test "hail is snow only where the Gen 9 Pack turns it into snow" do
    { nil => :w_hail, 0 => :w_hail, 1 => :w_snow, 2 => :w_hail }.each do |type, key|
      with_hail_type(type) { assert_equal t(key), PokeAccess::Battle.weather_name(:Hail), "for #{type.inspect}" }
    end
  end

  test "a snowstorm is snow, and fog has its word in battle too" do
    assert_equal [t(:w_snow), t(:w_fog)], [:Snowstorm, :Fog].map { |id| PokeAccess::Battle.weather_name(id) }
  end

  test "a weather and a terrain of the game's own are said by its names" do
    with_kind(:BattleWeather, :Moonglow => "Moonglow Haze") do
      assert_equal ["Moonglow Haze", nil, nil], [:Moonglow, :Unknown, :None].map { |id| PokeAccess::Battle.weather_name(id) }
    end
    with_kind(:BattleTerrain, :Midnight => "Midnight", :Electric => "Electric") do
      assert_equal [t(:bt_field_effect, :f => "Midnight"), t(:bt_electric), nil, nil],
                   [:Midnight, :Electric, :Unknown, :None].map { |id| PokeAccess::Battle.terrain_name(id) }
    end
  end

  private

  def t(key, vars = {}); PokeAccess::I18n.t(key, vars); end

  # The block's value with Settings::HAIL_WEATHER_TYPE at type, or without it for nil.
  def with_hail_type(type)
    made = !Object.const_defined?(:Settings)
    Object.const_set(:Settings, Module.new) if made
    Settings.const_set(:HAIL_WEATHER_TYPE, type) if type
    yield
  ensure
    Settings.send(:remove_const, :HAIL_WEATHER_TYPE) if type
    Object.send(:remove_const, :Settings) if made
  end

  # The block's value with GameData's kind answering names by id, raising for any other.
  def with_kind(kind, names)
    was = GameData.const_defined?(kind) ? GameData.send(:remove_const, kind) : nil
    data = Object.new
    data.define_singleton_method(:get) { |id| names.key?(id) ? Entry.new(names[id]) : raise("no #{id}") }
    GameData.const_set(kind, data)
    yield
  ensure
    GameData.send(:remove_const, kind)
    GameData.const_set(kind, was) if was
  end
end
