# Edas' party panel and summary where they part from the stock ones. The panel (0138_PScreen_Party) writes its HP figures at
# x 1000, off its bitmap (@hpX, @hpY), so only the bar shows; it draws the ball each member was caught in. The summary
# (0139_PScreen_Summary) leaves the original trainer and the ID out of its pages.
PokeAccess::Game.define("edas") do
  override("PokeAccess::Party", :panel_hp_figures?) { |_mod, _original, _args| false }

  override("PokeAccess::Party", :panel_marks) do |_mod, original, args|
    ball = PokeAccess::Summary.ball_name(args[0])
    ball ? original.call.dup.push(PokeAccess::I18n.t(:sum_ball, :b => ball)) : original.call
  end

  override("PokeAccess::Summary", :trainer_facts) { |mod, _original, args| mod.exp_facts(args[0]) }
end
