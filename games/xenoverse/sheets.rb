module PokeAccess
  # Who or what each of Xenoverse's overworld sheets shows. Their file names are the makers' Italian working names, so
  # each is said by the game's own words where it has them, in the language it is played in: the name its dialogue gives
  # a character, a trainer class or a species; else by a word of the mod's.
  module XenoverseSheets
    # The trainer class whose clothes a sheet wears, by its PBTrainers constant.
    CLASSES = {
      :CINTURANERA => %w[karateka karatekasakura], :PESCATORE => %w[pescatore], :SOLDATO => %w[soldato soldatostregato],
      :CAMPEGGIATORE => %w[allenatore-campeggiatore campeggiatorestregato],
      :CAMPEGGIATRICE => %w[allenatore-campeggiatrice], :MONTANARO => %w[montanaro montanarostregato],
      :PROFESSORE => ["scienziato", "professore", "carlo professore", "old_scienziato"],
      :PROFESSORESSA => ["scienziata", "professoressa", "mariella professoressa"],
      :TEAMDIMENSION => %w[teamdimension teamdimensionspenti dimensionmaterassini],
      :SACERDOTE => %w[guardiaofiuchia guardiemaya], :HIPHOPM => %w[hiphopboy hiphopspray], :HIPHOPF => %w[hiphopgirl],
      :DEEJAYM => %w[deejay], :FASHIONBLOGGERM => %w[fashionbloggerm fashionbloggerf], :CONSIGLIERE => %w[mascheragym],
      :ARCHEOLOGO => %w[archeologo], :HIPSTERM => %w[hipster], :HIPSTERF => %w[hipsterf], :BREAKER => %w[breaker],
      :BULLO => %w[bullo], :RANGERF => ["ranger femmina 1", "ranger maschio 1"], :REDNECKM => %w[redneckm],
      :REDNECKF => %w[redneckf], :SURFISTAM => %w[surfistam], :SURFISTAF => %w[nuotatrice],
      :PIGLIAMOSCHE => %w[pigliamosche], :CAVALIERE => %w[cavaliere], :BIDELLO => ["arturo bidello"],
      :FIGLIO_DEI_FIORI => %w[allenatore-figlio-dei-fiori],
      :FIGLIA_DEI_FIORI => ["allenatore-figliadeifiori", "figlia dei fiori"], :CHITARRISTA => %w[chitarrista],
      :BIKER => %w[motociclista], :POKFAN => ["pokéfanatico"], :SKATERF => ["skateboarder femmina"],
      :SKATERM => %w[skateboarder], :SCIATORE => %w[snowboard], :INDIANO => %w[indiano], :INDIANA => %w[pellerossaf],
      :INDIANOKID => %w[indianokid], :COWBOY => %w[cowboy cowboyrapidash], :COWGIRL => %w[cowgirl-default],
      :MAGGIORDOMO => %w[maggiordomo], :MERCANTEELDIW => %w[mercante], :MERCANTEALOLA => %w[mercantealola],
      :RUGBY => %w[allenatore-rugbista], :BASEBALL => ["baseball", "allenatore-baseball", "giocatore baseball"],
      :SCOLARO => %w[scolaro], :SCOLARA => %w[scolara scolarastregata], :CURIOSONE => %w[curiosone],
      :STUDENTE => ["scagnozzo evan 1", "scagnozzo evan 2", "comitiva evan 1", "comitiva evan 2", "cittadino-campus1"],
      :STUDENTESSA => %w[cittadino-campus2 cittadino-campus3], :ALLENATORE => %w[allenatore],
      :ALLENATRICE => %w[allenatrice], :GALANTONE => %w[erede-default], :LADY => %w[lady], :ACROBATA => %w[acrobata],
      :FORZUTO => %w[golia], :MANGIAFUOCO => %w[mangiafuoco], :NINJA => %w[ninja],
      :MAMMA => %w[mamma]
    }

    # The character a sheet draws: the name the game's dialogue gives them and a map whose texts translate it.
    CAST = {
      ["Aster", 39] => %w[ezio eziodimension aster], ["Versil", 28] => %w[padre versilesausto versildragalisk],
      ["Paolo", 14] => %w[paolo], ["Luca", 646] => %w[luca],
      ["Kay", 34] => ["kay (with pikachu xm)", "kay dimension", "boy_walk_7"],
      ["Alice", 28] => ["alice (with pikachu xf)", "alice dimension", "girl_walk_7"],
      ["Alter", 127] => ["boy_walk_9", "boy_walk_19", "girl_walk_9", "girl_walk_19", "kay shadow", "alice shadow"],
      ["Saul", 161] => %w[saul saulmalvagio saulposseduto], ["Will", 161] => %w[will willmalvagio],
      ["Silvia", 151] => %w[silvia silviamalvagia], ["Maurice", 150] => %w[maurice mauricemalvagio],
      ["Buster", 161] => %w[buster buster2 buster3], ["Revolver", 135] => %w[revolver],
      ["Crisante", 150] => ["crisante_walk", "ruben capopalestra"], ["Henné", 3] => %w[henne],
      ["Verbena", 148] => %w[alexandra], ["Alisso", 93] => %w[capopalestra1 alisso],
      ["Claudio", 34] => ["evan secondo capopalestra", "claudiolumen"], ["Wallace Daddy", 197] => %w[wallace],
      ["Surge", 337] => %w[lt.surge surgeyoung], ["Tamara", 135] => %w[helena helenafuria tamaracadutafuria],
      ["Victor", 189] => ["victor", "victorfuria", "victorfuria2", "victor furia", "victoresausto"],
      ["Oleandro", 118] => %w[oleandro oleandroesausto], ["Castalia", 346] => %w[castalia castaliaalter castaliasvenuta],
      ["Peyote", 397] => %w[peyote], ["Chua", 296] => %w[chua], ["Ruta", 264] => %w[ruta],
      ["Trey", 61] => ["trey", "alter trey"], ["Bellocchio", 9] => %w[looker lookerplatinum bellocchiovintage],
      ["Gold", 3] => %w[goldtrainer], ["Eric", 254] => %w[montanaroeric], ["Funesto", 13] => %w[montanarofuga],
      ["Tarassaco", 2] => ["pc creator"], ["Mimosa", 102] => %w[mimosa], ["Marino", 40] => %w[marino],
      ["Gennaro", 467] => ["gennaro bullo"], ["Min", 178] => %w[minhalloween], ["Mun", 178] => %w[munhalloween],
      ["Nea", 615] => %w[nea], ["Lin", 615] => %w[lin], ["Vakuum", 645] => %w[vakuman valterm valterf],
      ["S", 213] => %w[s sdown], ["A", 55] => %w[a abemoticon/2 abemoticon/4 abdance/2],
      ["B", 55] => %w[b abemoticon/6 abemoticon/8 abdance/4],
      ["Jimmy", 277] => ["chitarrista rock"], ["Dave", 277] => %w[batteristarock], ["Tina", 277] => %w[bassistarock],
      ["Freddie", 277] => %w[cantanterock cantantesolista], ["Giullare", 103] => %w[giullare],
      ["Capitano", 40] => %w[capitano old_capitano], ["Capotreno", 181] => %w[capitanotreno capitanotrenoprigioniero],
      ["Hostess", 224] => %w[hostess], ["Infermiera Joy", 14] => %w[infermiera infermieracompleta infermieracreepy],
      ["Assistente", 197] => %w[infermierinapalestra infermierina infermieracirco infermieracircoservice],
      ["Mascotte Granbull", 54] => %w[cittadino-granbullmascotte], ["Mewtwo", 380] => ["mewtwo x", "mewtwo"]
    }

    # The people the game names neither by a class nor by a name of their own, by the word that tells their looks. The
    # player's own sheets show whoever the player is, never the rival, who is the other of the two.
    PEOPLE = {
      :rjn_player_double => %w[boy_walk boy_walk_17 boy_walk_51 boy_walk_52 lapraspgg
                               girl_walk girl_walk_17 girl_walk_51 girl_walk_52 lapraspggg],
      :xv_little_boy => ["bimboprotagonista", "bimbo", "bimbo2", "bimbo città", "bimbo città2", "old_bimbo"],
      :xv_little_girl => %w[bimbaprotagonista bimba old_bimba], :xv_man => %w[ciccione padreevan emo old_man],
      :gsel_boy => ["ragazzo", "ragazzo2", "boy ludopoli", "boy ludopoli 2", "cittadino-grassone", "ragazzostregato",
                    "ragazzo2stregato", "old_boy"],
      :gsel_girl => %w[ragazza1 cittadino-ragazza1 cittadino-ragazza2 ragazzastregata old_girl],
      :xv_woman => ["donna1", "donna2", "donna città", "donna città2", "donnacittà3", "kimonoparadise", "old_woman"],
      :xv_old_man => ["anziano + naso", "anziano + naso 2", "anzianovintage", "anzianokingambit", "vecchiostregato",
                      "old_vecchio"],
      :xv_old_woman => %w[allenatore-vecchia], :xv_sailor => %w[marinaio marinaio2 old_marinaio],
      :xv_cook => %w[cuoco cuoca], :xv_clerk => ["market boy", "market girl", "marketcreepy", "commesselopunny"],
      :xv_prisoner => %w[prigioniero prigioniera miltankprigioniera], :xv_poncho => %w[poncho-default poncho-chitarra],
      :xv_musician => %w[musicista1 musicista2 musicista3],
      :xv_cheerleader => ["ponpon", "ragazza pon pon1", "ragazza pon pon2"],
      :xv_gym_guide => ["tizio palestra", "palestre-informatore"],
      :xv_costumed_child => %w[bimbohalloween bimboshuppet bimbanunvilow],
      :xv_silhouette => ["kay shadow 2", "alice shadow 2", "team dimension shadow", "lt.surge-shadow", "dragafuriashadow",
                         "kay_ombra", "kay_ombra_white", "alice_ombra", "alice_ombra_white"]
    }

    # What the sheets that draw no one show, by its word: filed with the objects (thing?).
    THINGS = {
      :xenoverse_torch => %w[fiaccola yamask candeleappese candeleappese2 candeleappese3 colonnacasino],
      :xenoverse_fireplace => %w[camino], :xv_torch_unlit => %w[candeleappese0],
      :xv_candle => %w[candlefly candleflyellow candle], :xv_fireflies => %w[lucciole], :xv_dust => %w[dust],
      :xv_crystal => %w[stone], :xv_glint => %w[stars2 stars stared starblue xenolite saladoro],
      :xv_drip => %w[fogne_goccia], :xv_water_jet => %w[fogne_flusso], :xv_ice_block => %w[blocchighiacciocastalia icenetei],
      :xv_ice_rock => %w[pietraghiaccio], :xv_frozen_tree => ["taglio ice"], :xv_frozen_box => %w[casseghiacciate],
      :xv_door => ["porte1", "porte3", "porte4", "ludopoliporte", "ludopoliporte2", "ludopoliportenight", "campusporte",
                   "beatvilleporte", "aranciopoliporte", "aranciopoliportenotte", "porta dimension", "onlineporta",
                   "portalobbyonline", "portalobbyonlineold", "portalobbyonline3", "e4wall", "portaroccia"],
      :xv_gate => %w[doorwest portatauros cancello-regno-caramello],
      :xv_distorted_tree => %w[alberiglitch alberiglitch2 palmaglitch], :xv_distorted_rock => %w[rocciaglitch rocciaglitch2],
      :xv_distorted_machine => %w[macchinarioglitch],
      :xv_floating_rock => %w[roccechua1 roccechua2 roccechuaalt1 roccechuaalt2/2 roccechuaalt2/4],
      :xv_eye_symbol => %w[roccechuaalt2/6 roccechuaalt2/8 simbolocchio simboloalter simboloalterbloccato],
      :xv_light_tile => ["luminarie finali", "luminarie finali2"], :xv_light => %w[light luceluxflon luceluxflon2],
      :xv_screen => %w[schermodecibel0 schermodecibel01 onlineball onlineballrotte schermorock schemrataradura panelwallace
                       panelaero tvapollo],
      :loc_sign => %w[onlineballold hiptop dioporco1 dioporco2 dioporco3 dioporco4],
      :xv_billboard => ["cartellonispot", "manifestodaddy", "manifestodaddy2", "manifestodaddy aeroporto",
                        "manifestodaddy2aeroporto", "shiny magikarp"],
      :xv_casino_poster => %w[henneface], :xv_cobweb => %w[ragnatele], :xv_laser => %w[laserdimension covoblocco],
      :xv_flames => %w[firezard fuoco firezardblue], :xv_campfire => %w[falo_animato], :xv_ghost_flame => %w[saulghost],
      :xv_panel => %w[fognapulsante pulsantebunker], :xv_machine => %w[genesectmoduli], :xv_flag => %w[flag],
      :xv_carp_flag => %w[kidoonflat], :xv_orb => %w[vakum potere], :xv_diary_page => %w[tamarapagine],
      :xv_whirl => %w[turbine tornadopeyote], :xv_rocks => %w[bollicine roccecascate], :xv_spikes => %w[blocchioleandro],
      :xenoverse_hook_rock => %w[rocciaologramma rocciaologramma2], :xv_lamp => %w[lucexpress sferina],
      :xv_mushroom => %w[fungoguaritore], :xv_fossil => %w[fossili], :xv_case => %w[lastra], :xv_boat => %w[marinoboat marinoboatghoast],
      :xv_dielebi_hole => %w[aegipavimento], :xv_tent => %w[tendanotte], :xv_nest => %w[uovosparkowl], :xv_bubble => %w[bigbubble],
      :xv_mirror => %w[verispecchioeasy], :xv_hollow_tree => ["alberi elettrici"],
      :xv_electric_cave => %w[electricpalude electricmontagna], :xv_vine => %w[liana],
      :xv_capsule => %w[capsulashulong capsulatrishout capsuleshyleon], :xv_capsule_full => %w[capsulaab capsularaichu],
      :xv_wall_hollow => %w[verispecchiodentro], :xv_family_photo => %w[fotofamiglia fotofamigliaxenoverse],
      :xv_emote => %w[icone_emozioni], :xv_pipe => %w[dittobunker chimaoozetubo], :xv_statue => %w[charmanderfiaccola],
      :xv_globe => %w[world1], :xv_sparks => ["electric1 copia"], :xv_totem => %w[tempioshyleon tempiotrishout],
      :xv_symbol => %w[cascatasimbolo], :xv_plaque => %w[miracolseme], :xv_piano => %w[piano], :xv_shade => %w[marshadow],
      :xv_green_mask => %w[mascheraverde], :xv_stump => %w[mimikyutronco], :xv_pokeball => %w[pokèball oldball pokestanza xenoball],
      :loc_chest => %w[closeopen closeopen2 closeopen_mt close armaturafausta armaturainfausta], :loc_sign_bin => %w[cestini],
      :xv_pads => %w[pedaneinvisibili], :xv_tide_shell => ["perla", "perlablu", "perla(rossa)"],
      :xv_portal => %w[portaledielebi portalestatico portalestaticofuria portalevakum portalealt],
      :xv_nest_pad => ["pedanenido", "teleport", "teleportblue", "teleportred", "teleportverde", "teleport bunker"],
      :loc_pc => %w[porygon porygonalter verispecchioporygon], :xv_tide_pillar => %w[pilastribraille],
      :xv_tide_sarcophagus => %w[cofagrigus],
      :xv_tide_sarcophagus_open => %w[sarcofago-vuoto sarcofago-senzaperla sarcofago-soldato sarcofago-consigliere],
      :xv_triangle => %w[triangle_a triangle_b triangle_c triangle_d triangle_e], :xv_nest_plant => %w[cutcutie],
      :xv_bunker_platform => %w[pedanebunker], :xv_dance_pad => %w[pedanebat], :loc_big_rock => %w[boulder],
      :loc_rock_smash => %w[spaccaroccia spaccaroccia2], :xv_glass => %w[piastrellealter piastrellealter2],
      :xv_mirror_own => %w[mirrorkay mirroralice], :xv_mirror_altered => %w[mirror mirroralteralice]
    }

    # The species a sheet draws where its name is no species constant once cleaned (species_word).
    SPECIES = {
      :SHYLEON => %w[722 vsshyleonx shyleont shyleonx astroshyleonback], :TRISHOUT => %w[723 723_2 vstrishoutx trishoutt astrotrishout],
      :SHULONG => %w[724 vsshulongx shulongt shulongx astroshulong], :MAGNEMITE => %w[magnemite],
      :PECKABONE => %w[peckaboneidle peckaboneegg peckabonecase], :DRAGALISK => %w[corpodraga codadragalisk dragaliskfuria dragaliskfury],
      :DECIDUEYE => %w[decidueyesconfitto], :DONANAS => %w[alterdonanas], :HIPPOPOTAS => %w[hippopotasstregato],
      :CHARMELEON => %w[charmaleon], :COFAGRIGUS => %w[cofagrigushiny], :AEGISLASHX => %w[aegislashxdentro aegislashx],
      :CHIMAOOZE => ["chimaooze agglomerato"], :GENGAR => %w[gengarattack], :ELEKIDX => %w[pokémon-elekidx elekidxshiny],
      :EEVEE => %w[pokémon-eevee], :LAPRAS => %w[laprasmalato], :BOUFFALANT => %w[bouffalantglitch],
      :TYRANITAR => %w[eviltyranitar], :HOOH => %w[ho-oh], :MIMIKYU => %w[mimiktri mimikshy mimikshu],
      :GALVANTULA => ["galvantula x ow 1-2-1-2-4-5-6"], :MILTANK => ["miltank (fermo)"], :HERACROSS => %w[heracross2]
    }

    # The lines that name a species inside: [key, species] by sheet.
    WITH_SPECIES = {
      "gengarpreso" => [:xv_trapped, :GENGAR], "gengarpreso2" => [:xv_trapped, :GENGAR],
      "giostratauros" => [:xv_mechanical, :TAUROS]
    }
    # The sheets named by more than one word that show a thing.
    MADE = %w[giostratauros led ledeng ledlight]

    # A species word's prefixes and tails that tell a version of its sheet, not another species.
    SPECIES_NOTE = /\A(?:old_|mega |dark |shiny )|(?: nuovo| guarito| ow| shiny| x| y|\d+)+\z/

    # Every table above by sheet: [kind, value].
    INDEX = {}
    [[:class, CLASSES], [:cast, CAST], [:people, PEOPLE], [:things, THINGS], [:species, SPECIES]].each do |kind, table|
      table.each { |value, sheets| sheets.each { |sheet| INDEX[sheet] = [kind, value] } }
    end

    # The speakers' portraits that belong to a character or a Pokemon with a sheet of its own, which never name another
    # sheet's event.
    CAST_PORTRAITS = %w[
      boy malepg femalepg versil mamma capitano ezio aster paolo luca trey altertrey astertrey boygirl evan marcello claudiolumen
      alexandra danilo henne ruben ruta chua maka castalia oleandro surge wallace saul will silvia maurice buster revolver
      victor helena helenafuria gold eric looker pcreator esteban esteban2 michela genny min mun nea lin vakum vakumalice
      vakumkay s a b aliceshadow kayshadow alterfemale altermale campione dimension dimensionf tiziopalestra gengar trishout
      shyleon shulong trishoutt shyleont shulongt trishoutx shyleonx shulongx sabolt saboltx scaleon turtonator golem
      miltank tyranitar bergmite pawniard ponytax rapidash rapidashx rapidashx2 decidueye feraligatr roserade alakazam
      sharpedox lapras pelipper mimejr rattata trevenant suicune raikou entei mewtwo luxflon dragalisk druddigon pidove
      smeargle gastly litwick meloetta slurpuff noivern hangead whisteract hippopotas exegg bouffalant eevee joltikx
      galvantulax elekidx shiny w mimikyu mimikt mimikshy mimish abra beedrill carnivine charmaleon chimaooze chimaooze2
      harrowk heracross kricketune milotic onix peckabone roselia scaracno wartortle dielebi donanas reginalous blastoise
      venusaur charizardx charizardy eviltyranitar
    ]

    # The kind and value of a sheet's entry, the one for its facing first ("abemoticon/2"), or nil.
    def self.entry(sheet, dir = nil)
      key = key_of(sheet)
      (dir && INDEX["#{key}/#{dir}"]) || INDEX[key]
    end

    # The name a sheet is listed by: its file's, in lower case.
    def self.key_of(sheet)
      PokeAccess::Util.utf8(PokeAccess::XenoverseNaming.sprite_key(sheet)).strip
    end

    # Whether a sheet shows a thing, not someone.
    def self.thing?(sheet, dir = nil)
      found = entry(sheet, dir)
      (found && found[0] == :things) || MADE.include?(key_of(sheet))
    end

    # Whether a sheet tells who wears it: one of the game's named characters or a trainer class.
    def self.telling?(sheet, dir = nil)
      found = entry(sheet, dir)
      found ? [:cast, :class].include?(found[0]) : false
    end

    # What a sheet shows, in the language the game or the mod is in; nil for a sheet no table lists.
    def self.label(sheet, dir = nil)
      kind, value = entry(sheet, dir)
      case kind
      when :class then class_name(value)
      when :cast then cast_name(value)
      when :people, :things then PokeAccess::I18n.t(value)
      else
        made = WITH_SPECIES[key_of(sheet)]
        made ? PokeAccess::I18n.t(made[0], :pokemon => PokeAccess::Data.species_name(made[1])) : species(sheet)
      end
    end

    # A character's name as the texts of the map the entry gives translate it.
    def self.cast_name(value)
      name = MessageTypes.getFromMapHash(value[1], value[0]) if defined?(MessageTypes) && MessageTypes.respond_to?(:getFromMapHash)
      PokeAccess.clean(name.to_s.empty? ? value[0] : name)
    end

    # A trainer class as the game names it, less the brackets it is written in ("(Hiker)"); nil for none.
    def self.class_name(constant)
      bare_class(PokeAccess::Data.trainer_type_name(constant.to_s))
    end

    # A class name less the brackets round the whole of it; one that names no class ("(???)") stays.
    def self.bare_class(name)
      text = name.to_s.strip
      text = $1 if text =~ /\A\(([^()]*[^()?][^()]*)\)\z/
      text.empty? ? nil : text
    end

    # The species a sheet draws, as the game spells it, or nil.
    def self.species(sheet)
      kind, value = entry(sheet)
      return kind == :species ? PokeAccess::Data.species_name(value) : nil if kind
      species_word(key_of(sheet))
    end

    # The species a sheet's name says once its version notes are gone ("mega entei", "pawniard ow shiny"), one the game
    # has in its Eldiw form alone among them ("tapukoko", TAPUKOKOX), or nil.
    def self.species_word(key)
      word = key.gsub(SPECIES_NOTE, "").strip.gsub(/[ -]/, "")
      return nil unless word =~ /\A[a-z]{3,}\z/
      number = PokeAccess::Locator.species_key(word.upcase) || PokeAccess::Locator.species_key("#{word.upcase}X")
      number ? PokeAccess::Data.species_name(number) : nil
    end
  end
end
