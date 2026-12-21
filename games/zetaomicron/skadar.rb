module PokeAccess
  # Skadar City (map 308): its five building doors ("poke", events 2 and 4 to 7) take the player in only while switch
  # 188 is on, which the map's parallel event 3 keeps on while the player faces up, as stepping into a door does. The
  # mod reads that switch as on, so the doors are listed and routed by where they lead whichever way the player faces.
  module ZOSkadar
    MAP = 308
    FACING_UP = 188

    # The command list of a Skadar City event's page that waits for the facing switch, or nil elsewhere.
    def self.door_list(ev)
      return nil unless $game_map && $game_map.map_id == MAP
      pages = (ev.instance_variable_get(:@event).pages rescue nil) || []
      page = pages.find { |pg| waits_for_facing?(pg.condition) }
      page ? page.list : nil
    end

    # Whether a page's condition asks for the facing switch.
    def self.waits_for_facing?(c)
      (c.switch1_valid && c.switch1_id == FACING_UP) || (c.switch2_valid && c.switch2_id == FACING_UP) ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end
  end
end

PokeAccess::Game.define("zetaomicron") do
  sk = PokeAccess::ZOSkadar
  override("PokeAccess::World::Flags", :stored) do |_m, original, args|
    args[0] == :switch && args[1] == sk::FACING_UP ? true : original.call
  end
  override("PokeAccess::Locator", :transfer_command_lists) do |_m, original, args|
    list = sk.door_list(args[0])
    list.is_a?(Array) ? [list] : original.call
  end
end
