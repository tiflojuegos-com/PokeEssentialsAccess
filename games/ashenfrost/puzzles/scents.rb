# The scents Truffles and the children's Pokemon sniff out in Ashen Frost, each drawn in the colour of its sheet.
module PokeAccess
  module AshenScents
    # A scent's sheet, its colour in $1.
    SHEET = /\AHiddenItem_Smell(?:_(Red|Yellow|Green|Black))?\z/
    KEYS = { nil => :afe_smell, "Red" => :afe_smell_red, "Yellow" => :afe_smell_yellow, "Green" => :afe_smell_green,
             "Black" => :afe_smell_black }

    # The key of a scent's name by its sheet, or nil for any other sheet.
    def self.key(sheet); sheet.to_s =~ SHEET ? KEYS[$1] : nil; end
  end
end
