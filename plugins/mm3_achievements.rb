module PokeAccess
  # Mega MewThree's Achievement System (PokemonAchievements_Scene): a hidden command window moves the highlight over a
  # list of buttons, each painting its name and, in the release's own, its level, on a picture that turns to
  # completedButton once every goal is met; a box shows the focused achievement's description and progress.
  module MM3Achievements
    # The focused achievement: its name and place, finished where its button says so, its level where the button
    # paints it (Beyond DX's paints the name alone), then what the box says about it.
    def self.line(name, i, scene)
      box = PokeAccess.sprite(scene, "achievementText")
      total = PokeAccess.ivar(scene, :@buttons).length
      PokeAccess.sentences([PokeAccess::Verbosity.list_entry(name, i + 1, total),
                            finished?(scene, i) ? PokeAccess::I18n.t(:mm3_done) : nil,
                            painted_level(PokeAccess.sprite(scene, "button#{i}")),
                            PokeAccess.ivar(box, :@description),
                            PokeAccess::I18n.t(:mm3_progress, :n => count_words(PokeAccess.ivar(box, :@progress)))])
    end

    # The button's level said as it paints it, or nil where it paints none.
    def self.painted_level(button)
      level = PokeAccess.ivar(button, :@level).to_s
      painted = PokeAccess.ivar(button, :@access_mm3_painted)
      painted.is_a?(Array) && painted.include?(level) ? PokeAccess::I18n.t(:mm3_level, :n => count_words(level)) : nil
    end

    # Whether the achievement at i has its button drawn as completed: the game picks completedButton where
    # Achievements.getCurrentGoal finds no goal left for its internal name.
    def self.finished?(scene, i)
      entry = (PokeAccess.ivar(scene, :@_buttons) || [])[i]
      return false unless entry.is_a?(Array) && defined?(::Achievements)
      ::Achievements.getCurrentGoal(entry[0]).nil?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # A count the screen paints "5/10" in words, a lone one (a goal already finished) as it is.
    def self.count_words(painted)
      n, tot = painted.to_s.split("/")
      tot ? PokeAccess::I18n.t(:mm3_of, :n => n, :tot => tot) : n.to_s
    end
  end
end

PokeAccess::FocusReader.define("PokemonAchievements_Scene", :index => "command_window", :items => :@buttons,
                               :slot => :mm3_achievement, :close => :pbEndScene, :optional => true,
                               :hook_container => true) do |name, i, scene|
  PokeAccess::MM3Achievements.line(name, i, scene)
end

# The strings a button paints, kept on it for line.
PokeAccess::Hooks.on_paint("AchievementButton", :refresh, :optional => true) do |button, rows, _a|
  button.instance_variable_set(:@access_mm3_painted, rows.map { |r| r[0] })
end
