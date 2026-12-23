# Whether a shiny Pokemon is told by its icon before Essentials 19 (Party.shiny_icon?): the game takes the shiny file of its
# species where it ships one, else the common one, and the party's panels and the load screen's team say a shiny by that. A
# panel that draws the star says it all the same (Essentials 18's, Vitro's and Xenoverse's), and the engine Reborn,
# Rejuvenation and Desolation share cuts the shiny icon out of the species' sheet.
Harness.load_common("rv_common")

class ShinyIconTest < PokeAccessTest
  T = PokeAccess::I18n
  Party = PokeAccess::Party

  # The icons a game ships: a shiny of its own for the first species and for the second's form 1, none for the third.
  SHIPPED = %w[icon001 icon001s icon002 icon002_1 icon002s_1 icon003]

  # pbPokemonIconFile and pbCheckPokemonIconFiles as Essentials 16 writes them: the first file there is, as each trait is
  # let go.
  ICON_FILE = lambda do |pk|
    form = pk.form == 0 ? "" : "_#{pk.form}"
    names = [[pk.shiny?, form], [false, form], [pk.shiny?, ""], [false, ""]].map do |shiny, look|
      sprintf("icon%03d%s%s", pk.species, shiny ? "s" : "", look)
    end
    "Graphics/Icons/#{names.find { |name| SHIPPED.include?(name) }}"
  end

  test "the party tells a shiny member whose species or form has a shiny icon, and no other" do
    with_icons do
      told = [[1, 0], [2, 1], [2, 0], [3, 0]].map { |species, form| star?(Party.member_line(shiny(species, form))) }
      assert_equal [true, true, false, false], told
    end
  end

  test "a Pokemon shiny by its own number, which no flag turns common, is told by its icon too" do
    pk = shiny(1)
    def pk.makeNotShiny; @shiny = false; end
    def pk.shiny?; true; end
    def pk.dup; copy = super; def copy.shiny?; true; end; copy; end
    with_icons { assert Party.shiny_icon?(pk) }
  end

  test "asking leaves the Pokemon shiny" do
    pk = shiny(3)
    with_icons { Party.shiny_icon?(pk) }
    assert pk.shiny?
  end

  test "the load screen's team tells the shiny ones by the same icons" do
    with_icons do
      assert_equal T.t(:load_party, :list => "Especie1 #{T.t(:pk_shiny)}, Especie3"),
                   PokeAccess::LoadPanel.team_line([shiny(1), shiny(3)], true)
    end
  end

  test "a shiny is told where the icons cannot be asked" do
    assert Party.shiny_icon?(shiny(3)), "no such function"
    GameFunctions.with(:pbPokemonIconFile => lambda { |_pk| raise ArgumentError, "no icon" }) { assert Party.shiny_icon?(shiny(3)) }
  end

  test "a panel that draws the star tells every shiny, and its load screen by the icons alone" do
    told = lambda { [Party.shiny_drawn?(shiny(3)), Party.shiny_icon?(shiny(3))] }
    with_icons do
      ["games/vitro/party.rb", "games/xenoverse/party.rb"].each do |rel|
        with_files(rel) { assert_equal [true, false], told.call, rel }
      end
      battle = Class.new { def pbSideSize(_index); 1; end }
      Harness.named(:PokeBattle_Battle => battle) { assert_equal [true, false], told.call, "Essentials 18" }
    end
  end

  test "Reborn's engine tells every shiny, its icons cut out of a sheet" do
    was = $cache
    $cache = Struct.new(:pkmn, :moves, :abil).new({}, {}, {})
    with_icons { with_files("games/rv_common/party_rv.rb") { assert star?(Party.member_line(shiny(3))) } }
  ensure
    $cache = was
  end

  private

  def with_icons(&blk); GameFunctions.with(:pbPokemonIconFile => ICON_FILE, &blk); end
  def shiny(species, form = 0); Poke.build(:name => "Tito", :species => species, :form => form, :shiny => true); end
  def star?(line); line.include?(T.t(:pk_shiny)); end
end
