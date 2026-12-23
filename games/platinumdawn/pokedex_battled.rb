# Platinum Dawn's Pokédex entry: C on the info page paints how many of the species have been battled over its height and
# weight, and C again brings them back. Core reads the page whole, at full verbosity alone with those rows; the swap says
# the rows it changed and nothing else, at every level.
module PokeAccess
  module PlatinumDawnDex
    # The rows an info page paints that the page before did not, when both show the same species and C has swapped the
    # count in or out between them; nil for any other redraw.
    # param rows the page's painted texts in reading order
    def self.swapped(scene, page, rows)
      shown = [PokeAccess.ivar(scene, :@species), page, PokeAccess.ivar(scene, :@checkingNumberBattled) ? true : false]
      last, before = PokeAccess.ivar(scene, :@access_dex_shown), PokeAccess.ivar(scene, :@access_dex_rows)
      scene.instance_variable_set(:@access_dex_shown, shown)
      scene.instance_variable_set(:@access_dex_rows, rows)
      return nil unless page == 1 && last && last[0, 2] == shown[0, 2] && last[2] != shown[2]
      fresh = rows.reject { |r| before.include?(r) }
      fresh.empty? ? nil : fresh
    end
  end
end

PokeAccess::Game.define("platinumdawn") do
  override("PokeAccess::PokedexInfoV21", :read) do |mod, original, args|
    scene, page = args
    fresh = PokeAccess::PlatinumDawnDex.swapped(scene, page, mod.painted_rows || [])
    next original.call unless fresh
    PokeAccess::Cursor.changed?(scene, :pdx_page, mod.page_text(scene, page))
    lines = PokeAccess::PaintCapture.pair_labels(fresh.map { |r| PokeAccess::DexEntry.unknown_marks(PokeAccess.clean(r.to_s)) })
    PokeAccess.speak(lines.join(", "), true)
  end
end
