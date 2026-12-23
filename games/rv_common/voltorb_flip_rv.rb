module PokeAccess
  # The keys the Voltorb Flip board takes in the engine Reborn, Rejuvenation and Desolation share: the first two open
  # the notes with A, X or Y, told by the A button as the player has it; Desolation keeps the core's Ctrl.
  module VoltorbFlipRV
    # Whether Ctrl opens the notes; the game where it does overrides it.
    def self.ctrl?; false; end

    # What the A button does on the board: it opens the notes; a game where it may do otherwise overrides it.
    def self.action; :mg_vf_memo_key; end

    # The A button's line and quitting's.
    def self.keys
      [PokeAccess::I18n.t(action, :key => PokeAccess::KeyHints.key(:a, "Z")),
       PokeAccess::I18n.t(:piano_exit, :key => PokeAccess::KeyHints.key(:b, "X"))].join(". ")
    end

    def self.bind
      PokeAccess::Hooks.override("PokeAccess::Minigames", :vf_keys, :tag => "rv_common") do |_mod, original, _args|
        PokeAccess::VoltorbFlipRV.ctrl? ? original.call : PokeAccess::VoltorbFlipRV.keys
      end
    end
  end
end

PokeAccess::VoltorbFlipRV.bind if PokeAccess::DataRV.engine?
