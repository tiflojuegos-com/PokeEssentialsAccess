module PokeAccess
  # The machines of the bag of the engine Reborn, Rejuvenation and Desolation share, as a bag decorator: beside the
  # focused one the bag paints each party member with a mark (tmcheck, tmdash, tmnope), said as who can learn its move
  # and who knows it, or that nobody can.
  module BagMachinesRV
    @told = nil

    def self.name(_ad, _itemid); nil; end

    # A machine's marks, asked of the game once per move and party, since a bag row is watched every frame.
    def self.marks(_bag, itemid)
      return [] unless (pbIsTM?(itemid) rescue false)
      move = pbGetTM(itemid)
      key = [move, $Trainer.party.map { |pk| pk && [pk.object_id, pk.moves.map { |m| m && m.move }] }]
      @told = [key, PokeAccess::MoveTutorRV.party_marks(move)] unless @told && @told[0] == key
      @told[1]
    rescue StandardError => e
      PokeAccess.swallowed(e)
      []
    end

    # Forgets the party's answer.
    def self.reset; @told = nil; end
  end
end

if PokeAccess::DataRV.engine?
  PokeAccess::Caches.register(:rv_bag_machines) { PokeAccess::BagMachinesRV.reset }
  decorators = PokeAccess::Menus.bag_decorators
  decorators.push(PokeAccess::BagMachinesRV) unless decorators.include?(PokeAccess::BagMachinesRV)
end
