# The windows Grueling Gold leaves beside its menus: the pause menu's level cap and the main quest's current stage
# (pbShowLevelCap, in its Customizable Level Cap), and the panel of the party's "Base Stats" and "Minimal Grinding..."
# commands ($pkmn_info), which the second rewrites as the player changes a value.
module PokeAccess
  module GgMenuPanels
    @pause = nil
    @panel = nil

    # Keeps the pause menu's windows on show, for the frame after the menu says its focused command.
    def self.pause_shown(scene)
      shown = %w[levelcapwindow questwindow].map { |k| PokeAccess.sprite(scene, k) }.select { |w| w && w.visible }
      @pause = shown.map { |w| w.text }
    end

    # Says the pause menu's windows once it runs, the lines not said the last time it opened.
    def self.poll
      return if @pause.nil?
      lines = @pause
      @pause = nil
      PokeAccess::PausePanel.say(lines)
    end

    # Says the party panel queued: whole when it opens, then the lines that changed.
    def self.say_party
      win = party_window
      return @panel = nil if win.nil?
      lines = win.text.to_s.split("\n").map { |l| PokeAccess.clean(l) }.reject { |l| l.empty? }
      known = @panel && @panel[0].equal?(win) ? @panel[1] : []
      @panel = [win, lines]
      fresh = lines.reject { |l| known.include?(l) }
      PokeAccess.speak(PokeAccess.sentences(fresh), false) unless fresh.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
    end

    # The party panel while its viewport is on screen, or nil.
    def self.party_window
      up = [$viewport_stats, $viewport_min].any? { |v| v && !v.disposed? }
      up ? $pkmn_info : nil
    end
  end
end

PokeAccess::Game.define("gruelinggold") do
  after("PokemonPauseMenu_Scene", :pbShowLevelCap) { |scene, _r, _a| PokeAccess::GgMenuPanels.pause_shown(scene) }
  poll_each_frame { PokeAccess::GgMenuPanels.poll }
  before("PokemonParty_Scene", :pbShowCommands) { |_scene, _a| PokeAccess::GgMenuPanels.say_party }
  before("PokemonParty_Scene", :pbChoosePokemon) { |_scene, _a| PokeAccess::GgMenuPanels.say_party }
end
