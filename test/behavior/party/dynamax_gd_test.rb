# The Dynamax plugins (ZUD, the Deluxe Battle Kit's), asked in either spelling: the G-Max Factor mark in the summary
# header and the PC panel, and the Dynamax meter on the stats page, which the kit's NO_DYNAMAX switch hides.
class DynamaxGdTest < PokeAccessTest
  T = PokeAccess::I18n
  SWITCH = 498

  test "marks the G-Max Factor in the summary header, asked in either plugin's spelling" do
    { :gmaxFactor? => "ZUD", :gmax_factor? => "the kit" }.each do |meth, who|
      assert_equal T.t(:dmax_factor), PokeAccess::Summary.header_icons(answering(meth => true)), who
    end
  end

  test "puts the mark after the header's other icons" do
    pk = answering(:gmaxFactor? => true)
    pk.shiny = true
    assert_equal "#{T.t(:pk_shiny)}, #{T.t(:dmax_factor)}", PokeAccess::Summary.header_icons(pk)
  end

  test "draws no mark for a Pokemon without the factor" do
    [answering(:gmax_factor? => false), answering(:gmaxFactor? => false), answering({})].each_with_index do |pk, i|
      assert_equal "", PokeAccess::Summary.header_icons(pk), "case #{i}"
    end
  end

  test "says the Dynamax meter after the stats, asked in either plugin's spelling" do
    zud = answering(:dynamaxAble? => true, :dynamax_lvl => 7)
    kit = answering(:dynamax_able? => true, :dynamax_lvl => 3)
    assert_equal stats_page(T.t(:dmax_level, :n => 7)), PokeAccess::SummaryGameData.stats_text(zud), "ZUD"
    assert_equal stats_page(T.t(:dmax_level, :n => 3)), PokeAccess::SummaryGameData.stats_text(kit), "the kit"
  end

  test "draws no meter for a Pokemon that cannot Dynamax" do
    [answering(:dynamaxAble? => false, :dynamax_lvl => 7), answering(:dynamax_able? => false, :dynamax_lvl => 3),
     answering({})].each_with_index do |pk, i|
      assert_equal stats_page, PokeAccess::SummaryGameData.stats_text(pk), "case #{i}"
    end
  end

  test "says level 0 for a Pokemon that can Dynamax but gives no level" do
    assert_equal stats_page(T.t(:dmax_level, :n => 0)), PokeAccess::SummaryGameData.stats_text(answering(:dynamaxAble? => true))
  end

  test "hides the kit's meter while its switch against Dynamax is on, but not ZUD's" do
    with_no_dynamax(true) do
      assert_equal stats_page, PokeAccess::SummaryGameData.stats_text(answering(:dynamax_able? => true, :dynamax_lvl => 3)),
                   "the kit"
      assert_equal stats_page(T.t(:dmax_level, :n => 7)),
                   PokeAccess::SummaryGameData.stats_text(answering(:dynamaxAble? => true, :dynamax_lvl => 7)),
                   "ZUD draws its meter without asking"
    end
  end

  test "shows the kit's meter while its switch is off" do
    with_no_dynamax(false) do
      assert_equal stats_page(T.t(:dmax_level, :n => 3)),
                   PokeAccess::SummaryGameData.stats_text(answering(:dynamax_able? => true, :dynamax_lvl => 3))
    end
  end

  test "says a Dynamaxed Pokemon's focused move as the Max Move ZUD's summary paints, any other as itself" do
    max = Struct.new(:id, :name, :type, :base_damage, :accuracy).new(:MAXFLARE, "Max Flare", :FIRE, 1, 0)
    move = Struct.new(:id, :name, :category, :base_damage, :accuracy, :pp, :total_pp, :description)
                 .new(:EMBER, "Ember", 1, 40, 100, 25, 25, "A small flame.")
    was = GameData::Move.method(:get)
    GameData::Move.define_singleton_method(:get) { |id| id == :MAXFLARE ? max : was.call(id) }
    PokeAccess::Dynamax.learning = nil
    zud_page do
      big, small = [true, false].map do |on|
        pk = answering(:dynamax? => on)
        pk.define_singleton_method(:get_maxmove) { |_move, _category| :MAXFLARE }
        pk.define_singleton_method(:compat_maxmove?) { |_move| true }
        pk
      end
      said = PokeAccess::SummaryGameData.move_detail(big, move)
      assert_match(/\AMax Flare\..*TypeFIRE.*90/, said)
      assert_includes said, "A small flame."
      assert_match(/\AEmber/, PokeAccess::SummaryGameData.move_detail(small, move))
      PokeAccess::Dynamax.learning = :TACKLE
      assert_match(/\AEmber/, PokeAccess::SummaryGameData.move_detail(big, move), "choosing the move to forget")
    end
  ensure
    PokeAccess::Dynamax.learning = nil
    GameData::Move.define_singleton_method(:get, was) if was
  end

  test "says the meter with the memo, not the stats, beside BW Summary Screen, whose memo page is where it is drawn" do
    kit = answering(:dynamax_able? => true, :dynamax_lvl => 3)
    with_plugins("BW Summary Screen") do
      assert_equal stats_page, PokeAccess::SummaryGameData.stats_text(kit)
      assert_includes PokeAccess::SummaryGameData.memo_extras(kit), T.t(:dmax_level, :n => 3)
    end
    with_plugins { refute_includes PokeAccess::SummaryGameData.memo_extras(kit), T.t(:dmax_level, :n => 3) }
  end

  test "says nothing of Dynamax for an Eternatus where ZUD's v20 release draws the page" do
    eternatus = answering(:dynamax_able? => true, :dynamax_lvl => 0, :gmax_factor? => true)
    eternatus.define_singleton_method(:isSpecies?) { |id| id == :ETERNATUS }
    v20_page do
      assert_equal stats_page, PokeAccess::SummaryGameData.stats_text(eternatus)
      assert_equal "", PokeAccess::Summary.header_icons(eternatus)
    end
    assert_equal stats_page(T.t(:dmax_level, :n => 0)), PokeAccess::SummaryGameData.stats_text(eternatus), "the kit's own"
  end

  test "counts the kit's switch as off when there are no game switches to ask" do
    was = $game_switches
    with_no_dynamax(true) do
      $game_switches = nil
      assert_equal stats_page(T.t(:dmax_level, :n => 3)),
                   PokeAccess::SummaryGameData.stats_text(answering(:dynamax_able? => true, :dynamax_lvl => 3))
    end
  ensure
    $game_switches = was
  end

  test "writes the Max Move's own description where the game's page does" do
    max = Struct.new(:id, :name, :type, :base_damage, :accuracy, :description)
                .new(:MAXFLARE, "Max Flare", :FIRE, 1, 0, "Turns the sunlight harsh.")
    move = Struct.new(:id, :name, :category, :base_damage, :accuracy, :pp, :total_pp, :description)
                 .new(:EMBER, "Ember", 1, 40, 100, 25, 25, "A small flame.")
    was = GameData::Move.method(:get)
    seam = PokeAccess::SummaryGameData.method(:described_move)
    GameData::Move.define_singleton_method(:get) { |id| id == :MAXFLARE ? max : was.call(id) }
    PokeAccess::SummaryGameData.define_singleton_method(:described_move) { |_move, shown| shown }
    pk = answering(:dynamax? => true)
    pk.define_singleton_method(:get_maxmove) { |_move, _category| :MAXFLARE }
    pk.define_singleton_method(:compat_maxmove?) { |_move| true }
    said = zud_page { PokeAccess::SummaryGameData.move_detail(pk, move) }
    assert_includes said, "Turns the sunlight harsh."
    refute_includes said, "A small flame."
  ensure
    GameData::Move.define_singleton_method(:get, was) if was
    PokeAccess::SummaryGameData.define_singleton_method(:described_move, seam) if seam
  end

  test "marks the factor last in the PC panel where STORAGE_GMAX_FACTOR is set" do
    with_setting(:STORAGE_GMAX_FACTOR, true) do
      assert_equal pc_panel + [T.t(:dmax_factor)], PokeAccess::Party.pc_details(answering(:gmax_factor? => true))
    end
  end

  test "leaves the PC panel alone for a Pokemon without the factor, or where the setting is off or absent" do
    factor = answering(:gmax_factor? => true)
    with_setting(:STORAGE_GMAX_FACTOR, true) do
      assert_equal pc_panel, PokeAccess::Party.pc_details(answering(:gmax_factor? => false)), "no factor"
    end
    with_setting(:STORAGE_GMAX_FACTOR, false) { assert_equal pc_panel, PokeAccess::Party.pc_details(factor), "setting off" }
    assert_equal pc_panel, PokeAccess::Party.pc_details(factor), "setting absent"
  end

  private

  # Runs the block with only the named plugins installed.
  def with_plugins(*names)
    manager = Object.const_defined?(:PluginManager) ? ::PluginManager : nil
    Object.send(:remove_const, :PluginManager) if manager
    stand = Module.new
    stand.define_singleton_method(:installed?) { |name, *_a| names.include?(name) }
    Object.const_set(:PluginManager, stand)
    yield
  ensure
    Object.send(:remove_const, :PluginManager)
    Object.const_set(:PluginManager, manager) if manager
  end

  # Runs the block with the summary drawn by ZUD's release for v20.
  def v20_page
    scene = Object.const_defined?(:PokemonSummary_Scene) ? PokemonSummary_Scene : Object.const_set(:PokemonSummary_Scene, Class.new)
    scene.send(:define_method, :zud_drawPageTwo) {}
    yield
  ensure
    scene.send(:remove_method, :zud_drawPageTwo)
  end

  # Runs the block with the summary drawing ZUD's Max Moves, a Fire move of 40 worth 90.
  def zud_page
    scene = Object.const_defined?(:PokemonSummary_Scene) ? PokemonSummary_Scene : Object.const_set(:PokemonSummary_Scene, Class.new)
    scene.send(:define_method, :_ZUD_DrawMoveSel) { |m| [m, "???"] }
    Object.send(:define_method, :pbMaxMoveBaseDamage) { |_move, _shown = nil| 90 }
    yield
  ensure
    scene.send(:remove_method, :_ZUD_DrawMoveSel)
    Object.send(:remove_method, :pbMaxMoveBaseDamage)
  end

  # Chispa answering each of methods with its value.
  def answering(methods)
    pk = Poke.build(:name => "Chispa")
    methods.each { |m, v| pk.define_singleton_method(m) { v } }
    pk
  end

  # The stats page of such a Pokemon, its stats and ability at Poke.build's defaults (the engine names ability 1
  # "Ability1"), with the given sentences between them.
  def stats_page(*extras)
    stats = T.t(:sum_stats, :hp => 40, :tot => 40, :atk => 30, :def => 28, :spa => 32, :spd => 26, :spe => 35)
    (["#{T.t(:sm_stats)}. #{stats}"] + extras + [T.t(:sum_ability, :a => "Ability1")]).join(" ")
  end

  # The PC panel the core draws for such a Pokemon: its ability, then no item.
  def pc_panel
    [[T.t(:pc_ability, :a => "Ability1"), :full], [T.t(:pc_no_item), :medium]]
  end

  # Runs the block with the game's Settings::<name> set to value, then puts back what was there, or nothing.
  def with_setting(name, value)
    had = ::Settings.const_defined?(name, false) ? [::Settings.const_get(name)] : nil
    ::Settings.send(:remove_const, name) if had
    ::Settings.const_set(name, value)
    yield
  ensure
    ::Settings.send(:remove_const, name) if ::Settings.const_defined?(name, false)
    ::Settings.const_set(name, had[0]) if had
  end

  # Runs the block with the kit's NO_DYNAMAX naming SWITCH, and that switch on or off.
  def with_no_dynamax(on)
    with_setting(:NO_DYNAMAX, SWITCH) do
      $game_switches[SWITCH] = on
      yield
    end
  end
end
