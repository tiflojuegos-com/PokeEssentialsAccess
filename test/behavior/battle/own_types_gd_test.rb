# Type Icons in Battle (plugins/battle_type_icons.rb): the types each databox draws beside its battler, said on the HP key of
# the player's own; Consonancia's copy draws none for a transformed battler.
class OwnTypesGdTest < PokeAccessTest
  # A battler as the readers see it, in none of the forms Consonancia asks about unless told.
  class Battler
    attr_reader :index, :name, :level, :hp, :totalhp, :displayGender, :status, :pokemon, :effects
    def initialize(index, form = nil)
      @index = index; @name = "Charizard"; @level = 36; @hp = @totalhp = 30; @displayGender = 0; @status = :NONE
      @form = form; @effects = {}
      @pokemon = Struct.new(:terastallized).new(form == :tera)
    end
    def pbTypes(_extra = false); [:FIRE, :FLYING]; end
    %w[mega primal ultra dynamax].each { |f| define_method("#{f}?") { @form == f.to_sym } }
  end

  TYPES = "TypeFIRE TypeFLYING"

  test "the player's own says its types after its state, whatever its status, and a foe's stay in the foes' line" do
    assert_equal ", #{phrase}", ending(Battler.new(0))
    assert_equal ", #{phrase}", ending(Battler.new(2, :mega)), "its partner's place, Mega Evolved"
    refute_includes PokeAccess::Battle.battler_state(Battler.new(1), true), phrase
  end

  test "Consonancia's says none while the battler is transformed" do
    with_files("games/consonancia/battle_box.rb") do
      assert_equal ", #{phrase}", ending(Battler.new(0))
      [:mega, :primal, :ultra, :dynamax, :tera].each do |form|
        refute_includes PokeAccess::Battle.battler_state(Battler.new(0, form)), phrase, form.to_s
      end
    end
  end

  private

  def phrase; PokeAccess::I18n.t(:bt_type, :t => TYPES); end

  # The end of a battler's HP line, as long as its types' part.
  def ending(battler); PokeAccess::Battle.battler_state(battler)[-(phrase.length + 2)..-1]; end
end
