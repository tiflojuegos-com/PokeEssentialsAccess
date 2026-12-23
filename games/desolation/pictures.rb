# The pictures Desolation's events show with something to tell. The trainer registration picks the player's look on a
# grid of six portraits (charbg, then charbg1 to charbg6 as the arrows light each) with no word on it, and paints the
# controls as a picture; later scenes show the title cards of its acts, the endings' and a few illustrations.
module PokeAccess
  module DesolationPictures
    # The grid with no look lit yet, and the six looks.
    GRID = "charbg"
    LOOKS = { "charbg1" => :deso_look_1, "charbg2" => :deso_look_2, "charbg3" => :deso_look_3, "charbg4" => :deso_look_4,
              "charbg5" => :deso_look_5, "charbg6" => :deso_look_6 }
    # The words other pictures paint, transcribed (the controls with each key as the player has it), and the keys of the
    # illustrations told; a card fades in over several pictures, of which the first with the drawing and the one with the
    # title count.
    TOLD = {
      "helpbg2" => "Arrow Keys: Move. C: Talk/Select. X: Open Menu; Skip Text. Z: Run. S: Registered Item; Rotate Tile " \
                   "Puzzle. A: Mega/Z-Move; Dismount/Trigger; Sort. D: Quick-save. F1: Rebind Controls. F12: Soft " \
                   "Reset. Alt: Toggle Fast-Forward (3x speed).",
      "act1_1" => :deso_pic_act1, "act1_4" => "ACT 1: Beginnings", "act2_1" => :deso_pic_act2,
      "act2_4" => "ACT 2: Dreams", "act3_1" => :deso_pic_act3, "act3_4" => "ACT 3: Nightmare",
      "Title Screen Des" => "Pokémon Desolation", "Title Screen Bad End" => "Pokémon Desolation. BAD END",
      "Wal1" => :deso_pic_mirror, "Wal8" => :deso_pic_mirror_blood, "EventWaldenwall" => :deso_pic_waldenhall,
      "ron" => :deso_pic_ron
    }

    @told = {}

    # Tells a picture just shown: a look as the arrows light it, cutting in; any other queued, once per event, as an
    # event shows one again and again to fade it.
    def self.shown(name)
      n = name.to_s
      return PokeAccess.speak(PokeAccess::I18n.t(LOOKS[n]), true) if LOOKS.key?(n)
      return look_hint if n == GRID
      what = TOLD[n]
      return if what.nil? || @told[[n, event_id]]
      @told[[n, event_id]] = true
      hints = PokeAccess::KeyHints
      PokeAccess.speak(what.is_a?(Symbol) ? PokeAccess::I18n.t(what) : hints.localize(what, hints::RGSS_LETTERS), false)
    end

    # The keys that work on the grid, which nothing on it names, while key hints are said.
    def self.look_hint
      PokeAccess.speak(PokeAccess::I18n.t(:deso_look_hint), false) if PokeAccess::Verbosity.hints?
    end

    # The event the map is running, or nil.
    def self.event_id
      PokeAccess.ivar((pbMapInterpreter rescue nil), :@event_id)
    end

    # Forgets what was told, on a map change (Caches).
    def self.reset
      @told = {}
    end
  end
end

PokeAccess::Caches.register(:deso_pictures) { PokeAccess::DesolationPictures.reset }

PokeAccess::Game.define("desolation") do
  on_picture { |name, _args| PokeAccess::DesolationPictures.shown(name) }
end
