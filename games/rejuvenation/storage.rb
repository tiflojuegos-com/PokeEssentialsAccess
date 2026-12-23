module PokeAccess
  # Rejuvenation's PC (Storage.rb): marks named in words in its Mark menu, which fades those not set, and drawn as pictures
  # on the panels; a search that greys every Pokemon it does not match, in the boxes and in the party.
  module RejuvStorage
    # The tag the Mark menu fades a mark that is not set with.
    FADED = /\A<o=\d+>/i

    # The marks a Pokemon carries, by the names the Mark menu gives them.
    def self.marks(pk)
      bits = pk.markings.to_i
      names = getMarkingNames
      (0...names.length).select { |i| (bits >> i) & 1 == 1 }.map { |i| names[i] }
    end

    # A slot's words with one more where a search left its Pokemon in colour.
    def self.with_match(words, pk)
      return words unless pk && BoxSearchHandler.hasSearch? && BoxSearchHandler.matchesSearch?(pk)
      words.dup.push(PokeAccess::I18n.t(:ss2_tint_match))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      words
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  override("PokeAccess::Marking", :shown) { |_mod, _original, args| PokeAccess::RejuvStorage.marks(args[0]) }

  override("PokeAccess::Marking", :set_row?) do |_mod, _original, args|
    args[0] !~ PokeAccess::RejuvStorage::FADED
  end

  override("PokeAccess::Party", :slot_marks) do |_mod, original, args|
    storage = PokeAccess.ivar(args[0], :@storage)
    PokeAccess::RejuvStorage.with_match(original.call, storage[storage.currentBox, args[1]])
  end

  override("PokeAccess::Party", :party_slot_marks) do |_mod, original, args|
    PokeAccess::RejuvStorage.with_match(original.call, PokeAccess.ivar(args[0], :@storage).party[args[1]])
  end
end
