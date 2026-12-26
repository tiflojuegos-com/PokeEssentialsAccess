# Pallet Town's two houses and Professor Oak's laboratory are different rooms of map 42.
class FireAshPalletLabGdTest < ProfileProcessTest
  WORLD = <<-'RUBY'
    require File.join(Harness::ROOT, "test", "support", "world_builder")

    def pbGetMapNameFromId(id); { 42 => "Pallet House", 48 => "Professor Oak's Lab" }.fetch(id, ""); end

    class PalletDoor < TestGameEvent
      attr_reader :trigger

      def initialize(map, id, point, name, sprite, landing, trigger = 1, lead = [])
        list = lead + [TestCmd.new(355, ['pbSetSelfSwitch(53, "A", true, 42)']),
                TestCmd.new(201, [0] + landing + [8, 1]),
                TestCmd.new(355, ["playOakLabBGM"]),
                TestCmd.new(0, [])]
        page = TestPage.new(:trigger => trigger, :sprite => sprite, :list => list)
        super(:id => id, :x => point[0], :y => point[1], :name => name, :pages => [page])
        @map_id = map
      end
    end
  RUBY

  PLAY = <<-'RUBY'
    def lab(map = 33, landing = [42, 32, 27], sprite = "doors3", trigger = 1)
      PalletDoor.new(map, 11, [44, 19], "Lab door", sprite, landing, trigger)
    end

    probe(:label) do
      named = [:en, :pl].map do |language|
        PokeAccess::Config.language = language
        PokeAccess::Locator.target_name(lab)
      end
      PokeAccess::Config.language = :en
      looped = PalletDoor.new(33, 11, [44, 19], "Lab door", "doors3", [42, 32, 27], 1, [TestCmd.new(117, [46])])
      named + [PokeAccess::Locator.target_name(looped)]
    end

    def home(map = 33, id = 9, point = [13, 28], landing = [42, 3, 8], sprite = "doors5", trigger = 1)
      PalletDoor.new(map, id, point, "Home door", sprite, landing, trigger)
    end

    probe(:houses) do
      doors = [home, home(33, 10, [23, 28], [42, 3, 23])]
      [:en, :pl, :de, :es, :fr, :pt].map do |language|
        PokeAccess::Config.language = language
        doors.map { |door| PokeAccess::Locator.target_name(door) }
      end
    end

    probe(:other_doors) do
      doors = [lab(34), lab(33, [42, 3, 8]), lab(33, [42, 32, 27], "doors5"),
               lab(33, [42, 32, 27], "doors3", 3), home(34), home(33, 12), home(33, 9, [13, 29]),
               home(33, 9, [13, 28], [42, 3, 23]), home(33, 10, [23, 28], [42, 3, 8]),
               home(33, 9, [13, 28], [42, 3, 8], "doors3"), home(33, 9, [13, 28], [42, 3, 8], "doors5", 3),
               PalletDoor.new(33, 9, [13, 28], "Shop door", "doors5", [42, 3, 8])]
      doors.map { |door| PokeAccess::Locator.ruled_name(door) }
    end

    def lab_pokedex(map, id, point, script, trigger = 0)
      list = []
      list << TestCmd.new(355, [script]) if script
      list << TestCmd.new(0, [])
      page = TestPage.new(:trigger => trigger, :sprite => "", :list => list)
      event = TestGameEvent.new(:id => id, :x => point[0], :y => point[1],
                                :name => "Pok\xC3\xA9dex", :pages => [page])
      event.instance_variable_set(:@map_id, map)
      event.instance_variable_set(:@trigger, trigger)
      event
    end

    probe(:pokedex_pickup) do
      PokeAccess::Config.language = :en
      line = '$Trainer.has_pokedex=true'
      active = lab_pokedex(48, 3, [2, 7], line)
      gone = lab_pokedex(48, 3, [2, 7], nil)
      other_map = lab_pokedex(47, 3, [2, 7], line)
      other_event = lab_pokedex(48, 22, [2, 7], line)
      other_tile = lab_pokedex(48, 3, [2, 8], line)
      other_trigger = lab_pokedex(48, 3, [2, 7], line, 1)
      locator = PokeAccess::Locator
      target = [:objects, :all, :extras].map { |category| locator.in_category?(active, category) }
      untouched = [other_map, other_event, other_tile, other_trigger].map do |event|
        locator.in_category?(event, :objects)
      end
      [target, locator.target_name(active), locator.in_category?(gone, :all), untouched]
    end
  RUBY

  profile "fireash", WORLD, PLAY, "gamedata"

  test "names the laboratory's door by the lab's own map in each language, past a common event the walk cannot read" do
    assert_equal ["entrance to Professor Oak's Lab", "wejście do: Professor Oak's Lab",
                  "entrance to Professor Oak's Lab"], played(:label)
  end

  test "locates the lab Pokédex as an object until its active pickup page ends" do
    assert_equal [[true, true, false], "Pokédex", false, [false, false, false, false]], played(:pokedex_pickup)
  end

  test "distinguishes the two homes on the shared map in all six languages" do
    assert_equal [["entrance to your house", "entrance to Gary's house"],
                  ["wejście do twojego domu", "wejście do domu Gary’ego"],
                  ["Eingang zu deinem Haus", "Eingang zu Garys Haus"],
                  ["entrada a tu casa", "entrada a la casa de Gary"],
                  ["entrée de ta maison", "entrée de la maison de Gary"],
                  ["entrada da sua casa", "entrada da casa do Gary"]], played(:houses)
  end

  test "leaves changed warps, other maps, doors, sprites and inactive touch pages alone" do
    assert_equal Array.new(12), played(:other_doors)
  end
end
