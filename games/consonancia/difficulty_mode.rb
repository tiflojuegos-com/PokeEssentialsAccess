module PokeAccess
  # Consonancia's difficulty choice (Scene_DifficultyMode, 0439_Modos de Juego.rb), opened from the event of map 76:
  # up and down light one of two pictures, each a mode's box with its description painted in; @modes names them and
  # @mode_index is the lit one. Choosing asks a yes or no message, which the dialogue reader says.
  module ConsonanciaModes
    # What each mode's picture paints under its name, transcribed (the game ships in Spanish alone), by the mode's
    # place in @modes.
    PAINTED = ["Ideal para aquellos que juegan por primera vez.",
               "Ideal para expertos o aquellos que juegan por segunda vez."]

    # The lit mode as its picture shows it: its name, its description and its place among the modes.
    def self.line(mode, i, scene)
      text = PokeAccess.sentences([mode.to_s, PAINTED[i]])
      PokeAccess::Verbosity.list_entry(text, i + 1, (PokeAccess.ivar(scene, :@modes) || []).length)
    end
  end
end

PokeAccess::Game.define("consonancia") do
  focus_reader("Scene_DifficultyMode", :on => :update_mode_sprites, :index => :@mode_index, :items => :@modes,
               :close => :dispose_sprites) do |mode, i, scene|
    PokeAccess::ConsonanciaModes.line(mode, i, scene)
  end
end
