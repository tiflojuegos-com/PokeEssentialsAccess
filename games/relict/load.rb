# Relict's load screen. Each panel paints its title alone (the continue panel's save data is commented out and the party
# is never set), so nothing is composed from the save: the focused command is all there is to say. The figure sitting
# beside the panels, who can be stroked with the mouse (arcyAmie), is on the info key, and what a stroke does is said.
module PokeAccess
  module RelictLoad
    # The sprites a held button shows over the figure, by the part under the mouse, and the line of each.
    STROKES = [["arcy_spot", :rel_load_hair], ["arcy_spot_alt", :rel_load_shoulder]]

    # Keeps the picture beside the panels on the info key, which the options opened from here let go of.
    def self.publish
      line = PokeAccess::I18n.t(:rel_load_scene)
      PokeAccess::Info.set_info(:text, line) unless PokeAccess::Info.info_text == line
    end

    # Says each stroke as its sprite comes up, once until the mouse leaves the figure.
    def self.stroked(scene)
      shown = STROKES.select { |name, _key| (PokeAccess.sprite(scene, name).visible rescue false) }
      before = PokeAccess::Cursor.current(scene, :strokes) || []
      return if shown == before
      PokeAccess::Cursor.store(scene, :strokes, shown)
      shown.each { |stroke| PokeAccess.speak(PokeAccess::I18n.t(stroke[1]), true) unless before.include?(stroke) }
    end
  end
end

PokeAccess::Game.define("relict") do
  override("PokeAccess::LoadPanel", :summary) { |_mod, _original, _args| nil }
  override("PokeAccess::LoadPanel", :publish) { |_mod, _original, _args| PokeAccess::RelictLoad.publish }
  after("PokemonLoad_Scene", :arcyAmie) { |scene, _r, _a| PokeAccess::RelictLoad.stroked(scene) }
  # After it, as the screen goes on updating while it fades out.
  after("PokemonLoad_Scene", :pbEndScene, :hook_container => true) { |_s, _r, _a| PokeAccess::Info.clear_text }
end
