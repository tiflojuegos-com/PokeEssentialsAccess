# Enhanced UI 1.1.x's IV ratings and shiny leaves (plugins/enhanced_ui_v1.rb), said where the release's settings draw them:
# Nightmare's 1.1.3 turns all four on, in letters, on the summary and in the PC panel; Keishou, Ashen Frost and
# Soulstones 2 leave them off, and their pages stay as they were.
class EnhancedUiV1RatingsGdTest < PokeAccessTest
  T = PokeAccess::I18n
  UI = PokeAccess::EnhancedUIV1
  Stat = Struct.new(:id, :name)
  STATS = [Stat.new(:HP, "PS"), Stat.new(:ATTACK, "Ataque"), Stat.new(:DEFENSE, "Defensa"),
           Stat.new(:SPECIAL_ATTACK, "At. Esp."), Stat.new(:SPECIAL_DEFENSE, "Def. Esp."), Stat.new(:SPEED, "Velocidad")].freeze
  IVS = { :HP => 31, :ATTACK => 30, :DEFENSE => 0, :SPECIAL_ATTACK => 27, :SPECIAL_DEFENSE => 20, :SPEED => 5 }.freeze
  GRADES = "PS S, Ataque A, Defensa F, At. Esp. B, Def. Esp. C, Velocidad D"
  NIGHTMARE = { :SUMMARY_IV_RATINGS => true, :STORAGE_IV_RATINGS => true, :SUMMARY_SHINY_LEAF => true,
                :STORAGE_SHINY_LEAF => true, :IV_DISPLAY_STYLE => 1 }.freeze

  test "with Nightmare's settings, the stats page ends with each stat's letter, in the release's order" do
    with_release(NIGHTMARE) do
      assert_equal stats_page(T.t(:mui_iv_ratings, :list => GRADES)), PokeAccess::SummaryGameData.stats_text(poke)
    end
  end

  test "grades each IV by the release's bands, at their edges" do
    edges = { :HP => 25, :ATTACK => 24, :DEFENSE => 17, :SPECIAL_ATTACK => 16, :SPECIAL_DEFENSE => 1, :SPEED => 30 }
    with_release(NIGHTMARE) do
      assert_equal T.t(:mui_iv_ratings, :list => "PS B, Ataque C, Defensa C, At. Esp. D, Def. Esp. D, Velocidad A"),
                   UI.iv_ratings(poke(0, edges))
    end
  end

  test "in the star style, says each IV as the star it draws, on the stats page and in the PC panel" do
    s = lambda { |n| T.t(:"mui_iv_star_#{n}") }
    stars = T.t(:mui_iv_stars, :list => "PS #{s.call(5)}, Ataque #{s.call(4)}, Defensa #{s.call(0)}, " \
                                        "At. Esp. #{s.call(3)}, Def. Esp. #{s.call(2)}, Velocidad #{s.call(1)}")
    with_release(:SUMMARY_IV_RATINGS => true, :STORAGE_IV_RATINGS => true, :IV_DISPLAY_STYLE => 0) do
      assert_equal stats_page(stars), PokeAccess::SummaryGameData.stats_text(poke), "the stats page"
      assert_equal pc_panel(stars), PokeAccess::Party.pc_details(poke), "the PC panel"
    end
  end

  test "counts the shiny leaves in the summary header, after its other icons" do
    pk = poke(3)
    pk.shiny = true
    with_release(NIGHTMARE) do
      assert_equal "#{T.t(:pk_shiny)}, #{T.t(:mui_leaves, :n => 3)}", PokeAccess::Summary.header_icons(pk)
    end
  end

  test "adds the leaves and then the letters to the PC panel, as Essentials Deluxe's patch draws them" do
    with_release(NIGHTMARE) do
      assert_equal pc_panel(T.t(:mui_leaves, :n => 3), T.t(:mui_iv_ratings, :list => GRADES)),
                   PokeAccess::Party.pc_details(poke(3))
    end
  end

  test "says six leaves as the crown, and no leaves as none" do
    { 6 => T.t(:mui_leaf_crown), 1 => T.t(:mui_leaves, :n => 1), 0 => nil }.each do |n, want|
      want.nil? ? assert_nil(UI.leaves(poke(n)), "#{n} leaves") : assert_equal(want, UI.leaves(poke(n)), "#{n} leaves")
    end
    assert_nil UI.leaves(Poke.build), "a Pokemon with no leaves to give"
  end

  test "with the settings off, as Keishou, Ashen Frost and Soulstones 2 ship them, nothing changes on any page" do
    pk = poke(3)
    with_release({}) do
      assert_equal stats_page, PokeAccess::SummaryGameData.stats_text(pk), "the stats page"
      assert_equal "", PokeAccess::Summary.header_icons(pk), "the header"
      assert_equal pc_panel, PokeAccess::Party.pc_details(pk), "the PC panel"
    end
  end

  test "a game without the release reads none of it, though its settings name the same parts on" do
    with_settings(:SUMMARY_IV_RATINGS => true, :STORAGE_SHINY_LEAF => true) do
      assert_equal [false, false], [UI.shows?(:SUMMARY_IV_RATINGS), UI.shows?(:STORAGE_SHINY_LEAF)]
    end
  end

  private

  # Chispa with IVS (or ivs) and n shiny leaves (six are the crown).
  def poke(leaves = 0, ivs = IVS)
    pk = Poke.build(:name => "Chispa", :happiness => 204, :iv => ivs.dup)
    pk.define_singleton_method(:shiny_leaf) { leaves }
    pk.define_singleton_method(:shiny_crown?) { leaves == 6 }
    pk
  end

  # The stats page of such a Pokemon, its stats and ability at Poke.build's defaults, with the given sentences between.
  def stats_page(*extras)
    stats = T.t(:sum_stats, :hp => 40, :tot => 40, :atk => 30, :def => 28, :spa => 32, :spd => 26, :spe => 35)
    (["#{T.t(:sm_stats)}. #{stats}"] + extras + [T.t(:sum_ability, :a => "Ability1")]).join(" ")
  end

  # The PC panel of such a Pokemon, its ability and no item, with the given rows after them.
  def pc_panel(*extras)
    [[T.t(:pc_ability, :a => "Ability1"), :full], [T.t(:pc_no_item), :medium]] + extras
  end

  # Runs the block as a game running the release with these settings (none else on) and the stats walkable.
  def with_release(settings)
    meta = (class << UI; self; end)
    meta.send(:alias_method, :ratings_spec_shows, :shows?)
    UI.define_singleton_method(:shows?) { |setting| settings.key?(setting) ? settings[setting] : false }
    with_stats { yield }
  ensure
    meta.send(:alias_method, :shows?, :ratings_spec_shows)
    meta.send(:remove_method, :ratings_spec_shows)
  end

  # Runs the block with these game Settings set, then puts back whatever stood there before.
  def with_settings(settings)
    saved = {}
    settings.each do |k, v|
      saved[k] = ::Settings.const_defined?(k, false) ? [::Settings.const_get(k)] : nil
      ::Settings.send(:remove_const, k) if saved[k]
      ::Settings.const_set(k, v)
    end
    yield
  ensure
    settings.each_key do |k|
      ::Settings.send(:remove_const, k) if ::Settings.const_defined?(k, false)
      ::Settings.const_set(k, saved[k][0]) if saved[k]
    end
  end

  # Runs the block with GameData::Stat.each_main walking STATS where the stubs have none, then takes it back out.
  def with_stats
    had_each = GameData::Stat.respond_to?(:each_main)
    GameData::Stat.define_singleton_method(:each_main) { |&b| STATS.each(&b) } unless had_each
    yield
  ensure
    class << GameData::Stat; remove_method :each_main; end unless had_each
  end
end
