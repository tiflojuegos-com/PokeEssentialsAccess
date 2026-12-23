# Who speaks where only the portrait beside the message (showMug) tells it: the ally who steps in around a fight
# (common events 26 and 27), whose lines paint no name. A stranger who has not told theirs yet stays unnamed.
module PokeAccess
  module AwakeningSpeakers
    # The name each of those portraits goes by, by the start of its file's name.
    FACES = { "Liamc" => "Liam", "Lanac" => "Lana" }
    @fresh = nil

    # Keeps whose portrait has just come up, until its first message.
    def self.shown(file); @fresh = FACES[file.to_s.split("_")[0]]; end

    def self.gone; @fresh = nil; end

    # The name that leads the first message under a portrait, or nil for one with a name box.
    def self.lead(message)
      name = @fresh
      @fresh = nil
      message.to_s =~ PokeAccess::NAME_CODES ? nil : name
    end
  end
end

PokeAccess::Game.define("awakening") do
  kernel("showMug", :after) { |args, _r| PokeAccess::AwakeningSpeakers.shown(args[0]) }
  kernel("quitMug", :after) { |_args, _r| PokeAccess::AwakeningSpeakers.gone }
  message_speaker { |message| PokeAccess::AwakeningSpeakers.lead(message) }
end
