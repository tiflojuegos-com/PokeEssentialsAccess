module PokeAccess
  # Events of the S.S. Comet the core files wrongly: the left cabin's bin holding the Room Key, drawn with the cabin's
  # tiles, goes with the objects, and its locked doors with the exits.
  module XenoverseComet
    # The locked doors as [map, event] => [x, y, sheet]: the central cabin's, whose two locked pages come before and
    # after the key is found and whose third opens it, and one drawn as a wall that never opens.
    LOCKED_DOORS = { [43, 8] => [15, 17, "Porte1"], [48, 7] => [20, 15, "e4wall"] }

    # True for the bin (map 4, event 20) on either of its action pages, with the key or emptied.
    def self.bin?(event)
      $game_map && $game_map.map_id == 4 && event.id == 20 && event.x == 11 && event.y == 28 &&
        event.character_name.to_s.empty? && PokeAccess.ivar_i(event, :@trigger) == 0 &&
        !!(PokeAccess::Locator.live_text(event) =~ /\bcestino\b/i)
    end

    # True for a door of LOCKED_DOORS on one of its action pages; an open page transfers and is left to the core.
    def self.locked_door?(event)
      door = $game_map && LOCKED_DOORS[[$game_map.map_id, event.id]]
      return false unless door && event.x == door[0] && event.y == door[1]
      event.character_name.to_s.casecmp(door[2]) == 0 && PokeAccess.ivar_i(event, :@trigger) == 0
    end
  end
end

PokeAccess::Game.define("xenoverse") do
  event_name do |event|
    if PokeAccess::XenoverseComet.bin?(event)
      PokeAccess::I18n.t(:loc_sign_bin)
    elsif PokeAccess::XenoverseComet.locked_door?(event)
      PokeAccess::I18n.t(:loc_sign_locked)
    end
  end
  event_category(:objects) { |event| PokeAccess::XenoverseComet.locked_door?(event) }

  override("PokeAccess::Locator", :in_category?) do |locator, original, args|
    event, category = args
    if locator.tag_override(event)
      original.call
    elsif PokeAccess::XenoverseComet.bin?(event)
      category == :all || category == :objects
    elsif PokeAccess::XenoverseComet.locked_door?(event)
      category == :all || category == :exits
    else
      original.call
    end
  end
end
