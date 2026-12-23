# Independent Hidden Power Type: the memo page ends with the Pokemon's own Hidden Power type, as its icon shows it, and the
# fight menu says it for the move.
class HiddenPowerTypeGdTest < PokeAccessTest
  T = PokeAccess::I18n
  MEMO = ["Naturaleza firme.", "Conocido en Ruta 1."].freeze

  test "ends the memo page with the Pokemon's own Hidden Power type, after what the page paints" do
    assert_equal "#{T.t(:sm_memo)}. #{MEMO.join(' ')} #{T.t(:sm_hidden_power, :t => 'TypeFIRE')}",
                 PokeAccess::SummaryGameData.memo_page_text(typed(:FIRE), MEMO)
  end

  test "adds nothing for a Pokemon with no Hidden Power type of its own, or one it cannot read" do
    unread = Poke.build(:name => "Chispa")
    def unread.hptype; raise "no type"; end
    { "no hptype" => Poke.build(:name => "Chispa"), "a nil one" => typed(nil), "one that raises" => unread }.each do |what, pk|
      assert_equal "#{T.t(:sm_memo)}. #{MEMO.join(' ')}", PokeAccess::SummaryGameData.memo_page_text(pk, MEMO), what
    end
  end

  test "the fight menu's line and the info key say the Pokemon's own type for its Hidden Power alone" do
    battler = Struct.new(:hptype).new(:FIRE)
    power = move("Hidden Power")
    line = PokeAccess::BattleScene.move_text(power, battler)
    assert_includes line, T.t(:mv_type, :t => "TypeFIRE")
    assert_includes PokeAccess::Info.move_info(power), T.t(:mv_type, :t => "TypeFIRE")
    assert_includes PokeAccess::BattleScene.move_text(move("Tackle"), battler), T.t(:mv_type, :t => "TypeNORMAL")
    assert_includes PokeAccess::BattleScene.move_text(move("Hidden Power"), Struct.new(:hptype).new(nil)),
                    T.t(:mv_type, :t => "TypeNORMAL"), "a Pokemon with none"
  end

  private

  # A battle move whose own type is Normal, as display_type gives it.
  def move(name)
    Struct.new(:id, :name, :type, :pp, :total_pp, :power, :accuracy) do
      def display_type(_battler); type; end
    end.new(:HIDDENPOWER, name, :NORMAL, 15, 15, 60, 100)
  end

  # Chispa answering hptype with type.
  def typed(type)
    pk = Poke.build(:name => "Chispa")
    pk.define_singleton_method(:hptype) { type }
    pk
  end
end
