module PokeAccess
  # Soulstones' badges are the Agency's clearance levels: each slot of its trainer card (pbDrawTrainerCardFront,
  # 0158_PScreen_TrainerCard.rb) shows, once won, the level cap it raises the team to.
  module Soulstones1Clearance
    # The number each badge icon shows, in the order of the slots.
    CAPS = [45, 55, 65, 80, 95, 115, 135, 150, 160, 175]

    # The clearance level, with the cap of the last slot won.
    def self.text(trainer)
      n = PokeAccess::Util.badge_count(trainer)
      return nil if n.nil?
      won = (0...CAPS.length).select { |i| (trainer.badges[i] rescue nil) }
      line = PokeAccess::I18n.t(:ss1_clearance, :n => n)
      won.empty? ? line : "#{line}, #{PokeAccess::I18n.t(:ss1_level_cap, :n => CAPS[won.last])}"
    end
  end
end

PokeAccess::Game.define("soulstones1") do
  override("PokeAccess::TrainerCard", :badge_line) do |_mod, original, _args|
    PokeAccess::Soulstones1Clearance.text(PokeAccess::Info.player_object) || original.call
  end

  trainer_part(:badges) { |trainer| PokeAccess::Soulstones1Clearance.text(trainer) }
end
