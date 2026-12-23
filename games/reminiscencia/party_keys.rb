module PokeAccess
  # Reminiscencia's party screen moves the member under the cursor to the lead with the 1 key (raw 0x31), sliding the
  # two cards and refreshing with the cursor left on the old lead; said as the new lead, then the focused member. Its T
  # key opens the boxes, as the picture in its corner says (CajaMenu), and comes back to the list.
  module ReminPartyLead
    # The boxes' key, once per screen and out of battle, where it only refuses.
    def self.box_key(scene)
      return if PokeAccess.ivar(scene, :@access_box_key) || !PokeAccess::Verbosity.hints?
      return if defined?($insideBattle) && $insideBattle
      scene.instance_variable_set(:@access_box_key, true)
      key = PokeAccess::KeyHints.key(:fast_travel, "T")
      PokeAccess.speak(PokeAccess::I18n.t(:rem_key_action, :key => key, :action => PokeAccess::I18n.t(:rem_box)), false)
    end

    # Notes that the boxes have just closed, for the list they were opened from.
    def self.box_closed; @box = true; end

    # The list rebuilt as the boxes close: takes its lead as it is now and reads the member under the cursor.
    def self.rebuilt(scene)
      return unless @box
      @box = false
      party = PokeAccess.ivar(scene, :@party)
      scene.instance_variable_set(:@access_lead, party[0])
      PokeAccess::Party.announce_member(scene, party, PokeAccess.ivar(scene, :@activecmd))
    end

    # Remembers who leads as the list takes a choice.
    def self.start(scene)
      @box = false
      party = PokeAccess.ivar(scene, :@party)
      scene.instance_variable_set(:@access_lead, party.is_a?(Array) ? party[0] : nil)
    end

    # After a refresh while the player chooses: when the lead is another Pokemon, says so and reads the member now
    # under the cursor.
    def self.refreshed(scene)
      party = PokeAccess.ivar(scene, :@party)
      return unless party.is_a?(Array) && party[0]
      last = PokeAccess.ivar(scene, :@access_lead)
      scene.instance_variable_set(:@access_lead, party[0])
      return if last.nil? || last.equal?(party[0])
      PokeAccess.speak(PokeAccess::I18n.t(:rem_party_lead, :name => party[0].name), true)
      PokeAccess::Party.announce_member(scene, party, PokeAccess.ivar(scene, :@activecmd))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# On Reminiscencia's party screen, a refresh while the player chooses a member is the 1 key's swap with the lead, and a
# rebuild after the boxes ran the return from them.
PokeAccess::Game.define("reminiscencia") do
  around("PokemonScreen_Scene", :pbChoosePokemon, :optional => true) do |scene, nxt, _a|
    scene.instance_variable_set(:@access_choosing, true)
    PokeAccess::ReminPartyLead.start(scene)
    PokeAccess::ReminPartyLead.box_key(scene)
    begin
      nxt.call
    ensure
      scene.instance_variable_set(:@access_choosing, false)
    end
  end
  after("PokemonScreen_Scene", :pbRefresh, :optional => true) do |scene, _r, _a|
    PokeAccess::ReminPartyLead.refreshed(scene) if PokeAccess.ivar(scene, :@access_choosing)
  end
  kernel("pbPokeCenterPC", :after) { |_args, _r| PokeAccess::ReminPartyLead.box_closed }
  after("PokemonScreen_Scene", :pbHardRefresh, :optional => true) do |scene, _r, _a|
    PokeAccess::ReminPartyLead.rebuilt(scene) if PokeAccess.ivar(scene, :@access_choosing)
  end
end
