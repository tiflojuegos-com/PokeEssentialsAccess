# The fight menu of the engine Reborn, Rejuvenation and Desolation share (games/rv_common/fight_menu_rv.rb), bound with
# core's gen-6 battle hooks over a FightMenuDisplay made here and opened as Rejuvenation's pbFightMenu opens it: the
# Z-Move and Terastallization buttons said as they come up, queued, and as they toggle, cutting in; while the Z-Move
# button is on, the Z-move in its move's place in the move line, as the buttons then paint it, and the move itself
# again once it is off or the menu opens anew; each line with the type its button paints, at the fight line's levels.
Harness.load_common("rv_common")

class RvFightMenuTest < PokeAccessTest
  T = PokeAccess::I18n

  # Rejuvenation's FightMenuDisplay as far as the hooks go: the battler it is set up for, a cursor that moves only onto
  # a move, and its four buttons (0 hidden, 1 shown, 2 pressed).
  Display = Class.new do
    attr_accessor :megaButton, :ultraButton, :teraButton, :zButton
    def initialize; @index = 0; @battler = nil; end
    def battler=(b); @battler = b; end
    def setIndex(v)
      return false unless @battler && @battler.moves[v]
      @index = v
      true
    end
  end

  # A battle move as the engine builds it: the symbol in move, and no id.
  Move = Struct.new(:move, :name, :type, :category, :pp, :totalpp)
  HYPER_VOICE = Move.new(:HYPERVOICE, "Hyper Voice", :NORMAL, :special, 10, 15)
  EMBER = Move.new(:EMBER, "Ember", :FIRE, :special, 25, 25)
  BLITZ = Move.new(:BREAKNECKBLITZ, "Breakneck Blitz", :NORMAL, :special, 0, 0)

  # A battler with its moves and the Z-moves they turn into (nil where none); its Z-move check takes a slot when its
  # flag says so, as the engine's does.
  class Fighter
    attr_reader :moves, :zmoves
    def initialize(moves, zmoves); @moves = moves; @zmoves = zmoves; end
    def pbCompatibleZMoveFromMove?(move, moveindex = false)
      !@zmoves[moveindex ? move : @moves.index(move)].nil?
    end
  end

  # Desolation's battler: a Z-crystal that suits every move, and no Z-moves to paint in their place.
  class PlainFighter
    attr_reader :moves
    def initialize(moves); @moves = moves; end
    def pbCompatibleZMoveFromMove?(_move, _moveindex = false); true; end
  end

  test "the Z-Move button coming up is said behind the move the menu opens on, queued" do
    with_menu { |menu| open(menu, fighter, 0, :zButton => [1]) }
    assert_equal [[line(HYPER_VOICE), true], [ready(:bt_m_zmove), false]], SpeakCapture.log
  end

  test "pressing Z-Move says it on, then the Z-move in the move's place with no PP of its own, queued" do
    with_menu do |menu|
      open(menu, fighter, 0, :zButton => [1])
      SpeakCapture.clear
      menu.zButton = 2
    end
    assert_equal [[toggled(:bt_special_on, :bt_m_zmove), true], [z_line(BLITZ), false]], SpeakCapture.log
  end

  test "while Z-Move is on, the cursor says the Z-move where a move has one and the move itself elsewhere" do
    with_menu do |menu|
      open(menu, fighter, 0, :zButton => [1, 2])
      SpeakCapture.clear
      menu.setIndex(1)
      menu.setIndex(0)
    end
    assert_equal [[line(EMBER), true], [z_line(BLITZ), true]], SpeakCapture.log
  end

  test "while Z-Move is on, the info key tells of the Z-move" do
    assert_match(/\ABreakneck Blitz\b/, z_sheet)
  end

  test "the info key tells of the Z-move with no PP, as its button paints none" do
    sheet = z_sheet
    assert_match(/\ABreakneck Blitz\. /, sheet)
    refute_match(/PP/, sheet)
  end

  test "the Z-move's line says its name at brief, its type from medium and its category in full" do
    lines = vb_levels do
      with_menu do |menu|
        open(menu, fighter, 0, :zButton => [1])
        menu.zButton = 2
      end
      SpeakCapture.last
    end
    assert_equal ["Breakneck Blitz", "Breakneck Blitz. #{type(BLITZ)}", z_line(BLITZ)], lines
  end

  test "the move and the Z-move in its place say the type Rejuvenation's buttons paint (pbMoveBattleSceneType)" do
    painted = lambda { |m, _b| [:HYPERVOICE, :BREAKNECKBLITZ].include?(m.move) ? :FAIRY : m.type }
    GameFunctions.with(:pbMoveBattleSceneType => painted) do
      with_menu do |menu|
        open(menu, fighter, 0, :zButton => [1])
        menu.zButton = 2
      end
    end
    fairy = T.t(:mv_type, :t => PBTypes.getName(:FAIRY))
    assert_equal [[["Hyper Voice", fairy, T.t(:cat_special), T.t(:mv_pp, :pp => 10, :tot => 15)].join(". "), true],
                  [ready(:bt_m_zmove), false], [toggled(:bt_special_on, :bt_m_zmove), true],
                  [["Breakneck Blitz", fairy, T.t(:cat_special)].join(". "), false]], SpeakCapture.log
  end

  test "without that function, the line says the type the engine's pbType gives, as Reborn and Desolation paint it" do
    pixilated = Class.new(Move) { def pbType(_attacker); :FAIRY; end }
    voice = pixilated.new(:HYPERVOICE, "Hyper Voice", :NORMAL, :special, 10, 15)
    with_menu { |menu| open(menu, Fighter.new([voice], [nil]), 0) }
    fairy = T.t(:mv_type, :t => PBTypes.getName(:FAIRY))
    assert_equal [[["Hyper Voice", fairy, T.t(:cat_special), T.t(:mv_pp, :pp => 10, :tot => 15)].join(". "), true]],
                 SpeakCapture.log
  end

  test "Rejuvenation's line says the types the field adds after the move's own and its boost last, from medium" do
    added = Class.new(Move) { def getSecondaryType(_attacker, _type, _opts = {}); [:FLYING]; end }
    press = added.new(:FLYINGPRESS, "Flying Press", :FIGHTING, :special, 10, 10)
    lines = vb_levels do
      GameFunctions.with(:pbFieldMoveHighlights => lambda { |_m, _b| :buff }) do
        with_menu { |menu| open(menu, Fighter.new([press], [nil]), 0) }
      end
      SpeakCapture.last
    end
    also = T.t(:reb_move_also_type, :t => PBTypes.getName(:FLYING))
    pp = T.t(:mv_pp, :pp => 10, :tot => 10)
    assert_equal ["Flying Press. #{pp}",
                  ["Flying Press", type(press), also, pp, T.t(:reb_move_boosted)].join(". "),
                  ["Flying Press", type(press), also, T.t(:cat_special), pp, T.t(:reb_move_boosted)].join(". ")], lines
  end

  test "Ctrl+T keeps the whole line at brief, the field's added types and mark among it, the Z-move's too" do
    added = Class.new(Move) { def getSecondaryType(_attacker, _type, _opts = {}); [:FLYING]; end }
    press = added.new(:FLYINGPRESS, "Flying Press", :FIGHTING, :special, 10, 10)
    PokeAccess::Config.verbosity = :brief
    rows = []
    GameFunctions.with(:pbFieldMoveHighlights => lambda { |_m, _b| :nerf }) do
      with_menu do |menu|
        open(menu, Fighter.new([press], [BLITZ]), 0, :zButton => [1])
        rows.push(PokeAccess::Info.row_text)
        menu.zButton = 2
        rows.push(PokeAccess::Info.row_text)
      end
    end
    weak = T.t(:reb_move_weakened)
    assert_equal [["Flying Press", type(press), T.t(:reb_move_also_type, :t => PBTypes.getName(:FLYING)),
                   T.t(:cat_special), T.t(:mv_pp, :pp => 10, :tot => 10), weak].join(". "),
                  [z_line(BLITZ), weak].join(". ")], rows
  ensure
    PokeAccess::Config.verbosity = :full
  end

  test "a rolled type is said as one, and added types are left unsaid where the move's own is among them" do
    rolled = Class.new(Move) { def getSecondaryType(_attacker, _type, _opts = {}); [:RAINBOW]; end }
    own = Class.new(Move) { def getSecondaryType(_attacker, _type, _opts = {}); [:FIRE, :WATER]; end }
    lines = [rolled.new(:WATERGUN, "Water Gun", :WATER, :special, 25, 25),
             own.new(:EMBER, "Ember", :FIRE, :special, 25, 25)].map do |m|
      with_menu { |menu| open(menu, Fighter.new([m], [nil]), 0) }
      SpeakCapture.last
    end
    assert_includes lines[0], T.t(:reb_move_random_type)
    refute_includes lines[1], T.t(:reb_move_also_type, :t => PBTypes.getName(:WATER))
  end

  test "Desolation's line takes its one added type and the field's mark from its buttons' pbFieldNotesBattle" do
    added = Class.new(Move) { def getSecondaryType(_attacker); :ICE; end }
    ember = added.new(:EMBER, "Ember", :FIRE, :special, 25, 25)
    buttons = Object.new
    def buttons.pbFieldNotesBattle(_move); 2; end
    with_menu do |menu|
      menu.instance_variable_set(:@buttons, buttons)
      open(menu, PlainFighter.new([ember]), 0)
    end
    assert_equal [[["Ember", type(ember), T.t(:reb_move_also_type, :t => PBTypes.getName(:ICE)), T.t(:cat_special),
                    T.t(:mv_pp, :pp => 25, :tot => 25), T.t(:reb_move_weakened)].join(". "), true]], SpeakCapture.log
  end

  test "releasing Z-Move says it off, then the move again" do
    with_menu do |menu|
      open(menu, fighter, 0, :zButton => [1, 2])
      SpeakCapture.clear
      menu.zButton = 1
    end
    assert_equal [[toggled(:bt_special_off, :bt_m_zmove), true], [line(HYPER_VOICE), false]], SpeakCapture.log
  end

  test "on a move with no Z-move, pressing Z-Move is said and the move is not said again" do
    with_menu do |menu|
      open(menu, fighter, 1, :zButton => [1])
      SpeakCapture.clear
      menu.zButton = 2
    end
    assert_equal [[toggled(:bt_special_on, :bt_m_zmove), true]], SpeakCapture.log
  end

  test "the menu opened again with the button left on says the move itself, then the button coming up" do
    with_menu do |menu|
      open(menu, fighter, 0, :zButton => [1, 2])
      SpeakCapture.clear
      open(menu, fighter, 0, :zButton => [1])
    end
    assert_equal [[line(HYPER_VOICE), true], [ready(:bt_m_zmove), false]], SpeakCapture.log
  end

  test "Desolation's battler keeps each move in place with Z-Move on, the button still said" do
    with_menu do |menu|
      open(menu, PlainFighter.new([HYPER_VOICE, EMBER]), 0, :zButton => [1])
      SpeakCapture.clear
      menu.zButton = 2
      menu.setIndex(1)
    end
    assert_equal [[toggled(:bt_special_on, :bt_m_zmove), true], [line(EMBER), true]], SpeakCapture.log
  end

  test "the Terastallization button is said as it comes up, queued, and as it toggles, cutting in, the move unsaid" do
    with_menu do |menu|
      open(menu, fighter, 0, :teraButton => [1])
      menu.teraButton = 2
      menu.teraButton = 1
    end
    assert_equal [[line(HYPER_VOICE), true], [ready(:bt_m_tera), false], [toggled(:bt_special_on, :bt_m_tera), true],
                  [toggled(:bt_special_off, :bt_m_tera), true]], SpeakCapture.log
  end

  test "a button that stays hidden, stays as it was or comes up pressed says nothing" do
    [[0, 0], [1, 1], [2, 2], [0, 2], [nil, 2], [1, 0], [2, 0], [1, 3]].each do |from, to|
      [:teraButton=, :zButton=].each do |setter|
        with_menu do |menu|
          menu.send(setter, from) unless from.nil?
          SpeakCapture.clear
          menu.send(setter, to)
        end
        assert_nothing_spoken "#{setter} from #{from.inspect} to #{to}"
      end
    end
  end

  test "each button keeps its state apart from the other and from core's Mega Evolution one" do
    with_menu do |menu|
      open(menu, fighter, 0, :megaButton => [1], :teraButton => [1], :zButton => [1])
      SpeakCapture.clear
      menu.zButton = 2
      menu.teraButton = 2
      menu.megaButton = 2
    end
    assert_equal [toggled(:bt_special_on, :bt_m_zmove), z_line(BLITZ), toggled(:bt_special_on, :bt_m_tera),
                  T.t(:bt_mega_on)], SpeakCapture.lines
  end

  test "the display holds the game's class name only while the hooks bind, not while a test runs" do
    held = with_menu { |_menu| Object.const_defined?(:FightMenuDisplay) ? Object.const_get(:FightMenuDisplay) : nil }
    refute_same Display, held
  end

  private

  # A battler with Hyper Voice, which turns into Breakneck Blitz, and Ember, which has no Z-move.
  def fighter
    Fighter.new([HYPER_VOICE, EMBER], [BLITZ, nil])
  end

  # The menu opened as Rejuvenation's pbFightMenu opens it: the battler set, the cursor put on slot, then each button
  # set hidden and then to each state given for it.
  def open(menu, battler, slot, states = {})
    menu.battler = battler
    menu.setIndex(slot)
    [:megaButton, :ultraButton, :teraButton, :zButton].each do |button|
      ([0] + (states[button] || [])).each { |v| menu.send("#{button}=", v) }
    end
  end

  # A move's line at full verbosity, as core's reader says it: name, type, category and PP.
  def line(m)
    [m.name, type(m), T.t(:cat_special), T.t(:mv_pp, :pp => m.pp, :tot => m.totalpp)].join(". ")
  end

  # A Z-move's line at full verbosity: name, type and category, with no PP.
  def z_line(m)
    [m.name, type(m), T.t(:cat_special)].join(". ")
  end

  def type(m)
    T.t(:mv_type, :t => PBTypes.getName(m.type))
  end

  # The line of a button coming up for mechanic name.
  def ready(name)
    T.t(:bt_special_ready, :name => T.t(name))
  end

  # The line of a button toggled (key on or off) for mechanic name.
  def toggled(key, name)
    T.t(key, :name => T.t(name))
  end

  # What the info key says of the first move with the Z button on.
  def z_sheet
    with_menu do |menu|
      open(menu, fighter, 0, :zButton => [1, 2])
      PokeAccess::Info.info_text.to_s
    end
  end

  # Yields a new display with core's gen-6 battle hooks and rv_common's fight menu bound to it.
  def with_menu
    load = lambda do
      Harness.named(:FightMenuDisplay => Display) do
        Harness.evaluate("core/battle/gen6/battle_g6.rb")
        PokeAccess::FightRV.bind
      end
    end
    Isolation.within_change(:menu, load) { yield Display.new }
  end
end
