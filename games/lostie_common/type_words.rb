# The Spanish names of the types in Opalo and Iberia, by the stock English ones their type tables hold: the type icons
# (types.png, pokedexTypes.png) and the dialogue say them in Spanish. The game's own lines that take a type from the
# table ("se transformó en el tipo Water", Hidden Power's) are said as written. Each of the two declares it; Pokemon Z,
# whose builds translate their table, does not: the French one has a "Poison" and a "Dragon" of its own.
module PokeAccess
  module LostieTypes
    WORDS = { "Fighting" => "Lucha", "Flying" => "Volador", "Poison" => "Veneno", "Ground" => "Tierra", "Rock" => "Roca",
              "Bug" => "Bicho", "Ghost" => "Fantasma", "Steel" => "Acero", "Fire" => "Fuego", "Water" => "Agua",
              "Grass" => "Planta", "Electric" => "Eléctrico", "Psychic" => "Psíquico", "Ice" => "Hielo",
              "Dragon" => "Dragón", "Dark" => "Siniestro", "FAIRY" => "Hada" }

    # A type's name as its icon says it.
    def self.word(name); WORDS[name.to_s] || name; end
  end
end
