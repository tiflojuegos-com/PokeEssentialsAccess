# What the Berrydex shows by pictures alone (Hero Legacy, Royal): the plant page's ideal weather, zones and soil and the
# battle page's Natural Gift type, said as lines of the page. Gamedata pass.
class BerrydexPicturesGdTest < PokeAccessTest
  Dex = PokeAccess::BerryDex

  test "the plant page's weather and zone icons are said, the unsuitable zones apart" do
    icons = %w[Graphics/UI/BerryDex/Plant\ Icons/Rain Graphics/UI/BerryDex/Plant\ Icons/ForestGrass
               Graphics/UI/BerryDex/Plant\ Icons/Cave_UNPREF Graphics/UI/BerryDex/bg]
    with_weather(:Rain => "Rain") do
      lines = Dex.picture_lines(:ORANBERRY, t(:bdx_page_plant), icons)
      assert_equal [t(:bdx_weather, :list => "Rain"), t(:bdx_zones, :list => "Forest Grass"),
                    t(:bdx_zones_bad, :list => "Cave")], lines
    end
  end

  test "the battle page's Natural Gift type is its berry's flag's, and other pages have no pictures to say" do
    get = GameData::Item.method(:get)
    GameData::Item.define_singleton_method(:get) { |_id| Struct.new(:flags).new(["Berry", "NaturalGift_POISON_80"]) }
    assert_match(/POISON/i, Dex.picture_lines(:ORANBERRY, t(:bdx_page_battle), [])[0])
    assert_equal [], Dex.picture_lines(:ORANBERRY, t(:bdx_page_info), [])
  ensure
    GameData::Item.define_singleton_method(:get, get)
  end

  private

  def with_weather(names)
    data = Class.new do
      define_singleton_method(:try_get) { |id| names.key?(id) ? Struct.new(:real_name).new(names[id]) : nil }
    end
    was = GameData.const_defined?(:Weather, false) ? GameData.const_get(:Weather) : nil
    GameData.send(:remove_const, :Weather) if was
    GameData.const_set(:Weather, data)
    yield
  ensure
    GameData.send(:remove_const, :Weather)
    GameData.const_set(:Weather, was) if was
  end

  def t(key, vars = {}); PokeAccess::I18n.t(key, vars); end
end
