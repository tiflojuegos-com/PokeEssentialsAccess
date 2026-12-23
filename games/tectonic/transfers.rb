module PokeAccess
  # Tectonic's ways out of a map by calls of its own, which carry the player as a Transfer Player command does: the
  # borders and stairs it crosses with mapTransitionTransfer, its doors (swingingDoorTransfer and its kin, and the
  # avatar chambers', which take a key), the sides of a PokEstate's plot, its gate with the truck, and the pier the
  # fishing contest is left by.
  module TecTransfers
    # A border or a door: the map and the tile it leads to; a border's keeps the player as far from it as they were
    # from the event.
    WAY = /\b(?:mapTransitionTransfer|\w+DoorTransfer)\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)/
    CHAMBER = /\bavatarChamberDoor\(\s*:\w+\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)/
    PLOT_SIDE = /\btransferTo(Wester|Easter)Estate\b/
    ESTATE_GATE = /\btruckChoices\b/
    CONTEST_END = /\bcatching_minigame\.endMinigame\b/

    # The map the truck takes the player back to: where they came into the PokEstate from, or the game's own stand-in.
    def self.back_from_estate
      ($PokEstate.instance_variable_get(:@estate_teleport) || ::FALLBACK_RETURN_POSITION)[0]
    end

    # The map the fishing contest was entered from.
    def self.back_from_contest
      $catching_minigame.instance_variable_get(:@returnLocation)[2]
    end

    # The plot a side of the PokEstate leads to, as the game's sign names it on arrival, or nil for any other event: the
    # box before or after this one, the last and the first joined.
    def self.plot(ev)
      step = PokeAccess::Locator.script_call_find(ev) { |s| s =~ PLOT_SIDE ? ($1 == "Wester" ? -1 : 1) : nil }
      step ? sign(($PokEstate.estate_box + step) % ::Settings::NUM_STORAGE_BOXES) : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The sign of a plot: its number, and the name of its box where the player gave it one.
    def self.sign(box)
      number = PokeAccess::Tectonic.intl("PokÉstate {1}", box + 1)
      own = $PokemonStorage[box].getName(box)
      own == "Box #{box + 1}" ? number : "#{number} - #{own}"
    end
  end
end

PokeAccess::Game.define("tectonic") do
  warps = PokeAccess::TecTransfers
  transfer_script(warps::WAY)
  transfer_script(warps::CHAMBER)
  transfer_script(warps::PLOT_SIDE) { |_m| nil }
  transfer_script(warps::ESTATE_GATE) { |_m| warps.back_from_estate }
  transfer_script(warps::CONTEST_END) { |_m| warps.back_from_contest }
  event_name do |ev|
    plot = PokeAccess::TecTransfers.plot(ev)
    plot ? PokeAccess::I18n.t(:loc_exit_to, :map => plot) : nil
  end
end
