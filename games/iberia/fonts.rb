# Iberia's load screen calls FontInstaller.install on every new or continued game (0105_PokemonLoad), where Opalo's
# skips it under mkxp: where Windows' font folder lacks the game's fonts it says so in English, tries to copy them
# there, which fails without administrator rights, and asks to restart. mkxp-z already draws with the game's Fonts
# folder, so the install is a no-op.
PokeAccess::Game.define("iberia") do
  override("FontInstaller", :install) { |_m, _original, _a| nil }
end
