# Vitro's events by what a sighted player sees (games/vitro/naming.rb), its quest markers, and the two puzzles that only show:
# the Persian statues of the Rocket hideout and the triangle of Origin Island. Loaded whole in a process of its own.
class VitroNamingTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    $VERBOSE = nil
    require File.join(Harness::ROOT, "test", "support", "world_builder")
    $game_self_switches = {}

    module MessageTypes
      TrainerNames = 14 unless const_defined?(:TrainerNames)
    end

    # The game's table of trainers' names in the language played.
    def pbGetMessageFromHash(type, text)
      $trainer_names && type == MessageTypes::TrainerNames ? ($trainer_names[text] || text) : text
    end

    class << $PokemonGlobal
      attr_accessor :storedRouteMon, :daycare
    end
    $PokemonGlobal.storedRouteMon = {}
    $PokemonGlobal.daycare = [[nil, 0], [nil, 0]]
  RUBY

  PLAY = <<-'RUBY'
    TALK = [TestCmd.new(101, ["Hola."])]

    class << PokeAccess::Data
      def trainer_type_name(id); "Clase#{id}"; end
    end

    def event(id, name, sprite, list = TALK, opts = {})
      page = TestPage.new({ :sprite => sprite, :list => list }.merge(opts))
      $game_map.events[id] = TestGameEvent.new(:id => id, :name => name, :x => id, :y => 5, :pages => [page])
    end

    def on_map(map_id)
      $game_map.map_id = map_id
      $game_map.events.clear
      PokeAccess::World::Mechanics.forget
      yield
    ensure
      $game_map.events.clear
    end

    def called(*args)
      ev = event(*args)
      [PokeAccess::Locator.target_name(ev), PokeAccess::Locator.event_category(ev)]
    end

    def names_play
      loc = PokeAccess::Locator
      tag = lambda { |who| [TestCmd.new(101, ["\\tg[#{who}]Hola."])] }
      probe(:cast) do
        on_map(8) do
          [called(1, "EV001", "trchar075"), called(2, "E4", "trchar069"), called(3, "Kurt", "Cesar_2"),
           called(4, "Tamao", "trchar086", tag.call("Chica Kimono")), called(5, "Tamao", "trchar089"),
           called(6, "Sem", "trchar007"), called(7, "Participante 1", "trchar010", tag.call("Kai"))]
        end
      end
      probe(:cast_language) do
        $trainer_names = { "Morti" => "Morty" }
        name = on_map(8) { called(1, "EV001", "trchar075")[0] }
        $trainer_names = nil
        name
      end
      probe(:kept_names) do
        on_map(8) do
          $game_variables[12] = 0
          $game_variables[14] = 0
          unmet = [called(1, "Silver", "trchar004", tag.call("Chico Pelirrojo"))[0], called(2, "Kris", "trchar001")[0]]
          $game_variables[12] = "Plata"
          $game_variables[14] = "Eco"
          met = [called(1, "Silver", "trchar004")[0], called(2, "Kris", "trchar000_4")[0], called(3, "KrisMalamar", "trchar001")[0]]
          $game_variables[12] = 0
          $game_variables[14] = 0
          [unmet, met]
        end
      end
      probe(:disguises) do
        on_map(115) do
          [called(1, "Petrel", "Director", tag.call("???"))[0], called(2, "Proton", "trchar058", tag.call("???"))[0]]
        end
      end
      probe(:people) do
        on_map(30) do
          people = [["THE ONLY ROADBLOCK", "Senora3"], ["EV002", "Nina"], ["Move Tutor", "trchar035"], ["Asistente 2", "Scientist_F"],
                    ["Repartidor!", "Repartidor"], ["Roughneck", "Roughneck_1"], ["EV007", "Consejitos"]].each_with_index.map do |row, i|
            called(i + 1, row[0], row[1])
          end
          shop = called(20, "Sus", "Consejitos", [TestCmd.new(355, ["pbPokemonMart([:POTION])"])])[0]
          [people, shop]
        end
      end
      probe(:glasses) { on_map(66) { called(1, "Sus", "Consejitos")[0] } }
      probe(:open_range) do
        on_map(41) do
          list = [TestCmd.new(355, ["trainer=createTrainer(15, \"Horacio\", party)\nresult = customTrainerBattle(trainer,_I(\"Chof\"))"])]
          called(16, "Trainer(1", "trchar015", list)[0]
        end
      end
      probe(:pokemon) do
        on_map(8) do
          [called(1, "Jefe/size(2,1)", "282s"), called(2, "EV002", "245_a"), called(3, "Gyarados/noShadow", "130s_swimming"),
           called(4, "Marill", "241"), called(5, "EV005", "Ho-oH Anim"), called(6, "Puerta", "001")]
        end
      end
      probe(:things) do
        on_map(8) do
          [["noShadow", "Fuente"], ["EV002", "Obra"], ["Ingreso/noShadow", "puertas"], ["Ingreso/noShadow", "electric"],
           ["Raikou/DarkTone", "Object ball"], ["Starters/noShadow", "balls"]].each_with_index.map { |row, i| called(i + 1, row[0], row[1], []) }
        end
      end
      probe(:item_ball) do
        on_map(8) { called(1, "Item", "Object ball", [TestCmd.new(111, [12, "Kernel.pbItemBall(PBItems::RARECANDY)"])])[0] }
      end
      probe(:spots) do
        on_map(11) do
          commons = [6, 7, 8, 32].map { |id| called(id, "size(2,1)", "", [TestCmd.new(117, [id])])[0] }
          calls = ["pbShowMap", "pbTradeLog", "pbBerryBlender", "Kernel.pbSetPokemonCenter"].each_with_index.map do |s, i|
            called(20 + i, "EV0", "", [TestCmd.new(355, [s])])[0]
          end
          sign = called(30, "EV030", "", [TestCmd.new(355, ["Kernel.pbSetPokemonCenter"]), TestCmd.new(101, ["Este PC está conectado."])])[0]
          makers = [event(31, "EV031", "", [TestCmd.new(355, ["pbDebugSurfTile"])]), $game_map.events[6]].map { |ev| loc.hidden?(ev) }
          [commons, calls, sign, makers]
        end
      end
      probe(:markers) do
        on_map(8) do
          %w[red blue green boss nada].each_with_index.map do |pic, i|
            loc.name_marks(event(i + 1, "EV001", "Senor", [TestCmd.new(108, ["quest_marker #{pic}"])] + TALK))
          end
        end
      end
      probe(:pillar) do
        on_map(155) do
          loc.target_name(event(3, "Arceus", "", TALK + [TestCmd.new(201, [0, 156, 9, 9, 0, 1])]))
        end
      end
    end

    def hideout_play
      loc = PokeAccess::Locator
      line = lambda { PokeAccess::Puzzles.state_line(PokeAccess::World::Mechanics.instance.spec) }
      assist = lambda do |on, blk|
        was = PokeAccess::Config.puzzle_assist
        PokeAccess::Config.puzzle_assist = on
        got = blk.call
        PokeAccess::Config.puzzle_assist = was
        got
      end
      probe(:statues) do
        on_map(80) do
          eyes = [1, 2, 0].map do |column|
            World.next_frame
            ev = event(1, "Trainer(4)", "Estatua Persian", TALK, :trigger => 2)
            ev.define_singleton_method(:pattern) { column }
            [loc.target_name(ev), loc.event_category(ev)]
          end
          button = event(52, "noShadow", "ObjectShine")
          plain = assist.call(false, lambda { [loc.target_name(button), PokeAccess::Puzzles.active?] })
          World.next_frame
          helped = assist.call(true, lambda { [loc.target_name(button), PokeAccess::Puzzles.active?, line.call] })
          $game_self_switches[[80, 2, "A"]] = true
          spent = assist.call(true, line)
          $game_self_switches.clear
          $game_switches[92] = true
          World.next_frame
          off = assist.call(true, lambda { PokeAccess::Puzzles.active? })
          $game_switches[92] = false
          [eyes, plain, helped, off, spent]
        end
      end
      probe(:triangle) do
        on_map(152) do
          $game_variables[48] = 0
          $game_player.x = 19
          $game_player.y = 18
          ev = event(3, "Triangulo1/noShadow", "Triangulo", [TestCmd.new(122, [48, 48, 1, 0, 1])])
          ev.instance_variable_set(:@x, 19)
          ev.instance_variable_set(:@y, 17)
          first = said { PokeAccess::Puzzles.tick }
          ev.instance_variable_set(:@x, 16)
          ev.instance_variable_set(:@y, 19)
          $game_variables[48] = 1
          moved = said { PokeAccess::Puzzles.tick }
          ev.instance_variable_set(:@x, 19)
          ev.instance_variable_set(:@y, 14)
          $game_variables[48] = 2
          again = said { PokeAccess::Puzzles.tick }
          plain = assist.call(false, lambda { line.call.to_s })
          helped = assist.call(true, lambda { line.call.to_s })
          $game_variables[48] = 10
          PokeAccess::Puzzles.tick
          $game_variables[48] = 0
          lost = said { PokeAccess::Puzzles.tick }
          $game_variables[48] = 11
          caught = [said { PokeAccess::Puzzles.tick }, PokeAccess::Puzzles.active?]
          $game_variables[48] = 0
          [first, moved, again, plain, helped, caught, loc.target_name(ev), lost]
        end
      end
    end

    def basement_play
      probe(:crates) do
        on_map(129) do
          crates = [[4, 17, 19], [5, 3, 18], [6, 7, 21]].map do |id, x, y|
            ev = event(id, "Size(2,2)noShadowBoulder", "Armario")
            ev.x = x
            ev.y = y
            ev
          end
          names = crates.map { |ev| PokeAccess::Locator.target_name(ev) }
          open = lambda do
            World.next_frame
            PokeAccess::Config.puzzle_assist = true
            PokeAccess::Puzzles.active?
          end
          shut = [open.call, PokeAccess::Puzzles.info_line]
          crates[0].y += 1
          crates[1].x -= 1
          part = [open.call, PokeAccess::Puzzles.info_line]
          crates[1].x -= 1
          crates[2].x -= 1
          [names, shut, part, open.call]
        end
      end
    end

    def ring_play
      probe(:parked) do
        on_map(53) do
          w = $game_map.width
          h = $game_map.height
          [[3, 0], [0, 2], [w - 1, h - 1], [3, 1]].each_with_index do |(x, y), i|
            ev = event(i + 1, "Silver", "trchar004")
            ev.x = x
            ev.y = y
          end
          door = event(5, "EV005", "", [TestCmd.new(201, [0, 1, 2, 3, 0, 0])])
          door.x = 3
          door.y = 0
          (1..5).map { |id| PokeAccess::Locator.hidden?($game_map.events[id]) ? true : false }
        end
      end
      probe(:web) { on_map(57) { called(2, "DoDo1", "gym_spider") } }
    end

    names_play
    ring_play
    hideout_play
    basement_play
  RUBY

  profile "vitro", WORLD, PLAY

  def object(key)
    [t(key), :objects]
  end

  test "the cast goes by the name the game gives them, a name box first for who has not said theirs" do
    names = ["Morti", "Bruno", "César", "Chica Kimono", "Komomo", "Marta", "Kai"]
    assert_equal names.map { |n| [n, :people] }, played(:cast)
  end

  test "the cast is said in the language the game is played in" do
    assert_equal "Morty", played(:cast_language)
  end

  test "the friend and the rival go by the names the game keeps, and by what is known until then" do
    assert_equal [["Chico Pelirrojo", t(:loc_person)], ["Plata", "Eco", "Eco"]], played(:kept_names)
  end

  test "a disguise says only what it looks like" do
    assert_equal ["Director", "Clase58"], played(:disguises)
  end

  test "anyone else goes by what their sheet shows, a shop by its trade" do
    people, shop = played(:people)
    keys = [:vitro_n_woman, :vitro_n_little_girl, :vitro_n_move_tutor, :vitro_n_assistant, :vitro_n_courier]
    assert_equal keys.map { |k| [t(k), :people] } + [["Clase13", :people], [t(:vitro_n_gym_guide), :people]], people
    assert_equal t(:loc_shopkeeper), shop
    assert_equal t(:vitro_n_man_glasses), played(:glasses)
  end

  test "a trainer whose sight lost its parenthesis goes by the class createTrainer gives" do
    assert_equal "Clase15", played(:open_range)
  end

  test "a Pokemon goes by the species its sheet draws, whatever the editor calls it" do
    species = [282, 245, 130, 241, 250].map { |n| ["Especie#{n}", :objects] }
    assert_equal species, played(:pokemon)[0, 5]
    assert_equal "Puerta", played(:pokemon)[5][0], "001 is the editor's own marker"
  end

  test "a thing goes by what it is, filed as an object, and an item ball by its item" do
    keys = [:vitro_n_fountain, :vitro_n_works_fence, :vitro_n_door, :vitro_n_electric_fence, :vitro_n_poke_ball, :vitro_n_poke_balls]
    assert_equal keys.map { |k| object(k) }, played(:things)
    refute_equal t(:vitro_n_poke_ball), played(:item_ball)
  end

  test "what the tiles draw goes by the common event or the screen it runs, and what only the makers use is hidden" do
    commons, calls, sign, makers = played(:spots)
    assert_equal [:vitro_n_bed, :loc_sign_tv, :loc_sign_bin, :loc_sign_vending].map { |k| t(k) }, commons
    assert_equal [:vitro_n_town_map, :loc_sign_computer, :vitro_n_blender, :loc_healing_machine].map { |k| t(k) }, calls
    assert_equal t(:loc_sign_computer), sign
    assert_equal [true, false], makers
  end

  test "a quest marker is said with the event under it" do
    marks = [:perseida_qm_red, :qm_excl_blue, :perseida_qm_green, :vitro_qm_boss].map { |k| [t(k)] } + [[]]
    assert_equal marks, played(:markers)
  end

  test "the pillar that asks for a word does not give it away with where it leads" do
    assert_equal t(:vitro_alph_pillar), played(:pillar)
  end

  test "a statue of the hideout says its eyes, and with the assist the button that shuts them and what they do" do
    eyes, plain, helped, off, spent = played(:statues)
    assert_equal [:vitro_hideout_statue_red, :vitro_hideout_statue_dark, :vitro_hideout_statue_blue].map { |k| object(k) }, eyes
    assert_equal [t(:vitro_n_sparkle), false], plain
    assert_equal [t(:vitro_hideout_button), true], helped[0, 2]
    assert_includes helped[2], PokeAccess.sentences([t(:vitro_hideout_hint), t(:vitro_hideout_first)])
    assert_includes spent, t(:vitro_hideout_hint)
    refute_includes spent, t(:vitro_hideout_first)
    refute off
  end

  test "the triangle of Origin Island says where it goes each time it is touched, and with the assist what is left" do
    first, moved, again, plain, helped, caught, name, lost = played(:triangle)
    assert_equal [], lost, "Deoxys gone, its triangle is not told of"
    left = PokeAccess::Routes::Text.steps([2, 4, 4, 4])
    up = PokeAccess::Routes::Text.steps([8, 8, 8, 8])
    assert_equal [], first
    assert_equal [t(:vitro_origin_moved, :at => left)], moved.map(&:first)
    assert_equal [t(:vitro_origin_moved, :at => up)], again.map(&:first)
    refute_includes plain, t(:vitro_origin_hint, :n => 9)
    assert_includes helped, t(:vitro_origin_hint, :n => 9)
    assert_equal [[], false], caught
    assert_equal t(:vitro_n_triangle), name
  end

  test "the store basement's crates go by crates, and its help lasts while one closes a way" do
    names, shut, part, moved = played(:crates)
    assert_equal [t(:vitro_crate)] * 3, names
    assert_equal [true, true, false], [shut[0], part[0], moved]
    assert_equal crates_line([17, 19, [2]], [3, 18, [4, 4]], [7, 21, [4]]), shut[1]
    assert_equal crates_line([2, 18, [4]], [7, 21, [4]]), part[1], "a crate out of the way is told no more, one half pushed is"
  end

  test "whoever waits on the map's outermost ring for a scene stays out of the list until it brings them in" do
    assert_equal [true, true, true, false, false], played(:parked)
  end

  test "a web of Azalea's gym is filed as an object" do
    assert_equal [t(:vitro_azalea_web, :col => t(:vitro_azalea_col_left), :dir => t(:vitro_azalea_dir_up)), :objects], played(:web)
  end

  # The basement's help for crates at x, y, each with the pushes it needs.
  def crates_line(*crates)
    pushes = crates.map { |x, y, way| t(:vitro_crate_push, :x => x, :y => y, :steps => PokeAccess::Routes::Text.steps(way)) }
    PokeAccess.sentences(pushes.push(t(:vitro_crates_hint)))
  end
end
