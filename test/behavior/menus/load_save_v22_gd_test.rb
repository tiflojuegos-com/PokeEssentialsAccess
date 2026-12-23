# The v22 title and save screens (UI::LoadVisuals, UI::SaveVisuals): the focused command, the save Continue would
# load, the slot cycled through, and each slot's summary, the free one past the last save read as empty.
class LoadSaveV22GdTest < PokeAccessTest
  COMMANDS = { :continue => "Continuar", :new_game => "Partida nueva" }
  Player = Struct.new(:name, :pokedex, :party)
  Dex = Struct.new(:seen_count)
  Stats = Struct.new(:play_time)

  test "Continue says the command and a summary of the save it would load, with no number for the only one" do
    UI::LoadVisuals.new(COMMANDS, saves[0, 1]).set_index(:continue)
    assert_equal [["Continuar. #{ayoub}", true]], SpeakCapture.log
  end

  test "Continue numbers and summarises the slot the screen starts on when there are several" do
    UI::LoadVisuals.new(COMMANDS, saves, 1).set_index(:continue)
    assert_equal [["Continuar. #{PokeAccess::I18n.t(:load_slot, :n => 2, :tot => 2)}. #{marta}", true]], SpeakCapture.log
  end

  test "Continue with no saves says the command alone" do
    { "an empty save list" => [], "none at all" => nil }.each do |what, save_data|
      SpeakCapture.clear
      UI::LoadVisuals.new(COMMANDS, save_data).set_index(:continue)
      assert_equal [["Continuar", true]], SpeakCapture.log, what
    end
  end

  test "another command is said by its name alone" do
    UI::LoadVisuals.new(COMMANDS, saves).set_index(:new_game)
    assert_equal [["Partida nueva", true]], SpeakCapture.log
  end

  test "cycling the slot says its number out of the total and its save" do
    vis = UI::LoadVisuals.new(COMMANDS, saves)
    vis.set_slot_index(1)
    assert_equal [["#{PokeAccess::I18n.t(:load_slot, :n => 2, :tot => 2)}. #{marta}", true]], SpeakCapture.log
    SpeakCapture.clear
    vis.set_slot_index(0)
    assert_equal [["#{PokeAccess::I18n.t(:load_slot, :n => 1, :tot => 2)}. #{ayoub}", true]], SpeakCapture.log
  end

  test "cycling says the slot the screen settles on, past the first one the last" do
    UI::LoadVisuals.new(COMMANDS, saves).set_slot_index(-1)
    assert_equal [["#{PokeAccess::I18n.t(:load_slot, :n => 2, :tot => 2)}. #{marta}", true]], SpeakCapture.log
  end

  test "below the medium level the slot's number goes without the total" do
    vis = UI::LoadVisuals.new(COMMANDS, saves)
    said = vb_levels do
      SpeakCapture.clear
      vis.set_slot_index(1, true)
      SpeakCapture.lines.dup
    end
    bare = "#{PokeAccess::I18n.t(:load_slot_bare, :n => 2)}. #{marta}"
    whole = "#{PokeAccess::I18n.t(:load_slot, :n => 2, :tot => 2)}. #{marta}"
    assert_equal [[bare], [whole], [whole]], said, "brief, medium and full"
  end

  test "cycling with no saves says nothing" do
    UI::LoadVisuals.new(COMMANDS, nil).set_slot_index(1)
    assert_nothing_spoken
  end

  test "the save screen says the focused slot's summary" do
    UI::SaveVisuals.new(saves).set_index(1)
    assert_equal [[marta, true]], SpeakCapture.log
  end

  test "the save screen says the free slot past the last save as it writes it" do
    UI::SaveVisuals.new(saves).set_index(2)
    assert_equal [["Create a new save file", true]], SpeakCapture.log
  end

  test "the title screen says its command as it takes the keys, and again only after something else was said" do
    vis = UI::LoadVisuals.new(COMMANDS, saves)
    2.times { vis.navigate }
    first = "Continuar. #{PokeAccess::I18n.t(:load_slot, :n => 1, :tot => 2)}. #{ayoub}"
    assert_equal [[first, false]], SpeakCapture.log
    PokeAccess.speak("Opciones", true)
    SpeakCapture.clear
    vis.navigate
    assert_equal [first], SpeakCapture.lines
  end

  test "once saved, the message is said alone, not behind the slot's summary again" do
    vis = UI::SaveVisuals.new(saves)
    UI::Save.new(vis).save_game(0)
    assert_equal [["Ash saved the game.", false]], SpeakCapture.log
    vis.set_index(1)
    assert_equal 2, SpeakCapture.lines.length, "the slots are read again after it"
  end

  test "choosing the slot to save in says its help line, and back from a declined question the slot again before it" do
    vis = UI::SaveVisuals.new(saves)
    vis.set_index(0, true)
    vis.navigate
    help = ["Choose a file to save in.", false]
    assert_equal [[ayoub, true], help], SpeakCapture.log
    PokeAccess.speak("Do you want to overwrite this save file?", false)
    SpeakCapture.clear
    vis.navigate
    assert_equal [[ayoub, false], help], SpeakCapture.log
  end

  test "with a save deleted, what is left under the cursor is said once, by the loop, behind the message" do
    left = saves[1, 1]
    { left => "Continuar. #{marta}", [] => "Partida nueva" }.each do |save_data, line|
      vis = UI::LoadVisuals.new(COMMANDS, save_data)
      SpeakCapture.clear
      vis.refresh_after_save_file_deleted
      PokeAccess.speak("The save file was deleted.", false)
      vis.navigate
      assert_equal ["The save file was deleted.", line], SpeakCapture.lines
    end
  end

  test "a save's place, badges and day are said as its panel writes them" do
    t = PokeAccess::I18n
    place = Struct.new(:map).new(Struct.new(:map_id).new(7))
    stats = Struct.new(:play_time, :real_play_time, :real_time_saved).new(600, 3660, Time.local(2026, 12, 9, 10, 0).to_i)
    player = Player.new("Marta", nil, nil)
    player.define_singleton_method(:badge_count) { 3 }
    hash = { :player => player, :stats => stats, :map_factory => place, :variables => [0, 5] }
    said = GameFunctions.with(:pbGetMapNameFromId => lambda { |_id| "\\PN's Room \\v[1]" }) do
      [:play_time, :real_play_time].map { |clock| PokeAccess::LoadSaveV22.slot_summary(hash, clock) }
    end
    want = [[0, 10], [1, 1]].map do |h, m|
      [t.t(:load_save, :name => "Marta"), t.t(:load_at, :map => "Marta's Room 5"), t.t(:tr_badges, :n => 3),
       t.t(:load_play, :h => h, :m => m), t.t(:load_saved_on, :date => "9/12/2026")].join(". ")
    end
    assert_equal want, said
  end

  test "a slot's summary says only what its save holds" do
    t = PokeAccess::I18n
    {
      Player.new(nil, Dex.new(12), nil) => [t.t(:load_dex, :n => 12), t.t(:load_play, :h => 0, :m => 10)].join(". "),
      Player.new("Marta", nil, nil) => [t.t(:load_save, :name => "Marta"), t.t(:load_play, :h => 0, :m => 10)].join(". "),
      Player.new("Marta", Dex.new(12), []) =>
        [t.t(:load_save, :name => "Marta"), t.t(:load_dex, :n => 12), t.t(:load_play, :h => 0, :m => 10)].join(". ")
    }.each do |player, want|
      SpeakCapture.clear
      UI::SaveVisuals.new([["Game.rxdata", { :player => player, :stats => Stats.new(600) }]]).set_index(0, true)
      assert_equal [want], SpeakCapture.lines, "for #{player.inspect}"
    end
  end

  test "what the save screen writes over its panels is said after the slot" do
    vis = UI::SaveVisuals.new(saves)
    vis.instance_variable_set(:@access_save_header, PokeAccess::LoadSaveV22.save_header(
      [["1/2", :positions, 500, 4], ["Different adventure!", :positions, 8, 4]]))
    vis.set_index(1)
    assert_equal ["#{marta}. Different adventure!. 1/2"], SpeakCapture.lines
  end

  test "a save holding no player and no play time reads as empty" do
    UI::SaveVisuals.new([["Game.rxdata", {}]]).set_index(0, true)
    assert_equal [PokeAccess::I18n.t(:pc_empty)], SpeakCapture.lines
  end

  private

  # Two saves: Ayoub's, with a team of a Pikachu and an egg, and Marta's, with none.
  def saves
    pikachu = Poke.build(:species => :PIKACHU)
    egg = Poke.build(:species => :TOGEPI)
    def egg.egg?; true; end
    [["Game.rxdata", { :player => Player.new("Ayoub", Dex.new(80), [pikachu, egg]), :stats => Stats.new(7380) }],
     ["Game2.rxdata", { :player => Player.new("Marta", Dex.new(12), nil), :stats => Stats.new(600) }]]
  end

  # Ayoub's save as a slot summary says it.
  def ayoub
    t = PokeAccess::I18n
    [t.t(:load_save, :name => "Ayoub"), t.t(:load_dex, :n => 80), t.t(:load_play, :h => 2, :m => 3),
     t.t(:load_party, :list => "SpeciesPIKACHU, #{t.t(:pty_egg)}")].join(". ")
  end

  # Marta's save as a slot summary says it.
  def marta
    t = PokeAccess::I18n
    [t.t(:load_save, :name => "Marta"), t.t(:load_dex, :n => 12), t.t(:load_play, :h => 0, :m => 10)].join(". ")
  end
end
