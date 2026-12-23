# Who speaks in Armonía's scenes. Its messages write the speaker's name in the text, and a scene goes on with the
# character's portrait alone (pictures 1 and 2), which is all that tells two of them apart: a line whose portrait is not
# the last speaker's and whose text names nobody is led by the name that portrait goes by.
module PokeAccess
  module ArmoniaSpeakers
    # The portraits by the start of their file's name, and the name the game writes with them.
    PORTRAITS = [["ayana", "Ayana"], ["burkea", "Burkea"], ["heim", "Heim"], ["morgan", "Morgan"], ["drei", "Drei"], ["een", "Een"],
                 ["twee", "Twee"], ["thiago", "Thiago"], ["florent", "Florent"], ["lideragua", "Anne"], ["negbed", "Jedmed"],
                 ["april", "April"], ["leila", "Leila"], ["hegel", "Hegel"], ["lliderfuego", "Kenia"], ["lliderhielo", "Daren"],
                 ["prenadita", "Minerva"], ["pastelin", "Elus"], ["enana", "Fae"], ["thorn", "Thorn"], ["eneti", "Eneti"],
                 ["constella", "Constella"], ["jefenytia", "Jefe"], ["lluna", "Lluna"], ["prisa", "Prisa"], ["aris", "Aris"],
                 ["murkrow", "Murkrow"], ["erebo", nil], ["hemera", nil]]
    # The maps where a character shows up before the game names them: until a message writes their name with the portrait
    # or the scene that names them is over (ArmoniaNaming::NAMED_BY, which a save keeps), they are someone.
    STRANGERS = { 13 => %w[thiago], 18 => %w[hegel lideragua], 60 => %w[een twee], 66 => %w[lluna pastelin], 84 => %w[lliderhielo],
                  94 => %w[ayana], 95 => %w[morgan], 100 => %w[prisa], 101 => %w[leila], 104 => %w[florent],
                  125 => %w[prenadita enana], 128 => %w[thorn], 154 => %w[eneti], 173 => %w[drei], 189 => %w[negbed],
                  208 => %w[aris constella] }
    # A speaker's name as a message writes it, ahead of what they say: in colour, in bold, or the marks of an unknown one.
    LABEL = /\A(?:\\sh|<ac>|\s)*(?:\\c\[\d+\]|<b>)?((?:[^:<>\\"]|\\PN){2,30}):(?:<\/c>|<\/b>|(?=\s))/
    MARKED = /\A(?:\\sh|<ac>|\s)*(?:\\c\[\d+\]|<b>|¿¿\?\?:)/
    # The pictures a scene shows its portraits in, the one on top first.
    SLOTS = [2, 1]
    @labels = {}

    # The name that leads a message, or nil: none for a line the text already names, that the last speaker goes on with,
    # or that no portrait goes with. The name a portrait was last written with is the one it keeps.
    def self.lead(message)
      forget unless @game.equal?($PokemonGlobal)
      return @speaker = nil if PokeAccess::Battle.in_battle?
      face = portrait
      return @speaker = nil if face.nil?
      label = label_of(message)
      if label
        @labels[face] = label
        @speaker = face
        return nil
      end
      name = face == @speaker ? nil : name_of(face)
      introduce(face, message)
      @speaker = face
      name
    end

    # Forgets the names heard and the last speaker, for the game now on: a new game and a load each bring their own
    # $PokemonGlobal.
    def self.forget
      @game = $PokemonGlobal
      @labels = {}
      @speaker = nil
    end

    # Keeps the name of someone unknown whose own line writes it ("¡JEDMED!"); one said over another's portrait names
    # no one.
    def self.introduce(face, message)
      name = PORTRAITS.assoc(face)[1]
      return if name.nil? || @labels[face] =~ /[A-Za-z]/
      @labels[face] = name if PokeAccess::Util.utf8(message.to_s) =~ /(?:\b|\\n)(?:#{name}|#{name.upcase})\b/
    end

    # The name in front of a message's text, or nil.
    def self.label_of(message)
      text = PokeAccess::Util.utf8(message.to_s)
      return nil unless text =~ MARKED
      text =~ LABEL ? $1 : nil
    end

    # The name a portrait goes by: as last written with it, else its own where the player knows them, strangers once the
    # scene that names them is over; someone for one the game keeps unknown.
    def self.name_of(face)
      return @labels[face] if @labels[face] =~ /[A-Za-z]/
      map = ($game_map.map_id rescue nil)
      met = !(STRANGERS[map] || []).include?(face) || PokeAccess::ArmoniaNaming.named_on?(map)
      (met ? PORTRAITS.assoc(face)[1] : nil) || PokeAccess::I18n.t(:arm_unknown_speaker)
    end

    # The portrait on the screen, by its entry of PORTRAITS, or nil.
    def self.portrait
      SLOTS.each do |slot|
        name = PokeAccess::Util.utf8(($game_screen.pictures[slot].name rescue nil).to_s).downcase
        next if name.empty?
        row = PORTRAITS.find { |start, _name| name.index(start) == 0 }
        return row[0] if row
      end
      nil
    end
  end
end

PokeAccess::Game.define("armonia") do
  message_speaker { |message| PokeAccess::ArmoniaSpeakers.lead(message) }
end
