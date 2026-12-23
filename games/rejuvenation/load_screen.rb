module PokeAccess
  # Rejuvenation's title menu (PokemonLoadScene): its Updates panel changes its own title once the check for updates
  # ends, which its command never learns, and the version is painted in a corner.
  module RejuvLoadScreen
    # Gives the panel's command the panel's words, the version with them, so the list says them as they change.
    def self.follow_updates(scene)
      commands = PokeAccess.ivar(scene, :@commands)
      return unless commands.is_a?(Array)
      commands.each_index do |i|
        panel = PokeAccess.sprite(scene, "panel#{i}")
        next unless PokeAccess.ivar(panel, :@id) == :CheckingForUpdates
        lines = PokeAccess.ivar(panel, :@ttsText).to_s.split("\n").map { |l| PokeAccess.clean(l) }
        words = PokeAccess.sentences(lines)
        commands[i] = words unless words.empty? || words == commands[i]
      end
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  before("PokemonLoadScene", :pbUpdate, :optional => true) { |scene, _a| PokeAccess::RejuvLoadScreen.follow_updates(scene) }
end
