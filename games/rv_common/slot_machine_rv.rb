module PokeAccess
  # The slot machine of the engine Reborn, Rejuvenation and Desolation share, whose pbPayout pays more than the stock
  # one the core counts.
  module SlotMachineRV
    # What each stock prize is there.
    PRIZES = { 300 => 500, 90 => 150, 15 => 30, 8 => 20, 4 => 10, 2 => 5 }

    def self.bind
      PokeAccess::Hooks.override("PokeAccess::Minigames", :slot_line_pay, :tag => "rv_common") do |_mod, original, _a|
        coins, bonus = original.call
        [PokeAccess::SlotMachineRV::PRIZES[coins] || coins, bonus]
      end
    end
  end
end

PokeAccess::SlotMachineRV.bind if PokeAccess::DataRV.engine?
