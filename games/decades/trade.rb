# Decades' trade scene shows the Pokémon that leaves and the one that arrives without a word of the stock scene's: the one
# that arrives is said, by its name and its form, as its half of the scene starts.
PokeAccess::Game.define("decades") do
  before("PokemonTrade_Scene", :pbScene2) do |scene, _args|
    pk = PokeAccess.ivar(scene, :@pokemon2)
    if pk
      form = (pk.species_data.form_name rescue nil).to_s
      who = form.empty? ? pk.name.to_s : "#{pk.name}, #{form}"
      PokeAccess.say_dialogue(PokeAccess::I18n.t(:dec_trade_arrives, :name => who))
    end
  end
end
