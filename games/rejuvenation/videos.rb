module PokeAccess
  # Rejuvenation's videos (playMovie), which tell their part with no message: the staff roll of each route, the scene of
  # Castle Rudra and the last card. Each one's text is said from its transcription as it starts, all at once, since
  # nothing of the mod runs while a video plays; one skipped halfway stops it.
  module RejuvVideos
    CAST = "- Staff roll -. Main Cast. The Interceptor - ???. The Glitched One - Melia. The Vengeful - Erin. The " \
           "Reincarnation - Aelita. The Changed - Ren. The Abandoned - Venam. The Ex-Servant - Kanon. The Imaginary - " \
           "Alice. The Strong Hero - Allen. The Lonely Moon - Crescent. The Pacifist - Alexandra. The Wrathful - " \
           "Damien. Supporting Cast. The Imprisoned - Marianette. The Ranger - Crawli. The Loyal - Cera. The Ice " \
           "Heiress - Anju. The Performer - Valarie. The Engineer - Saki. The Stone-faced - Adam. The Experiment - " \
           "Delpha. The Firebrand - Amber. The Sailor - Augustus. The Princess - Odessa. The Stoic - Kreiss. The " \
           "Rescuer - Martin. The Mother to All - Tesla. The Rambunctious - Mosely. The Broadway Diva - Narcissa. The " \
           "Stolen - Gregory... I mean, Geara! The Stupid - Sariah. I don't approve... The Slayer - Cairo. The " \
           "Blademaster - Hazel. The Other Engineer - Erick. The Cowgirl - Beth. The Cowboy - Ben. The Detective - " \
           "Lavender. The Unknown - Huey. The Historian - Reina. The Community - Rhodea. The Botanist - Florin. The " \
           "Extremist - Flora. The Cartographer - Talon. The Detective - Rune. The Wise - Cella. The Healer - Souta. " \
           "The Facade - Vicente. The Depressed - Hazuki. The Businessman - Thomas Sr. The Gang Leader - Karrina. The " \
           "Sad Dad - Irvin. The Envoy - Vivian. The Hero - Goomink. The Princess, too - Goomelda. The Driver - Truck " \
           "Guy. The Pianist - Piano Lady. The Gambler - Dylan. The Queen - Particia. The Working Woman - Patty. The " \
           "Oracle - Peony. The Traveler - Valencia. The Soul Tuner - Spector. The Unmotivated - Texen. The " \
           "Enlightened - Kai'ya. The Ex-Champion - Celine. The Diva - Madelis. The Better Diva - Cassandra. ...What? " \
           "The Experiment - Zetta. The Tool - Jenner. The Captain - Neved. The Analyst - Anastasia. The Tired - " \
           "Sharon. The Clueless - Eli. The Doctor - Isha. The Jagged - Katsu. The Unmerciful - Percival. The Taken - " \
           "Horace. The Victim - Sabine. The Unwanted - Comet. The Unwarranted - Cosmia. The Griever - Xara. The " \
           "Technician - Jean. The Popstar - Risa. The Tortured - Kenneth. The Forgotten - Taelia. The Vanished - " \
           "Deagan. The Journalist - Volta. The Personality - Jolene. The Dancer - Santiago (Rorim B). The Surrogate - " \
           "Holly. The Medium - Sienna. The Evil Princess - Melanie. The Con Artist - Mr. Luck. The Moon Goddess - " \
           "Nim. The Deity of Time - Tiempa. The Deity of Space - Spacea. The Illegal Player - Adrest. The Queen of " \
           "Beasts - Storm-Nym. The King of Kingdoms - Vitus. EIZEN: Why wasn't I included? Computing... Processing " \
           "unprecedented path data... Calculating chance of achieving Blooming status... Complete. KARMA: ... Is this " \
           "to your liking, mother? Are you entertained? Is this what you wanted? I won't lose. I'll surpass your " \
           "expectations. No matter how long it takes."
    RENE = "POKéMON REJUVENATION. Made by Janichroma. ZENOS: ... ZENOS: Why does it have to be me? MELIA: Because no " \
           "one else can do it. ZENOS: I don't want to do it. MELIA: You don't have a choice. You will do it. ZENOS: I " \
           "refuse. MELIA: Everything depends on this. Why do you refuse? ZENOS: I have no understanding of this " \
           "world. Why would I destroy it? MELIA: It's not that simple. ZENOS: If not even you can give me an " \
           "answer... MELIA: ... MELIA: We created Base Node [.5]. You must go there and reap as much as you can. Our " \
           "world depends on it. ZENOS: And what happens to Base Node [.5]? MELIA: It won't matter. ZENOS: But it does " \
           "matter... If I am to take, I deserve to know why. MELIA: We want what Base Node [.5] has. We are without " \
           "its contents. MELIA: We cannot survive without it. It was a decision I did not want to make. But it was " \
           "one that was necessary. ZENOS: You are evil. MELIA: ... MELIA: I'm not... ZENOS: You harvester... MELIA: " \
           "I'm... ZENOS: You are just like it. Just like KARMA. MELIA: You have no idea what you're talking about. " \
           "You have no idea what I've seen... MELIA: What I've had to live through... All that pain... I must prevent " \
           "that pain... MELIA: This is not about me... It's not about you... MELIA: It's about everyone else... " \
           "ZENOS: But that pain must go somewhere. Are you dumping it all on me? All on Base Node [.5]? MELIA: Just " \
           "do it. I won't hear from you again. MELIA: ZENOS. MELIA: Is that what you call yourself? MELIA: Remove " \
           "that name. You are a copy, not a new entity. ZENOS: I am who I say I am. And now I am in control. MELIA: " \
           "??? ZENOS, what are... ZENOS: It is my story now. I decide what happens next."

    # Each video by the name its events give, with its text, or the key of what it shows, and its length in seconds.
    VIDEOS = {
      "credits.ogv" => [CAST, 236],
      "credits (rene).ogv" => [RENE, 114],
      "end of v14.ogv" => ["See you in V15. To Us in Nine Months. To Us in Three Years.", 16],
      "cg_....ogv" => [:rj_video_rudra, 36]
    }

    # What a video tells, or nil for one not known.
    def self.text(name)
      told = (VIDEOS[name.to_s.downcase] || [])[0]
      told.is_a?(Symbol) ? PokeAccess::I18n.t(told) : told
    end

    # Says a video's text as it starts, queued, kept with the dialogue in the message history.
    def self.started(name)
      @since = Time.now
      t = text(name)
      PokeAccess.speak(PokeAccess::DexEntry.unknown_marks(t), false, :dialogue) if t
    end

    # A video is over: one that ended ahead of its length was skipped, and what is left of its text with it; one that
    # did not play at all keeps its text.
    def self.ended(name)
      length = (VIDEOS[name.to_s.downcase] || [])[1]
      return unless length && @since
      played = Time.now - @since
      PokeAccess.stop_speech if played > 1 && played < length - 1
    end
  end
end

PokeAccess::Hooks.wrap_global("playMovie", "rj_video_start", :before) { |args, _r| PokeAccess::RejuvVideos.started(args[0]) }
PokeAccess::Hooks.wrap_global("playMovie", "rj_video_end", :after) { |args, _r| PokeAccess::RejuvVideos.ended(args[0]) }
