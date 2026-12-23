# Modal text panels: a hand-built text window blocked on until confirm, outside pbMessage (the engine's is
# pbTopRightWindow, the level-up stat panels). Declared by function name; a battle's level-up mutes the first of its two.
module PokeAccess
  module ModalPanel
    # Runs the block with the first panel it shows silent, for a level-up whose gains the caller has already said: the
    # panel after it paints the new totals.
    def self.first_muted
      @mute = true
      begin
        yield
      ensure
        @mute = false
      end
    end

    # Speaks one panel's text, queued, unless it is the muted one. A panel of fields (FIELD_TAGS: a label and the value it
    # right-aligns) says each line as a sentence, label and value joined by a comma, or by a space after a colon.
    def self.say(text)
      return @mute = false if @mute
      t = text.to_s
      if t =~ PokeAccess::FIELD_TAGS
        t = PokeAccess.sentences(t.split(/\r?\n/).map { |r| PokeAccess.clean_fields(r).gsub(/:, /, ": ") })
      else
        t = PokeAccess.clean(t)
      end
      PokeAccess.speak_clean(PokeAccess::KeyHints.localize(t, nil, true), false)
    end

    # Declares a function of this shape: the text is its first argument and it blocks, so it is read on the
    # way in. A name the game lacks lands in Hooks.fn_absent and is skipped.
    def self.watch(fname)
      PokeAccess::Hooks.wrap_kernel(fname, "modal_panel_#{fname}", :before) do |args, _r|
        PokeAccess::ModalPanel.say(args[0])
      end
    end

    # Declares a battle scene's own pbTopRightWindow, past the function, where it has a public one: a scene without one
    # inherits the function, public too in the engines of Ruby 1.8.7.
    def self.watch_scene(cname)
      scene = PokeAccess.const_at(cname)
      return unless scene && scene.public_method_defined?(:pbTopRightWindow)
      return if scene.instance_method(:pbTopRightWindow).owner == Object
      PokeAccess::Hooks.before_hook(cname, :pbTopRightWindow) { |_s, args| PokeAccess::ModalPanel.say(args[0]) }
    end
  end
end

PokeAccess::ModalPanel.watch("pbTopRightWindow")
