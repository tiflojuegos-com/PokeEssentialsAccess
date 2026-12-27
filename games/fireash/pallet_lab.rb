module PokeAccess
  # Professor Oak's lab in Pallet Town: its door, named by the lab's own map (48) because the room it leads to belongs to
  # the houses' map (42, Pallet House), and the Pokédex drawn on its table, listed with the objects while it waits to
  # be picked up.
  module FireAshPalletLab
    # True when the event belongs to map id, by its own map or else the one shown.
    def self.on_map?(event, id)
      (PokeAccess.ivar(event, :@map_id) || ($game_map.map_id rescue nil)) == id
    end

    # True for the lab's door in Pallet Town (map 33, event 11) on the page that takes the player into the lab's room,
    # read past the followers' loop of its common event (transfer_command_dest_xy).
    def self.lab_door?(event)
      return false unless on_map?(event, 33) && event.id == 11 && event.name == "Lab door" && event.trigger == 1
      event.character_name == "doors3" && PokeAccess::Locator.transfer_command_dest_xy(event) == [42, 32, 27]
    end

    # True for the table's Pokédex (map 48, event 3) while its action page still hands it over.
    def self.pokedex_pickup?(event)
      return false unless on_map?(event, 48) && event.id == 3 && event.x == 2 && event.y == 7
      list = PokeAccess.ivar(event, :@list)
      return false unless PokeAccess.ivar(event, :@trigger) == 0 && list.is_a?(Array)
      PokeAccess::Locator.script_calls(list).any? { |script| script.strip == "$Trainer.has_pokedex=true" }
    end
  end
end

PokeAccess::Game.define("fireash") do
  # The player's house and Gary's, as the mailbox beside each door tells: both lead to map 42, whose name says neither.
  name_event(:fa_pallet_home, :map => 33, :event => 9, :sprite => "doors5")
  name_event(:fa_pallet_gary, :map => 33, :event => 10, :sprite => "doors5")
  event_name do |event|
    next nil unless PokeAccess::FireAshPalletLab.lab_door?(event)
    PokeAccess::I18n.t(:loc_entrance_to, :map => PokeAccess::Locator.map_name(48))
  end
  override("PokeAccess::Locator", :in_category?) do |locator, original, args|
    event, category = args
    lab = PokeAccess::FireAshPalletLab
    if [:objects, :extras].include?(category) && !locator.tag_override(event) && lab.pokedex_pickup?(event)
      category == :objects
    else
      original.call
    end
  end
end
