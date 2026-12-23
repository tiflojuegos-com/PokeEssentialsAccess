# The party lineups of core/battle/lineup.rb in the gen-6 pass: the balls v15-v17 slide on, read by their pictures'
# names once all are drawn, and v18's LineupAppearAnimation, read by its own mapping after the next battle message.
class BattleLineupTest < PokeAccessTest
  include SpeechHelpers

  # A ball as gen 6's scene adds it: an icon sprite that keeps its picture's name.
  Ball = Struct.new(:name)
  # A party member with the fields a ball is chosen by.
  Mon = Struct.new(:hp, :status, :egg)
  class Mon
    def isEgg?; egg; end
  end

  # A gen-6 scene with the given balls drawn, by picture name, the player's and then the foe's.
  class Scene
    def initialize(player, enemy)
      @sprites = { "player" => Ball.new("trainer") }
      player.each_with_index { |n, i| @sprites["player#{i}"] = Ball.new("Graphics/Pictures/#{n}") }
      enemy.each_with_index { |n, i| @sprites["enemy#{i}"] = Ball.new("Graphics/Pictures/#{n}") }
    end
  end

  def t(key, opts = {})
    PokeAccess::I18n.t(key, opts)
  end

  def line(side, parts)
    t(:bt_lineup, :name => t(side), :list => parts.map { |key, n| t(key, :n => n) }.join(", "))
  end

  test "a ball's picture tells what it shows, in each era's spelling" do
    names = %w[ballnormal ballstatus ballfainted ballempty icon_ball icon_ball_status icon_ball_faint icon_ball_empty
               icon_ballagua_faint]
    assert_equal [:ok, :status, :fainted, nil, :ok, :status, :fainted, nil, :fainted],
                 names.map { |n| PokeAccess::BattleLineup.kind_by_name("Graphics/Pictures/#{n}") }
  end

  test "gen 6's balls are said once all are drawn, both sides queued in one line" do
    six = %w[ballnormal ballnormal ballstatus ballfainted ballempty ballempty]
    PokeAccess::BattleLineup.gen6_frame(Scene.new(six[0, 3], []))
    assert_nothing_spoken
    scene = Scene.new(six, %w[ballnormal ballnormal ballnormal ballempty ballempty ballempty])
    PokeAccess::BattleLineup.gen6_frame(scene)
    PokeAccess::BattleLineup.gen6_frame(scene)
    mine = line(:bt_side_yours, [[:bt_lineup_ok, 2], [:bt_lineup_status, 1], [:bt_lineup_fainted, 1]])
    assert_equal [[PokeAccess.sentences([mine, line(:bt_side_foe, [[:bt_lineup_ok, 3]])]), false]], SpeakCapture.log
  end

  test "gen 6's balls made anew for a side are said again for that side alone" do
    scene = Scene.new(%w[ballnormal] * 6, %w[ballnormal] * 6)
    PokeAccess::BattleLineup.gen6_frame(scene)
    SpeakCapture.clear
    sprites = scene.instance_variable_get(:@sprites)
    6.times { |i| sprites["enemy#{i}"] = Ball.new("Graphics/Pictures/#{i < 2 ? 'ballfainted' : 'ballnormal'}") }
    PokeAccess::BattleLineup.gen6_frame(scene)
    assert_equal [line(:bt_side_foe, [[:bt_lineup_ok, 4], [:bt_lineup_fainted, 2]])], SpeakCapture.lines
  end

  test "a frame with no lineup up, as nearly all of a battle's are, only looks for each row's first ball" do
    asked = []
    sprites = { "player" => Ball.new("trainer") }
    sprites.define_singleton_method(:[]) { |key| asked.push(key); super(key) }
    scene = Object.new
    scene.instance_variable_set(:@sprites, sprites)
    PokeAccess::BattleLineup.gen6_frame(scene)
    assert_equal %w[player0 enemy0 enemy6], asked
  end

  test "gen 6's balls are not said at the brief level" do
    PokeAccess::Config.verbosity = :brief
    PokeAccess::BattleLineup.gen6_frame(Scene.new(%w[ballnormal] * 6, %w[ballfainted] * 6))
    assert_nothing_spoken
  ensure
    PokeAccess::Config.verbosity = :full
  end

  test "v18's lineup follows the next battle message, its foes' balls by the animation's own mapping" do
    party = [Mon.new(20, 0), Mon.new(0, 0), Mon.new(20, 1), Mon.new(20, 0, true), Mon.new(20, 0)]
    LineupAppearAnimation.new({}, nil, 1, party, [0, 2], true)
    assert_nothing_spoken
    PokeAccess.say_dialogue("¡Te desafía el Entrenador Pepe!")
    foe = line(:bt_side_foe, [[:bt_lineup_ok, 2], [:bt_lineup_status, 1], [:bt_lineup_fainted, 2]])
    assert_equal ["¡Te desafía el Entrenador Pepe!", foe], SpeakCapture.lines
  end

  test "v18's lineup says nothing at the brief level" do
    PokeAccess::Config.verbosity = :brief
    LineupAppearAnimation.new({}, nil, 0, [Mon.new(20, 0)], [0], false)
    PokeAccess.say_dialogue("¡Adelante, Pikachu!")
    assert_equal ["¡Adelante, Pikachu!"], SpeakCapture.lines
  ensure
    PokeAccess::Config.verbosity = :full
  end

  test "a lineup with no label is its list alone, and one with no ball filled is nothing" do
    assert_equal t(:bt_lineup_ok, :n => 2), PokeAccess::BattleLineup.text("", [2, 0, 0])
    assert_nil PokeAccess::BattleLineup.side_line(0, [nil, nil])
  end
end
