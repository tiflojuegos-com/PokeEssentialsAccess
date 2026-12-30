# Rejuvenation 14's lines its own reader says and the mod's readers had left out, with its whole profile loaded: whose
# turn the commands are for in a double battle, the Ball's target said again on each throw, the team preview an
# Inspect paints at the end of its report, and the trainer card's level cap. In a process of its own, since a class
# under the battle scene's name would stand in the way of the other tests' stand-ins.
class RejuvenationBattlePromptsTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil

    # The engine's data cache, by which rv_common knows its engine.
    class RvCache
      def pkmn; {}; end
      def moves; {}; end
      def abil; {}; end
    end
    $cache = RvCache.new

    # The game's reader, which the relay follows.
    def tts(text, _interrupt = false, lowercase: nil); text; end

    LEVELCAPS = [18, 25, 30, 35, 40, 45, 50, 55, 60]

    Battler = Struct.new(:name, :pokemon)
    Battle = Struct.new(:doublebattle, :battlers, :scene)

    # The command menu's display: the question in its box and the commands.
    class CommandMenuDisplay
      attr_reader :index
      def setTexts(value); @title = value[0]; end
      def index=(value); @index = value; end
    end

    # The scene up to its menus: the command menu's opening, and the Ball's target, which B leaves at -1 without
    # deselecting (Battle_Scene.rb:4989-5019).
    class PokeBattle_Scene
      def initialize(battle); @battle = battle; end
      def pbCommandMenuEx(_index, texts, _mode = 0)
        window = CommandMenuDisplay.new
        window.setTexts(texts)
        window.index = 0
      end
      def pbUpdateSelected(index); index; end
      def pbChooseBallTarget(_index)
        pbUpdateSelected(1)
        yield if block_given?
        -1
      end
      def pbChooseTargetOneSide(_index, _target, special: false); each_foe { yield }; end
      def pbChooseTargetAcupressure(_index); each_foe { yield }; end
      def each_foe
        [1, 3].each do |slot|
          pbUpdateSelected(slot)
          yield
        end
        3
      end
    end

    # The Inspect report as 14.0.32 runs it (Battle_Inspect.rb:139-300, 616-651): the team preview painted beside a
    # trainer's battler, which the game words only for its reader, then the report shown.
    Msg = Struct.new(:text)
    def pbShowInspect(_msgwindow, _rows); nil; end
    def drawPartyPreview(_pkmnindex); nil; end
    def ttsPartyPreview(_pkmnindex)
      tts("Youngster Ben\nRemaining Pokémon: 2, Rattata: 50% HP, 1 unrevealed Pokémon")
    end
    def pbShowBattleStats(chosenindex, _currentindex = nil)
      drawPartyPreview(chosenindex) if $trainer_battle
      pbShowInspect(Msg.new("Inspecting Rattata:"), ["Rattata", "HP: 50%"])
    end
  RUBY

  PLAY = <<-'RUBY'
    def team; [Battler.new("Pikachu", 1), Battler.new("Gyarados", 1), Battler.new("Eevee", 1), Battler.new("Onix", 1)]; end
    def prompts; ["What will\nEevee do?", "Fight", "Bag", "Pokémon", "Run"]; end

    probe(:doubles) { said { PokeBattle_Scene.new(Battle.new(true, team)).pbCommandMenuEx(2, prompts) } }
    probe(:singles) { said { PokeBattle_Scene.new(Battle.new(false, team)).pbCommandMenuEx(0, prompts) } }
    probe(:balls) do
      scene = PokeBattle_Scene.new(Battle.new(true, team))
      said { 2.times { scene.pbChooseBallTarget(0) } }
    end
    probe(:ball_info) do
      scene = PokeBattle_Scene.new(Battle.new(true, team))
      info = PokeAccess::Info
      info.set_info(:text, "Poké Ball", "Poké Ball")
      info.add_to_row("In Bag: 5", :bag)
      rows = []
      results = 2.times.map do
        scene.pbChooseBallTarget(0) { rows << [info.info_text, info.row_text] }
      end
      after = [info.info_text, info.row_text]
      scene.pbUpdateSelected(3)
      { :rows => rows, :results => results, :after => after, :outside => [info.info_text, info.row_text] }
    end
    probe(:one_side_info) do
      info = PokeAccess::Info
      { :pbChooseTargetOneSide => [0, :SingleOpposing], :pbChooseTargetAcupressure => [0] }.map do |meth, args|
        info.set_info(:text, "Pound", "Pound, Normal")
        rows = []
        answer = PokeBattle_Scene.new(Battle.new(true, team)).send(meth, *args) { rows << [info.info_text, info.row_text] }
        { :rows => rows, :answer => answer, :after => [info.info_text, info.row_text] }
      end
    end
    probe(:card) { said { PokemonTrainerCardScene.new(0).pbDrawTrainerCardFront }.last }
    PokeAccess::Battle.set_battle(Battle.new(false, team, PokeBattle_Scene.new(nil)))
    probe(:inspect_trainer) do
      $trainer_battle = true
      said = said { pbShowBattleStats(1) }
      [said, PokeAccess::Info.info_text]
    end
    probe(:inspect_wild) do
      $trainer_battle = false
      pbShowBattleStats(1)
      PokeAccess::Info.info_text
    end
  RUBY

  profile "rejuvenation", WORLD, PLAY

  test "a double battle's command menu says whose turn it is, as painted, queued ahead of the command" do
    assert_equal [["What will Eevee do?", false], ["Fight", false]], played(:doubles)
  end

  test "a single battle's command menu leaves the turn's line out" do
    assert_equal [["Fight", false]], played(:singles)
  end

  test "each Ball thrown in doubles says its first target, also after one left with B" do
    line = ["Gyarados, #{t(:bt_target_foe)}", true]
    assert_equal [line, line], played(:balls)
  end

  test "the Ball's target owns both keys until B and the item and count return" do
    seen = played(:ball_info)
    target = "Gyarados, #{t(:bt_target_foe)}"
    assert_equal [[target, target]] * 2, seen[:rows]
    assert_equal [-1, -1], seen[:results]
    assert_equal ["Poké Ball", "Poké Ball. In Bag: 5"], seen[:after]
    assert_equal seen[:after], seen[:outside]
  end

  test "the engine's choices for a one-side move and for Acupressure own both keys, and the move returns" do
    foes = %w[Gyarados Onix].map { |name| "#{name}, #{t(:bt_target_foe)}" }
    played(:one_side_info).each do |seen|
      assert_equal foes.map { |line| [line, line] }, seen[:rows]
      assert_equal [3, ["Pound", "Pound, Normal"]], [seen[:answer], seen[:after]]
    end
  end

  test "the trainer card's front ends with the level cap the badges held set" do
    assert_equal [t(:rv_level_cap, :n => 18), false], played(:card)
  end

  test "an Inspect's report ends with the team preview it paints, said only on the info key" do
    said, info = played(:inspect_trainer)
    assert_equal [], said, "the preview the game words for its reader is kept, not said"
    assert_equal "Inspecting Rattata: Rattata. HP: 50%. Youngster Ben. " \
                 "Remaining Pokémon: 2, Rattata: 50% HP, 1 unrevealed Pokémon", info
  end

  test "a wild battler's report, which paints no preview, ends with its rows" do
    assert_equal "Inspecting Rattata: Rattata. HP: 50%", played(:inspect_wild)
  end
end
