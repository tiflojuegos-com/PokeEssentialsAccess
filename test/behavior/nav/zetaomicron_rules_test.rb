# Zeta's and Omicron's field-move rules (games/zetaomicron/field_moves.rb): each move's story switch or badges, then a
# Pokemon that knows it or the item that stands in. Only the profile's module is loaded here; its overrides belong to
# the profile's process (zetaomicron_profile_test).
path = File.join(Harness::ROOT, "games", "zetaomicron", "field_moves.rb")
Harness.source(path).scan(/^module PokeAccess\r?\n.*?^end\r?\n/m).each { |m| eval(m, TOPLEVEL_BINDING, path) }

class ZetaomicronRulesTest < PokeAccessTest
  Rules = PokeAccess::ZetaFieldMoves

  # The game's item ids the rules ask for.
  IDS = { :DOLLY => 580, :PICKAXE => 581, :JETPACK => 582, :SCUBAGEAR => 583, :STARGATE => 584, :SKELETONKEY => 585,
          :MACHETE => 586, :LAPRAS => 587 }
  DOLLY = 580
  PICKAXE = 581
  JETPACK = 582
  SCUBA = 583
  STARGATE = 584
  SKELETON_KEY = 585
  MACHETE = 586

  test "takes over Cut, Surf, Strength, Rock Smash, Waterfall, Dive and the moves the events check, leaves others" do
    { :CUT => true, :SURF => true, :STRENGTH => true, :ROCKSMASH => true, :WATERFALL => true, :DIVE => true,
      :ROCKCLIMB => true, :WORMHOLE => true, :SECRETPOWER => true, :FLY => false, :FLASH => false }.each do |move, want|
      assert_equal want, Rules.handles?(move), move.to_s
    end
  end

  test "Cut waits for switch 6 and Surf for switch 8, then each takes a Pokemon that knows it" do
    got = [[6, :CUT], [8, :SURF]].map do |sw, move|
      [false, true].map do |on|
        $game_switches[sw] = on
        [true, false].map { |knows| in_game { knowing(knows) { Rules.can?(move) } } }
      end
    end
    assert_equal [[[false, false], [true, false]], [[false, false], [true, false]]], got
  ensure
    $game_switches[6] = false
    $game_switches[8] = false
  end

  test "Surf takes the Instant Lapras with nobody who knows it, its switch on" do
    $game_switches[8] = false
    off = in_game([587]) { knowing(false) { Rules.can?(:SURF) } }
    $game_switches[8] = true
    assert_equal [false, true], [off, in_game([587]) { knowing(false) { Rules.can?(:SURF) } }]
  ensure
    $game_switches[8] = false
  end

  test "a tree whose page takes the Machete falls to it, in some maps with Cut's switch, and to Cut any other" do
    plain, story, other = ["$PokemonBag.pbQuantity(PBItems::MACHETE) > 0", "$PokemonBag.pbQuantity(PBItems::MACHETE) > 0 && $game_switches[6]",
                           "Kernel.pbCut"].map do |test|
      ev = TestGameEvent.new(:id => 9, :x => 3, :y => 3, :pages => [TestPage.new(:list => [TestCmd.new(111, [12, test])])])
      { :move => :CUT, :ev => ev }
    end
    got = [false, true].map do |on|
      $game_switches[6] = on
      [[MACHETE], []].map { |items| in_game(items) { [plain, story, other].map { |gate| Rules.machete(gate) } } }
    end
    assert_equal [[[true, false, nil], [false, false, nil]], [[true, true, nil], [false, false, nil]]], got
    machete = in_game { PokeAccess::FieldMoves.item_name(:MACHETE) }
    names = [[true, true], [true, false], [false, true], [false, false]].map do |ready, knows|
      in_game { knowing(knows) { Rules.feller(ready, "Cut") } }
    end
    assert_equal [machete, machete, "Cut", PokeAccess::I18n.t(:list_or, :rest => "Cut", :last => machete)], names
    assert_nil Rules.machete(:move => :ROCKSMASH, :ev => plain[:ev])
  ensure
    $game_switches[6] = false
  end

  test "Rock Smash waits for switch 10, then takes the Pickaxe or a Pokemon that knows the move" do
    cases = [[false, [PICKAXE], true], [true, [PICKAXE], false], [true, [], false], [true, [], true]]
    got = cases.map do |on, items, knows|
      $game_switches[10] = on
      in_game(items) { knowing(knows) { Rules.can?(:ROCKSMASH) } }
    end
    assert_equal [false, true, false, true], got
  ensure
    $game_switches[10] = false
  end

  test "Strength waits for switch 4, then takes the Dolly or a Pokemon that knows the move" do
    cases = [[false, [DOLLY], true], [true, [DOLLY], false], [true, [], false], [true, [], true]]
    got = cases.map do |on, items, knows|
      $game_switches[4] = on
      in_game(items) { knowing(knows) { Rules.can?(:STRENGTH) } }
    end
    assert_equal [false, true, false, true], got
  ensure
    $game_switches[4] = false
  end

  test "Strength is free once used on the map, switch or not" do
    was = $PokemonMap
    $PokemonMap = Struct.new(:strengthUsed).new(true)
    assert_equal true, in_game { knowing(false) { Rules.can?(:STRENGTH) } }
  ensure
    $PokemonMap = was
  end

  test "Waterfall takes switch 9 or six badges, then the Jetpack or a Pokemon that knows the move" do
    cases = [[false, 5, [JETPACK], true, false], [true, 0, [JETPACK], false, true], [false, 6, [JETPACK], false, true],
             [false, 6, [], false, false], [false, 6, [], true, true]]
    got = cases.map do |on, badges, items, knows, _want|
      $game_switches[9] = on
      in_game(items, badges) { knowing(knows) { Rules.can?(:WATERFALL) } }
    end
    assert_equal cases.map { |c| c[4] }, got
  ensure
    $game_switches[9] = false
  end

  test "Dive takes eight badges, then the Scuba Gear or a Pokemon that knows the move" do
    cases = [[7, [SCUBA], true, false], [8, [SCUBA], false, true], [8, [], false, false], [8, [], true, true]]
    got = cases.map { |badges, items, knows, _want| in_game(items, badges) { knowing(knows) { Rules.can?(:DIVE) } } }
    assert_equal cases.map { |c| c[3] }, got
  end

  test "Waterfall and Dive count the badges the game's own settings ask for" do
    got = with_constant(Object, :BADGEFORWATERFALL, 3) do
      with_constant(Object, :BADGEFORDIVE, 4) do
        [[2, :WATERFALL], [3, :WATERFALL], [3, :DIVE], [4, :DIVE]].map do |n, move|
          in_game([JETPACK, SCUBA], n) { Rules.can?(move) }
        end
      end
    end
    assert_equal [false, true, false, true], got
  end

  test "Waterfall short of switch 9 and Dive have no answer with no player to count the badges" do
    was = $Trainer
    $Trainer = nil
    assert_equal [nil, nil], with_ids { [Rules.can?(:WATERFALL), Rules.can?(:DIVE)] }
  ensure
    $Trainer = was
  end

  test "an item the bag cannot be read for leaves the answer to a Pokemon that knows the move" do
    was = $PokemonBag
    $PokemonBag = nil
    $game_switches[10] = true
    assert_equal [true, false], [true, false].map { |k| with_ids { knowing(k) { Rules.can?(:ROCKSMASH) } } }
  ensure
    $PokemonBag = was
    $game_switches[10] = false
  end

  test "Rock Climb takes a Pokemon that knows it, as the events' pbCheckMove asks, the Hiking Boots left to them" do
    assert_equal [true, false], [true, false].map { |k| in_game { knowing(k) { Rules.can?(:ROCKCLIMB) } } }
  end

  test "Wormhole takes the Stargate with switch 237 and Secret Power the Skeleton Key, else a Pokemon that knows it" do
    $game_switches[237] = false
    off = in_game([STARGATE]) { knowing(false) { Rules.can?(:WORMHOLE) } }
    $game_switches[237] = true
    on = in_game([STARGATE]) { knowing(false) { Rules.can?(:WORMHOLE) } }
    known = in_game { knowing(true) { Rules.can?(:WORMHOLE) } }
    keys = [[SKELETON_KEY], []].map { |items| in_game(items) { knowing(false) { Rules.can?(:SECRETPOWER) } } }
    assert_equal [false, true, true, [true, false]], [off, on, known, keys]
  ensure
    $game_switches[237] = false
  end

  test "names the Stargate and the Skeleton Key while they stand in, and Wormhole by itself short of switch 237" do
    $game_switches[237] = false
    short = in_game([STARGATE]) { Rules.name(:WORMHOLE) }
    $game_switches[237] = true
    names = in_game([STARGATE, SKELETON_KEY]) { [Rules.name(:WORMHOLE), Rules.name(:SECRETPOWER), Rules.name(:ROCKCLIMB)] }
    assert_equal [nil, [PokeAccess::Data.item_name(STARGATE), PokeAccess::Data.item_name(SKELETON_KEY), nil]], [short, names]
  ensure
    $game_switches[237] = false
  end

  test "names the item while the bag holds it, and leaves the move its own name otherwise" do
    names = in_game([DOLLY, SCUBA]) { [Rules.name(:STRENGTH), Rules.name(:DIVE), Rules.name(:ROCKSMASH), Rules.name(:CUT)] }
    assert_equal [PokeAccess::Data.item_name(DOLLY), PokeAccess::Data.item_name(SCUBA), nil, nil], names
  end

  private

  # The block's value in a game whose bag holds the items given (by id), with the badge count given and the game's
  # item table holding IDS.
  def in_game(items = [], badges = 0)
    bag_was = $PokemonBag
    $PokemonBag = Object.new
    $PokemonBag.define_singleton_method(:pbQuantity) { |id| items.include?(id) ? 1 : 0 }
    $Trainer.badges = [true] * badges + [false] * (8 - badges)
    with_ids { yield }
  ensure
    $PokemonBag = bag_was
    $Trainer.badges = [false] * 8
  end

  # The block's value with PBItems holding IDS, the constants it lacked taken out after.
  def with_ids
    added = []
    IDS.each do |name, id|
      next if PBItems.const_defined?(name, false)
      PBItems.const_set(name, id)
      added.push(name)
    end
    yield
  ensure
    added.each { |name| PBItems.send(:remove_const, name) }
  end

  # The block's value with owner::name set to value, put back as it was after.
  def with_constant(owner, name, value)
    had = owner.const_defined?(name, false)
    was = had ? owner.const_get(name) : nil
    owner.send(:remove_const, name) if had
    owner.const_set(name, value)
    yield
  ensure
    owner.send(:remove_const, name) if owner.const_defined?(name, false)
    owner.const_set(name, was) if had
  end

  # The block's value with the core answering whether a party Pokemon knows a move, its own answer put back after.
  def knowing(answer)
    core = PokeAccess::FieldMoves
    was = core.method(:knows?)
    core.define_singleton_method(:knows?) { |_move| answer }
    yield
  ensure
    core.define_singleton_method(:knows?, was)
  end
end
