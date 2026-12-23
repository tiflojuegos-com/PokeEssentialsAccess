# Pokemon Z's title: the version drawn in the corner of its background, which no script keeps, told by the size of the
# picture's file in each build known; a build with another picture says none.
module PokeAccess
  module ZTitle
    # The two backgrounds, the second one shown once the story has reached the Arma Definitiva, and their sizes.
    BACKGROUNDS = ["Graphics/Titles/gen_2_bg.png", "Graphics/Titles/armaTitulo.png"]
    VERSIONS = { [44385, 249252] => "V2.18", [44379, 249269] => "V2.13", [44380, 249349] => "V2.12" }

    # The version this build's backgrounds paint, or nil.
    def self.version
      sizes = BACKGROUNDS.map { |path| File.size(path) }
      VERSIONS[sizes]
    rescue SystemCallError
      nil
    end
  end
end

PokeAccess::Game.define("pokemon_z") do
  override("PokeAccess::TitleScreen", :prompt) do |_mod, original, _args|
    PokeAccess.sentences([original.call, PokeAccess::ZTitle.version].compact)
  end
end
