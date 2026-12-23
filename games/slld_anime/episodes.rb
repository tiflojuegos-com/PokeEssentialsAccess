# Each episode opens with a title card (common event 5): the picture EpisodeTitel<n> (variable 75) paints the number and
# title over the portraits of Keira, Ash and Cole, each with the Pokemon they travel with, then the picture "start"
# paints PRESS ENTER and waits for confirm. TITLES are the words each picture paints, in the game's English; the title
# interrupts, the teams and the prompt are queued behind it. The one other picture that tells something is the opening's
# shadow of Team Rocket's balloon.
module PokeAccess
  module SlldEpisodes
    TITLES = {
      1 => "Episode 1: Stranded in Rikoto!",
      2 => "Episode 2: Bad Cheeping Budcheep!",
      3 => "Episode 3: A new Hamstar is Born!",
      4 => "Episode 4: Forest Heroes!",
      5 => "Episode 5: Holes 'n Memories!",
      6 => "Episode 6: Serpentine Gym - A Storm of Thorns!",
      7 => "Episode 7: A Tangle of Troubles in Dullfern Forst!",
      8 => "Episode 8: A Lesson in the Art of Chirping!",
      9 => "Episode 9: Deep Water Rescue Mission!",
      10 => "Episode 10: Thief Chase in Blackleaf Woods!",
      11 => "Episode 11: Straw Hat Platyplat!",
      12 => "Episode 12: Crestlight Gym - Twilight Fights!",
      13 => "Episode 13: Psychic-Type Contest: Moonky Business!"
    }
    PROMPT = "Press Enter"
    HEROES = ["Keira", "Ash", "Cole"]
    # The Pokemon under each hero's portrait, in HEROES' order, from the episode that first paints them so.
    TEAMS = {
      1 => [[:MOONKY], [:PIKACHU], []],
      2 => [[:MOONKY], [:PIKACHU], [:PURRLIT]],
      3 => [[:MOONKY], [:PIKACHU, :BUDCHEEP], [:PURRLIT]],
      5 => [[:MOONKY, :LAVENSEED], [:PIKACHU, :BUDCHEEP, :HEROVOR], [:PURRLIT]],
      6 => [[:MOONKY, :LAVENSEED], [:PIKACHU, :BUDCHEEP, :HEROVOR], [:PURRLIT, :GWORM]],
      9 => [[:MOONKY, :LAVENSEED], [:PIKACHU, :BUDCHERP, :HEROVOR], [:PURRLIT, :GWORM]],
      10 => [[:MOONKY, :LAVENSEED], [:PIKACHU, :BUDCHERP, :HEROVOR, :SALATAD], [:PURRLIT, :WORMUNE]],
      11 => [[:MOONKY, :LAVENBELLE], [:PIKACHU, :BUDCHERP, :HEROVOR, :SALATAD], [:PURRLIT, :WORMUNE]],
      12 => [[:MOONKY, :LAVENBELLE], [:PIKACHU, :BUDCHERP, :HEROVOR, :SALATAD], [:PURRLIT, :WORMUNE, :PLATYPLAT]]
    }

    # The heroes an episode's card shows, each with their Pokemon: "Keira: Moonky. Ash: Pikachu. Cole".
    def self.teams(episode)
      first = TEAMS.keys.select { |n| n <= episode }.max
      return "" unless first
      parts = []
      HEROES.each_with_index do |hero, i|
        names = TEAMS[first][i].map { |species| PokeAccess::Data.species_name(species).to_s }
        parts.push(names.empty? ? hero : "#{hero}: #{names.join(', ')}")
      end
      PokeAccess.sentences(parts)
    end

    # Says what a picture just shown paints, if it is a title card, its prompt or the balloon's shadow.
    def self.shown(name)
      n = name.to_s
      if n =~ /\AEpisodeTitel(\d+)\z/
        episode = $1.to_i
        return unless TITLES[episode]
        PokeAccess.speak(TITLES[episode], true)
        PokeAccess.speak(teams(episode), false)
      elsif n == "start"
        PokeAccess.speak(PROMPT, false)
      elsif n == "TeamRocketBallonShadow"
        PokeAccess.speak(PokeAccess::I18n.t(:slld_balloon_shadow), false)
      end
    end
  end
end

PokeAccess::Game.define("slld_anime") do
  on_picture { |name, _args| PokeAccess::SlldEpisodes.shown(name) }
end
