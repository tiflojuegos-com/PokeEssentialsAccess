# Platinum Dawn keeps more than gym badges in $Trainer.badges: its contest ribbons and story marks share the first rows
# with other regions' badges, and Sinnoh's gym badges fill the fourth (24 to 31). Its trainer card draws only the eight
# of the region the player is in (badges[i + region * 8]), so the info key's trainer line counts those eight too.
PokeAccess::Game.define("platinumdawn") do
  trainer_part(:badges) do |tr|
    row = (pbGetCurrentRegion(0) rescue 0).to_i * 8
    owned = (tr.badges rescue nil)
    owned.is_a?(Array) ? PokeAccess::I18n.t(:tr_badges, :n => (0...8).count { |i| owned[row + i] }) : nil
  end
end
