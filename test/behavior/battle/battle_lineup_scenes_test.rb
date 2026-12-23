# Gen 6's party lineups over scenes whose balls slide on as the games' own do: Insurgence's, Zeta's and Omicron's, one
# ball after another and never taking down the foe's; Vitro's, all six at once; Reborn's, a row for each trainer of a
# pair. Each row is said once per time it is shown, in single and double battles, as the foe sends out one after another.
class BattleLineupScenesTest < PokeAccessTest
  include SpeechHelpers

  # A sprite as pbAddSprite makes it, 200 pixels wide where it is the bar.
  Sprite = Struct.new(:x, :y, :name, :opacity, :visible) do
    def width; 200; end
  end
  Mon = Struct.new(:hp, :status)
  Trainer = Struct.new(:name)
  Battle = Struct.new(:party1, :party2, :player, :opponent, :doublebattle, :fullparty2) do
    def pbSecondPartyBegin(_side); fullparty2 ? 6 : 3; end
  end

  # What every one of these scenes does alike: the start of a trainer battle, each side's trainer leaving as its first
  # Pokemon comes out, and a frame, after which the mod looks at the balls.
  class Scene
    WIDTH = 512

    def initialize(battle)
      @battle = battle
      @sprites = {}
    end

    def start(frames = 120)
      @enablePartyAnim = true
      @partyAnimPhase = 0
      add_bars
      frames.times { frame }
    end

    # The foe's trainer and then the player's leave, taking their bars and their balls along.
    def send_out
      @sprites.delete_if { |name, _s| name =~ /\A(?:enemy|player|party)/ }
      30.times { frame }
    end

    # The foe sends out another: its lineup comes on, stays while the turn waits and fades.
    def foe_replaces(*restart)
      partyAnimationRestart(*restart)
      64.times { frame }
      partyAnimationFade
      30.times { frame }
    end

    def frame
      partyAnimationUpdate
      PokeAccess::BattleLineup.gen6_frame(self)
    end

    private

    def add(name, x, picture = "battleLineup")
      @sprites[name] = Sprite.new(x, 0, "Graphics/Pictures/#{picture}", 255, true)
    end

    def picture_of(party, index)
      pk = party[index]
      return "ballempty" unless pk
      return "ballfainted" if pk.hp <= 0
      pk.status > 0 ? "ballstatus" : "ballnormal"
    end
  end

  # 068_PokeBattle_ActualScene (Insurgence) and 0067 (Zeta and Omicron).
  class InsurgenceScene < Scene
    def add_bars; add("partybase1", -448); add("partybase2", WIDTH + 8); end

    def inPartyAnimation?; @enablePartyAnim && @partyAnimPhase < 4; end

    def partyAnimationRestart(top, second = false)
      @doublePreviewTop = top
      @previewSecondParty = second
      add("partybase1", -400)
      @partyAnimPhase = 0
    end

    def partyAnimationFade
      shown = 0
      while shown < 24
        if @partyAnimPhase == 4
          shown += 1
          6.times { |i| @sprites["enemy#{row(i)}"].x += 8 if shown >= i * 4 }
        end
        frame
      end
      6.times { |i| @sprites.delete("player#{row(i)}") }
      @previewSecondParty = false
      @sprites.delete("partybase1")
    end

    def partyAnimationUpdate
      return unless inPartyAnimation?
      if @partyAnimPhase == 0
        @sprites["partybase1"].x += 16
        @partyAnimPhase = 1 if @sprites["partybase1"].x + @sprites["partybase1"].width >= 248
        return
      end
      if @partyAnimPhase == 1
        @enemyendpos = 172
        @partyAnimPhase = 2
        @partyAnimI = row(0)
      end
      if @partyAnimPhase == 2
        return @partyAnimPhase = 4 if @partyAnimI >= row(6)
        add("enemy#{@partyAnimI}", -36, picture_of(@battle.party2, @partyAnimI))
        add("player#{@partyAnimI}", WIDTH + 4, picture_of(@battle.party1, @partyAnimI))
        @partyAnimPhase = 3
      end
      @sprites["enemy#{@partyAnimI}"].x += 16
      @sprites["player#{@partyAnimI}"].x -= 16 if @sprites["partybase2"]
      return if @sprites["enemy#{@partyAnimI}"].x < @enemyendpos
      @partyAnimPhase = 2
      @partyAnimI += 1
      @enemyendpos -= 32
    end

    def row(i); @previewSecondParty ? i + 6 : i; end
  end

  # Essentials v16's, the foe's second trainer on the last three balls.
  class V16Scene < Scene
    def add_bars; add("partybarfoe", -200); add("partybarplayer", WIDTH); end

    def inPartyAnimation?; @enablePartyAnim && @partyAnimPhase < 3; end

    # 0099_PokeBattle_Scene (Vitro): the balls the player's bar would bring on, put in their places as the foe's arrive.
    def partyAnimationRestart(_top)
      add("partybarfoe", -400)
      @partyAnimPhase = 0
    end

    def partyAnimationFade
      shown = 0
      while shown < 24
        if @partyAnimPhase == 3
          shown += 1
          6.times { |i| @sprites["enemy#{i}"].x += 8 if shown >= i * 4 }
        end
        frame
      end
      6.times { |i| @sprites.delete("player#{i}") }
      @sprites.delete("partybarfoe")
    end

    def partyAnimationUpdate
      return unless inPartyAnimation?
      if @partyAnimPhase == 0
        @sprites["partybarfoe"].x += 16
        @partyAnimPhase = 1 if @sprites["partybarfoe"].x + @sprites["partybarfoe"].width >= 248
        return
      end
      add_balls if @partyAnimPhase == 1
      6.times { |i| slide(i) }
    end

    def add_balls
      6.times do |i|
        foe = @battle.doublebattle && i >= 3 ? i % 3 + @battle.pbSecondPartyBegin(1) : i
        add("player#{i}", 516 + i * 96, picture_of(@battle.party1, i))
        add("enemy#{i}", -34 - i * 96, picture_of(@battle.party2, foe))
      end
      @partyAnimPhase = 2
    end

    def slide(i)
      foe = @sprites["enemy#{i}"]
      return unless foe.x < 174 - i * 16
      foe.x += 16
      @sprites["player#{i}"].x -= 16 if @sprites["partybarplayer"]
      return if foe.x < 174 - i * 16
      foe.x = 174 - i * 16
      @sprites["player#{i}"].x = 308 + i * 16
      @partyAnimPhase = 3 if i == 5
    end
  end

  # Battle_Scene.rb (Reborn and Rejuvenation): a row of its own for each trainer of a pair. One of Rejuvenation's whose
  # one trainer has more than six keeps its second row off the screen.
  class RebornScene < V16Scene
    def add_balls
      6.times do |i|
        add("player#{i}", 516 + i * 96, picture_of(@battle.party1, i))
        add("partner#{i}", 536 + i * 96, picture_of(@battle.party1, i + 6)) if @battle.player.is_a?(Array)
        add("enemy#{i}", -34 - i * 96, picture_of(@battle.party2, i))
        add("enemypartner#{i}", -54 - i * 96, picture_of(@battle.party2, i + 6)) if @battle.party2.length > 6
      end
      @partyAnimPhase = 2
    end

    def slide(i)
      super
      @sprites["partner#{i}"].x = @sprites["player#{i}"].x + 20 if @battle.player.is_a?(Array)
      @sprites["enemypartner#{i}"].x = @sprites["enemy#{i}"].x - 20 if @battle.opponent.is_a?(Array)
    end
  end

  test "Zeta's and Insurgence's lineup is said once for each Pokemon a trainer sends out, and never the player's off screen" do
    battle = Battle.new(party(2), party(4), Trainer.new("Zed"), Trainer.new("Ana"), false, false)
    scene = InsurgenceScene.new(battle)
    scene.start
    assert_equal [[[mine(2), foes(4)].join(". "), false]], heard
    scene.send_out
    said = (0..2).map do |i|
      battle.party2[i].hp = 0
      scene.foe_replaces(false)
      heard
    end
    assert_equal [1, 2, 3].map { |n| [[foes(4 - n, n), false]] }, said
  end

  test "a double battle's one trainer replacing both of its Pokemon says its lineup each time it comes on" do
    battle = Battle.new(party(3), party(4), Trainer.new("Zed"), Trainer.new("Ana"), true, false)
    scene = InsurgenceScene.new(battle)
    scene.start
    scene.send_out
    heard
    battle.party2[0].hp = battle.party2[1].hp = 0
    scene.foe_replaces(true)
    scene.foe_replaces(false)
    assert_equal [[foes(2, 2), false]] * 2, heard
  end

  test "a second trainer with a party of its own has its lineup said under its name, and the first one's as the foe's" do
    battle = Battle.new(party(3), party(3) + [nil] * 3 + party(4), Trainer.new("Zed"),
                        [Trainer.new("Ana"), Trainer.new("Leo")], true, true)
    scene = InsurgenceScene.new(battle)
    scene.start
    scene.send_out
    heard
    battle.party2[6].hp = battle.party2[0].hp = 0
    scene.foe_replaces(false, true)
    scene.foe_replaces(true, false)
    battle.party2[7].hp = 0
    scene.foe_replaces(false, true)
    assert_equal [[line("Leo", 3, 1), false], [foes(2, 1), false], [line("Leo", 2, 2), false]], heard
  end

  test "Vitro's replacement says the player's balls too, which land on screen with the foe's" do
    battle = Battle.new(party(2), party(4), Trainer.new("Zed"), Trainer.new("Ana"), false, false)
    scene = V16Scene.new(battle)
    scene.start
    assert_equal [[[mine(2), foes(4)].join(". "), false]], heard
    scene.send_out
    said = (0..2).map do |i|
      battle.party2[i].hp = 0
      scene.foe_replaces(false)
      heard
    end
    assert_equal [1, 2, 3].map { |n| [[[mine(2), foes(4 - n, n)].join(". "), false]] }, said
  end

  test "Vitro's double battle against two trainers says the lineup the two share once each time" do
    battle = Battle.new(party(3), party(3) + party(2), Trainer.new("Zed"), [Trainer.new("Ana"), Trainer.new("Leo")], true, false)
    scene = V16Scene.new(battle)
    scene.start
    scene.send_out
    heard
    battle.party2[3].hp = 0
    scene.foe_replaces(false)
    assert_equal [[[mine(3), foes(4, 1)].join(". "), false]], heard
  end

  test "Reborn's pairs say a row for each trainer, the second one's under its name" do
    battle = Battle.new(party(6) + party(1), party(2) + [nil] * 4 + party(3), [Trainer.new("Zed"), Trainer.new("Mia")],
                        [Trainer.new("Ana"), Trainer.new("Leo")], true, true)
    RebornScene.new(battle).start
    assert_equal [[[mine(6), line("Mia", 1), foes(2), line("Leo", 3)].join(". "), false]], heard
  end

  # A Rejuvenation trainer type that stands for two (TWOTRAINERSINONETYPES): one opponent, whose second row slides on too.
  class PairInOneScene < RebornScene
    def slide(i)
      super
      @sprites["enemypartner#{i}"].x = @sprites["enemy#{i}"].x - 20
    end
  end

  test "the second row of two trainers in one, who have no second name, is told with the first" do
    battle = Battle.new(party(1), party(8), Trainer.new("Zed"), Trainer.new("Ren y Mia"), false, false)
    PairInOneScene.new(battle).start
    assert_equal [[[mine(1), foes(8)].join(". "), false]], heard
  end

  test "a second row of the foe's left off the screen is not said" do
    battle = Battle.new(party(1), party(8), Trainer.new("Zed"), Trainer.new("Ana"), false, false)
    RebornScene.new(battle).start
    assert_equal [[[mine(1), foes(6)].join(". "), false]], heard
  end

  private

  def party(count); Array.new(count) { Mon.new(20, 0) }; end

  # What was said since the last call.
  def heard
    out = SpeakCapture.log.dup
    SpeakCapture.clear
    out
  end

  def mine(ok); line(PokeAccess::I18n.t(:bt_side_yours), ok); end

  def foes(ok, fainted = 0); line(PokeAccess::I18n.t(:bt_side_foe), ok, fainted); end

  def line(label, ok, fainted = 0)
    PokeAccess::BattleLineup.text(label, [ok, 0, fainted])
  end
end
