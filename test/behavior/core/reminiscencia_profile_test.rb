# The Pokemon Reminiscencia profile loaded whole over doubles with the shape of its scripts: the Pokocho maker stirred
# from the keyboard, the boxes' key and the return from them on the party screen, the PC's panel and the lines without a
# level, the fight buttons' figures, the options' help, the title's version and the databox's percentage. In a process of its own, since its overrides would reach the other tests here.
class ReminiscenciaProfileTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    NUMROWS = 8

    # 2479 Pokochos: the middle of the pot, and its quadrants and turns as the game reckons them from two mouse points.
    module CirclePoffin
      OXp = 320
      OYp = 240

      def self.checkQuadrant(x, y)
        return 1 if x > OXp && y <= OYp
        return 2 if x <= OXp && y < OYp
        return 3 if x < OXp && y >= OYp
        x >= OXp && y > OYp ? 4 : 0
      end

      def self.returnCos(x, y)
        side = [1, 3].include?(checkQuadrant(x, y)) ? (OXp - x).abs : (OYp - y).abs
        side / Math.hypot(OXp - x, OYp - y)
      end

      def self.clockwise?(a, b)
        qa, qb = checkQuadrant(*a), checkQuadrant(*b)
        qa == qb ? returnCos(*a) < returnCos(*b) : (qb - qa == 1 || (qb == 1 && qa == 4))
      end
    end

    # 2479 Pokochos, Poffin: a frame of play makes its arrow, reads the mouse twice and moves on to the next fire.
    class Poffin
      attr_accessor :guide, :level
      attr_reader :moves, :turns

      def initialize; @old = [320, 115]; @moves = []; @turns = []; @level = 1; end
      def createScene; :scene; end
      def createArrow; :arrow; end
      def nextLevel; :level; end
      def posMouse; [0, 0]; end
      def holdMouse?; false; end

      def play
        createArrow
        mouse = posMouse
        new = posMouse
        nextLevel
        return unless holdMouse? && Math.hypot(320 - mouse[0], 240 - mouse[1]) <= 125
        @moves.push(new)
        @turns.push(CirclePoffin.clockwise?(@old, new)) unless @old == new
        @old = new
      end
    end

    # 2110 PScreen_Party_NEW: the list, whose T key rebuilds it, opens the boxes and rebuilds it again.
    class PokemonScreen_Scene
      attr_accessor :party, :keys, :activecmd

      def initialize(party); @party = party; @activecmd = 0; @keys = []; @sprites = {}; end

      def pbChoosePokemon(_switching = false, _initialsel = -1)
        until @keys.empty?
          key = @keys.shift
          if key == :box
            pbHardRefresh
            pbPokeCenterPC { |storage| @party = storage.call(@party) if storage }
            pbHardRefresh
          else
            pbRefresh
          end
        end
        -1
      end

      def pbChangeSelection(_key, sel); sel; end
      def pbRefresh; :refreshed; end
      def pbHardRefresh; @activecmd = [@activecmd, @party.length - 1].min; end
      def pbShowCommands(_help, _commands, _index = 0, _heart = true); -1; end
    end

    # What the player does in the boxes: the party they leave, from the one they took.
    $in_the_boxes = nil
    def pbPokeCenterPC
      yield $in_the_boxes
    end

    # 0790 PokeBattle_MoveEffects: Hidden Power's type and power from the IVs.
    def pbHiddenPower(iv); [7, 50 + iv[0]]; end

    # 2140 PScreen_Options_NEW: the text box is empty as the screen opens, and each frame writes the focused row's help
    # once the windows have been updated.
    class PokemonOptionScene
      HELP = ["<ac>Añade restricciones a los Pokémon obtenibles.</ac>", "<ac>Ajusta la dificultad.</ac>"]
      Rows = Struct.new(:index) { def [](_row); 0; end }

      def pbStartScene(_inloadscreen = false)
        @sprites = { "textbox" => FakeTextWin.new, "option" => Rows.new(0) }
      end

      def pbOptions(rows)
        rows.each do |row|
          @sprites["option"].index = row
          pbUpdate
          @sprites["textbox"].text = HELP[row]
        end
        pbUpdate
      end
    end

    # 1740 MoveRelearner: the list painted as it opens and as the cursor moves, each move with its cost in Heart Scales.
    class MoveRelearnerScene
      Commands = Struct.new(:index, :top_item)
      def pbStartScene(pokemon, moves)
        @pokemon = pokemon
        @moves = moves
        @sprites = { "commands" => Commands.new(0, 0) }
        pbDrawMoveList
      end

      def pbDrawMoveList; :painted; end
      def moveCost(_category, _basedamage, _move); 2; end

      def to(row)
        @sprites["commands"].index = row
        pbDrawMoveList
      end
    end

    # 2090 PScreen_Load_NEW: the title writes the game's version as it is drawn; its buttons' loop, a frame here, starts
    # again after the options.
    VERSION_JUEGO = "2.3"
    class PokemonLoadScene
      def pbStartScene(_commands, _continue, _trainer, _framecount, _mapid)
        @index = 0
        pbDrawTextPositions(nil, [[_INTL("Versión " + VERSION_JUEGO), 10, 446, 0, nil, nil, true]])
      end

      def pbChoose(_commands)
        PokeAccess::Frame.run_pollers
        @index
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    def holding(key)
      was = Input.method(:press?)
      Input.define_singleton_method(:press?) { |*b| b[0] == key }
      yield
    ensure
      Input.define_singleton_method(:press?, was)
    end

    # The pot after a key held for some frames: where the spoon went and which turns the game took for clockwise.
    def stirred(key, frames)
      pot = Poffin.new
      holding(key) { frames.times { pot.play } }
      [pot.moves.length, pot.moves.uniq.length, pot.turns.count(true), pot.turns.count(false)]
    end
    probe(:stir_right) { stirred(Input::RIGHT, 60) }
    probe(:stir_left) { stirred(Input::LEFT, 60) }
    probe(:stir_none) { stirred(Input::UP, 60) }
    probe(:let_go) do
      pot = Poffin.new
      holding(Input::RIGHT) { pot.play }
      pot.play
      [pot.moves.length, pot.posMouse, pot.holdMouse?]
    end
    probe(:pot_opens) { said { Poffin.new.createScene } }
    probe(:arrow) do
      pot = Poffin.new
      said { [0, 0, 1, 1, 0].each { |way| pot.guide = way; pot.createArrow } }
    end
    probe(:fire) do
      pot = Poffin.new
      said { [1, 1, 2, 2, 3].each { |n| pot.level = n; pot.nextLevel } }
    end

    TRIO = [TestPoke.build(:name => "Bulbi"), TestPoke.build(:name => "Chispa"), TestPoke.build(:name => "Olas")]

    # The party list opened with the cursor on a member, the keys pressed on it and what the boxes leave.
    def list(cursor, keys, boxes = nil)
      scene = PokemonScreen_Scene.new(TRIO.dup)
      scene.activecmd = cursor
      scene.keys = keys
      $in_the_boxes = boxes
      yield scene if block_given?
      said { scene.pbChoosePokemon }
    end
    probe(:list_opens) { list(1, []) }
    probe(:box_key) { PokeAccess::KeyHints.key(:fast_travel, "T") }
    probe(:list_brief) do
      PokeAccess::Config.verbosity = :brief
      begin
        list(1, [])
      ensure
        PokeAccess::Config.verbosity = :full
      end
    end
    probe(:list_in_battle) do
      $insideBattle = true
      begin
        list(1, [])
      ensure
        $insideBattle = false
      end
    end
    probe(:list_again) do
      scene = PokemonScreen_Scene.new(TRIO.dup)
      said { 2.times { scene.pbChoosePokemon } }.length
    end
    probe(:boxes_leave_two) { list(2, [:box, :other], lambda { |party| [party[1], party[0]] }) }
    probe(:member) { PokeAccess::Party.member_line(TRIO[0]) }

    STORED = TestPoke.build(:name => "Olas", :level => 50, :hp => 10, :totalhp => 40, :status => 6)
    probe(:box_columns) do
      quiet = $VERBOSE
      $VERBOSE = nil
      seen = [8, 1, 0, -3, "8"].map { |n| Object.const_set(:NUMROWS, n); PokeAccess::Party.box_columns }
      Object.send(:remove_const, :NUMROWS)
      seen.push(PokeAccess::Party.box_columns)
      Object.const_set(:NUMROWS, 8)
      $VERBOSE = quiet
      seen
    end
    probe(:pc_line) { PokeAccess::Party.pc_line(STORED, ", fila 1") }
    probe(:pc_details) { PokeAccess::Party.pc_details(STORED) }
    probe(:pc_well) { PokeAccess::Party.pc_details(TestPoke.build(:hp => 40, :totalhp => 40, :shiny => true)).map { |t, _l| t } }
    probe(:pc_fainted) { PokeAccess::Party.pc_line(TestPoke.build(:name => "Olas", :hp => 0, :totalhp => 40)) }
    probe(:glance) { PokeAccess::Info.pokemon_info(STORED) }

    # 0830 PokeBattle_Scene's fight window over a battler: the move focused, as read_fight_move takes it.
    BattleMove = Struct.new(:id, :name, :type, :basedamage, :accuracy, :category, :pp, :totalpp)
    User = Struct.new(:moves, :iv)
    def fight(move)
      menu = Object.new
      menu.instance_variable_set(:@battler, User.new([move], [20, 0, 0, 0, 0, 0]))
      menu.instance_variable_set(:@index, 0)
      said { PokeAccess::Battle.read_fight_move(menu) }
    end
    HIDDEN = BattleMove.new(333, "Poder Oculto", 0, 1, 100, 1, 15, 15)
    probe(:fight_plain) { fight(BattleMove.new(33, "Placaje", 0, 40, 100, 0, 35, 35)) }
    probe(:fight_status) { fight(BattleMove.new(45, "Grunido", 0, 0, 0, 2, 40, 40)) }
    probe(:fight_hidden) { fight(HIDDEN) }
    probe(:hidden_info) { PokeAccess::Info.info_text }
    probe(:type_names) { [PokeAccess::Data.type_name(0), PokeAccess::Data.type_name(7)] }

    probe(:relearner) do
      $PokemonBag = Object.new
      def $PokemonBag.pbQuantity(_item); 7; end
      %w[brief medium full].map do |level|
        PokeAccess::Config.verbosity = level.to_sym
        scene = MoveRelearnerScene.new
        [said { scene.pbStartScene(TestPoke.build(:name => "Olas"), [33, 45]) }, said { scene.to(1) }, PokeAccess::Info.info_text]
      end
    end
    probe(:relearner_data) do
      [33, 45].map { |id| [PokeAccess::Data.move_name(id), PokeAccess::MoveInfo.by_id_via_data(id)] }
    end

    probe(:first_option) do
      scene = PokemonOptionScene.new
      scene.pbStartScene
      [[0], [1]].map do |rows|
        scene.pbOptions(rows)
        PokeAccess::Info.info_text
      end
    end
    probe(:title) do
      scene = PokemonLoadScene.new
      [said { scene.pbStartScene([], false, nil, 0, 0) }, said { scene.pbChoose([]) }, said { scene.pbChoose([]) }]
    end
    probe(:box_hp) do
      was = $PokemonSystem
      out = [0, 1].map do |option|
        $PokemonSystem = Struct.new(:porcentaje).new(option)
        [[1, 3], [30, 40], [40, 40], [1, 700], [0, 40]].map do |hp, tot|
          PokeAccess::Battle.shown_hp(TestPoke.build(:hp => hp, :totalhp => tot), true)
        end
      end
      $PokemonSystem = was
      out
    end

    probe(:box_types) do
      battler = Struct.new(:index, :name, :hp, :totalhp, :type1, :type2)
      out = [[0, 10, 11], [2, 10, 10], [1, 10, 11]].map do |index, one, two|
        PokeAccess::Battle.battler_state(battler.new(index, "Olas", 30, 40, one, two))
      end
      [out, [10, 11].map { |type| PokeAccess::Data.type_name(type) }]
    end

    probe(:own_names) do
      [PokeAccess::Party.status_word(6)] + [8, 9, 10].map { |w| PokeAccess::Battle.overworld_weather_name(w) }
    end
  RUBY

  profile "reminiscencia", WORLD, PLAY

  test "the profile's files load" do
    assert_equal [], played(:load_errors)
  end

  test "Right held stirs clockwise on the game's own reckoning, but where it crosses a quadrant, and Left the other way" do
    assert_equal [60, 60, 56, 4], played(:stir_right)
    assert_equal [60, 60, 4, 56], played(:stir_left)
    assert_equal [0, 0, 0, 0], played(:stir_none), "any other key leaves the pot to the mouse"
  end

  test "the key let go gives the pot back to the mouse" do
    assert_equal [1, [0, 0], false], played(:let_go)
  end

  test "the pot says its keys as it opens, each turn its arrow changes to and the fire as it grows" do
    assert_equal [[t(:rem_pokocho_keys), true]], played(:pot_opens)
    assert_equal [:rem_pokocho_right, :rem_pokocho_left, :rem_pokocho_right].map { |k| [t(k), false] }, played(:arrow)
    assert_equal [2, 3].map { |n| [t(:rem_pokocho_fire, :n => n), false] }, played(:fire)
  end

  test "the party list says the boxes' key after its first member, once, out of battle and with key hints" do
    member, key = played(:list_opens)
    assert_match(/\AChispa\b/, member[0])
    assert_equal [t(:rem_key_action, :key => played(:box_key), :action => t(:rem_box)), false], key
    assert_equal 1, played(:list_brief).length, "no hints at brief"
    assert_equal 1, played(:list_in_battle).length, "the key only refuses in battle"
    assert_equal 3, played(:list_again), "two members and one key"
  end

  test "back from the boxes the member under the cursor is read, and a new lead they left is not taken for a swap" do
    lines = played(:boxes_leave_two).map(&:first)
    assert_equal 3, lines.length, lines.inspect
    assert_equal played(:member), lines.last
  end

  test "a box's row holds what the game's cursor stride says, and the shared six where it says nothing usable" do
    assert_equal [8, 1, 6, 6, 6, 6], played(:box_columns)
  end

  test "a boxed Pokemon is read as its panel shows it: no level, no ability, the bar's share and the status" do
    assert_equal [[t(:pc_no_item), :medium], [t(:bt_hp_pct, :n => 25), :full], [t(:rem_help_alarm), :full]],
                 played(:pc_details)
    assert_match(/\AOlas( ♂)?, fila 1, /, played(:pc_line))
    assert_equal t(:pk_shiny), played(:pc_well).first
    assert_equal t(:bt_hp_pct, :n => 100), played(:pc_well).last, "a healthy one ends on its bar"
    assert_includes played(:pc_fainted), t(:pk_fainted)
  end

  test "the info key gives a Pokemon without the level the game never paints" do
    assert_match(/\A#{Regexp.escape(t(:pty_member_nolv, :name => 'Olas', :sex => '', :hp => 10, :tot => 40))}\. /,
                 played(:glance))
    refute_includes played(:glance), "50"
  end

  test "a fight move is said with the power and accuracy its button writes, before the PP" do
    line = played(:fight_plain).first.first
    assert_includes line, [t(:mv_power, :p => 40), t(:mv_acc, :a => 100), t(:mv_pp, :pp => 35, :tot => 35)].join(". ")
    assert_includes played(:fight_status).first.first,
                    [t(:mv_power, :p => t(:mv_power_none)), t(:mv_acc, :a => t(:mv_acc_perfect))].join(". ")
  end

  test "Hidden Power is said with its user's type and power, and so is it by the info key" do
    normal, own = played(:type_names)
    [played(:fight_hidden).first.first, played(:hidden_info)].each do |line|
      assert_includes line, t(:mv_type, :t => own)
      assert_includes line, t(:mv_power, :p => 70)
      refute_includes line, t(:mv_type, :t => normal)
    end
  end

  test "the move relearner says each move whole at full, with its place and its cost, and the Pokemon and the scales first" do
    brief, medium, full = played(:relearner)
    first, second = played(:relearner_data)
    cost = t(:rem_heartscale_cost, :n => 2, :item => t(:rem_heartscale_name))
    place = lambda { |move, i| t(:list_entry, :name => move[0], :n => i, :tot => 2) }
    assert_equal second[0], brief[1][0][0]
    assert_operator medium[1][0][0].length, :>, "#{place.call(second, 2)}, #{cost}".length
    assert_equal ["#{place.call(second, 2)}, #{cost}#{second[1][second[0].length..-1]}", true], full[1][0]
    opening = full[0][0][0]
    assert_match(/\A#{Regexp.escape(t(:rem_scales, :n => 7))}\. .*#{Regexp.escape("#{place.call(first, 1)}, #{cost}")}/, opening)
    assert_equal "#{second[1]} #{cost}", full[2]
  end

  test "the first row of the options has its help on the info key as they open, and each row its own" do
    assert_equal ["Añade restricciones a los Pokémon obtenibles.", "Ajusta la dificultad."], played(:first_option)
  end

  test "the title says its version once, queued behind the button it opens on" do
    play = t(:rem_title_play)
    assert_equal [[], [[play, true], ["Versión 2.3", false]], [[play, true]]], played(:title)
  end

  test "a databox's hit points are its figures, or with the game's option the percentage it writes, of two decimals" do
    figures = [[1, 3], [30, 40], [40, 40], [1, 700], [0, 40]].map { |hp, tot| t(:bt_hp_exact, :hp => hp, :tot => tot) }
    shares = [33.33, 75, 100, 0.14, 0].map { |n| t(:bt_hp_pct, :n => PokeAccess::I18n.number(n)) }
    assert_equal [figures, shares], played(:box_hp)
  end

  test "the HP line of the player's own battlers ends in the types their box draws, one alone when both are the same" do
    lines, types = played(:box_types)
    plain = t(:bt_state_nolevel, :name => "Olas", :hp => t(:bt_hp_exact, :hp => 30, :tot => 40))
    assert_equal ["#{plain}, #{t(:bt_type, :t => types.join(' '))}", "#{plain}, #{t(:bt_type, :t => types[0])}", plain], lines
  end

  test "the status and the weathers of the game's own are said in the mod's language" do
    assert_equal [:rem_help_alarm, :rem_w_puddles, :w_ash, :rem_w_fire].map { |k| t(k) }, played(:own_names)
  end
end
