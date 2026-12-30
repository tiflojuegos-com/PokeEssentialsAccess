# Fire Ash's 41 marts occupy separate spaces of map 971. Each exit takes the player back to its own town, so there
# is no transfer within the map for the ordinary room counter to follow. Use the shop layout only for room filtering.
PokeAccess::Game.define("fireash") do
  # Shops repeat every 19 columns and 14 rows. Keep local targets even without a route in room-only mode.
  override("PokeAccess::Locator", :filtered) do |locator, original, args|
    list = original.call
    next list unless [:room, :other_rooms].include?(PokeAccess::Config.hide_unreachable)
    next list if locator::SYNTHETIC.include?(args[1]) || PokeAccess::Camera.active?

    map = $game_map
    next list unless map && map.map_id == 971 && map.width == 210 && map.height == 70 && $game_player
    exit_event = map.events[2]
    next list unless exit_event && exit_event.x == 4 && exit_event.y == 8 && locator.transfer_command_dest(exit_event) == 43

    column = $game_player.x / 19
    row = $game_player.y / 14
    list.select { |target| target.x / 19 == column && target.y / 14 == row }
  end
end
