module PokeAccess
  # Lines the evolution scene writes straight into its message box ("X is evolving!"): while it runs, each new line
  # of the box is said, queued, unless the dialogue reader already said it, and stays on both info keys.
  module EvolutionText
    # Reads the scene's box while it runs (the block), and gives the info keys back as they were.
    def self.running(scene)
      PokeAccess::Info.kept do
        open(scene)
        begin
          yield
        ensure
          close
        end
      end
    end

    def self.open(scene)
      @scene = scene
      @last = nil
      @depth = PokeAccess.message_depth
    end

    def self.close
      @scene = nil
    end

    # Says the box's line when it changed, unless a message is up over it or the dialogue reader said it.
    def self.poll
      return unless @scene
      return if PokeAccess.message_depth > @depth.to_i
      win = PokeAccess.sprite(@scene, "msgwindow")
      t = win ? PokeAccess.clean((win.text rescue "").to_s) : ""
      return if t.empty? || t == @last
      @last = t
      PokeAccess::Info.set_info(:text, t, t)
      return if t == PokeAccess.clean(PokeAccess.last_dialogue.to_s)
      PokeAccess.speak(t, false, :dialogue)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.around_hook("PokemonEvolutionScene", :pbEvolution, :optional => true) do |scene, nxt, _a|
  PokeAccess::EvolutionText.running(scene) { nxt.call }
end
PokeAccess::Frame.each_pulse { PokeAccess::EvolutionText.poll }
