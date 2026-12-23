# The enemy buffs screen (EnemyBuffs_Scene): core reads its option rows; this reads the title (the challenge) and the
# textbox (what the buff on the cursor does and adds to the credits once Enter asks for it, the prompt for Enter after
# each move), both queued so that they do not cut the option.
PokeAccess::Game.define("fireash") do
  info_window "EnemyBuffs_Scene", "title", :buffs_title
  info_window "EnemyBuffs_Scene", "textbox", :buffs_detail
end
