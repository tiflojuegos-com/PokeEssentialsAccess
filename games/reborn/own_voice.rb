# Reborn's own screen reader ($tts over the shipped libTolk or nvdaControllerClient) talks for every Windows player:
# the relay (rv_common's OwnVoiceRV) mutes it while the mod speaks and says what it hands tts on the screens below,
# and anywhere the Blindstep coordinates and the lines map events say only through tts (the lit crystals, the ticket, the
# new game's word of the Blindstep password for whoever plays by ear).
PokeAccess::OwnVoiceRV.install([["PokemonNestMapScene", :pbStartScene, :kept], ["Scene_PulseDex_Info", :main, :kept],
                                ["Scene_PulseDex_Battle", :pbStartScene, :kept],
                                ["DefaultKeyboardControlsScene", :pbRender],
                                ["DefaultGamepadControlsScene", :pbRender],
                                ["PokeBattle_Scene", :pbDrawMoveDetails]],
                               [/\AX -?\d+, Y -?\d+, map \d+, /, /\A\d+ yellow crystals lit up, /,
                                /\A(?:Train|Seat|Destination|Adult): /, /\AIf you're hearing this/])
PokeAccess::OwnVoiceRV.leave_nest_to_game
PokeAccess::Hooks.clear_info_on("PokemonNestMapScene", :pbEndScene)
PokeAccess::Hooks.clear_info_on("Scene_PulseDex_Battle", :pbEndScene)
PokeAccess::Hooks.after_hook("Scene_PulseDex_Info", :main, :optional => true, :hook_container => true) do |_s, _r, _a|
  PokeAccess::Info.clear_text
end

# The character pick of the intro, said by the game's rebornIntroTTS as the choice moves.
PokeAccess::Game.define("reborn") do
  kernel("rebornIntroTTS", :around) { |_args, nxt| PokeAccess::OwnVoiceRV.relayed { nxt.call } }
end
