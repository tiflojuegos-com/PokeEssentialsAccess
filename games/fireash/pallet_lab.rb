# Pallet Town's lab uses a different room of the house map (42), so its map name is the house's.
PokeAccess::Game.define("fireash") do
  event_name do |event|
    map = PokeAccess.ivar(event, :@map_id) || ($game_map.map_id rescue nil)
    next nil unless map == 33 && event.id == 11 && event.name == "Lab door" &&
                    event.trigger == 1 && event.character_name == "doors3"
    next nil unless PokeAccess::Locator.walked_transfer(event) == [42, 32, 27]

    PokeAccess::I18n.t(:loc_entrance_to, :map => PokeAccess::I18n.t(:fa_oak_lab))
  end
end
