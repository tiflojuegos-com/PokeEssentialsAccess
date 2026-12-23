# Reminiscencia's full-screen notices (showControles, showEndingResults), said queued once painted, "=>" as a colon; the
# notices drawn as pictures; and the save screen's real play time window, said after the save's first question.
module PokeAccess
  module ReminInfoScreens
    # The notice open, by its function's name.
    @open = nil

    # Runs a notice's function with its painted text collected.
    def self.show(name)
      @open = name
      PokeAccess::PaintCapture.arm(:rem_info)
      yield
    ensure
      @open = nil
      PokeAccess::PaintCapture.take(:rem_info)
    end

    # Once per frame: says what the notice painted, the ending's results with the team its icons show.
    def self.poll
      return unless PokeAccess::PaintCapture.pending?(:rem_info)
      rows = PokeAccess::PaintCapture.take(:rem_info) || []
      t = PokeAccess::PaintCapture.text(rows.map { |r| r.to_s.gsub(/\s*=>\s*/, ": ") })
      return if t.empty?
      PokeAccess.speak(PokeAccess.sentences([t, @open == "showEndingResults" ? ending_team : nil]), false)
    end

    # The difficulty notice's pictures, before the starter of the story and of the extra chapter.
    NOTICES = { "PantallaDificultad" => :rem_difficulty_notice,
                "PantallaDificultad2" => :rem_difficulty_notice_extra }

    # Says a notice picture's words and, with key hints, the key the game waits for.
    def self.notice(picture)
      key = NOTICES[picture.to_s]
      return unless key
      line = PokeAccess::I18n.t(key)
      line = "#{line} #{continue_hint}" if PokeAccess::Verbosity.hints?
      PokeAccess.speak(line, true)
    end

    def self.continue_hint
      PokeAccess::I18n.t(:rem_notice_continue, :c => PokeAccess::KeyHints.key(:c, "C"))
    end

    # The team that reached the ending, which its results screen shows only as icons.
    def self.ending_team
      names = ($Trainer.party || []).map { |pk| PokeAccess.clean(pk.name.to_s) }
      names.empty? ? nil : PokeAccess::I18n.t(:rem_ending_team, :list => names.join(", "))
    end

    def self.save_time(save)
      t = PokeAccess.clean((PokeAccess.ivar(save, :@infowindow).text rescue "").to_s)
      PokeAccess.after_next_line(t) unless t.empty?
    end
  end
end

PokeAccess::Game.define("reminiscencia") do
  %w[showControles showEndingResults].each do |fn|
    kernel(fn, :around) { |_args, nxt| PokeAccess::ReminInfoScreens.show(fn) { nxt.call } }
  end
  poll_each_frame { PokeAccess::ReminInfoScreens.poll }
  after("PokemonSave", :initialize, :optional => true) { |save, _r, _a| PokeAccess::ReminInfoScreens.save_time(save) }
end

# The key-item ceremony, which this game shows for whatever a chest or a person hands over: a real item says nothing
# of its own, as the receive message names it; a picture name, which no message follows, is said by its picture.
PokeAccess::Game.define("reminiscencia") do
  override("PokeAccess::KeyItemGet", :announce) do |mod, _original, args|
    n = mod.picture_name(args[0])
    PokeAccess.speak(PokeAccess::I18n.t(:key_item_get, :name => n), false) if n
  end
end

# The words this game shows only as a map picture: the difficulty notice before the starter, under which it waits for a
# message with no text and no box, and the ending's last card.
PokeAccess::Game.define("reminiscencia") do
  picture_texts("Fin" => :rem_the_end)
  on_picture { |name, _args| PokeAccess::ReminInfoScreens.notice(name) }
end
