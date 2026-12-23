# Decades' encounter list writes under its heading, where the stock one counts the species, that evolution lines are
# scaled to the level: said once a visit, after the first type. The count stays with the whole line, as the icons drawn.
module PokeAccess
  module DecadesEncounters
    # The line under the heading of the text window, or nil.
    def self.note(scene)
      text = (PokeAccess.sprite(scene, "locwindow").text rescue nil).to_s
      line = PokeAccess.clean(text[/<al>(.*?)<\/al>/m, 1].to_s)
      line.empty? ? nil : line
    end
  end
end

PokeAccess::Game.define("decades") do
  after("EncounterList_Scene", :drawPresent) do |scene, _r, _a|
    line = PokeAccess::DecadesEncounters.note(scene)
    PokeAccess::Cursor.announce(scene, :decades_encounters, line, false) { line } if line
  end
end
