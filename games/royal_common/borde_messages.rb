# Royal's bordered messages: its PC shows them through its own pbDisplayBorde, unknown to the message net, and its
# bordered confirm has the (helpwindow, msg, ...) shape of the UIHelper prompts core reads.
PokeAccess::UIHelperWrap.wrap(["pbConfirmBorde"])

# The message in the black skin, which the game's screens ask and tell by in place of the stock one.
PokeAccess::MenuReturn.bare_fn("pbMessageBlack")

PokeAccess::Game.define("royal_common") do
  before("PokemonStorageScene", :pbDisplayBorde, :optional => true) do |_scene, args|
    PokeAccess.say_screen_message(args)
  end
end
