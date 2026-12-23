# Insurgence's entrance of a legendary (Kernel.doLegendEntrance, 179_ChallengeChampionship.rb): for some twenty seconds its
# alchemical symbol comes and goes over the whole screen, with its cry and no text; said as it starts. A name with no
# picture of its own shows nothing.
PokeAccess::Game.define("insurgence") do
  kernel("doLegendEntrance") do |args, _r|
    if FileTest.image_exist?("Graphics/Pictures/Alchemical_#{args[0]}")
      PokeAccess.speak(PokeAccess::I18n.t(:ins_legend_entrance), false)
    end
  end
end
