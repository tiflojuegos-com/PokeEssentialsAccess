# Pokemon Iberia 2.10 constants: its key hints and the thresholds of its IV stars.
PokeAccess::Game.define("iberia") do
  # Key hints for the letters its Input reads (0133_PokemonControls, with FL's Set the Controls defaults in
  # 0134_Controles): Z, X and C for A, B and C; A, S and D for X, Y and Z. L and R are Page Up and Page Down.
  key_hints "Z" => :a, "X" => :b, "C" => :c, "A" => :x, "S" => :y, "D" => :z

  # Its battle buttons are cut from a picture that says them in Spanish (battleCommandButtons.png), where its scene gives the
  # menu, in fights and in the Safari Zone, the stock English words, which its message file leaves untranslated.
  names(:command_names, "Fight" => :bt_cmd_fight, "Bag" => :bt_cmd_bag, "Run" => :bt_cmd_run, "Call" => :bt_cmd_call,
                        "Ball" => :rem_o_pokeball, "Bait" => :bt_cmd_bait, "Rock" => :bt_cmd_rock)

  # Its type table holds the stock English names, where its icons draw the Spanish ones.
  override("PokeAccess::DataG6", :type_name) { |_mod, original, _args| PokeAccess::LostieTypes.word(original.call) }

  # Its Kernel.pbSurf (0164_Following.rb) asks nothing of who walks along.
  surf_company(:anyone)
end

# Its stats page (drawPageThree) draws the perfect star past 30, the high one past 20 and the low one past 5.
PokeAccess::IVStars.limits(30, 20, 5)
