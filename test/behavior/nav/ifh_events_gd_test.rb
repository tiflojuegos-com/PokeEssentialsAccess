require File.expand_path("../../support/profile_process", File.dirname(__FILE__))

# Infinite Fusion Hoenn's profile loaded whole, over a world shaped as the game's: its map events said by what they show
# (naming.rb), the icons over their heads (npc_icons.rb and the "symbols" bubbles), the furniture of a secret base
# (furniture.rb), the wild Pokemon that appear with an animation (wild_notice.rb) and the PokeNav's theme (pokenav.rb).
class IfhEventsGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    MAP_SECRET_BASES = 64
    class OverworldPokemonEvent
      attr_accessor :id, :map_id, :name, :x, :y, :character_name, :pokemon
      def initialize(id, opts)
        @id = id; @name = "OW_normal"; @x = opts[:x]; @y = opts[:y]; @map_id = opts[:map]; @character_name = opts[:sheet]
      end

      def setup_pokemon(shiny, chain = false); @pokemon = Struct.new(:shiny?).new(shiny); @part_of_pokeradar_chain = chain; end
    end
    class PokeRadar_UI; def set_text(_text, _x, _y); end; end
    def spawn_pokeradar_pokemon(_species, _level)
      return unless $spawned
      $game_map.events[$spawned.id] = $spawned
      $spawned.setup_pokemon($spawned.character_name.include?("Shiny"), true)
      PokeRadar_UI.new.set_text("PokeRadar Chain: 2", 1, 1)
    end
    class PokemonPokegearScreen
      def toggleDarkMode; $Trainer.pokenav.darkMode = !$Trainer.pokenav.darkMode; end
    end
    class SecretBaseController
      def moveSecretBaseItem(id, _old = nil); $game_temp.moving_furniture = id; end
      def rotateFurniture; $game_player.direction = 4; end
      def rotateSecretBaseItem(event); event.direction = 8; end
      def placeFurnitureAtCurrentPosition(_id, _dir); $game_temp.moving_furniture = nil if $room; end
      def resetFurniture(_id); $game_temp.moving_furniture = nil; end
    end
    def rotate_held_furniture_right; $game_player.direction = 6 if $game_temp.moving_furniture; end
    def rotate__held_furniture_left; $game_player.direction = 2 if $game_temp.moving_furniture; end
    def getEnteredSecretBase; $base; end
    def isPlayerFemale; $female ? true : false; end
    def get_default_rival_name; $female ? "Brendan" : "May"; end
    def get_hoenn_character_name(name); name == "Norman" ? "Norman (fr)" : name; end
  RUBY

  PLAY = <<-'RUBY'
    require File.join(Harness::ROOT, "test/support/world_builder")
    CLASSES = %w[AROMALADY BLACKBELT COOLTRAINER_F TEAM_AQUA_GRUNT_M TEAM_MAGMA_GRUNT_M SCHOOLMATE_JR SCIENTIST YOUNGSTER POKEFAN_F]
    SPECIES = %w[RALTS LOTAD WINGULL SHROOMISH ODDISH ZORUA ZIGZAGOON]
    PokeAccess::Data.define_singleton_method(:trainer_type_name) { |id| CLASSES.include?(id.to_s) ? "<#{id}>" : nil }
    PokeAccess::Data.define_singleton_method(:species_name) { |id| id.to_s.capitalize }
    PokeAccess::Locator.define_singleton_method(:species_key) { |n| SPECIES.include?(n.to_s) ? n.to_sym : nil }
    LOC = PokeAccess::Locator

    # An event of the map as its live page draws it.
    def drawn(name, sheet, opts = {})
      page = TestPage.new(:sprite => sheet, :list => opts[:list] || [TestCmd.new(101, ["Hi"])])
      ev = TestGameEvent.new(:id => opts[:id] || 5, :name => name, :x => opts[:x] || 5, :y => opts[:y] || 5, :pages => [page])
      ev.direction = opts[:row] || 2
      column = opts[:column] || 0
      ev.define_singleton_method(:pattern) { column }
      $game_map.events[ev.id] = ev
      LOC.clear_verdicts
      ev
    end

    def name_of(name, sheet, opts = {}); LOC.target_name(drawn(name, sheet, opts)); end
    def filed(name, sheet); LOC.event_category(drawn(name, sheet)); end

    probe(:people) do
      [["EV007", "NPC_Hoenn_AromaLady"], ["karate", "NPC_karate_m"], ["Ace", "NPC_Hoenn_AceTrainer_F"],
       ["aqua_invaded", "NPC_Hoenn_Aqua_Grunt_M"], ["EV032", "NPC_Hoenn_Schoolmate_Junior"], ["EV004", "NPC_scientist_m"],
       ["npc", "NPC_youngster3"], ["EV009", "NPC_Hoenn_Pokeman_F"]].map { |n, s| name_of(n, s) }
    end
    probe(:song_makers) do
      [90, 33].map do |map|
        ev = drawn("note .sl", "invisible", :id => 15)
        ev.define_singleton_method(:map_id) { map }
        PokeAccess::HoennNaming.event_name(ev)
      end
    end
    probe(:gym_guide) do
      cuts = [TestCmd.new(101, ["Do you want a trim?"]), TestCmd.new(355, ["hairShop(list,true,m)"])]
      [name_of("GymHypeMan", "NPC_Hoenn_GymMan", :list => cuts), name_of("Hairstyle", "NPC_shopkeeper_f", :list => cuts)]
    end
    probe(:traveller) { %w[johto kalos].map { |region| name_of("exotic pokemon Quests", "traveller_#{region}") } }
    probe(:looks) do
      [["EV014", "NPC_oldman2"], ["EV019", "NPC_Fat"], ["DeliveryMan", "NPC_postman"], ["Receptionist_left", "NPC_tech_f"],
       ["EV009", "NPC_Hoenn_Uncle"], ["Day Care Man", "NPC_oldman2"]].map { |n, s| name_of(n, s) }
    end
    probe(:characters) do
      [["GymLeader", "NPC_Hoenn_Leader_Roxanne"], ["archie", "NPC_Hoenn_Magma_Maxie"], ["mr stone2", "NPC_Hoenn_MrStone"],
       ["Dad", "NPC_Hoenn_Leader_Norman"], ["Tabitha", "NPC_Hoenn_Aqua_Exec_F"]].map { |n, s| name_of(n, s) }
    end
    probe(:kept) { [name_of("Stern", "NPC_oldman2"), name_of("peeko", "POKEMON_WINGULL_perched"), name_of("ADVENTURER_KALOS", "walk")] }
    probe(:family) do
      [false, true].map do |female|
        $female = female
        [name_of("mom_male", "NPC_Hoenn_BrendanMom"), name_of("mom_female", "NPC_Hoenn_MayMom"), name_of("rival_brother", "NPC_Hoenn_Max")]
      end
    end
    probe(:pokemon) do
      [["ParasIdle", "POKEMON_ZIGZAGOON"], ["Trade", "POKEMON_RALTS"], ["Zorua", "Followers/LOTAD"], ["Zorua", "POKEMON_ZORUA"],
       ["EV062", "fusion_shroomish_oddish"], ["EV030", "fusion_MOVER"]].map { |n, s| name_of(n, s) }
    end
    probe(:day_care) do
      global = $PokemonGlobal
      $PokemonGlobal = Struct.new(:daycare).new([[Struct.new(:name).new("Rufo")], [nil]])
      out = [name_of("DayCare_water1", "Followers/LOTAD"), PokeAccess::HoennNaming.day_care_name(2)]
      $PokemonGlobal = global
      out
    end
    probe(:things) do
      [["lilypad.sl", "lilypad"], ["shroomish2", "POKEMON_ODDISH_hiding"], ["BOAT.sl size(4,1)", "boat_alpha"], ["trash", ""],
       ["Shell hiddenitem", ""], ["Note", "Objects_Hoenn"]].map { |n, s| name_of(n, s) }
    end
    probe(:frames) do
      [["nests", 2], ["nests", 8], ["nests2", 4], ["birthday", 6], ["graffiti_logo", 2], ["graffiti_logo", 4]].map { |s, row| name_of("nest", s, :row => row) } +
        [name_of("egg.sl", "nests2", :row => 6, :column => 1), name_of("size(2,1)", "beachball_special", :row => 4)]
    end
    probe(:filed) { [filed("lilypad.sl", "lilypad"), filed("switch size(1,2).sl", "lighting_button"), filed("EV007", "NPC_Hoenn_AromaLady")] }

    def bubble_over(row, column, opts = {})
      $game_map.events.clear
      who = drawn("Cutter", "NPC_Hoenn_Karate", :id => 45, :x => 54, :y => 43)
      over = drawn("dialog.sl", "symbols", { :id => 68, :x => 54, :y => 42, :row => row, :column => column }.merge(opts))
      over.define_singleton_method(:opacity) { opts[:opacity] || 255 }
      [who, over]
    end

    probe(:bubbles) do
      [[2, 0], [2, 1], [4, 0], [4, 1], [4, 2], [4, 3], [6, 0], [6, 1], [6, 2], [6, 3]].map { |row, column| LOC.name_marks(bubble_over(row, column)[0]) }
    end
    probe(:bubble_listed) { bubble_over(2, 0).map { |ev| LOC.hidden?(ev) } }
    probe(:bubble_elsewhere) { [LOC.name_marks(bubble_over(2, 0, :x => 55)[0]), LOC.name_marks(bubble_over(2, 0, :opacity => 0)[0])] }
    probe(:icons) do
      $game_map.events.clear
      [[:@show_quest_icon], [:@show_dialog_icon], [:@show_trade_icon], [:@show_tutor_icon], [:@show_quest_icon, :@show_tutor_icon], []].map do |flags|
        ev = drawn("EV001", "NPC_oldman")
        flags.each { |f| ev.instance_variable_set(f, true) }
        LOC.name_marks(ev)
      end
    end

    def wild(id, opts = {})
      OverworldPokemonEvent.new(id, { :x => $game_player.x + 3, :y => $game_player.y, :map => $game_map.map_id, :sheet => "Followers/LOTAD" }.merge(opts))
    end

    probe(:shiny) do
      [said { wild(70, :sheet => "Followers/Shiny/LOTAD").setup_pokemon(true) }, said { wild(71).setup_pokemon(false) },
       said { wild(73).setup_pokemon(true) },
       said { wild(72, :map => $game_map.map_id + 1).setup_pokemon(true) }]
    end
    probe(:radar) do
      $game_map.events.clear
      $spawned = wild(80)
      found = said { spawn_pokeradar_pokemon(:LOTAD, 5) }
      $spawned = nil
      failed = said { spawn_pokeradar_pokemon(:LOTAD, 5) }
      $spawned = wild(81, :sheet => "Followers/Shiny/LOTAD")
      [found, failed, said { spawn_pokeradar_pokemon(:LOTAD, 5) }]
    end

    probe(:theme) do
      $Trainer = Struct.new(:pokenav).new(Struct.new(:darkMode).new(false))
      2.times.map { said { PokemonPokegearScreen.new.toggleDarkMode } }
    end

    Item = Struct.new(:instanceId, :name, :getMainEvent)
    $game_temp = Struct.new(:moving_furniture, :moving_furniture_oldItemPosition).new
    chair = drawn("SECRET_BASE_ITEM", "player/SecretBases/Furniture/red_chair.png")
    $base = Struct.new(:layout).new(Struct.new(:items).new([Item.new("chair_1", "Red Chair", chair)]))
    BASE = SecretBaseController.new
    probe(:furniture) { [LOC.target_name(chair), LOC.event_category(chair)] }
    probe(:held) { said { BASE.moveSecretBaseItem("chair_1", [3, 3]) } }
    probe(:turned) { [said { rotate_held_furniture_right }, said { rotate__held_furniture_left }, said { BASE.rotateFurniture }] }
    probe(:menu_queues) do
      BASE.rotateFurniture
      after = PokeAccess::Menus.read_queued?(Object.new)
      PokeAccess.speak("otra", true)
      [after, PokeAccess::Menus.read_queued?(Object.new)]
    end
    probe(:no_room) { said { BASE.placeFurnitureAtCurrentPosition("chair_1", 2) } }
    probe(:placed) { $room = true; said { BASE.placeFurnitureAtCurrentPosition("chair_1", 2) } }
    probe(:turned_free) { said { rotate_held_furniture_right } }
    probe(:turned_in_place) { said { BASE.rotateSecretBaseItem(chair) } }
    probe(:ended) do
      [[3, 3], nil].map do |old|
        BASE.moveSecretBaseItem("chair_1", old)
        $game_temp.moving_furniture_oldItemPosition = old
        said { BASE.resetFurniture("chair_1") }
      end
    end
  RUBY

  profile "infinitefusion_hoenn", WORLD, PLAY, "gamedata"

  test "the profile loads whole and what it declares here binds" do
    assert_equal [], played(:load_errors)
    ours = %w[PokemonPokegearScreen SecretBaseController rotate_held PokeRadar_UI setup_pokemon spawn_pokeradar]
    assert_equal [], (played(:missing_hooks) + played(:absent_functions)).select { |m| ours.any? { |o| m.to_s.include?(o) } }
  end

  test "people are said by the class of their sheet, whatever the editor called them" do
    assert_equal %w[<AROMALADY> <BLACKBELT> <COOLTRAINER_F> <TEAM_AQUA_GRUNT_M> <SCHOOLMATE_JR> <SCIENTIST> <YOUNGSTER> <POKEFAN_F>],
                 played(:people)
  end

  test "the Gym's guide, who cuts hair once its Leader is beaten, is no shopkeeper" do
    assert_equal [t(:if_ho_gym_guide), t(:loc_shopkeeper)], played(:gym_guide)
  end

  test "the traveller of the marts' quests is said as one, whatever region's clothes are drawn" do
    assert_equal [t(:if_traveller)] * 2, played(:traveller)
  end

  test "a look no trainer class has is said in words, and a role the editor alone tells keeps its own" do
    assert_equal [:if_old_man, :if_man, :if_ho_postman, :if_receptionist, :if_ho_uncle, :if_ho_day_care_man].map { |k| t(k) },
                 played(:looks)
  end

  test "a sheet drawn for one character says who it is, in the game's language, over a name left from someone else" do
    assert_equal ["Roxanne", "Maxie", "Mr. Stone", "Norman (fr)", "Shelly"], played(:characters)
  end

  test "a name of the game's own stays, and a traveller is said with the region" do
    assert_equal ["Stern", "peeko", t(:if_ho_adventurer, :region => "Kalos")], played(:kept)
  end

  test "the undrawn spot between the two recruits making up a song is said as one of them, on their map alone" do
    camp, elsewhere = played(:song_makers)
    assert_equal ["<TEAM_MAGMA_GRUNT_M>", nil], [camp, elsewhere]
  end

  test "each mother is the player's or the rival's by the player's gender" do
    assert_equal [[t(:if_mom), t(:if_rival_mom, :name => "May"), t(:if_ho_rival_brother, :name => "May")],
                  [t(:if_rival_mom, :name => "Brendan"), t(:if_mom), t(:if_ho_rival_brother, :name => "Brendan")]], played(:family)
  end

  test "a Pokemon is said by the species its sheet shows, a disguised Zorua as any wild one, never as a Zorua" do
    assert_equal ["Zigzagoon", "Ralts", t(:loc_wild, :name => "Lotad"), "Zorua",
                  t(:if_ho_fusion, :a => "Shroomish", :b => "Oddish"), t(:if_ho_fusion_any)], played(:pokemon)
  end

  test "a Pokemon left at the Day Care is said by its own name" do
    assert_equal ["Rufo", nil], played(:day_care)
  end

  test "things are said as what they are, by their sheet or by the editor's name for a map tile" do
    assert_equal [:if_lilypad, :if_ho_leaves, :if_ho_boat, :if_ho_trash, :if_ho_shell, :if_ho_note].map { |k| t(k) }, played(:things)
  end

  test "a thing whose sheet draws another state on each row or column says the one drawn" do
    keys = [:if_nest_egg, :if_nest_empty, :if_ho_egg, :if_ho_garland, :if_ho_logo_aqua, :if_ho_logo_magma,
            :if_nest_empty, :if_ho_ball_pile]
    assert_equal keys.map { |k| t(k) }, played(:frames)
  end

  test "things are filed with the objects, those a puzzle names too, and people with the people" do
    assert_equal [:objects, :objects, :people], played(:filed)
  end

  test "the bubble over someone is said with them, by the picture it draws, and a blank one is not" do
    keys = [:if_icon_dialog, :if_icon_quest, :if_icon_egg, :if_icon_clothes, :if_icon_hair, :if_icon_hat,
            :if_icon_hm, :if_icon_magma, :if_icon_aqua]
    assert_equal keys.map { |k| [t(k)] }.push([]), played(:bubbles)
  end

  test "the bubble is no target of its own, and one elsewhere or not drawn marks nobody" do
    assert_equal [false, true], played(:bubble_listed)
    assert_equal [[], []], played(:bubble_elsewhere)
  end

  test "the icon over a character's head is said with them, the move tutor's over the quest's as it is drawn" do
    assert_equal [[:if_icon_quest], [:if_icon_dialog], [:if_icon_trade], [:if_icon_tutor], [:if_icon_tutor], []].map { |ks| ks.map { |k| t(k) } },
                 played(:icons)
  end

  test "a shiny one is said with where it is as it sparkles, on this map alone, and any other is not" do
    name = "#{t(:loc_wild, :name => "Lotad")}, #{t(:pk_shiny)}"
    line = [[t(:if_ho_wild_here, :name => name, :dir => PokeAccess::Locator.dir_phrase(3, 0)), false]]
    assert_equal [line, [], line, []], played(:shiny), "the third turned out shiny after its plain sprite was drawn"
  end

  test "the PokeRadar app's scan says the chain its banner paints and the Pokemon it brings, once, and nothing when it fails" do
    here = lambda { |name| [t(:if_ho_wild_here, :name => name, :dir => PokeAccess::Locator.dir_phrase(3, 0)), false] }
    lotad = t(:loc_wild, :name => "Lotad")
    banner = ["PokeRadar Chain: 2", false]
    assert_equal [[banner, here.call(lotad)], [], [here.call("#{lotad}, #{t(:pk_shiny)}"), banner]], played(:radar)
  end

  test "the PokeNav's theme is said as it changes" do
    assert_equal [[[t(:if2_nav_dark), true]], [[t(:if2_nav_light), true]]], played(:theme)
  end

  test "furniture is said by the game's name for it, among the objects" do
    assert_equal ["Red Chair", :objects], played(:furniture)
  end

  test "picking furniture up says what is held and the keys that move it" do
    hint = t(:if_ho_fur_hint, :left => t(:key_page_down), :right => t(:key_page_up))
    assert_equal [["#{t(:if_ho_fur_held, :name => "Red Chair")}. #{hint}", false]], played(:held)
  end

  test "each turn says the way it faces, only while something is held" do
    assert_equal [6, 2, 4].map { |d| [[facing(d), true]] }, played(:turned)
    assert_equal [], played(:turned_free)
    assert_equal [[facing(8), true]], played(:turned_in_place)
  end

  test "the menu that reopens after a turn queues its row behind it, and no other one" do
    assert_equal [true, false], played(:menu_queues)
  end

  test "how a move ends is said: placed, back where it was or put away, and nothing with no room" do
    assert_equal [], played(:no_room)
    assert_equal [[t(:if_ho_fur_placed, :name => "Red Chair"), false]], played(:placed)
    assert_equal [:if_ho_fur_back, :if_ho_fur_stored].map { |k| [[t(k, :name => "Red Chair"), false]] }, played(:ended)
  end

  private

  def facing(direction); t(:if_ho_fur_facing, :dir => PokeAccess::Routes::Text.dir(direction)); end
end
