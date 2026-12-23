module PokeAccess
  # The pictures Rejuvenation's events show to be read: letters, files, records, quest cards, adverts and menus painted
  # whole, transcribed as the game writes them; what only a drawing tells is a key of lang/, an icon among the words
  # included ({item}).
  module RejuvWritten
    # Picture name => its words, or the key that describes it.
    TEXTS = {
      "KarmaFiles1" =>
        "Ley Lines. The Core contains invisible tunnels that wrap around the planet. These tunnels transport necessary " \
        "information of all life on earth. Locations of certain people, beasts and natural environments are directly " \
        "linked to the Ley Lines. Although intangible and invisible to the eye, the Ley Lines can be pierced. A Ley Line " \
        "rift will secrete physical matter that contains corrupted data on life itself. Physical contact with the " \
        "corrupted data may result in corrupted appearance and DNA.",
      "KarmaFiles1_1" =>
        "Ley Lines. In the event the Core is shut down, the Ley Lines will cease to function. Data sustaining continuous " \
        "and new life will no longer be possible. In approximately 20 years, the process of Planet Death shall reach its " \
        "peak. Approximately 20 years after its peak, the land will start to crumble into the ocean and the layers will " \
        "begin to buckle. Reactivation requires the presence of the Archetype.",
      "KarmaFiles2" =>
        "Nymiera, Vitus, MISSING.EXE. During the process of the world's reset, Nymiera.EXE, Vitus.EXE and MISSING.EXE " \
        "shall be executed immediately. The following programs will be responsible for maintaining the order of Life, " \
        "Death and Balance respectively. Each executable has been equipped with a soul, provided by three volunteers of a " \
        "smaller project separate from the Overseers project.",
      "KarmaFiles2_1" =>
        "Volunteers. Nymiera. Age: 32. Gender: Female. Status: Xerneas Host. MISSING. Age: 25. Gender: N/A. Status: " \
        "Zygarde Host. Vitus. Age: 36. Gender: Male. Status: Yveltal Host.",
      "KarmaFiles3" =>
        "Glitch Rifts. The reconstruction of ALL living beings is not a perfect process. Both humans and Pokemon are " \
        "prone to data corruption. Contact with corrupted Ley Line matter will transform the victim into a monstrous " \
        "state. The state depends on the individual and has different traits depending on species. However, a consistent " \
        "trait between both parties is the presence of types thought to be primarily found in Pokemon. Perhaps people and " \
        "Pokemon aren't as different as previously speculated.",
      "KarmaFiles4" =>
        "Karma.EXE. Karma is a self-learning AI created by project head, Variya. Karma is tasked with producing different " \
        "worlds, all with the intent on finding the one with the best possible ending. Karma decides whether a world is " \
        "eligible for \"Blooming\", or whether it's \"Wilting\". Karma is the Monarch of the Core, and manages the fate " \
        "of each and every single living being.",
      "KarmaFiles4_1" =>
        "Wilting. Worlds deemed unsalvageable. In this case, Karma abandons the world and the Core is shut off. Worlds in " \
        "this state shall begin to deteriorate until they completely dissipate. Blooming. Worlds deemed a success. In " \
        "this case, Karma releases the world from the Core's control. The Core completely dissolves and true free will is " \
        "restored. Humans set their own path from that point forward at this state.",
      "KarmaFiles4_2" =>
        "All personalities, lineage, past, present and future have been decided by Karma since the beginning of any " \
        "particular world. Although this removes individuality within each world, it is expected of Karma to \"free\" " \
        "worlds during the process of \"Blooming\". Karma's presence within the system has been signified by the symbol " \
        "of a human eye.",
      "KarmaFiles5" =>
        "The Interceptor. Variya created a method to give people the chance at deciding their own fates: The Interceptor. " \
        "By Karma's programming, they are REQUIRED to have one active Interceptor at any given time. This user has the " \
        "ability to defy the fate given by Karma. However, Karma has the ability to manipulate and guide the Interceptor " \
        "if need be.",
      "KarmaFiles5_1" =>
        "However, the Interceptor has \"benefits\" that are also unknown to Karma for the purpose of balancing. These " \
        "\"benefits\" are locked deep within Zeight: The ability to access countless versions of themselves and access " \
        "their data. These are known as the Interceptor Perks. These \"perks\" cannot be edited or removed by Karma.",
      "KarmaFiles6" =>
        "You have been cordially invited to the Obsidian Garden. Come, take the leap and find me. I'll be waiting for " \
        "you. Variya Sette",
      "Records_1" =>
        "Hospital of Hope. Patient Records. First name: Risa. Last name: Elizabeth Raider. Gender: Female. Date of birth: " \
        "June 19th. Place of residence: Gearen City. Age: 18. Current status: Terminally ill, diagnosed with ({crossed}). " \
        "Cured.",
      "Records_2" =>
        "Hospital of Hope. Patient Records. First name: Mosely. Last name: Carmicle. Gender: Female. Date of birth: March " \
        "7th. Place of residence: District of Hope. Age: 8 (Last seen). Current status: Missing. Photo missing.",
      "Records_3" =>
        "Hospital of Hope. Patient Records. First name: Lavender. Last name: Bloom. Gender: Female. Date of birth: April " \
        "20th. Place of residence: Dream District. Age: 16. Current status: Hospitalized.",
      "Records_4" =>
        "Hospital of Hope. Patient Records. First name: Veronica. Last name: Vasile. Gender: Female. Date of birth: March " \
        "26th. Place of residence: Gearen City. Age: 17. Current status: Hospitalized, turned to stone. No cure found " \
        "yet.",
      "Records_5" =>
        "Hospital of Hope. Patient Records. First name: Talon. Last name: Atriedes. Gender: Male. Date of birth: January " \
        "18th. Place of residence: Akuwa Town. Age: 45. Current status: Hospitalized, turned to stone. No cure found yet. " \
        "Photo missing.",
      "Records_6" =>
        "Hospital of Hope. Patient Records. First name: ???. Last name: ???. Gender: Male. Date of birth: ???. Place of " \
        "residence: Kanto (Islands). Age: Approx. 53. Current status: Treated & Released. Photo missing.",
      "Records_7" =>
        "Hospital of Hope. Records. Isiah Halvard, a profound brain surgeon and doctor who lived in Aevium pre-calamity. " \
        "Isiah was famous for his incredible 99% success rate with his procedures. Though he was great, unfortunately his " \
        "legacy ended in tragedy. Undeniable proof of medical abuse and malpractice against his only son was found. He " \
        "was thrown in jail for his actions, but escaped his confinement not long after. He then took his son and went " \
        "missing. Weeks later, he was found dead at home with his son nowhere to be found. He died shortly before his " \
        "48th birthday.",
      "Records_8" => :rj_pic_grid,
      "Records_9" =>
        "Hiyoshi Hospital. Patient Records. First name: Anathea. Last name: Theolia. Gender: Female. Height: 5'6 - 5'7 " \
        "(168cm). Residence: Marble Mansion. Age: Late 30's. Description: Long black hair, scar in the shape of a key on " \
        "the back of her neck. Married to Vitus Theolia. Mother of 4 children.",
      "QuestLegend" =>
        "Quest Legend. Timed: Quests may expire after a set amount of time. Do these quickly! Multiple Routes: The quest " \
        "may go in a different direction depending on choices made. Rewards may differ too.",
      "Quest#01" =>
        "Snatched Pokemon! Timed. I was just taking a stroll with my Starly down by Oceana Pier when some guy suddenly " \
        "stole my Starly! Please, someone get it back for me! I don't have another Pokemon to do it for myself. Rewards: " \
        "$890, {item} x2. Client: Shayla.",
      "Quest#02" =>
        "Missing Mother. Timed. Hi, this is Sasha from the Petal Salon. Recently my mother, Rosa, left to take care of a " \
        "hair appointment, but... She hasn't come back yet, and it's been a few days... I'm asking from the bottom of my " \
        "heart! Please help! Rewards: $850, Haircut. Client: Sasha.",
      "Quest#03" =>
        "The Hidden Library. Timed. Legend has it that there's a secret library hiding somewhere beneath East Gearen " \
        "City. I need someone who is interested in helping me locate this fascinating and ancient place! Rewards: {ball} " \
        "x5, {ball} x3. Client: Henry.",
      "Quest#04" =>
        "Love Letter. Timed. I'm leaving soon, and I have some unfinished business that I may need some help with. " \
        "Rewards: $850, ???. Client: Roman.",
      "Quest#05" =>
        "Dangerous Pokemon. Timed. I was waiting for my ship to arrive, when suddenly a strange group of Pokemon appeared " \
        "and started attacking me! The Pokemon were very strong! Someone please take care of them! Rewards: $350, {item} " \
        "x1. Client: ???.",
      "Quest#06" =>
        "Battle Request! Timed. Hello! I'm looking for a trainer to spar with. I need your help! Serious trainers only. " \
        "Please don't go easy on me. I'll be on the rooftop of Chrisola Hotel. Rewards: $1000, ???. Client: ???.",
      "Quest#07" =>
        "Wretched Music! Timed. There's been very loud, weird music coming out of the basement of our hotel at night. " \
        "It's annoying our guests and visitors! Please talk to me at the front desk of Chrisola Hotel for more details. " \
        "Rewards: $850, {chest} x1. Client: Chrisola Hotel.",
      "Quest#08" =>
        "The Hidden Library 2. Timed. I believe I may know the location of the Hidden Library! I need someone to help me " \
        "out with this. This is the final stretch! Rewards: $950, {item} x1, ???. Client: Henry.",
      "Quest#09" =>
        "Stolen Cargo. Some thugs stole our cargo and now they're trying to escape with it! Please chase them down! " \
        "Rewards: $950, {candy} x2. Client: ???.",
      "Quest#10" =>
        "Bounty? I'm not a trainer, but there's a really cute Pokemon on Route 2 that I want! Could you please get it for " \
        "me? I'll be waiting at the Sheridan Arena! Rewards: $1920, ???. Client: Gracie.",
      "Quest#11" =>
        "Fetch an Item. Multiple routes. There's an item that's being sold on Route 2, but I can't make the trip. Can " \
        "someone please go out and retrieve it for me? Thank you. :) Rewards: $1890, {item} x1. Client: Presly.",
      "Quest#12" =>
        "Battle Request 2. I'm looking for another trainer to spar with. This is really important to me. Serious trainers " \
        "only! I'll be outside of The Cherry Blossom Inn at night. Rewards: $1600, ???. Client: ???.",
      "Quest#13" =>
        "Secret of the Black Shards. We're doing some investigation work on Black Shards at the Terajuma Excavation Site. " \
        "If you're a trainer that's willing to learn more about Black Shards, make your way over here! Rewards: $4326. " \
        "Client: Gilda.",
      "Quest#14" =>
        "Abnormal Phenomenon. Timed. I am a scientist at the Weather Institute up on Mt. Terajuma. Recently, we've been " \
        "seeing some weird phenomenon disrupt our radars! Please help us investigate the issues we've been experiencing! " \
        "Rewards: $5000, {candy} x1, ???. Client: Weather Institute.",
      "Quest#15" =>
        "Building Bridges. I own a construction company which has helped build bridges all around Terajuma Jungle. " \
        "Recently my workers (Pokemon) have refused to to their jobs anymore! Please help me set them straight? Rewards: " \
        "$4890, {item} x1. Client: Gerald.",
      "Quest#16" =>
        "Suspicious Person! Timed. There's a mysterious person hanging around Helojak Island now that Team Xen's left the " \
        "place. Please take a look for me. :) Rewards: $4255, {item} x1. Client: ???.",
      "Quest#17" =>
        "Battle Request 3. Timed. Looking for a serious trainer from Terajuma to spar with. This is really important, so " \
        "again, serious trainers only please! Rewards: ???. Client: ???.",
      "QuestWG1" =>
        "Generator Problems. I am in dire need of a competent trainer to take care of a recent phenomenon that can mean " \
        "the end of West Gearen if not taken care of. Not much I can say besides that. Accept and I shall give more " \
        "details! Rewards: $5500, ???. Client: Gabriel.",
      "QuestWG2" =>
        "House Sitting. I have to go out of town for a few hours and I need someone to look after the home of Saki " \
        "Blakeory. Simple, right? I have a lot of money, so expect an honest pay. Rewards: $999K, ???. Client: Erina.",
      "QuestWG3" => "The Hidden Library 3. Timed. Audio file attached. Rewards: {portrait}. Client: Karen.",
      "QuestNEO1" =>
        "Pokeball Conundrum. It seems like the people behind the store \"Pokeball Emporium\" are experiencing weird " \
        "shortage issues. I'm looking for an honest trainer to go and see if they can help them out. Rewards: $12356, " \
        "???. Client: Adrienn.",
      "QuestNEO2" =>
        "Forest Restoration. Goldenwood Forest has fallen into rapid disarray ever since the Team Xen attack. I'm taking " \
        "this opportunity to restore it back to its original form. Perhaps even better. It'll be a lot of work. " \
        "Worthwhile, though. Rewards: $250K, ???. Client: Jan.",
      "QuestNEO3" =>
        "Mall Opportunities. There are two empty spaces available for rent at the new Everglade mall. Right now it looks " \
        "like one has already been reserved by one of the employees at Gearen Laboratory, Witch. Could you settle things " \
        "with her? K bye. Rewards: $25840, ???. Client: Aya.",
      "QuestNEO4" =>
        "Shipwreck Recovery. The wreck of the S.S. Oceana remains on the seafloor, and we worry that it'll harm the sea's " \
        "ecosystem if it stays there. We'll need the help of a trainer capable of using Dive to help us with this " \
        "problem! Rewards: $15000, ???. Client: Adrienn.",
      "QuestSashila1" =>
        "Legend of the Void. I'm researching the origins and mysteries behind the Voidal Chasm. I just need someone who " \
        "is willing to do some investigating, recon and research with me! Rewards: $12500, ???. Client: Marten.",
      "QuestSashila2" =>
        "Badland Baddies. There are a group of thieves holed away at Fort Rystrine. Just take care of them. Rewards: " \
        "$22500, {berries} x3, {item} x1. Client: Damien.",
      "QuestSashila3" =>
        "My Sister Fell! My sister and I were playing in the desert even though mommy said not to. We went too far and a " \
        "harsh sandstorm began... And when we tried to find shelter... My sister fell into a large hole in the ground and " \
        "now she's gone! Rewards: $32500, Abomasite. Client: ???.",
      "QuestSashila4" =>
        "I Need to Get Stronger! I've traveled far and wide, yet I haven't been able to find a suitable trainer. At " \
        "least, not since... then. I am in desperate need to become stronger. Someone please spar with me. Rewards: " \
        "$32500, ???. Client: ???.",
      "QuestBuildingBridges" => "I diagnose you with...",
      "QuestBuildingBridges_1" => "Sadness",
      "Difficulty_1" => "Select your difficulty mode. Story Mode. Classic Mode.",
      "Difficulty_2" =>
        "Story Mode. For those who want to enjoy the game's story without too much challenge. Teams will be easier to " \
        "deal with, and the impact of Field Effects is halved.",
      "Difficulty_3" =>
        "Classic Mode. The original Rejuvenation experience! Teams and Field Effects will operate at full power.",
      "introbg_3_1" => :rj_profile_1,
      "introbg_3_2" => :rj_profile_2,
      "introbg_3_3" => :rj_profile_3,
      "introbg_3_4" => :rj_profile_4,
      "introbg_3_5" => :rj_profile_5,
      "introbg_3_6" => :rj_profile_6,
      "ContentWarning" =>
        "Warning! This game contains the following. Frequent: Mature humor, Strong language, Comic mischief, " \
        "Psychological horror. Rarely: Flashing images/eye strain, Sudden sounds/movement, Mild violence, Animated blood, " \
        "Drug references, Unreality. Please take these warnings in account if you are sensitive to any of the topics " \
        "listed or are easily disturbed. Viewer discretion is advised.",
      "V13Paper" =>
        "Balance due!! This letter is to remind recipient RISA BURNETT that they own an outstanding debt to the Hospital " \
        "of Hope. A note from our doctors: Where is Risa's manager?? Did they forget about the debt they owed me? Pay now " \
        "or her condition will become public. 05/06/20XX. Balance Due: $74,009,006 ({red_digits}).",
      "V13Paper_1" =>
        "1/3. The Puppet Master's limitations and absolutely glorious rules~! 1.) The Puppet Master is incapable of " \
        "manipulating the real world! 2.) It is impossible to destroy the Puppet Master from his world! 3.) The Puppet " \
        "Master always tells the truth, even if it's a lie. 4.) The Puppet Master will never harm anything other than " \
        "objects.",
      "V13Paper_2" =>
        "2/3. Ligosomnia Engine. Presented by Xara and Jean as their senior project. The purpose of this was to further " \
        "research of Fennel from Unova. The engine would project the dreams of humans (Rather than Pokemon) into a " \
        "digital plane. Through this method, one would be able to enter the subconscious of someone and examine possible " \
        "causes for anxieties. \"Dreams give way to the subconscious\"",
      "V13Paper_3" =>
        "3/3. Ligosomnia Engine. The Ligosomnia Engine was also entered into the Top-Notch Student scholarship " \
        "competition but ultimately lost to Saki Blakeory's creation of Sakitron. After their loss, Xara and Jean have " \
        "stopped all productivity on the engine. Or so, that's what everyone thought.",
      "V13Advertisement" =>
        "We are hiring! We're looking for hard working students who are willing to put in the work! Requirements: " \
        "Determined, Math Proficient, Extensive medical knowledge, Internship Experience. Medi Pharmaceutical",
      "V13Advertisement_1" =>
        "We are hiring!!! Yesss, we're looking for students who are... I dunno, good at drama or something! Make us " \
        "laugh! Snatch some wigs! Do something! Requirements: Studious, English proficient, Extensive drama knowledge " \
        "(tea), 10 or more on-stage experiences. Dream Drama Club",
      "V13Advertisement_2" =>
        "We are hiring. Now. We at District Electricians are looking for students who excel at electrical engineering. " \
        "Requirements: Studious, Proficient in engineering, Proficient in engineering, 3 years of experience. District " \
        "Electricians",
      "V13Advertisement_3" =>
        "We are hiring!! We are looking for students who have a love for the outdoors and all things botanical! Hug a " \
        "tree! Requirements: Whimsical, Botanically proficient, Moderate botanical experience, Hugged a tree at least " \
        "once. Beautiful Botanics",
      "M2Party" => "Party Night! Central Buidling 99th Floor! When: Dec 16",
      "V13XenpurgisProposal" =>
        "Xenpurgis Proposal. The Xenpurgis was designed to be the strongest Dimensional Rift created. Using the massive " \
        "amount of energy obtained from the Shadow Pokemon Lab and other sources, we've made this impossible feat " \
        "possible. Allowing the Xenpurgis to be set loose in Grand Dream City will ensure the success of Project " \
        "Renovare. This proposal was approved by Madame X",
      "V13XenpurgisProposal2" =>
        "Through many test trials, we have manufactured a way for the Xenpurgis to be completely and utterly unbeatable. " \
        "For this to be possible, we must set four points of energy across certain marked areas (This is provided in " \
        "report before.) The importance of the points will be explained further in a future report. Cassandra",
      "V13XenpurgisProposal3" =>
        "Usually Dimensional Rifts are comprised of one soul. I have been experimenting with using more than one. The " \
        "setbacks I've experienced with this is that no matter how hard I try, I cannot merge all souls into " \
        "chimera-esque being. But I can connect them in a node-like format. All separate, yet connected at the same time. " \
        "I need to do more testing.",
      "M2List" => "M2's (S)hit List. Karrina, Spacea, Vitus, Geara, Ren, Tiempa, Angie, you.",
      "M2List_1" => :rj_pic_m2list_1,
      "M2List_2" => :rj_pic_m2list_2,
      "LavenderLetter_1" =>
        "Dearest Lavender. Your mother and I miss you very dearly. As such, we have decided that we cannot live away from " \
        "you in Hoenn any longer. For you see, dearest Lavender, you have shamed us in the worst way possible. You " \
        "haven't even realized it, have you? The room you're reading this letter in? It's all fake. Can't see the truth? " \
        "I pity you. Huey is with us at The Back Alley. You weren't there for him. We're watching you. Make a sound and " \
        "his sound will stop. Bring no one. A reminder: This is all your fault. Love, Mom and Dad",
      "ProjectRapture_1" =>
        "Project Rapture. Confidentiality rank: S. Any information in this file should not be disclosed to any Storm " \
        "Chaser besides Jenner and Karrina. Project Rapture is the process of deceiving Melia into joining the Storm " \
        "Chasers. Jenner shall be given the Snag Machine by [REDACTED]. He is then to notify Team Xen of Melia's presence " \
        "at Goldenwood Forest. Participants: Jenner, Karrina.",
      "ProjectRapture_2" =>
        "Project Rapture. Confidentiality rank: S. When this happens, Melia is to flee Goldenwood Forest and return to " \
        "East Gearen Laboratory. Jenner will then send her to Route 2, where Spacea and Tiempa will appear before her. " \
        "They will give her the offer. Participants: Jenner, Karrina.",
      "ProjectRapture_3" =>
        "Project Rapture. Confidentiality rank: S. Karrina's position is to distract any companions of Melia. Ayone who " \
        "decides to aid her shall be thrown off the main path. We have entrusted the TM Rock Smash to her for this very " \
        "reason. Participants: Jenner, Karrina.",
      "ProjectRapture_4" =>
        "Project Rapture. Confidentiality rank: S. The following info should not be disclosed to Jenner. After Project " \
        "Rapture is complete, eradication of Jenner's status shall proceed. More info shall be noted in file \"Project " \
        "Eradication\". Participants: Jenner, Karrina.",
      "V13Card_1" =>
        "My name is Lunala. I am from Bridgeport's 3rd District. I undertook the Archetype today for the very first time. " \
        "It rejected me. I am losing light fast... My body could not handle its immense power. I am sorry to my mother. I " \
        "could not become a success. Tell Leo that I will miss him. This is the end for me. For life. Long live Garufa " \
        "Incorporated. Lunala",
      "V13Card_2" =>
        "My name is Azar. I took on the Archetype's power. While I was able to have the power inside of me... I did not " \
        "have the aptitude to manifest its power... Upon doing so, my eyes were completely destroyed. If it weren't for " \
        "Garufa's tech, I would not be able to write... my final thoughts down. Despite the immediate medical attention I " \
        "have received. It looks like the Archetype itself is shutting my body down. Marcy... My dear Marcy... I could " \
        "not save you. Azar",
      "V13Card_3" =>
        "My name... Jessica. I... can barely speak... The gatling trail... I... I could not... manifest... So... many... " \
        "bullets... Live... Garufa Incorporated... Mommy... I love... you... Jessica",
      "V13Card_4" =>
        "My name is Hannah. I undertook the Archetype's power. It did not reject me, however... As a result of my " \
        "inaptitude, I have been diagnosed Genesis Syndrome. Genesis Syndrome is when your body lacks the power to " \
        "sustain the power of the Archetype. Because of this, it acts as a parasite and drains the life out of its host. " \
        "Even if the Archetype is removed now, my body will most certainly not survive. This is goodbye. Hannah",
      "V13Card_5" =>
        "My name is Gillian. I undertook the Archetype's power today. Unfortunately, I was diagnosed with Genesis " \
        "Syndrome. I completely lost the ability to speak, and I think my vision is starting to fade as well. Is... Is " \
        "all life on Earth going to perish? Why can't we handle God's power? This is what us humans get for becoming " \
        "arrogant. Garufa Incorporated will save all of us. They must. Gillian",
      "V13Card_6" =>
        "My name is Emma. I undertook the Archetype's power today, and it failed miserably. I was unable to manifest its " \
        "power and was mortally wounded during a test. I thought I actually had potential... But I guess not. The doctors " \
        "say I don't have long left. It's cruel, isn't it? Life is just so cruel. But this is the path me and all the " \
        "other volunteers chose. Humanity has nothing left but us. ...Is it all worth it in the end, though? What do we " \
        "want to survive for? ...Anyway. I'm losing energy fast. Garufa Incorporated is our last hope. Please, save us. " \
        "Emma",
      "V13Monitor3" => "Scan Patient. Dispatch Treatment. Drain Archetype.",
      "V13Monitor4" => "Scan Patient",
      "V13Monitor6" => "Drain Archetype",
      "V13Monitor7" => "Drain Archetype? Effect of Archetype will not be removed. Confirm. Cancel.",
      "V13Monitor8" =>
        "Patient #073. Gender: Female. Existential Age: 75. Actual Age: 18. Soul Status: ERROR. Archetype Reading: ERROR. " \
        "Diagnosis: Genesis Syndrome detected. Patient is asymptomatic. Bodily failure detected in multiple areas. Seek " \
        "treatment pod immediately.",
      "RylandDecision_1" => "Sacrifice Them All. Save Ryland. Wait for a Phone Call.",
      "KarrinaDecision_1" => "Intervene Karrina. Let Karrina Attack.",
      "MissingPoster" =>
        "Missing. Have you seen this girl? Xara Bela. Age: 18. Gender: Female. Height: 170 cm. Weight: 135 lbs. Eye " \
        "color: Blue. Hair color: Red. Last seen wearing a plain white shirt with a black jacket with medium length " \
        "sleeves on top.",
      "BlakeoryAtheneumWebPage_1" =>
        "Madame X. Madame X is the leader of the criminal organization Team Xen. Her whereabouts and goals are often " \
        "speculated about, but have not been confirmed yet. Any further info on her is scarce. Madame X is still at large.",
      "BlakeoryAtheneumSearch_3" =>
        "Blakeory Atheneum. Interceptor. Results: 1 result found ({mask}). The Interceptor [CLASSIFIED INFORMATION]",
      "BlakeoryAtheneumSearch_2" =>
        "Blakeory Atheneum. Madame X. Results: 24 results found. Madame X [Criminal leader]. Madame Ex [TV Show]. Madame " \
        "Hex [TV Show personality]. Madame Dex [Internet persona]. Madame Blissey [War veteran]. Madame Nurse [TV Show]. " \
        "Madame Aroma [Carnival executive committee]. [Show more]",
      "RuneStory_8" =>
        "Dear Rune. If you do not stop investigating the case of the missing students, we will unleash a neverending " \
        "nightmare upon you. If you value your and Huey's life, cease.",
      "FloorPlans" => :rjd_bs_plans_picture,
      "v13Warning_1" =>
        "Warning! ALERT: Tornado warning in Spotlight City area! ALERT: Hail in the Kugearen and Amberette Town area! " \
        "ALERT: Strong thunderstorms in the Route 4 area! ALERT: Hail in the Sheridan Village area! ALERT: Hail in the " \
        "Hiyoshi City area! ALERT: Strong thunderstorms in the Hiyoshi City area! ALERT: Strong Winds in the Hiyoshi " \
        "City area! ALERT: Tornado warning in the Hiyoshi City area!",
      "V13Talks" => "How do I look? Great, thanks. Great, thanks. How do I look?",
      "XenTransmission_2" => "Incoming Transmission...",
      "SakiStream" =>
        "YaGirlSaki. Exploring the Unknown!! Rad AFF!!!! Category: Real Life. Chat. GroundBoi2: Oml Saki! TerraFan: " \
        "LOOOOL. Poliwagon: Saki? Can You answer my dm's.. GardeniaStan: Take back what you said about grass types now.",
      "SakiStream_1" => "TheErickening: Saki?? Where have you been? I've been trying to contact you for so long!!!",
      "SakiStream_3" => "Connecting...",
      "SakiStream_4" => "Offline. TheErickening: Saki?? Damnit, connection was lost...",
      "NarcissaBroadway" => "Presenting Narcissa the Goddess",
      "NarcissaBroadway_1" => "The Lady in Red. I Met Her in Autumn. Rain Fall. In the Lights. The Grass is always Greener.",
      "NarcissaBroadway_6" => "Detective Rina. Nisa. Skylines. 365 Days Without You.",
      "clapboard1" => "Scene 1. Take 1. Roll 1. Prod. Co: Pokestars Aevium. Director: Me :)",
      "clapboard2" => "Scene 6. Take 3. Roll 4. Prod. Co: Pokestars Aevium. Director: Me :)",
      "clapboard3" => "Scene 11. Take 5. Roll 13. Prod. Co: Pokestars Aevium. Director: Me :)",
      "clapboardaction" => "Action!",
      "RorimAction" => "Pokewood. Scene: Battle #1. Production: PKMN Rejuv. Director: Rorim B. Camera: A",
      "RorimAction2" => "Pokewood. Scene: Battle #2. Production: PKMN Rejuv. Director: Rorim B. Camera: B",
      "BlacksteepleFlshbck_1" => "What's wrong? Huh? W-Wait...!",
      "RiftFlashBack_1" => "Why do I feel this way?",
      "RiftFlashBack_2" => "Is any of this real?",
      "RiftFlashBack_3" => "I miss you... But I know this isn't real...",
      "RiftFlashBack_4" => "I feel so warm...",
      "ObeliskFormat" => "Obelisk U 01. Garufa Inc",
      "ObeliskFormat_2" => "Welcome",
      "introOak" => "Registrator 2.0",
      "DungeonIntro" => "Axis Factory",
      "MeliaAudition" => "Melia's Audition Tape",
      "BestieBeatdown_2" => "Bestie Beatdown",
      "M2GuiltyorNah" => "M5's Guilty or Nah",
      "MovieCountDown_Fin" => "Fin",
      "Countdown3" => "3",
      "Countdown2" => "2",
      "Countdown1" => "1",
      "CountdownGo" => "Go!",
      "Completed!" => "Completed!",
      "QuestComplete_2" => "Quest Complete!",
      "GameOver_3" => "Game Over",
      "TeraResultsScreen" =>
        "Yeah, They Died! Rewards: Diamond Core, Pearl Core, Muscle Wing, Exp. Candy XL, Exp. Candy L, Exp. Candy XL, " \
        "Exp. Candy L.",
      "M2BFFS" => "M2 and Cassandra BFF's 4 Life!!!"
    }

    # The students' marks, one list to a picture: the rows in red and the rest.
    MARKS = {
      "V13HueyReward" => {
        :red => "Talon A. 3.8, Xara B. 3.9, Terrance B. 3.9",
        :rest => "Henry A. 3.7, Zenith A. 3.4, Varus A. 3.6, Kelsy A. 3.2, James A. 3.1, Jeremy B. 4.0, Sal B. 3.7, " \
                 "Parcey B. 3.2, Laura B. 3.6, Kristopher B. 3.7, Saki B. 3.9, Peter B. 3.7, Mel C. 3.4"
      },
      "V13HueyReward_1" => {
        :red => "Ingrid C. 3.9, Triston G. 3.9, Kyle I. 3.9, Kyle K. 3.9, Corine M. 3.9",
        :rest => "Manny C. 3.7, Uca C. 3.2, Len D. 3.2, Margaret E. 3.4, Billy F. 3.6, Arnold G. 3.7, Danielle H. 3.2, " \
                 "Rachel H. 3.6, Vanelope J. 3.7, Ash K. 3.2, Jackson O. 3.4"
      },
      "V13HueyReward_2" => {
        :red => "Tatsuya P. 3.9, Ruba S. 3.9, Timmy T. 3.9, Akane V. 3.7, Weylin W. 3.9, Serena Y. 3.9, Miller Z. 3.9",
        :rest => "Sammy Q. 3.2, Izzy R. 4.0, Yula S. 3.2, Keke S. 3.4, Megan V. 3.7, Dalton W. 3.6, Hillary X. 3.7, Leela " \
                 "Y. 3.4, Eshros Z. 3.2"
      }
    }

    # What stands for a drawing among the words => its key.
    ICONS = { "item" => :rj_icon_item, "ball" => :rj_icon_ball, "chest" => :rj_icon_chest, "candy" => :rj_icon_candy,
              "berries" => :rj_icon_berries, "portrait" => :rj_icon_portrait, "crossed" => :rj_icon_crossed,
              "red_digits" => :rj_icon_red_digits, "mask" => :rj_icon_mask }

    # What a picture says, or nil for one with nothing to read.
    def self.text(name)
      return PokeAccess::I18n.t(:rj_pic_marks, MARKS[name]) if MARKS.key?(name)
      said = TEXTS[name]
      return said ? PokeAccess::I18n.t(said) : nil unless said.is_a?(String)
      PokeAccess::DexEntry.unknown_marks(said.gsub(/\{(\w+)\}/) { PokeAccess::I18n.t(ICONS[$1]) })
    end
  end
end
