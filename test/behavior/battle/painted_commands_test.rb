# The command buttons of the games on gen-6 scripts that cut them from a picture with other words than the menu was given
# (CommandMenuButtons): each button is said as it is painted.
class PaintedCommandsTest < PokeAccessTest
  # The gen-6 command window and its display, whose setTexts hands the window the labels after the message.
  Window = Struct.new(:commands) do
    def initialize(commands); super; @commands = commands; end
  end
  class Display
    def initialize(texts); @window = Window.new(texts); end
  end

  FIGHT = ["Luchar", "Mochila", "Pokémon", "Huir"].freeze

  test "without a game's own picture a button is said as the text it was given" do
    assert_equal FIGHT, said(FIGHT)
  end

  test "Iberia's buttons are said by the Spanish words painted, in a fight and in the Safari Zone" do
    with_files("games/lostie_common/iv_stars.rb", "games/iberia/constants.rb") do
      assert_equal [t(:bt_cmd_fight), t(:bt_cmd_bag), "Pokémon", t(:bt_cmd_run)], said(["Fight", "Bag", "Pokémon", "Run"])
      assert_equal [t(:rem_o_pokeball), t(:bt_cmd_bait), t(:bt_cmd_rock), t(:bt_cmd_run)], said(["Ball", "Bait", "Rock", "Run"])
      assert_equal [t(:bt_cmd_call)], said(["Call"])
    end
  end

  test "the bag's button is Bolsa in Edas, Perseida, Realidea and Reminiscencia, and Bag stays in an English game" do
    %w[edas perseida realidea reminiscencia].each do |game|
      with_files("games/#{game}/constants.rb") do
        assert_equal ["Luchar", t(:rem_menu_bag), "Pokémon", "Huir"], said(FIGHT), game
        assert_equal ["Fight", "Bag"], said(["Fight", "Bag"]), "#{game} in English"
      end
    end
  end

  test "Awakening's bag button is Objetos, or Bolsa on its second picture, and a trainer battle's last one Huir" do
    with_files("games/awakening/battle_commands.rb") do
      texts = ["Luchar", "Inventario", "Pokémon", "Llamar"]
      words = [false, true].map { |altered| $game_switches[302] = altered; said(texts) }
      assert_equal [["Luchar", t(:rel_radial_bag), "Pokémon", t(:bt_cmd_run)],
                    ["Luchar", t(:rem_menu_bag), "Pokémon", t(:bt_cmd_run)]], words
    end
  end

  test "the Safari Zone's rock is Roca in Opalo and Africanus" do
    %w[opalo africanus].each do |game|
      with_files("games/#{game}/constants.rb") do
        assert_equal ["Ball", "Cebo", t(:bt_cmd_rock), "Huir"], said(["Ball", "Cebo", "Piedra", "Huir"]), game
      end
    end
  end

  private

  # What each button of a menu given texts says as the cursor reaches it.
  def said(texts)
    display = Display.new(texts)
    SpeakCapture.clear
    texts.each_index { |i| PokeAccess::Battle.read_command(display, i, true) }
    SpeakCapture.lines.dup
  end

  def t(key, vars = nil); PokeAccess::I18n.t(key, vars); end
end
