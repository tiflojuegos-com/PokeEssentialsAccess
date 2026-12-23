# The gatehouses between places of Eric Lostie's games, all under one name in the editor, which tells none from another:
# each is said by the place its map hangs from.
module PokeAccess
  module LostieGatehouses
    # That name in each build: the Spanish of every game, and Pokemon Z's English and French.
    NAMES = %w[Transición Transition Passerelle]

    # The place a map named as a gatehouse stands by, or nil for any other map and for one with no place above it.
    def self.place_id(map_id)
      maps = PokeAccess::Locator.map_infos
      info = maps[map_id]
      above = gatehouse?(info) ? maps[info.parent_id.to_i] : nil
      above.nil? || gatehouse?(above) ? nil : info.parent_id.to_i
    end

    # Whether a map is named as the gatehouses are.
    def self.gatehouse?(info)
      !info.nil? && NAMES.include?(PokeAccess::Util.utf8(info.name.to_s))
    end

    # Whether the player gave a map a name of their own.
    def self.renamed?(map_id)
      !(PokeAccess::MapNames.get(map_id) rescue nil).to_s.empty?
    end
  end
end

PokeAccess::Game.define("lostie_common") do
  override("PokeAccess::Locator", :map_name) do |_mod, original, args|
    said = original.call
    place = PokeAccess::LostieGatehouses.renamed?(args[0]) ? nil : PokeAccess::LostieGatehouses.place_id(args[0])
    place ? PokeAccess::I18n.t(:lo_gatehouse, :place => PokeAccess::Locator.map_name(place)) : said
  end
end
