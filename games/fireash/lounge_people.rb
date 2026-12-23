# The guests and staff of the Grandeur Club, whose numbered sheets ("NPC GC 09") Fire Ash alone has: said by what each
# one shows where nothing else names them.
module PokeAccess
  module FireAshLounge
    # What each sheet shows: the key of the word for it, or the trainer class whose clothes it wears.
    LOOKS = { 2 => :loc_look_guard, 3 => :loc_look_nurse, 4 => :loc_look_guard, 8 => "TEAMROCKET_M", 9 => :loc_look_cook,
              10 => :loc_look_old_man, 11 => :loc_look_boy, 12 => :loc_look_girl, 13 => :loc_look_girl,
              14 => :loc_look_man, 15 => :loc_look_woman, 16 => "SCIENTIST", 17 => :loc_look_man, 18 => :loc_look_girl,
              19 => :loc_look_boy, 20 => :loc_look_man, 21 => :loc_look_boy, 22 => :loc_look_man, 23 => :loc_look_man,
              24 => :loc_look_girl, 25 => :loc_look_man, 26 => :loc_look_man, 27 => :loc_look_man, 28 => :loc_look_man,
              29 => :loc_look_boy, 30 => :loc_look_man, 32 => :loc_look_girl, 33 => :loc_look_woman,
              34 => :loc_look_old_man, 35 => :loc_look_boy, 36 => :loc_look_girl, 37 => :loc_look_boy,
              38 => :loc_look_girl, 39 => :loc_look_boy, 40 => :loc_look_girl, 41 => "SCIENTIST", 42 => :loc_look_boy,
              43 => :loc_look_boy, 44 => :loc_look_man }

    # The word for what a sheet of the club shows, or nil for another sheet.
    def self.look(sheet)
      shown = LOOKS[sheet[/\ANPC GC 0*(\d+)\z/, 1].to_i]
      return nil unless shown
      shown.is_a?(String) ? PokeAccess::Locator.trainer_class_name(shown.to_sym) : PokeAccess::I18n.t(shown)
    end
  end
end

PokeAccess::Game.define("fireash") do
  override("PokeAccess::FireAshNaming", :look) do |_mod, original, args|
    original.call || PokeAccess::FireAshLounge.look(args[0])
  end
end
