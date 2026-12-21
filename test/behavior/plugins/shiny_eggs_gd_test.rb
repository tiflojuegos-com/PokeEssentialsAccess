# Shiny Egg Icons (plugins/shiny_eggs.rb): a shiny egg's icons are tinted blue, so wherever core names an egg (the
# party, the box, the bag's party column, the load screen's team and the glance at a party member) it says the egg is
# shiny; a plain egg stays a bare egg.
class ShinyEggsGdTest < PokeAccessTest
  Egg = Struct.new(:shiny) do
    def egg?; true; end
    def shiny?; shiny; end
  end

  def setup
    super
    @made = !Object.const_defined?(:PokemonIconSprite)
    Object.const_set(:PokemonIconSprite, Class.new) if @made
    PokemonIconSprite.send(:define_method, :shinyegg_pokemon_eq) { |_pk| nil }
  end

  def teardown
    PokemonIconSprite.send(:remove_method, :shinyegg_pokemon_eq)
    Object.send(:remove_const, :PokemonIconSprite) if @made
    super
  end

  test "a shiny egg is named shiny in the party and the box, a plain one is not" do
    shiny = Egg.new(true)
    plain = Egg.new(false)
    egg = PokeAccess::I18n.t(:pty_egg)
    marked = "#{egg}, #{PokeAccess::I18n.t(:pk_shiny)}"
    party = [shiny, plain]
    assert_equal [marked, egg], [PokeAccess::Party.party_line(party, 0), PokeAccess::Party.party_line(party, 1)]
    assert_equal [marked, egg], [PokeAccess::Party.pc_line(shiny), PokeAccess::Party.pc_line(plain)]
  end

  test "a shiny egg is named shiny on the load screen's team and in the glance at a party member" do
    egg = PokeAccess::I18n.t(:pty_egg)
    marked = "#{egg}, #{PokeAccess::I18n.t(:pk_shiny)}"
    assert_equal PokeAccess::I18n.t(:load_party, :list => "#{marked}, #{egg}"),
                 PokeAccess::LoadPanel.team_line([Egg.new(true), Egg.new(false)])
    assert_equal [marked, egg], [PokeAccess::Info.pokemon_info(Egg.new(true)), PokeAccess::Info.pokemon_info(Egg.new(false))]
  end

  test "without the addon's tint a shiny egg is a bare egg" do
    PokemonIconSprite.send(:remove_method, :shinyegg_pokemon_eq)
    assert_equal PokeAccess::I18n.t(:pty_egg), PokeAccess::Party.pc_line(Egg.new(true))
  ensure
    PokemonIconSprite.send(:define_method, :shinyegg_pokemon_eq) { |_pk| nil }
  end
end
