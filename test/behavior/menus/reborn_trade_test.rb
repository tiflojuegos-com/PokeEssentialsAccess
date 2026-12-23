# Reborn's online trade (games/reborn/online_trade.rb): the slots of both teams, empty ones and eggs among them, the
# partner's team as it arrives and an offer turned down, said as the trade plugin's reader says them and in place of the
# species the game hands its own reader; the card of the member offered, at the Pokemon choice's levels; the partner's
# offer as the game's reader says it, with its types; and the waits, there and in the lobby.
Harness.load_common("rv_common")

# The trade screen as Reborn's Online/Trade.rb runs it: main draws both headings and the player's icons, then updates and
# hands its reader the species under the selector as it moves; the selector moves only once the partner's team is in and
# until a member is offered; an offer received is shown and asked about within the update that finds it.
class RebornTradeScene
  # The window that says the wait.
  Shown = Struct.new(:visible)

  attr_accessor :index, :theirparty, :theirchosen, :waiting, :received, :listreceived, :answer, :asked
  attr_writer :frames

  def initialize
    @index = 1
    @waiting = Shown.new(false)
  end

  def tts(line); PokeAccess::OwnVoiceRV.relay(line); end

  def main
    mylist
    lastread = nil
    (@frames || []).each do |frame|
      frame.call(self)
      update
      if lastread != @index
        pk = @index <= 6 ? $Trainer.party[@index - 1] : (@theirparty || [])[@index - 7]
        tts("#{"Ana's" if @index > 6}#{getMonName(pk.species, pk.form)}") if pk
        lastread = @index
      end
    end
    :traded
  end

  def mylist
    pbDrawTextPositions(nil, [["Ame's list", 130, 6, 2, nil, nil], ["Ana's list", 385, 6, 2, nil, nil]])
  end

  def update
    their_info if @received && @pokemonselected
    their_list if @listreceived
    update_selector if !@pokemonselected && @theirparty
  end

  def update_selector; nil; end
  def their_list; @listreceived = false; end

  # The menu the accept key opens on a slot, left with Cancel.
  def check_input; PokeAccess.speak("What do you want to do?", true) if @menu; end
  def menu; @menu = true; check_input; @menu = false; end

  def offer
    show_information
    @waiting.visible = true
    @pokemonselected = true
  end

  def show_information
    @waiting.visible = false
    pkmn = $Trainer.party[@index - 1]
    pbDrawTextPositions(nil, card(pkmn, 4, 227)) unless pkmn.isEgg?
    tts("Your Pokémon: Level #{pkmn.level} #{pkmn.name}")
    :shown
  end

  def their_info
    @received = false
    @waiting.visible = false
    pbDrawTextPositions(nil, card(@theirchosen, 262, 485)) unless @theirchosen.isEgg?
    tts("Pokémon Offered:")
    tts("Level #{@theirchosen.level} #{@theirchosen.name}")
    tts("Species: #{getMonName(@theirchosen.species, @theirchosen.form)}")
    tts("Item: NO ITEM")
    tts("Ability: #{@theirchosen.ability}")
    @asked = PokeAccess::Info.info_text
    @answer == :no ? trade_declined : @waiting.visible = true
    :told
  end

  def trade_declined
    @waiting.visible = false
    @pokemonselected = false
    @theirchosen = nil
  end

  def card(pkmn, x, sign_x)
    moves = (0..3).map { |i| pkmn.moves[i] || "--" }
    rows = [[pkmn.name, 0], ["Lv: #{pkmn.level}", 27], [pkmn.ability, 257], [moves[0], 149], [moves[1], 175],
            [moves[2], 201], [moves[3], 227], [pkmn.item || "NO ITEM", 58]].map { |t, y| [t, x, y, 0, nil, nil] }
    rows.push([["♂", "♀"][pkmn.gender], sign_x, 60, false, nil, nil]) if [0, 1].include?(pkmn.gender)
    rows
  end
end

# The lobby's class: hosting puts the wait up, and an answer takes it down for its message and up again in one update.
class RebornLobby
  attr_accessor :answered

  def initialize; @waitgraph = RebornTradeScene::Shown.new(false); end
  def host; @waitgraph.visible = true; end

  def initiate_trade(_user, _player)
    @waitgraph.visible = false
    @waitgraph.visible = true
  end

  def tradeorbattle; end

  def update
    initiate_trade(1, "Ana") if @answered
    @answered = false
  end
end

class RebornTradeTest < PokeAccessTest
  V = PokeAccess::OwnVoiceRV
  TYPES = { :NORMAL => "Normal", :FIRE => "Fire", :FLYING => "Flying" }
  SPECIES = { :EEVEE => "Eevee", :CHARIZARD => "Charizard", :TOGEPI => "Togepi" }
  Mon = Struct.new(:species, :name, :level, :type1, :type2, :item, :gender, :moves, :ability, :egg) do
    def isEgg?; egg ? true : false; end
    def form; 0; end
  end
  Player = Struct.new(:name, :party)

  test "the trade opens on the player's first Pokemon, queued, its species under the team's heading and no more" do
    log = on_trade_screen { |scene| play(scene, lambda { |_s| nil }) }
    assert_equal [["Eevee, Ame's list, #{t(:list_pos, :i => 1, :n => 6)}", false]], log
  end

  test "each slot walked says its icon and its team, an egg as one and an empty place as empty, once" do
    log = on_trade_screen do |scene|
      scene.theirparty = [member(1), member(2)]
      play(scene, *[1, 2, 3, 4, 7, 8, 9].map { |i| lambda { |s| s.index = i } })
    end
    assert_equal [slot("Eevee", "Ame's list", 1), slot("Charizard", "Ame's list", 2), slot(t(:pty_egg), "Ame's list", 3),
                  slot(t(:pc_empty), "Ame's list", 4), slot("Charizard", "Ana's list", 1), slot(t(:pty_egg), "Ana's list", 2),
                  slot(t(:pc_empty), "Ana's list", 3)], log.map { |l| l[0] }
    assert_equal [false] + [true] * 6, log.map { |l| l[1] }
  end

  test "back from a slot's menu the slot is said again, queued" do
    log = on_trade_screen { |scene| play(scene, lambda { |s| s.menu }) }
    assert_equal [["What do you want to do?", true], [slot("Eevee", "Ame's list", 1), false]], log.last(2)
  end

  test "the partner's team is said, queued, as its icons are drawn, and the slot it leaves alone is not said again" do
    log = on_trade_screen do |scene|
      play(scene, lambda { |_s| SpeakCapture.clear }, lambda do |s|
        s.theirparty = [member(1), member(2)]
        s.listreceived = true
      end)
    end
    assert_equal [["Ana's list, Charizard, #{t(:pty_egg)}", false]], log
  end

  test "an offer the partner turns down is said, then the slot again, which the info key takes" do
    kept = nil
    log = on_trade_screen do |scene|
      scene.theirparty = [member(1)]
      declining = lambda do |s|
        SpeakCapture.clear
        s.trade_declined
      end
      play(scene, lambda { |s| s.offer }, declining, lambda { |_s| kept = scene_info })
    end
    back = slot("Eevee", "Ame's list", 1)
    assert_equal [[t(:online_trade_declined), false], [back, false]], log
    assert_equal back, kept
  end

  test "the info key holds the slot while the trade runs and forgets it as it closes" do
    inside, after = nil, :unread
    on_trade_screen do |scene|
      play(scene, lambda { |_s| inside = scene_info })
      after = scene_info
    end
    assert_equal [slot("Eevee", "Ame's list", 1), nil], [inside, after]
  end

  test "offering a member says its card as painted, top to bottom, its types beside the name, cutting in" do
    assert_equal [[eevee_card, true]], offering(1)
  end

  test "a member of two types has both said, in their order, and its four moves and held item as painted" do
    card = "Charizard, #{t(:pc_types, :t => 'Fire Flying')}, Lv: 36, Charcoal, ♂, Flamethrower, Air Slash, " \
           "Earthquake, Roost, Blaze"
    assert_equal [[card, true]], offering(2)
  end

  test "an egg offered, whose card paints nothing, is said as an egg, without the level the game hands its reader" do
    assert_equal [[t(:pty_egg), true]], offering(3)
  end

  test "the info key and Ctrl+T keep the whole card, at brief too" do
    kept = []
    [:full, :brief].each do |level|
      PokeAccess::Config.verbosity = level
      offering(1) { kept.push([scene_info, PokeAccess::Info.row_text]) }
    end
    assert_equal [[eevee_card, eevee_card]] * 2, kept
  ensure
    PokeAccess::Config.verbosity = :full
  end

  test "brief says the member's name, medium adds its types, full the whole card" do
    lines = vb_levels do
      SpeakCapture.clear
      offering(1).last[0]
    end
    assert_equal ["Eevee", "Eevee, #{t(:pc_types, :t => 'Normal')}", eevee_card], lines
  end

  test "the card is painted as the game's would" do
    shown = nil
    on_trade_screen { |scene| shown = scene.show_information }
    assert_equal :shown, shown
  end

  test "the partner's offer is said as the game's reader says it, its types after its species, and kept for the info key" do
    said, asked = received(member(1))
    lines = ["Pokémon Offered:", "Level 36 Charizard", "Species: Charizard, #{t(:pc_types, :t => 'Fire Flying')}",
             "Item: NO ITEM", "Ability: Blaze"]
    assert_equal lines.map { |l| [l, false] }, said
    assert_equal PokeAccess.sentences(lines), asked
  end

  test "an egg the partner offers is said as one, with nothing its panel leaves unpainted" do
    said, asked = received(member(2))
    assert_equal [["Pokémon Offered:", false], [t(:pty_egg), false]], said
    assert_equal "Pokémon Offered: #{t(:pty_egg)}", asked
  end

  test "an offer the player turns down says so after the offer's own lines" do
    said, _asked = received(member(2), :no)
    assert_equal [t(:pty_egg), t(:online_trade_declined)], said.map { |l| l[0] }.last(2)
  end

  test "once the offer is told, a species the game hands its reader has nothing added" do
    log = on_trade_screen do |scene|
      scene.theirchosen = member(1)
      scene.their_info
      SpeakCapture.clear
      V.relayed { V.relay("Species: Eevee") }
    end
    assert_equal [["Species: Eevee", false]], log
  end

  test "a wait is said once each time it comes up, queued" do
    log = on_trade_screen do |scene|
      [false, true, true, false, true].each do |up|
        scene.waiting.visible = up
        scene.update
      end
    end
    assert_equal [[t(:rv_online_waiting), false]] * 2, log
  end

  test "accepting the offer waits again, said though the window goes down and up within one update" do
    log = on_trade_screen do |scene|
      scene.offer
      2.times { scene.update }
      scene.theirchosen = member(1)
      scene.received = true
      2.times { scene.update }
    end
    assert_equal [t(:rv_online_waiting)] * 2, log.map { |l| l[0] }.grep(t(:rv_online_waiting))
    assert_equal t(:rv_online_waiting), log.last[0], "after the offer's own lines"
  end

  test "the lobby's wait is said again after an answer's message, within one update, and after its menu" do
    lobby = RebornLobby.new
    log = on_trade_screen do
      lobby.host
      2.times { lobby.update }
      lobby.answered = true
      2.times { lobby.update }
      lobby.tradeorbattle
      2.times { lobby.update }
    end
    assert_equal [[t(:rv_online_waiting), false]] * 3, log
  end

  private

  # Runs the trade's main over frames, each a lambda given the scene before that frame's update.
  def play(scene, *frames)
    scene.frames = frames
    scene.main
  end

  # What was said as the partner's offer came in for a member already offered, answered yes or no, and what the info key
  # held as it was asked about.
  def received(mon, answer = nil)
    asked = nil
    said = on_trade_screen do |scene|
      scene.answer = answer
      scene.offer
      SpeakCapture.clear
      scene.theirchosen = mon
      scene.theirparty = []
      scene.their_info
      asked = scene.asked
    end
    [said, asked]
  end

  # What was said as the player offered the member at the selector's index (1 to 3), the block run with its card up.
  def offering(index)
    on_trade_screen do |scene|
      scene.index = index
      scene.show_information
      yield if block_given?
    end
  end

  def scene_info; PokeAccess::Info.info_text; end

  # What was said while the block ran, given a trade scene, with Reborn's relay of the game's reader and its trade reader
  # as the profile loads them, the player's party of three and the game's type and species names in. The trainer and the
  # game's reader are put back after.
  def on_trade_screen
    trainer, reader = $Trainer, $tts
    with_files("games/reborn/own_voice.rb", "games/reborn/online_trade.rb",
               named: { :Scene_Trade => RebornTradeScene, :Connect => RebornLobby }) do
      { :@active => true, :@live => [], :@only => [], :@last_frame => nil, :@cut_first => false }
        .each { |iv, value| V.instance_variable_set(iv, value) }
      $Trainer = Player.new("Ame", (0..2).map { |i| member(i) })
      GameFunctions.with(:getTypeName => lambda { |ty| TYPES[ty].to_s },
                         :getMonName => lambda { |species, _form = 0| SPECIES[species] }) { yield RebornTradeScene.new }
    end
    SpeakCapture.log
  ensure
    $Trainer, $tts = trainer, reader
  end

  # An Eevee, a Charizard or an egg, by number from 0.
  def member(i)
    [Mon.new(:EEVEE, "Eevee", 12, :NORMAL, nil, nil, 1, ["Tackle", "Tail Whip"], "Run Away", false),
     Mon.new(:CHARIZARD, "Charizard", 36, :FIRE, :FLYING, "Charcoal", 0,
             ["Flamethrower", "Air Slash", "Earthquake", "Roost"], "Blaze", false),
     Mon.new(:TOGEPI, "Egg", 1, :NORMAL, nil, nil, 2, ["Tackle"], "Run Away", true)][i]
  end

  # A slot's line: what its icon shows, its team's heading and its place of six.
  def slot(icon, heading, place)
    "#{icon}, #{heading}, #{t(:list_pos, :i => place, :n => 6)}"
  end

  # Eevee's card as said: name, type, level, no item, sex sign, its two moves and its ability.
  def eevee_card
    "Eevee, #{t(:pc_types, :t => 'Normal')}, Lv: 12, NO ITEM, ♀, Tackle, Tail Whip, Run Away"
  end

  # The Spanish text of an i18n key.
  def t(key, vars = {})
    PokeAccess::I18n.t(key, vars)
  end
end
