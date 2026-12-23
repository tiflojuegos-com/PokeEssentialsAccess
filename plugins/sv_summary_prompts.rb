# The SV Summary Screen's key buttons ("Details", "Close"), whose key is part of their picture: painted text gets it in
# front, so the pages say them with their hints; and its two special-key panels (held item, ability): their paint,
# captured as they open and said on the first frame of their own loop, interrupting, the Close button last.
module PokeAccess
  module SVSummaryPrompts
    # The key each frame of the button's picture draws (button_desc), by the type drawButton is asked for.
    KEYS = %w[C D X]

    # Runs a button's paint and notes its text again behind the key its picture draws ("[D] Details").
    def self.button(type)
      ret = nil
      rows = PokeAccess::PaintCapture.sample { ret = yield }
      key = KEYS[type.to_i]
      rows.each { |r| PokeAccess::PaintCapture.note(key ? "[#{key}] #{r[0]}" : r[0], r[1], r[2], r[3]) }
      ret
    end

    def self.arm
      @pending = true
      PokeAccess::PaintCapture.arm(:sv_prompt)
    end

    def self.flush
      return unless @pending
      @pending = false
      rows = PokeAccess::PaintCapture.take_by_source(:sv_prompt) || {}
      keys, text = (rows[:positions] || []).partition { |r| r =~ PokeAccess::KeyHints::HINT }
      said = text.concat(rows[:dtex] || [])
      said.concat(keys.map { |r| PokeAccess::KeyHints.localize(r) }) if PokeAccess::Verbosity.hints?
      t = PokeAccess.sentences(said.map { |r| PokeAccess.clean(r.to_s) }.uniq)
      PokeAccess.speak(t, true) unless t.empty?
    end
  end
end

PokeAccess::Hooks.around_hook("PokemonSummary_Scene", :drawButton, :optional => true) do |_s, nxt, args|
  PokeAccess::SVSummaryPrompts.button(args[4]) { nxt.call }
end
[:pbItemPrompt, :pbAbilityPrompt].each do |m|
  PokeAccess::Hooks.before_hook("PokemonSummary_Scene", m, :optional => true) { |_s, _a| PokeAccess::SVSummaryPrompts.arm }
end
# Flushed from the frame poller, which the panel's loop reaches through Input.update on its first frame.
PokeAccess::Frame.each_pulse { PokeAccess::SVSummaryPrompts.flush }
