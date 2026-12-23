# Relict's difficulty picker (PickDifficulty, sprite buttons): the option under @index in @difficulties
# ([title, description] pairs), its description while descriptions are said, again after a choice taken back; the info
# key keeps both.
PokeAccess::Game.define("relict") do
  # Containers, as they ask to confirm; a choice taken back leaves the picker on its option.
  after("PickDifficulty", :update, :hook_container => true) do |scr, _ret, _args|
    diffs = PokeAccess.ivar(scr, :@difficulties)
    idx   = PokeAccess.ivar(scr, :@index)
    if diffs.is_a?(Array) && idx && diffs[idx] && idx != (scr.instance_variable_get(:@access_diff) rescue nil)
      scr.instance_variable_set(:@access_diff, idx)
      line = PokeAccess::Verbosity.info_line(:descriptions, [[diffs[idx][0], :brief], [diffs[idx][1], :full]], ". ")
      PokeAccess.speak_clean(line, true)
    end
  end

  after("PickDifficulty", :confirm_selection, :hook_container => true) do |scr, _r, _a|
    scr.instance_variable_set(:@access_diff, nil) unless PokeAccess.ivar(scr, :@exit_loop)
  end

  # run is the picker's loop, unguarded as its update and its confirm speak inside it; the difficulty leaves the
  # info key when it is over.
  after("PickDifficulty", :run, :optional => true, :hook_container => true) do |_s, _r, _a|
    PokeAccess::Info.clear_text
  end
end
