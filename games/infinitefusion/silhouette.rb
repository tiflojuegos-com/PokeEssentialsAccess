# The dark silhouette that fades in beside the player at night on the nightmare's quest (spawnSilhouette) and stays until it
# is spoken to: said, with where it stands, as it appears.
PokeAccess::Game.define("infinitefusion") do
  kernel("spawnSilhouette", :around) do |_args, nxt|
    before = $game_map.events.keys
    ret = nxt.call
    id = $game_map.events.keys.find { |k| !before.include?(k) }
    if id
      ev = $game_map.events[id]
      dir = PokeAccess::Locator.dir_phrase(ev.x - $game_player.x, ev.y - $game_player.y)
      PokeAccess.speak("#{PokeAccess::I18n.t(:if_ka_silhouette)}, #{dir}", false)
    end
    ret
  end
end
