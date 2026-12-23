# The names Perseida's name box paints (pbDisplayNametagWindow, 0055_Messages) in place of the ones its messages carry:
# someone not met yet goes by a description, the four heroes and their teacher by "???" until switch 92, and the
# Corlitleo by the name the player gives them (variable 92). A name may also bring its own colours, as tags.
module PokeAccess
  module PerseidaSpeakers
    # What the box writes for someone the messages call with a question mark.
    STRANGERS = {
      "B?" => "Entrenador novato", "K?" => "Entrenadora confiada", "R?" => "Cazabichos", "A?" => "Chica Peliroja",
      "C?" => "Pokémon extraño", "Mor?" => "Niña siniestra", "Choi?" => "Mujer misteriosa",
      "Geist?" => "Caballero Oscuro", "F?" => "Guardia Real", "Lebone?" => "Esqueleto"
    }
    # The heroes, hidden until HEROES_KNOWN is on, and the names they are given then.
    HEROES = { "Céfiro?" => "Céfiro", "Luxor?" => "Luxor", "Aurora?" => "Aurora", "Maestra?" => "La Maestra" }
    # The one of them the box passes through the game's translations.
    TEACHER = "Maestra?"
    HEROES_KNOWN = 92
    HIDDEN = "???"
    # The travelling shopkeeper, a stranger until she says her name.
    SHOPKEEPER = "Gnomura"
    SHOPKEEPER_KNOWN = 83
    FAMILY = "Corlitleo"
    FAMILY_NAME = 92
    # The names the English messages give the cast, for an event known by its sheet, with no line of its own to take it from.
    ENGLISH = {
      "Mamá" => "Mom", "Papá" => "Dad", "Profesor Pine" => "Professor Pine", "Aquel Hombre" => "That Man",
      "Ámbar" => "Ambar", "¿Príncipe?" => "Prince?", "Miembro de los Corlitleo" => "Member of the Corlitleo"
    }

    # One of the cast, by the name the Spanish messages carry, as the box paints it in the game's language.
    def self.cast_name(name)
      painted(PokeAccess::GameLang.code == :en ? ENGLISH[name] || name : name)
    end

    # The name as the box paints it.
    def self.painted(name)
      name = PokeAccess::Util.utf8(name)
      return _INTL(STRANGERS[name]) if STRANGERS.key?(name)
      return hero(name) if HEROES.key?(name)
      return _INTL("Mercader extraño") if name == SHOPKEEPER && !$game_switches[SHOPKEEPER_KNOWN]
      given = $game_variables[FAMILY_NAME].to_s
      given.empty? || given == "0" ? name : name.gsub(FAMILY, given)
    end

    # A message's text as its window writes it. Under a speech bubble (0056_Messages_Bubble) the game paints no name box: over
    # someone in sight the name still tells whose line it is, over a spot with no one (the voices of the dream, map 86) it goes.
    def self.boxed(text)
      text.index("\\tg") && voice? ? text.gsub(PokeAccess::NAME_CODES, "") : text
    end

    # True while the message to come floats over an event with nothing drawn.
    def self.voice?
      return false unless $PokemonTemp.respond_to?(:speechbubble_bubble) && $PokemonTemp.speechbubble_bubble
      ev = $game_map.events[$PokemonTemp.speechbubble_talking]
      ev && ev.character_name.to_s.empty? ? true : false
    end

    # One of the heroes or their teacher, by what is known of them so far.
    def self.hero(name)
      return HIDDEN unless $game_switches[HEROES_KNOWN]
      name == TEACHER ? _INTL(HEROES[name]) : HEROES[name]
    end
  end
end

PokeAccess.register_name_filter { |name| PokeAccess::PerseidaSpeakers.painted(name) }
