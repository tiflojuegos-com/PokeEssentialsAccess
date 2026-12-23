# Decades' Full Restore says nothing when used from the bag or the party, only fills the Pokémon's bar: its hit points are
# said once it takes effect, but in the bag where its panel changes, which is read again by itself.
module PokeAccess
  module DecadesRestore
    # What the bag's panel shows of a Pokémon an item is used on.
    def self.shown(pk); [pk.hp, (pk.status rescue nil)]; end

    # Before the item is used: that, as it was.
    def self.note(pk); @before = shown(pk); end

    # After it: the hit points it leaves, unless the bag's panel tells them.
    # param scene the screen the item is used from
    def self.used(pk, scene)
      bag = PokeAccess.const_at("PokemonBag_Scene")
      return if bag && scene.is_a?(bag) && @before != shown(pk)
      PokeAccess.speak("#{pk.name}, #{PokeAccess::Battle.hp_phrase(pk.hp, pk.totalhp, false)}", false)
    end
  end
end

PokeAccess::Hooks.wrap_singleton("ItemHandlers", :triggerUseOnPokemon, "decades_full_restore_note", :before) do |args, _r|
  PokeAccess::DecadesRestore.note(args[2]) if args[0].to_s == "FULLRESTORE"
end
PokeAccess::Hooks.wrap_singleton("ItemHandlers", :triggerUseOnPokemon, "decades_full_restore", :after) do |args, used|
  PokeAccess::DecadesRestore.used(args[2], args[3]) if used && args[0].to_s == "FULLRESTORE"
end
