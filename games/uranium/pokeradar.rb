module PokeAccess
  # Uranium's Poke Radar counter (Sprite_PokeRadar): the chained Pokemon's icon with the length of the chain, in the
  # corner of the map while the chain lasts. Said when it changes and when it goes, and kept for the info key.
  module UraniumRadar
    # What the counter shows, [species, count], or nil without a chain.
    def self.chain
      d = $PokemonTemp && $PokemonTemp.pokeradar
      d && d[2].to_i > 0 ? [d[0], d[2]] : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The counter in words: the Pokemon and its number, or the word painted in the number's place at its longest.
    def self.line(hud)
      species, count = chain
      return nil unless species
      painted = PokeAccess.clean((PokeAccess.ivar(hud, :@chaincounter).text rescue "").to_s)
      painted = PokeAccess::I18n.t(:radar_chain, :n => count) if painted.empty? || painted =~ /\A\d+\z/
      "#{PokeAccess::Data.species_name(species)}, #{painted}"
    end

    # Says the counter once per change, queued after what the search or the battle left.
    def self.update(hud)
      now = chain
      return if now == @shown
      @text = now ? line(hud) : nil
      PokeAccess.speak(@text || PokeAccess::I18n.t(:ura_radar_over), false)
      @shown = now
    end

    # The info key's line on the map while a chain lasts.
    def self.text; chain ? @text : nil; end
  end
end

PokeAccess::Game.define("uranium") do
  after("Sprite_PokeRadar", :update, :hook_container => true) { |hud, _r, _a| PokeAccess::UraniumRadar.update(hud) }
  PokeAccess::Info.map_owner(:uranium_radar) { PokeAccess::UraniumRadar.text }
end
