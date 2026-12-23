# The PC panel of Vitro (pbUpdateOverlay in 0171_PScreen_Storage) draws a bar of the Pokemon's HP and the icon of its status, and
# not the marks, whose call is left out there and in the summary: the marks are heard in their own list alone.
module PokeAccess
  module VitroStorage
    # The bar's share, then the status, as rows of the panel's details; a fainted one is told by its line.
    def self.health(pk)
      party = PokeAccess::Party
      [party.hp_share(pk), party.status_word((pk.status rescue nil))].compact.map { |text| [text, :full] }
    end
  end
end

PokeAccess::Game.define("vitro") do
  override("PokeAccess::Marking", :shown) { |_mod, _original, _args| [] }
  override("PokeAccess::Party", :pc_details) do |_mod, original, args|
    original.call + PokeAccess::VitroStorage.health(args[0])
  end
end
