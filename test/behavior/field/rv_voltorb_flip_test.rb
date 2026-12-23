# The Voltorb Flip of the engine Reborn, Rejuvenation and Desolation share (games/rv_common/voltorb_flip_rv.rb): the
# board's key hint names the A button, which opens the notes in the first two, as the player has it, and the quit key as
# the core does.
Harness.load_common("rv_common")

class RvVoltorbFlipTest < PokeAccessTest
  test "the board's hint names the A button for the notes, Z by default, and X to quit" do
    with_profile_keys do
      assert_equal "#{t(:mg_vf_memo_key, :key => 'Z')}. #{t(:piano_exit, :key => 'X')}", PokeAccess::Minigames.vf_keys
    end
  end

  test "the notes key is the one the player bound to the A button" do
    PokeAccess::Config.rebinds = { :a => 0x46 }
    with_profile_keys do
      notes = t(:mg_vf_memo_key, :key => PokeAccess::ConfigMenu.keyname(0x46))
      assert_equal "#{notes}. #{t(:piano_exit, :key => 'X')}", PokeAccess::Minigames.vf_keys
    end
  end

  private

  def t(key, vars = nil)
    PokeAccess::I18n.t(key, vars)
  end

  # Runs the block with the shared key hint in place of the core's.
  def with_profile_keys(&blk)
    Isolation.within_change(:rv_voltorb_flip, lambda { PokeAccess::VoltorbFlipRV.bind }, &blk)
  end
end
