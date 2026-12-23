# Who Hero Legacy's characters are, by the names its own messages write them with in each language it is played in: its
# editor and its portraits have the German ones. A message shown with a portrait (\f[Barry2]) often names nobody, so a
# line whose portrait is not the last speaker's is led by the name it goes by.
module PokeAccess
  module HeroLegacyCast
    # German name => [English, French].
    NAMES = { "Silber" => %w[Silver Silver], "Eich" => %w[Oak Chen], "Barry" => %w[Barry René], "Gladio" => %w[Gladion Gladio],
              "Maike" => %w[May Flora], "Amalia" => %w[Zinnia Amaryllis], "Misty" => %w[Misty Ondine],
              "Blau" => %w[Blue Blue], "Rot" => %w[Red Red], "Géraldine" => %w[Skyla Géraldine],
              "Sandro" => %w[Brycen Sandro], "Roy" => %w[Raihan Roy], "Wibke" => %w[Winona Alizée],
              "Lamina" => %w[Fantina Lamina], "Kai" => %w[Bugsy Hector], "Flavia" => %w[Flannery Adriane],
              "Cheren" => %w[Cheren Tcheren], "Lilly" => %w[Lillie Lilie], "Delion" => %w[Leon Tarak],
              "Siegfried" => %w[Lance Peter], "Lilia" => %w[Iris Iris], "Troy" => %w[Steven Pierre],
              "Diantha" => %w[Diantha Dianthéa], "Lauro" => %w[Alder Goyah], "Birk" => %w[Birch Seko],
              "Lind" => %w[Elm Orme], "Esche" => %w[Juniper Keteleeria], "Platan" => %w[Sycamore Platane],
              "Kukui" => %w[Kukui Euphorbe], "Eibe" => %w[Rowan Sorbier], "Rocko" => %w[Brock Pierre], "Matilda" => %w[Matilda Mathilda],
              "Dr. Schrittritt" => ["Dr. Footstep", "Dr. Pas"], "Petra Fakt" => ["Cara Liss", "Petra Fakt"],
              "Saphir Smith" => ["Sapphire Smith", "Saphir Smith"], "Rubin Smith" => ["Ruby Smith", "Rubin Smith"],
              "Smaragd Smith" => ["Emerald Smith", "Smaragd Smith"] }
    # The files that name someone another way.
    FILES = { "Geraldine" => "Géraldine", "Lance" => "Siegfried", "Leon" => "Delion", "Oak" => "Eich" }
    # A message's portrait code, by its character.
    PORTRAIT = /\\f\[([A-Za-z]+?)\d*\]/i
    # The codes and tags before a message's words.
    CODES = /\\[A-Za-z]+\[[^\]]*\]|<[^>]*>/
    # Someone the message itself keeps unknown.
    UNKNOWN = "???"
    @said = {}

    # Someone's name in the language the game is played in: as its messages write it, else as its battles do (the
    # trainers' own table), else as the editor has it. Kept per language.
    def self.name(german)
      n = FILES[german] || german
      key = [PokeAccess::GameLang.language_index, n]
      @said[key] ||= translated(n)
    end

    # The uncached name (see name).
    def self.translated(n)
      row = NAMES[n]
      case PokeAccess::GameLang.code
      when :en then return row[0] if row
      when :fr then return row[1] if row
      else return n if row
      end
      shown = (pbGetMessageFromHash(MessageTypes::TRAINER_NAMES, n) rescue nil).to_s
      shown.empty? ? n : shown
    end

    # The name that leads a message, or nil: none without a portrait, for the one who spoke last in this talk, or for a
    # message that opens with a name of its own.
    def self.lead(message)
      text = PokeAccess::Util.utf8(message.to_s)
      face = text =~ PORTRAIT ? $1 : nil
      return @speaker = nil if face.nil? || !known?(face)
      return nil if face == @speaker
      @speaker = face
      names_itself?(text, face) ? nil : name(face)
    end

    # Whether a portrait is of someone with a name (the player's own in the intro is not).
    def self.known?(face)
      NAMES.key?(FILES[face] || face) || %w[Serena Cynthia Ziva].include?(face)
    end

    # Whether a message's words open with the speaker's name or as someone unknown.
    def self.names_itself?(text, face)
      words = text.gsub(CODES, "").strip
      [name(face), FILES[face] || face, UNKNOWN].any? { |n| words =~ /\A#{Regexp.escape(n)}\s*:/ }
    end

    # Forgets who spoke last as the map's own interpreter takes up another event; the common events it calls and the
    # parallel ones have interpreters of their own, which leave the talk under way alone.
    def self.talk_begins(interpreter)
      @speaker = nil if PokeAccess.ivar(interpreter, :@main)
    end
  end
end

PokeAccess::Game.define("herolegacy") do
  message_speaker { |message| PokeAccess::HeroLegacyCast.lead(message) }
  before("Interpreter", :setup) { |interpreter, _args| PokeAccess::HeroLegacyCast.talk_begins(interpreter) }
end
