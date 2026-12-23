module PokeAccess
  # The Pokedex form page of the engine Reborn, Rejuvenation and Desolation share (PokedexFormScene): pbUpdate paints
  # the species, then its form and gender on one row, on opening and after each change the chooser makes. What it paints
  # is said, and kept for the info key while the page is up.
  module DexFormsRV
    # The painted rows in reading order, the form and the gender that share a row apart.
    def self.painted_text(pairs)
      parts = PokeAccess::PaintCapture.laid_out(pairs).map { |r| r.to_s.split(/\s{3,}/) }.flatten
      parts.map { |p| PokeAccess.clean(p) }.reject { |p| p.empty? }.join(", ")
    end

    # Says a redraw of the page.
    def self.redrawn(rows)
      t = painted_text(rows)
      return if t.empty?
      PokeAccess.speak(t, true)
      PokeAccess::Info.set_info(:text, t)
    end

    # Takes the page's redraws from core's reader.
    def self.bind
      PokeAccess::Hooks.override("PokeAccess::DexEntry", :gen6_form_updated, :tag => "rv_dex_forms") do |_mod, _original, args|
        PokeAccess::DexFormsRV.redrawn(args[1])
      end
    end
  end
end

PokeAccess::DexFormsRV.bind if PokeAccess::DataRV.engine?
