# The appearance pbChangePlayer puts on (core/menus/appearance.rb): said with its number and, where it has one, its
# gender, only when it changes; Insurgence puts the same one on again on every map transfer, and a refused id changes
# nothing.
class AppearanceChangeTest < PokeAccessTest
  # A trainer type's gender as the engine's helper answers it: 0 boy, 1 girl, 2 either.
  BOY = 0
  GIRL = 1
  EITHER = 2

  # GameData::PlayerMetadata (v21 on): each appearance's trainer type, by its id.
  class PlayerMetadata
    def self.get(id); Struct.new(:trainer_type).new(:"POKEMONTRAINER_#{id}"); end
  end

  test "says the appearance pbChangePlayer puts on, numbered from one, interrupting" do
    [0, 3, 7].each do |id|
      SpeakCapture.clear
      with_player_id(-1) { pbChangePlayer(id) }
      assert_equal [[t(:ap_number, :n => id + 1), true]], SpeakCapture.log, "appearance #{id}"
    end
  end

  test "says nothing when pbChangePlayer puts on the appearance already in use" do
    with_player_id(2) { pbChangePlayer(2) }
    assert_nothing_spoken
  end

  test "says nothing when the game refuses the appearance" do
    with_player_id(0) { [9, -1].each { |id| pbChangePlayer(id) } }
    assert_nothing_spoken
  end

  test "adds whether the appearance is a boy or a girl, by its trainer type" do
    { BOY => :ap_boy, GIRL => :ap_girl }.each do |gender, key|
      SpeakCapture.clear
      with_trainer_types(gender) { with_player_id(-1) { pbChangePlayer(1) } }
      assert_equal ["#{t(:ap_number, :n => 2)}, #{t(key)}"], SpeakCapture.lines, "trainer type gender #{gender}"
    end
  end

  test "adds the player's own gender where the trainer type is of either" do
    with_trainer(Struct.new(:gender).new(GIRL)) do
      with_trainer_types(EITHER) { with_player_id(-1) { pbChangePlayer(1) } }
    end
    assert_equal ["#{t(:ap_number, :n => 2)}, #{t(:ap_girl)}"], SpeakCapture.lines
  end

  test "numbers the appearances as they come where GameData keeps a PlayerMetadata, from one elsewhere" do
    { PlayerMetadata => 2, nil => 3 }.each do |metadata, n|
      SpeakCapture.clear
      with_game_data(metadata) { with_player_id(-1) { pbChangePlayer(2) } }
      assert_equal [t(:ap_number, :n => n)], SpeakCapture.lines, "PlayerMetadata #{metadata.inspect}"
    end
  end

  test "adds the gender of the trainer type GameData's PlayerMetadata gives the appearance" do
    with_game_data(PlayerMetadata) do
      GameFunctions.with(:pbGetTrainerTypeGender => lambda { |type| type == :POKEMONTRAINER_2 ? GIRL : nil }) do
        with_player_id(-1) { pbChangePlayer(2) }
      end
    end
    assert_equal ["#{t(:ap_number, :n => 2)}, #{t(:ap_girl)}"], SpeakCapture.lines
  end

  test "says the appearance asked for where the engine keeps no readable record" do
    meta = $PokemonGlobal.singleton_class
    meta.send(:alias_method, :pa_readable_player_id, :playerID)
    meta.send(:define_method, :playerID) { raise NoMethodError, "playerID" }
    with_player_id(0) { pbChangePlayer(4) }
    assert_equal [t(:ap_number, :n => 5)], SpeakCapture.lines
  ensure
    meta.send(:alias_method, :playerID, :pa_readable_player_id)
    meta.send(:remove_method, :pa_readable_player_id)
  end

  test "reads the appearance in use from the player where the engine keeps it there, else from the save" do
    with_player_id(2) do
      assert_equal 3, with_trainer(Struct.new(:character_ID).new(3)) { PokeAccess::Appearance.current_id }, "v19 on"
      assert_equal 2, PokeAccess::Appearance.current_id, "gen 6"
    end
  end

  test "describes both directional character choices before the player selects either one" do
    interpreter = directional_choice('pbChangePlayer(1)', 'pbChangePlayer(2)')
    result = [['Left', 'Right'], 2, [0, 1]]
    with_game_data(PlayerMetadata) do
      genders = { :POKEMONTRAINER_1 => BOY, :POKEMONTRAINER_2 => GIRL }
      GameFunctions.with(:pbGetTrainerTypeGender => lambda { |type| genders[type] }) do
        PokeAccess::Appearance.describe_directional_choices(interpreter, result)
      end
    end

    assert_equal ["Left, #{t(:ap_number, :n => 1)}, #{t(:ap_boy)}",
                  "Right, #{t(:ap_number, :n => 2)}, #{t(:ap_girl)}"], result[0]
    assert_equal [2, [0, 1]], result[1..-1]
    assert_equal ['Left', 'Right'], interpreter.instance_variable_get(:@list)[0].parameters[0]
  end

  test "describes all three visual choices when each branch picks one distinct appearance" do
    labels = ['Left', 'Middle', 'Right']
    interpreter = directional_choice('pbChangePlayer(3)', 'pbChangePlayer(1)', 'pbChangePlayer(5)')
    result = [labels.dup, 3, [0, 1, 2]]
    with_game_data(PlayerMetadata) do
      genders = { :POKEMONTRAINER_3 => GIRL, :POKEMONTRAINER_1 => GIRL, :POKEMONTRAINER_5 => GIRL }
      GameFunctions.with(:pbGetTrainerTypeGender => lambda { |type| genders[type] }) do
        PokeAccess::Appearance.describe_directional_choices(interpreter, result)
      end
    end
    refute_equal labels, result[0]
    assert_equal labels.zip([3, 1, 5]).map { |label, id| "#{label}, #{t(:ap_number, :n => id)}, #{t(:ap_girl)}" }, result[0]
    assert_equal [3, [0, 1, 2]], result[1..-1]
    assert_equal labels, interpreter.instance_variable_get(:@list)[0].parameters[0]
  end

  test "leaves a three-way choice alone when a branch is duplicated or the menu filters it" do
    labels = ['Left', 'Middle', 'Right']
    unrelated = directional_choice('pbChangePlayer(3)', 'pbChangePlayer(3)', 'pbChangePlayer(5)')
    real = directional_choice('pbChangePlayer(3)', 'pbChangePlayer(1)', 'pbChangePlayer(5)')
    with_game_data(PlayerMetadata) do
      duplicate = [labels.dup, 3, [0, 1, 2]]
      PokeAccess::Appearance.describe_directional_choices(unrelated, duplicate)
      assert_equal labels, duplicate[0]
      filtered = [['Left', 'Right'], 3, [0, 2]]
      PokeAccess::Appearance.describe_directional_choices(real, filtered)
      assert_equal ['Left', 'Right'], filtered[0]
    end
  end

  test "leaves movement choices, unavailable appearances and hidden choice mappings alone" do
    cases = [[directional_choice('pbMoveRoute(1)', 'pbMoveRoute(2)'), [['Left', 'Right'], 2, [0, 1]]],
             [directional_choice('pbChangePlayer(1)', 'pbChangePlayer(2)'), [['Right'], 1, [1]]],
             [directional_choice('pbChangePlayer(1)', 'pbChangePlayer(1)'), [['Left', 'Right'], 2, [0, 1]]]]
    with_game_data(PlayerMetadata) do
      cases.each do |interpreter, result|
        before = result[0].dup
        PokeAccess::Appearance.describe_directional_choices(interpreter, result)
        assert_equal before, result[0]
      end
    end
    result = [['Left', 'Right'], 2, [0, 1]]
    PokeAccess::Appearance.describe_directional_choices(directional_choice('pbChangePlayer(1)', 'pbChangePlayer(2)'), result)
    assert_equal ['Left', 'Right'], result[0]
  end

  private

  def directional_choice(*scripts)
    command = Struct.new(:code, :indent, :parameters)
    labels = scripts.length == 2 ? ['Left', 'Right'] : ['Left', 'Middle', 'Right']
    list = [command.new(102, 0, [labels, labels.length])]
    scripts.each_with_index do |script, option|
      list.push(command.new(402, 0, [option]), command.new(102, 1, [['Yes', 'No'], 2]),
                command.new(402, 1, [0]), command.new(355, 2, [script]), command.new(404, 1, []))
    end
    list.push(command.new(404, 0, []))
    interpreter = Object.new
    interpreter.instance_variable_set(:@list, list)
    interpreter.instance_variable_set(:@index, 0)
    interpreter
  end

  # The mod's line for key in the running language.
  def t(key, args = {})
    PokeAccess::I18n.t(key, args)
  end

  # Runs the block with the gen-6 save's appearance record at id, put back afterwards.
  def with_player_id(id)
    was = $PokemonGlobal.instance_variable_get(:@playerID)
    $PokemonGlobal.playerID = id
    yield
  ensure
    $PokemonGlobal.instance_variable_set(:@playerID, was)
  end

  # Runs the block with trainer as the player, answering the block's value.
  def with_trainer(trainer)
    was = $Trainer
    $Trainer = trainer
    yield
  ensure
    $Trainer = was
  end

  # Runs the block with the gen-6 metadata giving every appearance a trainer type of the given gender.
  def with_trainer_types(gender)
    Object.const_set(:MetadataPlayerA, 8)
    GameFunctions.with(:pbGetMetadata => lambda { |map, field| map == 0 && field == 9 ? [:POKEMONTRAINER_B] : nil },
                       :pbGetTrainerTypeGender => lambda { |type| type == :POKEMONTRAINER_B ? gender : nil }) { yield }
  ensure
    Object.send(:remove_const, :MetadataPlayerA)
  end

  # Runs the block on a GameData engine, keeping the appearances in metadata as GameData::PlayerMetadata where given.
  def with_game_data(metadata)
    Object.const_set(:GameData, Module.new)
    GameData.const_set(:PlayerMetadata, metadata) if metadata
    yield
  ensure
    Object.send(:remove_const, :GameData)
  end
end
