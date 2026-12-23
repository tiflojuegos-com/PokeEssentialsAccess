# Pokemon Golden Crown: the profile's name and its game-wide settings.
PokeAccess::Game.define("goldencrown") do
  # The speed key steps $GameSpeed inside Input.update, in any scene.
  PokeAccess::Turbo.follow_key
end
