module PokeAccess
  # The Fame Checker plugin: the famous people the player has heard of, listed by name, each with a page of small pictures,
  # one a fact: a question mark until it is found, then its own, with a caption below and a line in the message box, both
  # of which show as the cursor stands on it.
  module FameChecker
    # The person the list came to rest on as "<name>, <n> of <m> facts found", or nil on its last row, which the message
    # box tells. The name is kept (@shown) for the box that repeats it.
    # param person the key of the plugin's data, :CANCEL on the last row
    def self.person_line(person)
      entry = (::FameChecker.compiledData || {})[person]
      return nil unless entry
      met = $PokemonGlobal.FamousPeople[person]
      @shown = (met[:Name] || entry[:Name]).to_s
      found, all = met[:Complete]
      return @shown unless entry[:FameInfo] && all.to_i > 0
      "#{@shown}, #{PokeAccess::I18n.t(:fame_found, :n => found, :of => all)}"
    end

    # The fact the cursor stands on, by its caption, or that it is still to find, with its place among them all.
    def self.fact_line(list)
      person = list.currentInfoPerson
      facts = ::FameChecker.compiledData[person][:FameInfo]
      at = list.currentElement
      found = $PokemonGlobal.FamousPeople[person][:FameInfo][at]
      caption = PokeAccess.clean((facts[at][:MiddleScreenText] || []).join(" "))
      caption = PokeAccess::I18n.t(:fame_fact) if caption.empty?
      PokeAccess::Verbosity.list_entry(found ? caption : PokeAccess::I18n.t(:ftree_unknown), at + 1, facts.length)
    end

    # The text of the message box, or nil for an empty one or one that only repeats the name just said in capitals.
    def self.box_text(message)
      text = PokeAccess.clean(message.to_s)
      shown, @shown = @shown, nil
      text.empty? || text == shown.to_s.upcase ? nil : text
    end
  end
end

# Fills the page of facts of the person the list moves to, or of the one whose facts are opened.
PokeAccess::Hooks.after_hook("FameChecker::InfoList", :setFamousPerson, :optional => true) do |list, shown, args|
  fame = PokeAccess::FameChecker
  if args[1]
    PokeAccess.speak(fame.person_line(args[0]), true)
  elsif shown == 1
    PokeAccess.speak(fame.fact_line(list), true)
  end
end

PokeAccess::Hooks.after_hook("FameChecker::InfoList", :changePosition, :optional => true) do |list, moved, args|
  PokeAccess.speak(PokeAccess::FameChecker.fact_line(list), true) if moved == 0 && !args[1]
end

PokeAccess::Hooks.before_hook("FameChecker::RuntimeHandler", :messageDisplay, :optional => true) do |_screen, args|
  PokeAccess.speak(PokeAccess::FameChecker.box_text(args[1]), false)
end
