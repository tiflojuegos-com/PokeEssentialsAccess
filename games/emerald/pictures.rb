module PokeAccess
  # Emerald's event pictures, which no message goes with: the pages the game opens with, the Ranger Guild's requests and
  # Birch's plea, as they are written, kept for the info key while they are up; the scenes with no words, and a reward
  # shown by its icon alone, in the mod's words, queued.
  module EmeraldPictures
    REQUESTS = {
      "Mission 1 Route 106" => ["Defeat all of the Sandygast",
                                "We need help taking down all of the Sandygast that are on Route 106. There are a total of 4 of them " \
                                "and we just need prove that they are gone so they will leave our beach alone!",
                                "2x Dive Ball, 2x Super Potion", "1/5"],
      "Mission 2" => ["Find my Skitty!",
                      "I lost my Skitty in Petalburg woods when we were traveling to Rustboro City. I am scared of those filthy " \
                      "bugs in that forest, so I would rather have someone else like a Pokemon Ranger find her for me. Please take " \
                      "this request and find her for me. I beg of you...", "6000$", "1/5"],
      "Mission 3" => ["Will somebody catch an Abra for me?",
                      "I have always wanted an abra for myself, but don't know where to find one. Someone please trade me an abra " \
                      "and I will trade you something cool in return!", "Pichu", "2/5"],
      "Mission 4" => ["The Seashore Robbery!",
                      "Someone stole a bunch of Soda Pop's from my restauraunt the Seashore House located near Slateport City. If " \
                      "anyone can meet me at the Seashore House I can give more info.", "6x Soda Pop, 2500$", "2/5"],
      "Mission 5" => ["Brother Trouble",
                      "My brother has this crazy idea of taking the gym challenge and leaving Dewford Island. I want a strong " \
                      "ranger or trainer to show him its not a smart idea to leave. Show him that being a trainer isn't as easy as " \
                      "it looks.", "1x Carbos", "1/5"],
      "Mission 6" => ["Lost Person",
                      "A few days ago someone went inside Granite Cave to explore the dephs of the dark cave. A few days later and " \
                      "he still hasn't retuned. I need a capable ranger to go in and find him.", "1x Lagging Tail, 1x Revive", "2/5"],
      "Mission 7" => ["Trick House Materials",
                      "I need a few materials for my trick house located on Route 110. If your interested in finding them for me. I " \
                      "shall be waiting outside my house. Meet me and I will give you more details then...",
                      "1x Tm 104 Throat Chop, 1x Moon Stone, 3x Timer Ball", "3/5"],
      "Mission 8" => ["Unwanted Krabby",
                      "The beach on Route 115 is flooded with a bunch of unwanted krabbys. We need someone like a Pokemon Ranger to " \
                      "drive them away. Catch them or defeat them. Do whatever it takes for them to leave!", "1x Nugget", "2/5"],
      "Mission 9" => ["Find the Volcanic Ash",
                      "Our Client has asked us to go to Route 113 and find some Volcanic Ash for them. Why they can't do it " \
                      "themselves, who knows. He wants a total of 5 Volcanic Ash. Happy finding ranger!",
                      "2x Sacred Ash, 3x Rash Mint", "1/5"],
      "Mission 10" => ["Terror in Ranger Cave!",
                       "A very strong Pokemon appeared in the cave next to our guild. None of the rangers thus far have been able to " \
                       "deal with it. We need someone strong to take it down for us!", "1x Rockium Z", "3/5. Recommended lv: 35-40"],
      "Mission 11" => ["Perfect Picture",
                       "I am trying to envision some new background images for the Pokemon Storage System. I don't have any Pokemon, " \
                       "so I would like someone to accompany me to a few places where I can take pictures for some ideas. If your " \
                       "interested I will arrive shortly. -Lanette", "2x Dive Ball, 2x Super Potion", "3/5"],
      "Mission 12" => ["Ash Patch Mayhem",
                       "The patches of Ash outside of Route 114 have been overrun by some wild Pokemon. The task is to clear the wave " \
                       "of Pokemon feeding on the patches. 1x Sitrus Berry, 1X Eject Pack", nil, "1/5"],
      "Mission 13" => ["Fiery Disorder",
                       "I heard some weird drilling noise coming from Fiery Path. Could someone go and check it out for me? " \
                       "Preferably a Pokemon Ranger! 1x Rocky Helmet, 1x Power Belt", nil, "2/5. Recommended Level: 20-25"],
      "Mission 14" => ["Mirage Applin Catching Challenge",
                       "I am Drayden a Gym Leader from the Unova Region. I am looking for an Applin, but don't have time to look for " \
                       "one myself. I heard you can find one in Mirage Tower in the Route 111 Desert. Please find me one and I will " \
                       "trade you Something special!", "Axew", "4/5"],
      "Mission 15" => ["Garbage Pickup",
                       "The Residents of the Battle Frontier have thrown more Garbage then I can account for. Can a Pokemon Ranger " \
                       "please help me pick some garbage up. I will be standing in the front of the BATTLE PIKE waiting. Please hurry " \
                       "or I could be fired...", "1x Leftovers", "2/5"],
      "Mission 16" => ["Pyramid Escapade",
                       "I am looking for someone strong to face. I want the strongest ranger that you can send. Though the Battle " \
                       "Pyramid isn't fully created yet I need a person to test my abilites against. Will you come? We shall See. " \
                       "- Brandon", nil, "5/5"],
      "Mission 17" => ["Dayscare",
                       "One of the Pokemon that was left in our care ran away! I ran after it and it jumped over the ledge and into " \
                       "Artisan Cave. I am not strong enough to go in inside alone. Could a strong Ranger go inside for me and find it?",
                       "1x Lucky Punch, 1x Lucky Egg", "3.5/5"],
      "Mission 18" => ["Gym Questions",
                       "I am trying to come up with some new questions for my Gym back in Kanto. Can you come find me in one of the " \
                       "Battle Frontier Homes? I want to test someone and see if my new set of questions are worthy of being in my Gym " \
                       "back in Kanto. - Blaine", "1x Arcanium Z", "1.5/5"],
      "Mission 19" => ["Mega Confrontation",
                       "I am looking for a Mega Evolution Master to take on this quest. I need you to go around the Hoeen Region and " \
                       "record your battles with other Mega Evolution trainers. This task is needed for my studies. You can find me at " \
                       "the Battle Factory. I will be inside waiting for you...", "???", "5/5"],
      "Mission 20" => ["Duel Game",
                       "I need to fight someone. I want to show off my defense, my precise attacks, my fierce attacks and special " \
                       "attacks. Please some ranger accept my quest and take a beating for me!",
                       "Tm 75 - Swords Dance, 1x Covert Cloak", "3/5"],
      "Mission 21" => ["Poker Wilds",
                       "I created a game of Poker that is like the game from Dragon Quest. I want to show the Game Corner it can be " \
                       "super fun! Could a Ranger come over and try it for me? I need someone else besides myself to play it. You will " \
                       "need a coin case, but don't worry about the coins.", "1x Loaded Dice, 200 Coins for Coin Case", "1.5/5"],
      "Mission 22" => ["Where are my glasses?",
                       "I dropped my glasses somewhere... I am currently on Route 116 looking for them. Can someone please help me. " \
                       "Come speak to me on Route 116. I can give you more info then.", "1x Wise Glasses, 2x Carbos", "1.5/5"],
      "Mission 23" => ["Shore Package Delivery",
                       "A package washed up on the shore of Route 118. I have it in my possesion and it seems to have a return " \
                       "address. I am busy fishing can some ranger come deliver it to them for me? They live in Slateport City.",
                       "1x Mystic Water, 5x Net Ball", "1/5"],
      "Mission 24" => ["Winstrate Family Passion",
                       "We need someone strong to face. Our family never loses to random traveling trainers, so I thought of a " \
                       "different approach. Maybe the Ranger Guild has a strong trainer for us to face. What you say? Are you up for " \
                       "taking our family in a series of four Pokemon Battles?", "1x Soundium Z", "3/5 - Depends on your levels"],
      "Mission 25" => ["Cry of the lost Fox",
                       "My Zoruark's child got lost in the Sinister Swamp. It started jumping scared on the lotad's that lay in the " \
                       "water. I am to scared to go find it. Can someone go inside Sinister Swamp and bring me Zorua? I will be waiting " \
                       "at the Entrace of the Swamp for further directions.", nil, "2/5"],
      "Mission 26" => ["Rescue the Twins",
                       "One of our fellow rangers younger twin siblings got lost in Mt. Pyre. Can you meet the ranger there and help " \
                       "him find his siblings?", "1x Dawn Stone", "2.5/5"],
      "Mission 27" => ["Sparks of a Dark Ghost type Pokemon",
                       "I have a rare Pokemon that I need to test out, but it must only be used verses someone I can trust. A Pokemon " \
                       "Ranger once saved my life back in Kalos. I have decided to trust a strong ranger today. Meet me in the scorched " \
                       "slab and it will be shown through battle!", "???",
                       "4/5 if you have 6 badges and under. Recommended Levels: 50"],
      "Mission 28" => ["Moo Moo Trouble",
                       "Our Moomoo Farm near Route 123 has run out of Moomoo Milk. Something or someone is invading our farm and " \
                       "stealing all of our Miltank. We need a ranger to come to the farm and help us find out whats going on. It " \
                       "always happens at night. Please come quick.", "???",
                       "4/5 if you have 6 badges and under. Recommended Levels: 50"],
      "Mission 29" => ["Feebas Show and Tell",
                       "I heard Feebas can appear on Route 119, but it has just a small 1% chance. I want proof of this! Someone go " \
                       "catch a Feebas and show it to me. I a lifelong fisherman wants to see one up close.",
                       "1x Fossilized Fish, 1x Cornerstone Mask", "5/5"],
      "Mission 30" => ["Rustboro Sewers Pokemon",
                       "A Pokemon is stirring trouble in the sewers of Rustboro City. We would like a Pokemon Ranger to go take care " \
                       "of it. Head to Devon Corporation and talk to the lady at the counter for more details.",
                       "1x Black Sludge, $3000", "3/5. For Badges 1-2: 25 Recommended Level"],
      "Mission 31" => ["Mirage Island Pokemon Encounter",
                       "A Pokemon has started problems on the Island close to our Ranger Guild. We need a Ranger to surf over and take " \
                       "it down! Requirements: Ability to Surf, 5 Gym Badges.", "1x Absorb Bulb, 1x Energy Root, 1x Sun Stone",
                       "3.5/5. Levels scale depending on Gym Badge Count"],
      "Mission 32" => ["Lost Locket",
                       "I was exploring the Abandoned Ship and while doing so lost something important to me. A freaky Pokemon showed " \
                       "up out of thin air and the locket I had stumbled out of my Pocket. Meet me outside the ship. Requirements: " \
                       "Ability to Surf, 5 Gym Badges.", "1x Ability Capsule, 1x Ability Urge",
                       "3.5/5. Levels scale depending on Gym Badge Count"],
      "Mission 33" => ["Route 103 Berry Thief",
                       "A super strong Pokemon has been causing trouble for people on Route 103. It has also been eating a bunch of " \
                       "berries usually for the other wild Pokemon. We need a ranger to take it down!", "3x Lum Berry, 5x Sitrus Berry",
                       "3.5/5. Levels scale depending on Gym Badge Count"],
      "Mission 34" => ["Daycare Delivery",
                       "We need to deliver an egg to a customer of ours who couldn't pick it up themselves. Could a ranger please " \
                       "deliver it for us? I will be waiting outside the Pokemon Daycare. Notes: Fallarbor Town must be unlocked to " \
                       "finish this request.", "Egg", "1/5"],
      "Mission 35" => ["Spiky Turn",
                       "A Cacturne is messing with the trainers and people in the Desert on Route 111. We need a ranger to take it " \
                       "down! Notes: 4 gym Badges are needed.", nil, "3.5/5. Wild Pokemon Levels adjust depending on Gym Badge total"]
    }

    PAGES = {
      "Opening Message1" => "In the world which you are about to enter, you will embark on a grand adventure with you as the hero. " \
                            "Speak to people and check things wherever you go, be it towns, roads, or caves. Gather information " \
                            "and hints from every source.",
      "Opening Message2" => "New paths will open to you by helping people in need, overcoming challenges, and solving mysteries. " \
                            "At times, you will be challenged by others and attacked by wild creatures. Be brave and keep pushing on.",
      "Opening Message3" => "Through your adventure, we hope that you will interact with all sorts of people and achieve personal " \
                            "growth. That is our biggest objective. Press the X Button, and let your adventure begin!",
      "Opening Message4" => "Rest in peace RELIC CASTLE!",
      "Starter Scene" => "PROF. BIRCH is in trouble! Release a POKéMON and rescue him!"
    }

    # The rewards a request shows by an icon with no words.
    ICONS = { "Mission 16" => :em_pic_mega_stone, "Mission 25" => :em_pic_dark_shape, "Mission 30" => :em_pic_mega_stone,
              "Mission 35" => :em_pic_mega_stone }

    # The scenes with no words; the clash of the weather trio is several frames, said by its first.
    SCENES = {
      "Groudon and Kyogre" => :em_pic_trio, "Kyogre and Groudon fight_1" => :em_pic_clash,
      "Groudon and Kyogre Image 1" => :em_pic_mural, "Groudon and Kyogre Image 2" => :em_pic_delta,
      "Draconid People" => :em_pic_draconids
    }

    @up = nil

    # A request as its sheet lays it out: title, text, rewards (nil where they have no heading, written in the text, or
    # no words, said apart) and difficulty.
    def self.request(title, text, rewards, difficulty)
      parts = [title, text]
      parts.push("Rewards: #{rewards}") if rewards
      PokeAccess.sentences(parts.push("Mission Difficulty: #{difficulty}"))
    end

    # Every written picture by its name, as it is said.
    def self.texts
      all = PAGES.dup
      REQUESTS.each { |name, row| all[name] = request(*row) }
      all
    end

    # What a picture tells beyond its writing: a wordless reward or the scene it draws, or nil.
    def self.wordless(name)
      return PokeAccess::I18n.t(:em_pic_reward, :what => PokeAccess::I18n.t(ICONS[name])) if ICONS[name]
      SCENES[name] ? PokeAccess::I18n.t(SCENES[name]) : nil
    end

    # A picture shown: what it tells with no words, queued once while it stays up, and all of it on the info key.
    def self.shown(name)
      written = PokeAccess::PictureCues.text_for(name)
      extra = wordless(name)
      return if (written.nil? && extra.nil?) || name == @up
      @up = name
      PokeAccess::Info.set_info(:text, PokeAccess.sentences([written, extra].compact))
      PokeAccess.speak(extra, false) if extra
    end

    # A picture erased: the info key lets go of it.
    def self.erased
      PokeAccess::Info.clear_text if @up
      forget
    end

    # Forgets the picture up, so that it is told anew when it is shown again.
    def self.forget; @up = nil; end
  end
end

PokeAccess::Caches.register(:emerald_pictures) { PokeAccess::EmeraldPictures.forget }

PokeAccess::Game.define("emerald") do
  picture_texts(PokeAccess::EmeraldPictures.texts)
  on_picture { |name, _args| PokeAccess::EmeraldPictures.shown(name) }
  after("Game_Picture", :erase) { |_picture, _ret, _args| PokeAccess::EmeraldPictures.erased }
end
