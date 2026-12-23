# Consonancia's box storage ([MUI] Enhanced Pokemon UI's, edited), which paints over the boxes the keys that search and sort
# them all.
module PokeAccess
  module ConsonanciaPC
    # That row as painted, its keys apart: "W: Buscar |  Z: Ordenar (Pulsar en el nombre de la caja)".
    LEGEND = /\A[A-Z]: [^|]+\|/

    # Each of its keys with what it does, as the player has it now; none while key hints are left out.
    def self.legend(painted)
      return [] unless PokeAccess::Verbosity.hints?
      row = (painted || []).find { |r| r[0].to_s =~ LEGEND }
      row ? row[0].split("|").map { |hint| PokeAccess::KeyHints.localize(PokeAccess.clean(hint)) } : []
    end
  end
end

PokeAccess::Game.define("consonancia") do
  override("PokeAccess::Party", :box_hints) { |_mod, _original, args| PokeAccess::ConsonanciaPC.legend(args[0]) }
end
