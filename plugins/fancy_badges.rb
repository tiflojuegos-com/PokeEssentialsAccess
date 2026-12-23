# Fancy Badges (Luka S.J.): renderBadgeAnimation(n) spins badge n and paints its name under it, from FancyBadges::NAMES in
# the v20+ plugin, which loads last in a game with both, and FANCY_BADGE_NAMES in the script copies; said as the ceremony
# starts.
module PokeAccess
  module BadgeCeremony
    # The name the ceremony paints for badge n, or nil.
    def self.badge_name(n)
      names = PokeAccess.const_at("FancyBadges::NAMES") || PokeAccess.const_at("FANCY_BADGE_NAMES")
      names.is_a?(Array) ? names[n.to_i] : nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.wrap_kernel("renderBadgeAnimation", "plugin_fancy_badges", :before) do |args, _r|
  t = PokeAccess::BadgeCeremony.badge_name(args[0] || 0)
  PokeAccess.speak_clean(t, false) if t
end
