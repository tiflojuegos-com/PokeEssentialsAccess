# Essentials v18's battle scene (This Gym of Mine's 0149 to 0154), whose move hits, menus and level-up v19 keeps: what
# a hit takes from each target, animated past pbHPChanged; whose orders the command menu asks for; the targets of a
# battle with sides of different sizes; the move said again when its target is cancelled; the shift button; and the
# level-up, its gains by v18's order of old stats and then the panel of totals. In a process of its own, since its
# classes hold the names other tests' stand-ins take.
class V18SceneTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    V18Move = Struct.new(:id, :name, :type, :pp, :totalpp)
    V18State = Struct.new(:hpLost, :substitute)
    class V18Battler
      attr_accessor :name, :hp, :totalhp, :index, :moves, :pokemon, :damageState
      def initialize(name, index, hp = 100)
        @name = name; @index = index; @hp = hp; @totalhp = 100; @pokemon = :mon; @damageState = V18State.new(0, false)
        @moves = [V18Move.new(1, "Tackle", 0, 35, 35), V18Move.new(2, "Growl", 0, 40, 40)]
      end
    end
    class V18Battle
      attr_reader :battlers, :sideSizes
      def initialize(sizes, battlers); @sideSizes = sizes; @battlers = battlers; end
      def pbSideSize(index); @sideSizes[index % 2]; end
      def pbCanShift?(_index); @sideSizes[0] == 3; end
    end

    class BattleMenuBase
      attr_accessor :visible
      attr_reader :index, :mode
      def initialize; @index = 0; @mode = 0; @visible = false; end
      def index=(value); @index = value; end
      def mode=(value); @mode = value; end
      def setIndexAndMode(index, mode); @index = index; @mode = mode; end
    end
    class CommandMenuDisplay < BattleMenuBase
      USE_GRAPHICS = true
      def setTexts(value); @title = value[0]; end
    end
    class FightMenuDisplay < BattleMenuBase
      attr_reader :battler, :shiftMode
      def battler=(value); @battler = value; end
      def shiftMode=(value); @shiftMode = value; end
    end

    # The scene, its loops cut down to one choice: picks holds what each target choice returns.
    class PokeBattle_Scene
      attr_accessor :battle, :picks, :shown, :target_path
      def initialize(battle)
        @battle = battle
        @sprites = { "commandWindow" => CommandMenuDisplay.new, "fightWindow" => FightMenuDisplay.new }
      end
      def show(name); @sprites.each { |key, window| window.visible = key == name }; end

      def pbDisplayMessage(msg, _brief = false); msg; end
      def pbDisplayPausedMessage(msg)
        @shown = [PokeAccess::Info.info_text, PokeAccess::Info.row_text, PokeAccess.last_dialogue]
        msg
      end
      def pbShowCommands(_msg, _commands, default)
        yield if block_given?
        default
      end
      def pbSelectBattler(_index, _mode = 1); end
      def pbHPChanged(_battler, _old, _anim = false); end
      def pbHitAndHPLossAnimation(targets); PokeAccess.speak("animated #{targets.length}", false); end

      def pbCommandMenu(index, first = true)
        pbCommandMenuEx(index, ["What will\n#{@battle.battlers[index].name} do?", "Fight", "Bag", "Pokémon", "Run"], first ? 0 : 1)
      end
      def pbCommandMenuEx(index, texts, mode = 0)
        show("commandWindow")
        window = @sprites["commandWindow"]
        window.setTexts(texts)
        window.setIndexAndMode(0, mode)
      end

      def pbFightMenu(index, mega = false)
        window = @sprites["fightWindow"]
        window.battler = @battle.battlers[index]
        window.shiftMode = @battle.pbCanShift?(index) ? 1 : 0
        window.setIndexAndMode(0, mega ? 1 : 0)
        loop do
          show("fightWindow")
          break if yield window.index
        end
      end
      def pbChooseTarget(_index, _type, _sprites = nil)
        show("targetWindow")
        (@target_path || [1]).each do |slot|
          pbSelectBattler(slot, 2)
          yield if block_given?
        end
        ret = @picks.shift
        pbSelectBattler(-1)
        ret
      end

      def pbLevelUp(pokemon, _battler, old_hp, old_atk, old_def, old_spatk, old_spdef, old_speed)
        pbTopRightWindow("Max. HP<r>+#{pokemon.totalhp - old_hp}\r\nAttack<r>+#{pokemon.attack - old_atk}\r\n" \
                         "Defense<r>+#{pokemon.defense - old_def}\r\nSp. Atk<r>+#{pokemon.spatk - old_spatk}\r\n" \
                         "Sp. Def<r>+#{pokemon.spdef - old_spdef}\r\nSpeed<r>+#{pokemon.speed - old_speed}")
        pbTopRightWindow("Max. HP<r>#{pokemon.totalhp}\r\nSpeed<r>#{pokemon.speed}")
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    # A scene over a battle with these side sizes and its battlers in their slots.
    def field(sizes)
      battle = V18Battle.new(sizes, %w[Pikachu Onix Eevee Rattata].each_with_index.map { |n, i| V18Battler.new(n, i) })
      PokeBattle_Scene.new(battle)
    end

    probe(:hits) do
      scene = field([2, 2])
      _mine, onix, eevee, rattata = scene.battle.battlers
      onix.hp = 58; eevee.hp = 92; rattata.hp = 0
      said do
        scene.pbHitAndHPLossAnimation([[eevee, 100, 0]])
        scene.pbHitAndHPLossAnimation([[onix, 100, 2], [rattata, 1, 1]])
      end
    end
    probe(:doll) do
      scene = field([1, 1])
      onix = scene.battle.battlers[1]
      onix.damageState = V18State.new(25, true)
      said { scene.pbHitAndHPLossAnimation([[onix, 125, 0]]) }
    end
    probe(:past_the_doll) do
      scene = field([1, 1])
      onix = scene.battle.battlers[1]
      onix.damageState = V18State.new(25, true)
      onix.hp = 90
      said { scene.pbHitAndHPLossAnimation([[onix, 100, 0]]) }
    end

    probe(:orders) { [[2, 2], [1, 2], [1, 1]].map { |sizes| said { field(sizes).pbCommandMenu(0) } } }
    probe(:orders_titles) do
      ["", "Action: Quick Throw"].map do |title|
        said { field([2, 2]).pbCommandMenuEx(2, [title, "Fight", "Bag", "Pokémon", "Run"]) }
      end
    end

    # What the choice of a target from the move menu says, the menu's opening left out.
    def choosing(sizes, picks)
      scene = field(sizes)
      scene.picks = picks
      log = []
      scene.pbFightMenu(0) do |_index|
        ret = nil
        log.concat(said { ret = scene.pbChooseTarget(0, :foe) })
        ret >= 0
      end
      log
    end
    probe(:cancelled) { choosing([1, 2], [-1, 1]) }
    probe(:from_the_bag) do
      scene = field([1, 2])
      scene.picks = [-1]
      scene.show("commandWindow")
      said { scene.pbChooseTarget(0, :foe) }
    end
    probe(:same_sizes) { choosing([1, 1], [1]) }

    probe(:target_info) do
      scene = field([2, 2])
      scene.pbFightMenu(0) { true }
      info = PokeAccess::Info
      saved = [info.info_text, info.row_text]
      scene.target_path = [1, 1, 2, 3, [nil, true, nil, true]]
      scene.picks = [-1, 3]
      rows = []
      result = scene.pbChooseTarget(0, :foe) { rows << [info.info_text, info.row_text] }
      cancelled = [info.info_text, info.row_text]
      confirmed = scene.pbChooseTarget(0, :foe)
      after = [info.info_text, info.row_text]
      scene.pbSelectBattler(1, 2)
      outside = [info.info_text, info.row_text]
      { :rows => rows, :before => saved, :result => result, :cancelled => cancelled,
        :confirmed => confirmed, :after => after, :outside => outside }
    end

    probe(:question_info) do
      scene = field([1, 1])
      scene.pbFightMenu(0) { true }
      before = [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
      during = nil
      question = "Will Nori change Pokémon?"
      answer = scene.pbShowCommands(question, %w[Yes No], 1) do
        during = [PokeAccess::Info.info_text, PokeAccess::Info.row_text]
      end
      [before, during, answer, [PokeAccess::Info.info_text, PokeAccess::Info.row_text]]
    end

    probe(:shift) { [[3, 3], [2, 2]].map { |sizes| said { field(sizes).pbFightMenu(0) { true } } } }
    probe(:paused_info) do
      scene = field([1, 1])
      PokeAccess::Info.set_info(:text, "Bone Club", "Bone Club")
      line = "Cubone gained 139 Exp. Points!"
      result = scene.pbDisplayPausedMessage(line)
      [result, scene.shown, PokeAccess::Info.info_text, PokeAccess::Info.row_text]
    end
    probe(:stat_panels) do
      panels = []
      PokeAccess::Hooks.wrap_kernel("pbTopRightWindow", "check_panel_info", :around) do |_args, nxt|
        panels << [PokeAccess::Info.info_text, PokeAccess::Info.row_text, PokeAccess.last_dialogue]
        nxt.call
      end
      PokeAccess::Info.set_info(:text, "Bone Club", "Bone Club")
      mon = Poke.build(:totalhp => 100, :attack => 100, :defense => 100, :spatk => 100, :spdef => 100, :speed => 100)
      field([1, 1]).pbLevelUp(mon, nil, 99, 98, 97, 96, 95, 94)
      [panels, PokeAccess::Info.info_text, PokeAccess::Info.row_text]
    end
    probe(:level_up) do
      mon = Poke.build(:totalhp => 100, :attack => 100, :defense => 100, :spatk => 100, :spdef => 100, :speed => 100)
      said { field([1, 1]).pbLevelUp(mon, nil, 99, 98, 97, 96, 95, 94) }
    end
  RUBY

  profile "generic", WORLD, PLAY

  test "a move's hit says what each target lost, in the order they are animated and ahead of the animation" do
    assert_equal [[loses("Eevee", 8, t(:bt_hp_exact, :hp => 92, :tot => 100)), false], ["animated 1", false],
                  [foe_loses("Onix", 42, 58), false], [foe_loses("Rattata", 1, 0), false], ["animated 2", false]],
                 played(:hits)
  end

  test "a hit its Substitute took is no loss of the target's own, but one past the doll is" do
    assert_equal [["animated 1", false]], played(:doll)
    assert_equal [[foe_loses("Onix", 10, 90), false], ["animated 1", false]], played(:past_the_doll)
  end

  test "the command menu says whose orders it asks for, by its question, where the player's side fields several" do
    double, two_foes, single = played(:orders)
    assert_equal [["What will Pikachu do?", false], ["Fight", false]], double
    assert_equal [[["Fight", false]]] * 2, [two_foes, single]
  end

  test "a menu whose title does not name the battler says its name" do
    assert_equal [[["Eevee", false], ["Fight", false]]] * 2, played(:orders_titles)
  end

  test "one against two, the target is said, and cancelling it says the move again, queued" do
    target = ["Onix, #{t(:bt_target_foe)}", true]
    first, again, last, *rest = played(:cancelled)
    assert_equal [target, target, []], [first, last, rest]
    assert_match(/\ATackle/, again[0])
    refute again[1], "queued"
  end

  test "a target cancelled from outside the move menu says no move, and one on one no target is said" do
    assert_equal [["Onix, #{t(:bt_target_foe)}", true]], played(:from_the_bag)
    assert_equal [], played(:same_sizes)
  end

  test "the target and its side own both keys only during selection, including a spread move" do
    result = played(:target_info)
    foe = "Onix, #{t(:bt_target_foe)}"
    ally = "Eevee, #{t(:bt_target_ally)}"
    other = "Rattata, #{t(:bt_target_foe)}"
    assert_equal [foe, foe, ally, other, "#{foe}. #{other}"].map { |line| [line, line] }, result[:rows]
    assert_match(/Tackle/, result[:before].first)
    assert_equal [-1, 3], [result[:result], result[:confirmed]]
    assert_equal [result[:before]] * 3, [result[:cancelled], result[:after], result[:outside]]
  end

  test "a battle question owns both info keys for its choice loop and restores the underlying move" do
    before, during, answer, after = played(:question_info)
    assert_match(/Tackle/, before.first)
    assert_equal ["Will Nori change Pokémon?"] * 2, during
    assert_equal 1, answer
    assert_equal before, after
  end

  test "the shift button is said as it comes up in a triple battle, and only there" do
    triple, double = played(:shift)
    assert_includes triple, [t(:bt_shift), false]
    refute_includes double, [t(:bt_shift), false]
  end

  test "the info keys read the paused battle line until it closes, then return to the previous selection" do
    line = "Cubone gained 139 Exp. Points!"
    assert_equal [line, [line, line, line], "Bone Club", "Bone Club"], played(:paused_info)
  end

  test "the two level-up panels each own the info keys and the repeat key while waiting" do
    gains = [[:st_hp, 1], [:st_atk, 2], [:st_def, 3], [:st_spatk, 4], [:st_spdef, 5], [:st_speed, 6]]
    line = gains.map { |key, n| t(:lvl_stat, :stat => t(key), :n => n) }.join(", ")
    total = "Max. HP, 100. Speed, 100"
    assert_equal [[[line, line, line], [total, total, total]], "Bone Club", "Bone Club"], played(:stat_panels)
  end

  test "a level-up says the gains by v18's order of old stats, then the panel of totals and not the gains' own" do
    gains = [[:st_hp, 1], [:st_atk, 2], [:st_def, 3], [:st_spatk, 4], [:st_spdef, 5], [:st_speed, 6]]
    line = gains.map { |key, n| t(:lvl_stat, :stat => t(key), :n => n) }.join(", ")
    assert_equal [[line, false], ["Max. HP, 100. Speed, 100", false]], played(:level_up)
  end

  private

  # The line of a loss on the player's side, in hit points.
  def loses(name, n, rest)
    t(:bt_hp_change, :name => name, :verb => t(:bt_lose), :n => n, :rest => rest)
  end

  # The line of a foe's loss, as the share of its bar.
  def foe_loses(name, n, left)
    t(:bt_hp_change_pct, :name => name, :verb => t(:bt_lose), :n => n, :rest => t(:bt_hp_pct, :n => left))
  end
end
