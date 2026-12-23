# NettoHikari's Multiple Protagonists: pbSwitchCharacter swaps the player for another protagonist, which only the sprite
# shows. Says the one now in play on the next frame, queued behind the event's text, and nothing when it is the one who
# was: a scene may swap and swap back before a frame is drawn, to see to another's party. The key is $Trainer.metaID in
# 1.x (Essentials v16) and $player.character_ID in 4.x and 5.x.
module PokeAccess
  module MultipleProtagonists
    # The protagonist in play: its key and its name.
    def self.current
      pl = PokeAccess::Engine.player
      return [nil, ""] unless pl
      key = pl.respond_to?(:character_ID) ? pl.character_ID : (pl.metaID rescue nil)
      [key, (pl.name rescue nil).to_s]
    end

    # Notes who was in play before a swap, the first one of a run no frame has drawn.
    def self.switched(was)
      @before ||= [was]
    end

    # Each frame: says the protagonist in play when a swap left it other than who was before it.
    def self.poll
      return unless @before
      was = @before[0]
      @before = nil
      key, name = current
      return if key == was || name.empty?
      PokeAccess.speak(PokeAccess::I18n.t(:protagonist_now_playing, :name => name), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.wrap_kernel("pbSwitchCharacter", "plugin_multiple_protagonists", :around) do |_args, nxt|
  was = PokeAccess::MultipleProtagonists.current[0]
  ret = nxt.call
  PokeAccess::MultipleProtagonists.switched(was)
  ret
end

PokeAccess::Frame.each_pulse { PokeAccess::MultipleProtagonists.poll }
