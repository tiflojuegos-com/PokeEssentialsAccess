# Braille walls (the Regicode plugin, module RC): RC.show paints its text argument one picture per character; the
# override says it and still paints, and the locator names the unnamed events that open one.
module PokeAccess
  module RegiCode
    # The braille text as one line: "\\" (new screen) and "/" (line break) become pauses, "-" a space.
    def self.clean(text)
      spaced = text.to_s.gsub("\\", ". ").gsub("/", ", ").gsub("-", " ")
      PokeAccess.clean(spaced)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Whether an event the mapper left unnamed opens a braille wall on its live page.
    def self.wall?(ev)
      loc = PokeAccess::Locator
      loc.placeholder_name?(loc.own_name(ev)) &&
        !!loc.script_call_find(ev, [PokeAccess.ivar(ev, :@list) || []]) { |s| s =~ /\bRC\.show\s*\(/ }
    end
  end
end

PokeAccess::Locator.register_rule(:name) do |ev|
  PokeAccess::RegiCode.wall?(ev) ? PokeAccess::I18n.t(:regi_wall) : nil
end

PokeAccess::Hooks.override("RC", :show, :optional => true) do |_mod, original, args|
  t = PokeAccess::RegiCode.clean(args[0])
  PokeAccess.speak(t, true)
  original.call
end
