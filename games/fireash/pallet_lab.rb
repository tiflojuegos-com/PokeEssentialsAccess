# Pallet Town's lab uses a different room of the house map (42), so its map name is the house's.
module PokeAccess
  module FireAshPalletLab
    # The Pokédex is drawn on the lab table. Its action page uses an empty event graphic.
    def self.pokedex_pickup?(event)
      map = PokeAccess.ivar(event, :@map_id) || ($game_map.map_id rescue nil)
      return false unless map == 48 && event.id == 3 && event.x == 2 && event.y == 7
      return false unless PokeAccess.ivar(event, :@trigger) == 0

      list = PokeAccess.ivar(event, :@list)
      return false unless list.is_a?(Array)
      PokeAccess::Locator.script_calls(list).any? { |script| script.strip == '$Trainer.has_pokedex=true' }
    end
  end
end

PokeAccess::Game.define("fireash") do
  override("PokeAccess::Locator", :in_category?) do |locator, original, args|
    event, category = args
    if [:objects, :extras].include?(category) && PokeAccess::FireAshPalletLab.pokedex_pickup?(event) &&
       !locator.tag_override(event)
      category == :objects
    else
      original.call
    end
  end

  event_name do |event|
    map = PokeAccess.ivar(event, :@map_id) || ($game_map.map_id rescue nil)
    next nil unless map == 33 && event.id == 11 && event.name == "Lab door" &&
                    event.trigger == 1 && event.character_name == "doors3"
    next nil unless PokeAccess::Locator.walked_transfer(event) == [42, 32, 27]

    PokeAccess::I18n.t(:loc_entrance_to, :map => PokeAccess::I18n.t(:fa_oak_lab))
  end
end
