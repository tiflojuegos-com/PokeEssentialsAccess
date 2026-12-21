# Pokemon Solar Light & Lunar Dark 1.0.1: its field moves, by 0116_PField_FieldMoves.rb and 0216_Following Pokemon.rb,
# and the people the map's editor names misname.
PokeAccess::Game.define("solarlight") do
  # Its engine reads a watcher's "Trainer(n)" anywhere in the name (Game_Player#pbTriggeredTrainerEvents).
  sight_names(PokeAccess::Routes::Sight::ANYWHERE_NAME_RE)
  # Keira carries the editor name "Keira Room", and the girl who gives a Potion on Route 1 and then waits in Mossy
  # Town's Pokemon Centre a misspelt one.
  name_event(:solar_keira, :map => 242, :event => 3, :sprite => "BWKeira", :editor => "Keira Room")
  name_event(:solar_potion_girl, :map => 7, :event => 3, :sprite => "BWLass", :editor => "poiton girl")
  name_event(:solar_potion_girl, :map => 12, :event => 11, :sprite => "BWLass", :editor => "poiton girl after letter")
  # Pinewood's event name includes a quest-state note in the laboratory.
  name_event(:solar_pinewood, :map => 4, :event => 11, :sprite => "BWProffNew", :editor => "Prof Pinewood after quest")

  # Each field function takes its tool from the bag, with no badge and no Pokemon that knows the move; Flash and Fly take
  # theirs in the party's and the bag's handlers (0127_PItem_ItemEffects.rb).
  field_move_item(:CUT, :CLIPPERS)
  field_move_item(:ROCKSMASH, :HAMMER)
  field_move_item(:STRENGTH, :STRENGTHGLOVES)
  field_move_item(:SURF, :SURFBOARD)
  field_move_item(:DIVE, :SNORKLE)
  field_move_item(:WATERFALL, :BOARDMOTOR)
  field_move_item(:FLASH, :FLASHLIGHT)
  field_move_item(:FLY, :SERVICEWHISTLE)

  # Its Kernel.pbStrength takes the badge alone, with no Pokemon that knows the move.
  override("PokeAccess::FieldMoves", :can?) do |mod, original, args|
    if args[0] == :STRENGTH
      (mod.item_ready?(:STRENGTH) || mod.badge_ok?(:STRENGTH)) ? true : false
    else
      original.call
    end
  end

  # The Kernel.pbSurf it runs (the Following Pokemon script's) refuses while anyone walks along as a dependent event,
  # unless the following Pokemon's switch is on.
  surf_company(:dependents) { $game_switches[Following_Activated_Switch] }
end
