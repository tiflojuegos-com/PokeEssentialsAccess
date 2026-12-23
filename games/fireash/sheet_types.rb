# Fire Ash's character sheets keep the numbers its trainer types had before new ones were put in among them: sheet 105 is
# Dawn, whose type is now 108. Each sheet is read by the type it was drawn for.
module PokeAccess
  module FireAshSheets
    MOVED = { 72 => 239, 73 => 240, 75 => 78, 76 => 79, 77 => 81, 78 => 80, 115 => 109, 116 => 109, 132 => 121,
              238 => 237, 239 => 238, 240 => 164 }

    # The number of the trainer type a sheet number shows.
    def self.type_of(number)
      return MOVED[number] if MOVED.key?(number)
      case number
      when 79..114 then number + 3
      when 117..131, 223..233 then number + 1
      else number
      end
    end
  end
end

PokeAccess::Game.define("fireash") do
  override("PokeAccess::FireAshNaming", :sheet_type) do |_mod, _original, args|
    PokeAccess::FireAshSheets.type_of(args[0])
  end
end
