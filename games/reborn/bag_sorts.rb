# The two orders Reborn's bag puts a pocket in (X by name, A by type), which it says nowhere: the order set, cutting in,
# with the row the cursor is left on queued behind it.
PokeAccess::Game.define("reborn") do
  after("PokemonBag_Scene", :pbHandleSort, :optional => true) do |scene, _r, args|
    key = { :name => :rj_sorted_name, :type => :rj_sorted_type }[args[1]]
    if key
      PokeAccess.speak(PokeAccess::I18n.t(key), true)
      PokeAccess::Menus.queue_next_read(PokeAccess.sprite(scene, "itemwindow"))
    end
  end
end
