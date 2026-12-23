# Realidea's party panel (games/realidea/party.rb) over the gen-6 readers: the HP bar said as a share, since the panel
# writes its figures off its bitmap, while the info key keeps the figures the summary paints; and no marks nor
# original trainer's sex in the summary.
class RealideaPartyTest < PokeAccessTest
  T = PokeAccess::I18n
  Party = PokeAccess::Party
  MALE = " \xE2\x99\x82"

  test "a party member says its HP bar as a share of the total, as the panel writes no figures" do
    with_realidea do
      assert_equal head + ", " + T.t(:bt_hp_pct, :n => 85), Party.party_line([member(30, 35)], 0)
    end
  end

  test "a sliver of HP left is at least 1 percent, and with none left only the fainted slot is said" do
    with_realidea do
      assert_equal [head + ", " + T.t(:bt_hp_pct, :n => 1), head + ", " + T.t(:pk_fainted)],
                   [Party.party_line([member(1, 300)], 0), Party.party_line([member(0, 35)], 0)]
    end
  end

  test "the info key keeps the HP figures the summary paints" do
    with_realidea do
      pk = member(30, 35)
      Party.party_line([pk], 0)
      assert_equal PokeAccess::Info.pokemon_info(pk), PokeAccess::Info.info_text
    end
  end

  test "an annotated panel says its annotation in place of the bar" do
    with_realidea do
      assert_equal head + ", APTO", Party.party_line([member(30, 35)], 0, "APTO")
    end
  end

  test "the summary says no marks, which its pages leave out" do
    marked = member(30, 35)
    marked.define_singleton_method(:markings) { 1 }
    marks = lambda { PokeAccess::Summary.header_icons(marked).include?(PokeAccess::Marking.shown(marked)[0]) }
    assert_equal [true, false], [marks.call, with_realidea(&marks)]
  end

  test "the summary says the original trainer without a sex, as it paints the name in one colour" do
    pk = member(30, 35)
    pk.define_singleton_method(:ot) { "Laura" }
    pk.define_singleton_method(:otgender) { 1 }
    named = lambda { PokeAccess::Summary.trainer_facts(pk)[0] }
    assert_equal [T.t(:sum_ot, :name => "Laura, #{T.t(:chr_female)}"), T.t(:sum_ot, :name => "Laura")],
                 [named.call, with_realidea(&named)]
  end

  private

  # Runs the block with Realidea's party in force; answers what the block does.
  def with_realidea(&blk); with_files("games/realidea/party.rb", &blk); end

  # A male level-12 Bulba with hp of total HP left.
  def member(hp, total)
    Poke.build(:name => "Bulba", :level => 12, :hp => hp, :totalhp => total, :gender => 0)
  end

  # The member's name, sex sign and level, as the panel writes them, the species its icon shows after the nickname.
  def head
    T.t(:pty_head, :name => "Bulba, Especie1", :sex => MALE, :level => 12)
  end
end
