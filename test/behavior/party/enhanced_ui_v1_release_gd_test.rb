# What Enhanced UI 1.1.3 (Nightmare) shows past 1.1.2: one more move flag icon, each Pokemon's ball on its party panel and
# the egg group and body shape icons of the Pokedex's info page (Keishou's 1.1.2 draws these last two as well, and a seen
# species' habitat on the Pokedex list); and in
# the battler panel, whose star it is and the nature its tinted stat names show.
class EnhancedUiV1ReleaseGdTest < PokeAccessTest
  T = PokeAccess::I18n
  UI = PokeAccess::EnhancedUIV1
  DEX = { :POKEDEX_EGG_GROUPS => true, :POKEDEX_BODY_SHAPES => true }.freeze
  Species = Struct.new(:egg_groups, :gender_ratio, :shape)
  Named = Struct.new(:name)

  test "1.1.3's flag icons put the electrocuting one between the critical hit's and the thawing one" do
    with_functions_list(false) do
      UI.note_flag_icons([6, 7, 8, 9, 17].map { |f| ["icons", 5, 32, f * 26, 0, 26, 28] })
      words = [:dbk_flag_highcrit, :dbkf_electro, :dbk_flag_thaw, :dbk_flag_sound, :dbk_flag_wind].map { |k| T.t(k) }
      assert_equal T.t(:dbk_flags, :list => words.join(", ")), UI.flags_text
    end
  end

  test "1.1.2, which still lists the functions of variable power, has no such icon" do
    with_functions_list(true) { assert_equal UI::FLAG_KEYS, UI.flag_keys }
  end

  test "each party panel says the ball its icon shows, where the setting is on and the ball has an icon" do
    pk = Poke.build
    pk.define_singleton_method(:poke_ball) { :ULTRABALL }
    with_shown(:SHOW_PARTY_BALL => true) do
      with_bitmaps(/ULTRABALL\z/) { assert_equal [T.t(:sum_ball, :b => "ItemULTRABALL")], PokeAccess::Party.panel_marks(pk) }
      with_bitmaps(/\A\z/) { assert_equal [], PokeAccess::Party.panel_marks(pk), "a ball with no icon of its own" }
    end
    with_shown({}) { with_bitmaps(/./) { assert_equal [], PokeAccess::Party.panel_marks(pk), "the setting off" } }
  end

  test "the info page of an owned species ends with its egg groups and its body shape" do
    line = "#{T.t(:sum_egg_groups, :g => 'GroupBug, GroupFlying')} #{T.t(:bdx_dex_shape, :shape => 'ShapeWinged')}"
    assert_equal line, dex_extra(Species.new([:Bug, :Flying], :Female50Percent, :Winged), true)
    assert_equal "", dex_extra(Species.new([:Bug], :Female50Percent, :Winged), false), "not owned: the page draws none"
  end

  test "a genderless species shows the unknown group, Ditto too, unless it cannot breed" do
    unknown = T.t(:sum_egg_groups, :g => T.t(:egg_group_unknown))
    with_dex do
      assert_equal unknown, UI.dex_icons(Species.new([:Ditto], :Genderless, :Head)).first
      assert_equal T.t(:sum_egg_groups, :g => "GroupUndiscovered"),
                   UI.dex_icons(Species.new([:Undiscovered], :Genderless, :Head)).first
    end
  end

  test "the Pokedex list says the habitat whose icon it draws, for a seen species with one" do
    with_habitats(:DITTO => :Urban, :MEW => :None) do
      with_shown(:POKEDEX_HABITAT_ICONS => true) do
        assert_match(/\. #{Regexp.escape(T.t(:eui_habitat, :name => 'HabitatUrban'))}\z/, dex_row(:DITTO, true))
        [dex_row(:MEW, true), dex_row(:DITTO, false)].each { |row| refute_match(/Habitat/, row) }
      end
      with_shown({}) { refute_match(/Habitat/, dex_row(:DITTO, true)) }
    end
  end

  test "the move panel gives a Tera Blast the Tera Type while its button is pressed, and any other move its own" do
    blast = answering(:function => "CategoryDependsOnHigherDamageTera", :type => :NORMAL, :pbCalcType => :NORMAL)
    ember = answering(:function => "BurnTarget", :type => :FIRE, :pbCalcType => :FIRE)
    pressed, still = [true, false].map { |on| answering(:power_trigger => on, :tera_type => :WATER) }
    with_plugins("Terastal Phenomenon") do
      assert_equal [:WATER, :FIRE], [blast, ember].map { |m| UI.shown_type(pressed, m) }
      assert_equal :NORMAL, UI.shown_type(still, blast)
    end
    with_plugins { assert_equal :NORMAL, UI.shown_type(pressed, blast) }
  end

  test "the battler panel gives a foe the star of the Pokemon it shows, not the one behind an Illusion" do
    disguised = foe(:shiny? => true, :displayPokemon => answering(:name => "Riolu", :shiny? => false))
    assert_equal "Riolu", UI.battler_text(disguised)
    star = foe(:shiny? => false, :displayPokemon => answering(:name => "Riolu", :shiny? => true))
    assert_equal "Riolu, #{T.t(:dbk_shiny)}", UI.battler_text(star)
  end

  test "the player's own battler ends with the two stats its nature tints; a foe's never does" do
    nature = Struct.new(:stat_changes).new([[:ATTACK, 10], [:SPEED, -10]])
    pk = answering(:name => "Riolu", :nature_for_stats => nature)
    line = T.t(:sm_nature_effect, :up => "StatATTACK", :down => "StatSPEED")
    assert_equal "Riolu, #{line}", UI.battler_text(answering(:name => "Riolu", :pbOwnedByPlayer? => true, :pokemon => pk))
    assert_equal "Riolu", UI.battler_text(foe(:pokemon => pk, :displayPokemon => pk))
  end

  private

  # An object answering each field with its value.
  def answering(fields)
    obj = Object.new
    fields.each { |k, v| obj.define_singleton_method(k) { |*_a| v } }
    obj
  end

  def foe(fields)
    answering({ :name => "Zoroark", :pbOwnedByPlayer? => false, :opposes? => true }.merge(fields))
  end

  # What the overridden info page adds to the line the core says for data, less that line and the mark that joins them.
  def dex_extra(data, owned)
    with_dex do
      plain = with_shown({}) { PokeAccess::PokedexInfoV21.info_text(Object.new, "Yanma", data, owned) }
      PokeAccess::PokedexInfoV21.info_text(Object.new, "Yanma", data, owned)[plain.length..-1].sub(/\A[.\s]+/, "")
    end
  end

  # The list's row of a species, seen or not.
  def dex_row(species, seen)
    kept = PokeAccess::Util.method(:dex_seen?)
    PokeAccess::Util.define_singleton_method(:dex_seen?) { |_sp| seen }
    PokeAccess::Menus.dex_list_row(nil, [species, species.to_s, 3, 40, 132, false])
  ensure
    PokeAccess::Util.define_singleton_method(:dex_seen?, kept)
  end

  # Runs the block with each species living in its habitat, every icon there and habitats named after their ids.
  def with_habitats(homes)
    kept = GameData::Species.respond_to?(:get_species_form) ? GameData::Species.method(:get_species_form) : nil
    data = Struct.new(:habitat)
    GameData::Species.define_singleton_method(:get_species_form) { |sp, _form| data.new(homes[sp]) }
    dex = $player.pokedex
    was = dex.respond_to?(:last_form_seen) ? dex.method(:last_form_seen) : nil
    dex.define_singleton_method(:last_form_seen) { |_sp| [0, 0, 0, 0] }
    with_names(:Habitat, "Habitat") do
      GameData::Habitat.define_singleton_method(:exists?) { |_id| true }
      with_bitmaps(/./) { yield }
    end
  ensure
    kept ? GameData::Species.define_singleton_method(:get_species_form, kept) : GameData::Species.singleton_class.send(:remove_method, :get_species_form)
    was ? dex.define_singleton_method(:last_form_seen, was) : dex.singleton_class.send(:remove_method, :last_form_seen)
  end

  # Runs the block with the Pokedex settings on and the groups and shapes named after their ids.
  def with_dex(&blk)
    with_shown(DEX) { with_names(:EggGroup, "Group") { with_names(:BodyShape, "Shape", &blk) } }
  end

  # Runs the block with GameData::kind.get answering the id after a prefix, then puts back what stood there.
  def with_names(kind, prefix)
    kept = GameData.const_defined?(kind, false) ? GameData.const_get(kind) : nil
    GameData.send(:remove_const, kind) if kept
    stand = Class.new
    stand.define_singleton_method(:get) { |id| Named.new("#{prefix}#{id}") }
    GameData.const_set(kind, stand)
    yield
  ensure
    GameData.send(:remove_const, kind)
    GameData.const_set(kind, kept) if kept
  end

  # Runs the block with the release's settings answering as given, none else on.
  def with_shown(settings)
    kept = UI.method(:shows?)
    UI.define_singleton_method(:shows?) { |setting| settings[setting] || false }
    yield
  ensure
    UI.define_singleton_method(:shows?, kept)
  end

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

  # Runs the block with pbResolveBitmap finding the files whose name matches re.
  def with_bitmaps(re)
    had = Object.private_method_defined?(:pbResolveBitmap) || Object.method_defined?(:pbResolveBitmap)
    Object.send(:alias_method, :eui_kept_resolve, :pbResolveBitmap) if had
    Object.send(:define_method, :pbResolveBitmap) { |path| path =~ re ? path : nil }
    yield
  ensure
    Object.send(had ? :alias_method : :remove_method, :pbResolveBitmap, *(had ? [:eui_kept_resolve] : []))
    Object.send(:remove_method, :eui_kept_resolve) if had
  end

  # Runs the block with the battle scene listing the functions of variable power, as 1.1.2 does, or not.
  def with_functions_list(listed)
    scene = ::Battle::Scene
    had = scene.method_defined?(:pbVariablePowerFunctions) ? scene.instance_method(:pbVariablePowerFunctions) : nil
    scene.send(:remove_method, :pbVariablePowerFunctions) if had
    scene.send(:define_method, :pbVariablePowerFunctions) { [] } if listed
    yield
  ensure
    scene.send(:remove_method, :pbVariablePowerFunctions) if scene.method_defined?(:pbVariablePowerFunctions)
    scene.send(:define_method, :pbVariablePowerFunctions, had) if had
  end
end
