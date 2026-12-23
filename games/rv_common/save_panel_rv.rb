module PokeAccess
  # The save panel, the trainer card and the continue panel of the engine Reborn, Rejuvenation and Desolation share:
  # their Pokedex field paints the owned and the seen counts as "owned/seen" or "owned / seen", said with what each one
  # counts.
  module SaveRV
    DEX = /(Pok.{1,2}dex,?\s*)(\d[\d,]*\d|\d)\s*\/\s*(\d[\d,]*\d|\d)/

    # A line with its Pokedex counts worded.
    def self.worded(text)
      text.to_s.sub(DEX) { "#{$1}#{PokeAccess::I18n.t(:rv_dex_counts, :owned => $2, :seen => $3)}" }
    end

    # Words the counts in the save panel's window (a panel without that window is left to core), in the trainer card's
    # lines and in the continue panel's.
    def self.bind
      PokeAccess::Hooks.override("PokeAccess::SavePanel", :say, :tag => "rv_common") do |_mod, original, args|
        win = PokeAccess.sprite(args[0], "locwindow")
        next original.call unless win
        t = PokeAccess::SaveRV.worded(PokeAccess.clean_fields((win.text rescue nil)))
        PokeAccess.speak(t, false) unless t.empty?
      end
      PokeAccess::Hooks.override("PokeAccess::TrainerCard", :line_text, :tag => "rv_common") do |_mod, original, _a|
        PokeAccess::SaveRV.worded(original.call)
      end
      PokeAccess::Hooks.override("PokeAccess::LoadPanel", :lines_of, :tag => "rv_common") do |_mod, original, _a|
        original.call.map { |l| PokeAccess::SaveRV.worded(l) }
      end
    end
  end
end

PokeAccess::SaveRV.bind if PokeAccess::DataRV.engine?
