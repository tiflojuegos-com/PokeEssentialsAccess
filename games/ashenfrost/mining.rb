# Ashen Frost's Mining buries the items its wall is given (@itemlist, a node's own few) rather than the stock table's.
PokeAccess::Game.define("ashenfrost") do
  override("PokeAccess::Minigames", :mining_items) do |_mod, original, args|
    list = PokeAccess.ivar(args[0], :@itemlist)
    list.is_a?(Array) ? list : original.call
  end
end
