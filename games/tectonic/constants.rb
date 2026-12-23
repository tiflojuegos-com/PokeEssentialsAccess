# Pokémon Tectonic profile (Essentials v19 rewritten by its own "Chasm" plugins, Ruby 3.1): its settings live in
# $Options (GameLang reads the language there), its buttons keep RPG Maker XP's letters, and its battle names a fourth
# move category, adaptive, which core numbers nowhere.
PokeAccess::Game.define("tectonic") do
  key_hints PokeAccess::KeyHints::RGSS_LETTERS

  override("PokeAccess::MoveInfo", :category_word) do |_mod, original, args|
    args[0] == 3 ? PokeAccess::I18n.t(:tec_cat_adaptive) : original.call
  end

  # Its messages write the name of the party's first Pokémon with a code of their own, \pfp.
  override(PokeAccess, :dialogue_text) do |_mod, original, args|
    if args[0].to_s =~ /\\pfp/i
      args[0] = args[0].gsub(/\\pfp/i) { ($Trainer.party[0].name rescue nil).to_s }
    end
    original.call
  end
end

module PokeAccess
  # Tectonic's own strings as its screens paint them.
  module Tectonic
    # One of the game's own strings through its _INTL, so the running build's translation is said as painted; the
    # source string, filled in, where the game has none.
    def self.intl(text, *args)
      Object.new.send(:_INTL, text, *args)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      s = text.to_s.dup
      args.each_with_index { |a, i| s = s.gsub("{#{i + 1}}", a.to_s) }
      s
    end
  end
end
