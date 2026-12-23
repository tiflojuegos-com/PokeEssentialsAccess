# Soulstones' edit of FL's HMs as Items (games/soulstones1/field_moves.rb): a PokeGear app in the bag stands in for each
# of six field moves with no Pokemon that knows it, once that move's badge is won.
class Soulstones1FieldMovesTest < PokeAccessTest
  FM = PokeAccess::FieldMoves
  # The badge each move needs, as gen-6 games number them: Cut's is the second, Surf's the fourth.
  BADGES = { "BADGEFORCUT" => 1, "BADGEFORSURF" => 3 }

  test "each app in the bag stands in for its own move" do
    apps = { :CUT => :CUTITEM, :ROCKSMASH => :ROCKSMAMUKEM, :STRENGTH => :STRENGTHITEM, :SURF => :SURFITEM,
             :DIVE => :DIVEITEM, :WATERFALL => :WATERFALLITEM }
    with_profile do
      apps.each { |move, app| assert_equal true, in_world([app], 8) { FM.can?(move) }, "#{app} for #{move}" }
    end
  end

  test "an app stands in for no other move" do
    with_profile { assert_equal false, in_world([:CUTITEM], 8) { FM.can?(:SURF) } }
  end

  test "an app stands in for its move only once the move's badge is won" do
    with_profile do
      assert_equal({ :CUT => true, :SURF => false },
                   in_world([:CUTITEM, :SURFITEM], 2) { { :CUT => FM.can?(:CUT), :SURF => FM.can?(:SURF) } },
                   "with two badges Cut's is won and Surf's is not")
    end
  end

  test "with neither the app nor a Pokemon that knows it there is no move" do
    with_profile { assert_equal false, in_world([], 8) { FM.can?(:CUT) } }
  end

  test "without the profile an app is nothing to the core" do
    assert_equal false, in_world([:CUTITEM], 8) { FM.can?(:CUT) }
  end

  private

  # The block's value with a bag holding items, no party Pokemon that knows any move and the first badges won, the
  # game's badge constants defined; all put back afterwards.
  def in_world(items, badges)
    bag_was = $PokemonBag
    badges_was = $Trainer.badges
    knows = FM.method(:knows?)
    made = BADGES.keys.reject { |c| Object.const_defined?(c) }
    made.each { |c| Object.const_set(c, BADGES[c]) }
    $PokemonBag = Object.new
    $PokemonBag.define_singleton_method(:pbQuantity) { |id| items.include?(id) ? 1 : 0 }
    $Trainer.badges = [true] * badges + [false] * (8 - badges)
    FM.define_singleton_method(:knows?) { |_m| false }
    yield
  ensure
    $PokemonBag = bag_was
    $Trainer.badges = badges_was
    FM.define_singleton_method(:knows?, knows)
    made.each { |c| Object.send(:remove_const, c) }
  end

  # Runs the block with the profile's field_moves.rb evaluated.
  def with_profile(&blk); with_files("games/soulstones1/field_moves.rb", &blk); end
end
