module PokeAccess
  # Hoenn's end-of-part Hall of Fame (HallOfFameSimple_Scene) shows the whole team at once, as sprites with no panel.
  module IFHallOfFameSimple
    # The team on show, each member by its name and what only its sprite tells (its form, shiny); "" with none.
    def self.team(scene)
      members = (PokeAccess.ivar(scene, :@hallEntry) || []).map do |pk|
        name = (pk.egg? rescue false) ? PokeAccess::I18n.t(:hof_egg) : pk.name.to_s
        [name].concat(PokeAccess::HallOfFame.sprite_marks(pk)).join(" ")
      end
      members.empty? ? "" : PokeAccess::I18n.t(:load_party, :list => members.join(", "))
    end
  end
end

# A subclass that paints its own welcome and completion box, so the core reader is bound to it too. Its team is said as
# the scene opens; between the welcome and the box it paints a line with the date and game mode (writeInfo), said
# queued as painted.
PokeAccess::Game.define("infinitefusion_hoenn") do
  hall_of_fame("HallOfFameSimple_Scene")
  after("HallOfFameSimple_Scene", :pbStartSceneEntry, :optional => true) do |scene, _r, _a|
    t = PokeAccess::IFHallOfFameSimple.team(scene)
    PokeAccess.speak(t, false) unless t.empty?
  end
  around("HallOfFameSimple_Scene", :writeInfo, :optional => true) do |_s, nxt, _a|
    PokeAccess::PaintCapture.speak_around(:if2_hof_info, false) { nxt.call }
  end
end
