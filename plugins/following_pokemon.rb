# Following Pokemon EX's own keys on the map, which only show on the sprite behind the player: one sends the follower out
# or back into its ball, and in some copies two turn the party round, which changes who fights first. And the balloon over
# the follower when it is talked to.
module PokeAccess
  module FollowingPokemon
    # Runs a toggle, the block, and says the follower that came out or went in when the player asked for it: the key calls
    # it with no argument, while the scenes that hide the follower for a while say which way.
    def self.toggled(args)
      out = shown?
      @toggling = true
      ret = yield
      say(out ? :folp_in : :folp_out, follower) if args.compact.empty? && shown? != out
      ret
    ensure
      @toggling = false
    end

    # The follower was drawn again: with its animation and out of a toggle, a party with another Pokemon at its head was
    # turned round by the player.
    def self.redrawn(animated)
      was = @lead
      @lead = PokeAccess::Engine.player.party[0]
      return if @toggling || !animated || was.nil? || @lead.nil? || was.equal?(@lead)
      say(:folp_lead, @lead)
    end

    # The balloons of a talk by the plugin's own constant, which holds the id of its animation in the game.
    EMOTES = { :ANIMATION_EMOTE_HEART => :folp_emote_heart, :ANIMATION_EMOTE_MUSIC => :folp_emote_music,
               :ANIMATION_EMOTE_HAPPY => :folp_emote_happy, :ANIMATION_EMOTE_ELIPSES => :folp_emote_ellipsis,
               :ANIMATION_EMOTE_ANGRY => :folp_emote_angry, :ANIMATION_EMOTE_POISON => :folp_emote_poison }

    # The word for the balloon an animation id draws, or nil for any other animation.
    def self.emote(id)
      name = EMOTES.keys.find { |c| FollowingPkmn.const_defined?(c) && FollowingPkmn.const_get(c) == id }
      name && !id.nil? ? PokeAccess::I18n.t(EMOTES[name]) : nil
    end

    # Runs a talk with the follower, the block: the balloon it shows leads the line it says, and one with no line after
    # it leads nothing later.
    def self.talked
      @talking = true
      yield
    ensure
      @talking = false
      PokeAccess.before_next_line(nil) if @balloon
      @balloon = nil
    end

    # An animation played over the follower while it is talked to.
    def self.animated(id)
      return unless @talking && (@balloon = emote(id))
      PokeAccess.before_next_line(@balloon)
    end

    # The Pokemon that follows: the older copies have no method for it and take the first able one of the party.
    def self.follower
      return FollowingPkmn.get_pokemon if FollowingPkmn.respond_to?(:get_pokemon)
      PokeAccess::Engine.player.first_able_pokemon
    end

    # Whether a follower walks behind the player.
    def self.shown?
      FollowingPkmn.active? ? true : false
    end

    # Says a line about a Pokemon, cutting in; none for no Pokemon at hand.
    def self.say(key, pokemon)
      PokeAccess.speak(PokeAccess::I18n.t(key, :name => pokemon.name), true) if pokemon
    end
  end
end

PokeAccess::Hooks.wrap_singleton("FollowingPkmn", :toggle, "following_pokemon_toggle", :around) do |args, call_next|
  PokeAccess::FollowingPokemon.toggled(args) { call_next.call }
end
PokeAccess::Hooks.wrap_singleton("FollowingPkmn", :refresh, "following_pokemon_refresh", :after) do |args, _r|
  PokeAccess::FollowingPokemon.redrawn(args[0])
end
PokeAccess::Hooks.wrap_singleton("FollowingPkmn", :talk, "following_pokemon_talk", :around) do |_args, call_next|
  PokeAccess::FollowingPokemon.talked { call_next.call }
end
PokeAccess::Hooks.wrap_singleton("FollowingPkmn", :animation, "following_pokemon_animation", :before) do |args, _r|
  PokeAccess::FollowingPokemon.animated(args[0])
end
