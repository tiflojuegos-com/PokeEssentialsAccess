# What Ashen Frost adds to stock screens: the region map's sheets (009_UI_RegionMap.rb, one group of regions on several
# maps, swapped with JUMPUP and JUMPDOWN) and the bag's sorting (007_UI_Bag.rb).
module PokeAccess
  module AshenField
    # The healing spots the map leaves without a fast travel icon though visited: one map until switch 231, and another while
    # Mordecai, the second of the characters, is played.
    LATE_SPOT = 600
    LATE_SWITCH = 231
    CAFE_DISTRICT = 42
    MORDECAI = 2

    # Whether the map draws its icon on a visited square's healing spot (its first value, the map it leads to).
    def self.icon_drawn?(spot)
      return $game_switches[LATE_SWITCH] ? true : false if spot[0] == LATE_SPOT
      !(spot[0] == CAFE_DISTRICT && $player.character_ID == MORDECAI)
    end

    # Whether the sheet up is the player's own, the only one the map draws their head on.
    def self.own_sheet?(scene)
      scene.current_region == $game_map.metadata.town_map_position[0]
    end

    # The sheet the map swapped to, by the name its bottom bar paints, behind the square its swap said.
    def self.sheet_swapped(scene)
      name = PokeAccess.clean(PokeAccess.ivar(PokeAccess.sprite(scene, "mapbottom"), :@mapname).to_s)
      PokeAccess.speak(name, false) unless name.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The keys that swap the map's sheets, once as it opens, where this group of regions has more than one.
    def self.sheet_hint(scene)
      return unless PokeAccess.sprite(scene, "switcher") && PokeAccess::Verbosity.hints?
      PokeAccess.speak(PokeAccess::I18n.t(:ashen_map_sheets, :up => PokeAccess::KeyHints.key(:x, "A"),
                                                             :down => PokeAccess::KeyHints.key(:y, "S")), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Keeps the bag's list as the bag opens and says the key that sorts it: the screen paints F, and its button, AUX2, is
    # on W.
    def self.bag_opened(scene)
      @bag_list = PokeAccess.sprite(scene, "itemlist")
      return unless PokeAccess::Verbosity.hints?
      PokeAccess.speak(PokeAccess::I18n.t(:ashen_bag_sort, :key => PokeAccess::KeyHints.key(:r, "W")), false)
    end

    # Says the pocket is in order, with the first row, which the cursor is sent to, queued behind it.
    def self.sorted
      PokeAccess.speak(PokeAccess::I18n.t(:ashen_bag_sorted), true)
      PokeAccess::Menus.queue_next_read(@bag_list)
    end
  end
end

PokeAccess::Game.define("ashenfrost") do
  # The swap asks for the square under the cursor again, whose reader says it only if it counts as new; a container so. The
  # places to jump to are the new sheet's.
  before("PokemonRegionMap_Scene", :swap_maps) do |scene, _args|
    PokeAccess::Cursor.reset(scene, :region_map)
    PokeAccess::TownMap.opened(scene)
  end
  after("PokemonRegionMap_Scene", :swap_maps, :hook_container => true) do |scene, _ret, _args|
    PokeAccess::AshenField.sheet_swapped(scene)
    PokeAccess::RegionMap.say_roamers(scene)
  end
  after("PokemonRegionMap_Scene", :pbStartScene, :hook_container => true) do |scene, _ret, _args|
    PokeAccess::AshenField.sheet_hint(scene)
  end

  override("PokeAccess::RegionMap", :player_square?) do |_mod, original, args|
    original.call && PokeAccess::AshenField.own_sheet?(args[0])
  end
  override("PokeAccess::RegionMap", :fly_here?) do |_mod, original, args|
    spot = original.call && PokeAccess::TownMap.healing_spot(args[0], [args[1], args[2]])
    spot ? PokeAccess::AshenField.icon_drawn?(spot) : false
  end

  # Its quest journal (003_Quest_UI.rb) paints nothing where the plugin paints a hidden reward.
  override("PokeAccess::QuestUI", :other_lines) do |_mod, original, _args|
    hidden = PokeAccess::I18n.t(:quest_reward, :what => PokeAccess::I18n.t(:quest_hidden))
    original.call.reject { |line| line == hidden }
  end

  after("PokemonBag_Scene", :pbStartScene, :hook_container => true) { |scene, _ret, _args| PokeAccess::AshenField.bag_opened(scene) }
  after("PokemonBag", :sort_pocket_alphabetically) { |_bag, _ret, _args| PokeAccess::AshenField.sorted }

  # The pause menu's Controls opens mkxp-z's own window (System.show_settings), which only a mouse can use.
  PokeAccess::Hooks.wrap_singleton("System", :show_settings, "ashen_controls", :before) do |_args, _r|
    PokeAccess.speak(PokeAccess::I18n.t(:controls_window), true)
  end
end
