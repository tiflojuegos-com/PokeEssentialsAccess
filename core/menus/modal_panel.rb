# Modal text panels: a hand-built text window blocked on until confirm, outside pbMessage (the engine's is
# pbTopRightWindow, the level-up stat panels). Declared by function name; a battle's level-up mutes the first of its two.
module PokeAccess
  module ModalPanel
    # Says a level-up's gains and runs the block that shows its two panels, the first muted even if the gains fail to be
    # worked out.
    # param args the arguments of the scene's pbLevelUp; modern_order as in Battle.levelup_from_args
    def self.level_up(args, modern_order)
      gains = nil
      PokeAccess::Hooks.run_body("pbLevelUp gains") do
        gains = PokeAccess::Battle.levelup_from_args(args, modern_order)
        PokeAccess.speak(gains, false)
      end
      first_muted(gains) { yield }
    end

    # Runs the block with the first panel it shows silent, for a level-up whose gains the caller has already said: the
    # panel after it paints the new totals.
    # param said the caller's line for that panel, for the info key
    def self.first_muted(said = nil)
      was = [@mute, @said]
      @mute = true
      @said = said
      begin
        yield
      ensure
        @mute, @said = was
      end
    end

    # Speaks one panel's text, queued, and answers the line; the muted one is not spoken and answers what was said for
    # it. A panel of fields (FIELD_TAGS: a label and the value it right-aligns) says each line as a sentence, label and
    # value joined by a comma, or by a space after a colon.
    def self.say(text)
      if @mute
        @mute = false
        return @said
      end
      t = text.to_s
      if t =~ PokeAccess::FIELD_TAGS
        t = PokeAccess.sentences(t.split(/\r?\n/).map { |r| PokeAccess.clean_fields(r).gsub(/:, /, ": ") })
      else
        t = PokeAccess.clean(t)
      end
      line = PokeAccess::KeyHints.localize(t, nil, true)
      PokeAccess.speak_clean(line, false)
      line
    end

    # Says a panel and runs its loop (the block) with its line on the info key and the repeat key.
    def self.show(text)
      line = say(text)
      PokeAccess.note_dialogue(line)
      PokeAccess::Info.while_shown(line) { yield }
    end

    # Declares a function of this shape: the text is its first argument and it blocks, so it is read on the
    # way in. A name the game lacks lands in Hooks.fn_absent and is skipped.
    def self.watch(fname)
      PokeAccess::Hooks.wrap_kernel(fname, "modal_panel_#{fname}", :around) do |args, nxt|
        PokeAccess::ModalPanel.show(args[0]) { nxt.call }
      end
    end

    # Declares a battle scene's own pbTopRightWindow, past the function, where it has a public one: a scene without one
    # inherits the function, public too in the engines of Ruby 1.8.7.
    def self.watch_scene(cname)
      scene = PokeAccess.const_at(cname)
      return unless scene && scene.public_method_defined?(:pbTopRightWindow)
      return if scene.instance_method(:pbTopRightWindow).owner == Object
      PokeAccess::Hooks.around_hook(cname, :pbTopRightWindow) do |_s, nxt, args|
        PokeAccess::ModalPanel.show(args[0]) { nxt.call }
      end
    end
  end
end

PokeAccess::ModalPanel.watch("pbTopRightWindow")
