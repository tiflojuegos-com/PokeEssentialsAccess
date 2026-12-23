# Awakening's pictures: the words drawn on its chapter and conversation cards, the objective shown while W is held, the
# notice that a group conversation waits, the allies' sheets, the bars of the ally who is being protected, the last
# battle's lines, the endings' cards and a line for the story's scenes. Said by a picture observer and not as
# picture_texts, since several stay up while the player walks.
module PokeAccess
  module AwakeningPictures
    # The main story's objectives, pictures "1" to "45", then those of each route, as they are drawn.
    MAIN = ["Lee el libro de la estantería.", "Visita el norte del pueblo.", "Visita la cueva de la cascada.",
            "Dirígete al mundo exterior", "Dirígete a Edelweiss.", "Ve al Bosque Edelweiss", "Ve al Santuario del Agua",
            "Infíltrate en el Oratorio de Edelweiss", "Dirígete a las afueras.", "Ve a Lotus, tierra del desierto.",
            "Ve a casa de Khara.", "Visita la Taberna de Lotus.", "Ve al Desierto de Lotus.",
            "Escapa de los Calabozos del Desierto.", "Ve a la Cueva Sharpedo.", "Visita el Santuario del Viento",
            "Dirígete a la Mansión de Rhejat.", "Infíltrate en la Mansión.", "Ve a las afueras de Lotus (Sur).",
            "Escapa del Purgatorio.", "Dirígete a Combretum: Tierras Montañosas.", "Ve a la montaña Combretum",
            "Encuéntrate con Aidan en Mt Combretum", "Ve a Puerto Santo", "Ve a las Minas de Combretum",
            "Visita el Santuario del Fuego", "Derrota a Nina en su Guarida", "Investiga el Bosque Verbena",
            "Pide información a los lugareños", "Dirígete al Oratorio de Lilith", "Cura a Abarne",
            "Detén a Sakura en el Bosque", "Dirígete al Bosque del Oratorio", "Rescátate a ti mismo con ayuda de Pixi",
            "Investiga el Santuario de la Tierra", "Reúnete con Arya en Ciudad Áster", "Ayuda a Holly, Khara y Aidan",
            "Ve a la Aldea Perdida por información", "Derrota a Blas en el Santuario del Agua",
            "Pide ayuda al anciano Addae para detener a Rehjat", "Recolecta la rama bendita y vuelve con Addae",
            "Derrota a Rehjat en el Santuario del Viento", "Consigue las Caracolas y vuelve con Aidan",
            "Derrota a Nina en el Santuario del Fuego", "Dirígete a la Iglesia de Áster con Pixi"]
    ORDER = ["Vuelve a la Cueva de la Cascada con Pixi", "Visita la Aldea de las Hadas",
             "Ve a Puerto Santo para viajar al continente norte", "Dirígete a Pueblo Lirio", "Dirígete a Pueblo Tiquilia",
             "Explora las Ruinas del Antiguo Angard", "Dirígete a través de las montañas de Camelia", "Ve a Pendragon",
             "Dirígete al Castillo de Angard", "Ve al Empíreo", "Derrota al heraldo del Caos"]
    CHAOS = ["Vuelve a la cueva de la cascada con Noah", "Ve a la Aldea Perdida a por su objeto divino",
             "Ve al Santuario de los vientos por el objeto divino", "Ve a la cueva secreta a por el objeto divino",
             "Derrota al heraldo del falso Orden"]
    OBJECTIVES = [[/\A(\d+)\z/, MAIN], [/\AORDEN(\d+)\z/, ORDER], [/\AOCAOS(\d+)\z/, CHAOS]]

    # The group conversations' titles, pictures "Backs/Conversacion_1" to 55.
    TALKS = ["La cueva tras la cascada", "Cuidado por donde pisas", "¡Espérame por favor!", "Tenemos que irnos",
             "El mundo exterior", "Gastronomía de Pernettia.", "Las tierras heladas", "Mentir no es su mejor don",
             "Pixi la glotona", "Un destino inevitable", "Perspectivas", "La mentora de Cariel",
             "El santuario del Agua", "Civilizaciones antiguas", "Detrás del oratorio", "Cuantos pasadizos",
             "El Ídolo del Agua", "Khara, la bailarina.", "La estatua de la diosa.", "Gracias por creerme.",
             "Los negocios de Maximiliana.", "¡Hace mucho calor!", "El matamoscas.", "El terror de los mares.",
             "Acerca de Mary.", "El Santuario de los Vientos.", "Magia de Viento.", "Corazón del Santuario.",
             "Infiltrados.", "El Ídolo de los Vientos.", "El Enmascarado.", "Noche eterna.", "Purgatorio.",
             "Desiderátum Moon.", "Ya no estoy tan segura.", "El alcalde de Combretum.", "Los problemas de mi mente.",
             "Problemas amorosos.", "El fondo de la mina.", "Hemos vuelto a nacer.", "Qué calor.",
             "Santuario de Fuego.", "¡A por Nina!", "Ídolo de Fuego.", "El chico conejo", "Problemas de Verbena",
             "Una Amistad Peculiar", "Vuestras energías", "Recuerdos borrosos", "Mente y razón",
             "Después de la tormenta", "Los hijos del Bosque", "Santuario de la Tierra", "El Ídolo desaparecido.",
             "¡Todo está de cabeza!"]
    TALK = /\ABacks\/Conversacion_(\d+)\z/

    # The other pictures with words: the chapter cards, the defeats, the notices, the allies' sheets, the opening, the
    # routes' titles and the last battle's lines, led by who the portrait beside them shows.
    WORDS = {
      "Cap 0 imagen" => "Intro. Érase una vez", "Cap 1 imagen" => "Cap I. Angard, tierra de aventuras",
      "Cap 1a" => "Cap I. Recuerdos: Agua", "Cap 2 imagen" => "Cap II. El día en que el viento sopló",
      "Cap 3 imagen" => "Cap III. Recuerdos Embadurnados", "Cap 4 imagen" => "Cap IV. Lealtad",
      "Cap 5 imagen" => "Cap V. Caos sobre Angard",
      "Cap 6 imagen" => "Cap VI. El camino a seguir", "Cap 7 caos" => "Cap VII. En la negra noche",
      "Cap 7 orden" => "Cap VII. A la luz del Alba", "Cap 8 caos" => "Epílogo. Un nuevo mundo por crear",
      "Fin" => "Fin", "Game over" => "Game Over",
      "Game over 1" => "Fin. “Quien intenta ganarlo todo, lo perderá todo.” Un sabio",
      "Game over 2" => "Fin. “Darlo todo genera sabiduría; dar menos genera lamentos.” Un filósofo",
      "Game over 3" => "Fin. “La vida es una sucesión de penurias y batallas.” Un estratega",
      "Game over 4" => "Fin. “Diferentes en la vida, los hombres son iguales en la muerte.” Un filósofo",
      "Entradas" => "Hay nuevas entradas de personajes", "Amistad up" => "Nivel de amistad aumentado.",
      "Logo Negro" => "Pokémon Awakening", "Elegir ruta luz" => "Pokémon Awakening: A Goddess's Wish",
      "Elegir ruta caos" => "Pokémon Awakening: Shadows of Knowledge",
      "O-Frase1" => "Memento mori. Memento mori is a Latin phrase that may be freely translated as “Remember that youre " \
                    "mortal”, “Remember you will die”",
      "O-Frase1b" => "Is there anything after death besides pain?",
      "O-Frase2" => "Cogito, ergo sum. ma pensée, et donc ma propre existence, est incontestable.",
      "O-Frase2b" => "Qu'est-ce qui est bon et qu'est-ce qui est mauvais ? Qu'est-ce qui est vrai et qu'est-ce qui est faux ?",
      "O-Frase3" => "Recuerda que eres mortal y el destino está escrito.",
      "O-Frase3b" => "El pasado atormenta, el presente lastima, el futuro es incierto.",
      "Aidan ficha 1" => "Aliados. Aidan, Mago elemental, Lvl 3. El calor de Aidan aumentará tus ataques y velocidad al " \
                         "iniciar un combate, siempre. Habilidad de clase: Don del Fuego. X: Salir",
      "Aidan ficha 2" => "Aliados. Aidan, Mago Elemental, Lvl 3. Si Aidan no recibe daño la barra de sincronía aumenta " \
                         "en 1 (Aumenta su evasión). Habilidad de clase: Rosas Espinosas. X: Salir",
      "Apolo ficha" => "Equipo. Apolo, Lvl 3. Restaura la mitad de los ps y recupera los estados alterados al finalizar " \
                       "el combate. Habilidad de clase: Don del Dios solar. X: Salir",
      "Khara Ficha 1" => "Aliados. Khara, Bailarina Sagrada, Lvl 3. Inicia el combate con +1 en el contador de clase y " \
                         "velocidad. Habilidad de clase: Danza del adviento. X: Salir",
      "Khara Ficha 2" => "Aliados. Khara, Bailarina Sagrada, Lvl 3. Si Khara recibe daño la barra de sincronía aumenta " \
                         "en 2 (Aumenta su evasión). Habilidad de clase: ¡Yo te protegeré! X: Salir",
      "Sejmet ficha 1" => "Equipo. Sejmet, Lvl 3. Permite visualizar que pokémon invocará el enemigo. Habilidad de " \
                          "clase: Tercer ojo. X: Salir",
      "Sejmet ficha 2" => "Equipo. Sejmet, Lvl 3. Utiliza las artes oscuras para acabar con el enemigo cada 3 combates. " \
                          "Habilidad de clase: Ignis sombría. X: Salir",
      "Lana niña" => "Aliados. Lana, Aldeana, Lvl 1. Restaura la salud de tu equipo después de cada combate. Habilidad " \
                     "de clase: Ninguna. X: Salir",
      "Liam niño" => "Aliados. Liam, Aldeano, Lvl 1. Toma iniciativa y se encarga del siguiente combate. Habilidad de " \
                     "clase: Ninguna. X: Salir",
      "Aorden1" => "Noah: No os lo pondré tan fácil, ¡he perdido tanto para llegar hasta este punto!",
      "Aorden2" => "Pixi: Esa no es la solución, hermana, aún puedes redimirte.", "Aorden3" => "Noah: ¡Silencio!",
      "Aorden4" => "Noah: ¿Qué crees que haces? ¡Vete de aquí!",
      "Aorden5" => "Holly: Debemos aprovechar esta oportunidad. ¡Continúa con mi poder!",
      "Aorden6" => "Khara: Gracias a ti conseguí mi verdadera identidad, ¡puedes hacerlo!",
      "Aorden7" => "Lana: La sorpresa para mi es verte de una pieza, Daren.",
      "Aorden8" => "Aidan: No podemos tirar la toalla ahora, eso lo tengo clarísimo. ¡por Angard!",
      "Aorden9" => "Noah: ¡No podréis contra mí ni, aunque vinieseis todos juntos!",
      "Aorden10" => "Arya: Te equivocas, nuestro poder radica en los vínculos.",
      "Aorden11" => "Noah: ¡Solo sois unas hormigas, os lo demostraré!",
      "Aorden12" => "Daren: Noah emana una energía demasiado fuerte, ¡ten cuidado, Pixi!",
      "Caos1" => "Pixi: No os lo voy a permitir, la diosa ha hecho tanto por nosotros.",
      "Caos2" => "Noah: La diosa ya no está con nosotros, ¡supéralo de una vez!", "Caos3" => "Pixi: ¡Iros a pastar!",
      "Caos4" => "Pixi: ¿Qué crees que haces? ¿Por qué me sigues desafiando?",
      "Caos5" => "Noah: Estás mal, Pixi, por favor acéptalo. Este mundo debe...",
      "Caos6" => "Pixi: ¡Jamás! ¡El mundo de Gaia es perfecto! ¡Es su creación!",
      "Caos7a" => "Daren: Quien diría que nos volveríamos a reunir los 3 aquí.",
      "Caos7a2" => "Liam: La sorpresa para mi es verte de una pieza, Daren.",
      "Caos8" => "Noah: Todo por lo que hemos luchado se encuentra tan cerca",
      "Caos9" => "Daren: No podemos tirar la toalla ahora, eso lo tengo clarísimo.",
      "Caos10" => "Pixi: Aidan, Khara, Holly, todos a los que traicionasteis, os haré pagar.",
      "Caos11" => "Noah: Tienes que entender que nada es tan superficial como parece...",
      "Caos12" => "Pixi: Me da igual, os haré sufrir de la misma forma hasta el cansancio.",
      "Caos13" => "Daren: Pixi emana una energía demasiado fuerte, ¡ten cuidado, Noah!"
    }

    # The cards of the Order's ending, "Final orden/1" to 15 and "6a": who, then what became of them.
    EPILOGUE = {
      "1" => "Holly Von Torrens, Matriarca de las Aguas. Después de la guerra en el Empíreo, Holly regresó a Edelweiss " \
             "acompañada de buenas noticias, sus esfuerzos fueron reconocidos por todo Angard ganandose así " \
             "apropiadamente su título como Matriarca, aunque no le duró por tantos años, tuvo una sucesora en cuanto " \
             "pudo y se dedicó a viajar por Angard sanando a los afectados por el desbalance de los elementos " \
             "naturales. En cualquier rincón de Angard se escuchaban las historias de Santa Holly, quien fue " \
             "denominada así por la iglesia.",
      "2" => "Aidan von Pyro, Inventor de Prestigio. Luego de la guerra, Aidan volvió a Combretuma y pidió el relevo de " \
             "sus cargos, dejando el Pueblo en manos de Billy se aventuró junto con Astrid en busca de nuevas " \
             "invenciones. La pareja de magos trajo consigo un montón de avances tecnológicos para el reino. " \
             "Lastimosamente murió a temprana edad durante una de sus aventuras por crear estructuras mecánicas " \
             "automáticas.",
      "3" => "Khara von Bergliez, Bailarina del Reino. Tras la guerra volvió a Lotus, donde fue recibida como un héroe, " \
             "dirigió las tierras arenosas durante unos cuantos años, pero finalmente lo dejó en manos de Maximiliana " \
             "para seguir su verdadero sueño, ser una artista famosa en el reino. De vez en cuando solían verla con " \
             "Holly realizando eventos benéficos para los orfanatos del reino. A pesar de haber solucionado sus " \
             "problemas del pasado, renunció completamente a su vida de duquesa y prefirió labrar su propio camino.",
      "4" => "Arya von Angard, Reina de Angard. Al volver del Empíreo, su padre no dudó un solo instante en cederle la " \
             "corona. Como reina de Angard, su primera labor fue crear tratados con el continente céntrico por los " \
             "problemas que había causado su padre en el pasado. Arya se ganó un espacio memorable en los libros de " \
             "historia, siendo reconocida como la reina más noble hasta el momento. A pesar de ello vivió una decena de " \
             "años deprimida por la muerte de su amigo cercano, Aidan.",
      "5" => "Cariel y Silene, Duo dedicado al servicio. Silene y Cariel trabajaron juntos en mejorar la situación de " \
             "Angard central, enfocandose sobre todo en los niños. Cuando los dias de Silene llegaron a su fin, Cariel " \
             "tomó el relevo, volviéndose el primer alcalde de Edelweiss. Aunque al inicio parecía una tarea dura para " \
             "él, gracias al apoyo de Holly y la Reina fue un líder a la altura de su título. Cariel y las clérigas de " \
             "Edelweiss sirvieron al Sacroreino de Angard bajo el estandarte de Arya.",
      "6" => "Maximiliana y Mary, Dupla de Negocios. Luego de la guerra, Maximiliana se dedicó a mejorar la economía de " \
             "Lotus haciendo tratados con Khara y Aline. Por su parte, Mary se dedicó a limpiar los mares de Angard de " \
             "los ataques por parte de Piratas y llevarlos por un mejor camino. Mary se despidió también de sus lacayos " \
             "y saldó la deuda con su pueblo. Ambas fueron recordadas por sus hazañas como las que revivieron Lotus.",
      "6a" => "Bart y Zart, Hermanos Aventureros. Luego de los sucesos del Empíreo, saldaron su deuda con Mary y " \
              "emprendieron un montón de viajes juntos, ayudando a la gente que tenía problemas en altamar. Bart dedicó " \
              "su vida a la enseñanza como siempre había querido. Mientras que Zart se volvió un aventurero muy " \
              "reconocido en Angard. Aunque esto no fue suficiente para cautivar el corazón de Khara, así que renunció " \
              "a ello y siguió trabajando en si mismo. En su pueblo natal son considerados héroes.",
      "7" => "Billy y Tartiana, Los tórtolos apasionados. Billy y Tartiana finalmente decidieron casarse, la guerra fue " \
             "motivo suficiente para darse cuenta de cuanto se amaban. Tartiana mejoró bastante su actitud después de " \
             "contraer matrimonio y dejar su taberna en manos de Maximiliana para llevar una vida pacífica. Junto a " \
             "ella, Billy pudo llevar a Combretum a uno de sus mayores puntos económicos gracias a la minería. Tuvieron " \
             "felices 12 hijos y un hogar lleno de mucho amor.",
      "8" => "Astrid y Patty, Asistentes de investigación. Astrid y Patty se mudaron junto con Aidan al continente norte " \
             "para trabajar en sus invenciones. Donde quiera que él fuera, ellas le seguián, este grupo tenía una " \
             "dinámica muy divertida, al igual que cuando eran niños. A veces Patty visitaba a su hermano en Combretum " \
             "y le presentaba los inventos que habían hecho. Por su parte, Astrid dirigió una investigación con ayuda " \
             "de Corus y Holly acerca de la maldición Angarthana.",
      "9" => "Abar y Abarne, Los hijos del Bosque. Abarne le cedió su papel de Alcalde a Abar, para emprender un viaje " \
             "junto con Nerissa y Blas tras descubrir que fue mentora de Nerissa en el pasado. Junto decidieron buscar " \
             "un remedio para los males creados por el miasma del bosque. Por su parte, Abar ejerció un ejemplar papel " \
             "como alcalde de Verbena, aunque hubo algo que nunca le confesó a Abarne. Abar ofrecía su energía vital " \
             "como fuente de sanación. Abar murió 10 años después de los sucesos del Empíreo.",
      "10" => "Blas y Nerissa, Hechiceros del Reino. Tras redimirse por sus actos, Arya les concedió la oportunidad de " \
              "hacer el bien. Empezaron un sin número de investigaciones, las cuales implicaban sanar enfermedades " \
              "utilizando magia arcana. Nerissa se retiró un día sin avisar nada a Blas, años más tarde se supo que fue " \
              "porque se avecinaba su muerte, Blas guardó su tiara como recuerdo de su mentora y vivió el resto de su " \
              "vida pacíficamente en el continente sur, su tierra natal.",
      "11" => "Sakura y Aline, Duo Letal. Sakura renunció a sus servicios tras la guerra y confeso sus sentimientos " \
              "hacia Aline, los cuales fueron completamente correspondidos. Gracias a esto, Aline pidió disculpas a " \
              "Khara antes de querer empezar una nueva vida, pero ofreciendo su cabeza si era necesario. Al haber " \
              "aceptado sus disculpas sin necesidad de violencia, ambas se dedicaron a hacer arte por el mundo, Aline " \
              "cantaba y Sakura bailaba con armas ninjas por las calles de Áster.",
      "12" => "Corus y Kaelah, Eruditos benevolentes. Impulsado por su hermana, Corus decidió hacerle caso a su corazón " \
              "y declarar sus sentimientos por Kaelah. Kaelah siempre apoyó las investigaciones de Corus, aunque se " \
              "preocupaba a menudo por su bienestar. Corus logró encontrar una cura para la muerte, pero al ver que " \
              "Kaelah estaba en desacuerdo a irrumpir el ciclo natural de la vida, quemó sus investigaciones. Momentos " \
              "antes de su muerte, Corus le confesó esto a Kaelah y sonrió en sus brazos.",
      "13" => "Valuar y Brenda, Familia Real. Tras los sucesos del Empíreo, Valuar renunció al trono y lo cedió a su " \
              "hija, Brenda se recuperó gracias a la magia de una chica de cabello rosa y Corus. Ambos se dedicaron el " \
              "resto de sus vidas a viajar por el reino que tanto habían cuidado durante décadas. Valuar no paraba de " \
              "sonreir cada vez que observaba el reino que su hija estaba construyendo. Lo denominaron el Rey Gentil en " \
              "los libros de historia",
      "14" => "Lilith y Addae, Pareja protectora. Tras ver solucionados los problemas de hace 50 años, Lilith y Addae al " \
              "fin pudieron descansar de sus deberes. Decidieron compartir el resto de sus vidas juntos, por su parte, " \
              "Lilith era la única que conservaba los recuerdos de los héroes, pero decidió callárselos por el bien de " \
              "Angard. A menudo se los solía ver por las iglesias de Angard, a fin de cuentas, Lilith es un símbolo " \
              "religioso para el reino. Con ayuda de Holly y Corus, diezmaron el hambre y enfermedades en el reino.",
      "15" => "Pixi, Joven Misteriosa. Los sucesos de Empíreo marcaron para siempre a Pixi. Parece que todos olvidaron su " \
              "existencia y la tuya, pero ella no paraba de venir a dejar flores cada año. Es la única persona que te " \
              "recuerda. Dedicó su vida a ayudar de forma pasiva a todos los amigos que habían hecho y profesar tus " \
              "hazañas por el reino mediante cantos y danzas. La última vez que la vieron, sonreía y dijo que al fin se " \
              "volvería a reunir con la persona que más amó."
    }
    EPILOGUE_CARD = /\AFinal orden\/(\w+)\z/

    # The story's scenes with no words, and the line each is said by while descriptions are said; the riders come up one
    # by one beside those already there, and the notes (SLUP) after an answer an ally liked, more or less.
    SCENES = {
      "Escena inicial  1" => :awk_pic_sinking, "Escena inicial chica" => :awk_pic_sinking,
      "Escena inicial chico" => :awk_pic_sinking,
      "Final cap 3" => :awk_pic_feast, "Pixi cap 4" => :awk_pic_pixi_wings, "Pixi cristal" => :awk_pic_pixi_crystal,
      "Noah cap 7" => :awk_pic_noah_forest, "Nina caida" => :awk_pic_nina_falls, "arya scene cries" => :awk_pic_arya_cries,
      "Arya scene transform" => :awk_pic_arya_blade, "Valuar muere" => :awk_pic_valuar, "Lana death 1" => :awk_pic_duel,
      "Liam death 1" => :awk_pic_duel, "Lana death 3" => :awk_pic_lana_down, "Liam death 3" => :awk_pic_liam_down,
      "pixi death1" => :awk_pic_pixi_hurt, "Noahfinal" => :awk_pic_noah_flowers, "Noah Lana" => :awk_pic_noah_lana,
      "Noah Liam" => :awk_pic_noah_liam, "Pixi final" => :awk_pic_pixi_flower, "Pixi Final Lana" => :awk_pic_pixi_lana,
      "Pixi Final Liam" => :awk_pic_pixi_liam, "HollyLana" => :awk_pic_holly_lana, "HollyLiam" => :awk_pic_holly_liam,
      "Forneus 2" => :awk_pic_forneus, "pixi death2" => :awk_pic_pixi_eyes, "Aline attack 1" => :awk_pic_roof,
      "Aline attack 2" => :awk_pic_archer, "Velvet Room" => :awk_pic_velvet, "Lavenza" => :awk_pic_lavenza,
      "Fiend Matador" => :awk_pic_matador, "Fiend Daisoujou" => :awk_pic_monk, "Fiend Angel muerte" => :awk_pic_biker,
      "Fiend Ramera" => :awk_pic_harlot, "Fiend Trompetista" => :awk_pic_trumpeter,
      "Fiend jineteA" => :awk_pic_white_rider, "Fiend Jblanco" => :awk_pic_white_rider,
      "Fiend jineteb" => :awk_pic_red_rider, "Fiend Jrojo" => :awk_pic_red_rider,
      "Fiend jinetec" => :awk_pic_black_rider, "Fiend Jnegro" => :awk_pic_black_rider,
      "Fiend jinetes" => :awk_pic_pale_rider, "Fiend Jpalido" => :awk_pic_pale_rider,
      "SLUP1" => :awk_pic_notes3, "SLUP2" => :awk_pic_notes2
    }

    # An achievement's notice, "Logro Desbloqueado" beside its icon, as an event shows it.
    NOTICE = /\ALogro(\d+)\z/
    # The achievements the map itself gives while the player walks, each sliding its notice in from the side; the rest
    # that no picture shows are given with no sign on screen.
    SLID = [1, 7, 8, 9, 10, 11, 12, 14, 15, 21, 22, 23, 24, 25, 26, 31, 32, 33]
    # The notice of a waiting group conversation, up on the map until its key, L, is pressed.
    WAITING = "Conversación disponible"
    # The bars that stay up: an ally's life, the synchrony ring and the butterfly that turns time back.
    BARS = [[/\AVida([A-Z][a-z]+)(\d)\z/, :life], [/\AEspecial (\d)\z/, :sync], [/\ATempoback(off|caos|order)\z/, :time]]
    # The parts the life bar and the ring fill in.
    PARTS = 5
    # A held picture is shown again every frame; one not shown for more frames than this comes up anew.
    GAP = 10
    # The frames before a map change that already belong to the new map, whose events may run ahead of the change.
    SETTLE = 60

    @seen = {}
    @bars = {}
    @waiting = nil

    # Forgets what was up, as the map changes or a save is loaded, but for what the new map has just shown.
    def self.reset
      @seen = {}
      @bars = @bars.reject { |_family, row| !just_now?(row[1], SETTLE) }
      @waiting = nil unless just_now?(@waiting, SETTLE)
    end

    # Whether a frame count is of the last few frames; a loaded save sets the count anew, so one ahead of it is not.
    def self.just_now?(frame, within)
      return false unless frame
      gone = Graphics.frame_count - frame
      gone >= 0 && gone <= within
    end

    # Says what a picture shows as it comes up: an objective at once, the rest after what is being said.
    def self.shown(name)
      n = PokeAccess::Util.utf8(name.to_s)
      return waiting if n == WAITING
      return achievement($1.to_i) if n =~ NOTICE
      return if bar(n)
      goal = objective(n)
      t = goal || words(n) || scene(n)
      return unless t
      held = just_now?(@seen[n], GAP)
      @seen[n] = Graphics.frame_count
      PokeAccess.speak(PokeAccess::KeyHints.localize(t), goal ? true : false) unless held
    end

    # The objective a picture draws, or nil.
    def self.objective(n)
      row = OBJECTIVES.find { |re, _list| n =~ re }
      row && $1.to_i > 0 ? row[1][$1.to_i - 1] : nil
    end

    # The words drawn on any other picture, or nil.
    def self.words(n)
      return TALKS[$1.to_i - 1] if n =~ TALK
      return EPILOGUE[$1] if n =~ EPILOGUE_CARD
      WORDS[n]
    end

    # The line for a scene with no words, or nil when it is not one or descriptions are not said.
    def self.scene(n)
      SCENES[n] && PokeAccess::Verbosity.descriptions? ? PokeAccess::I18n.t(SCENES[n]) : nil
    end

    # Says once on each map that a group conversation waits, with its key.
    def self.waiting
      return if @waiting
      @waiting = Graphics.frame_count
      PokeAccess.speak(PokeAccess::I18n.t(:awk_pic_talk, :key => PokeAccess::KeyHints.key(:l, "Q")), false)
    end

    # Says a bar as it comes up or changes; true for any picture of one.
    def self.bar(n)
      row = BARS.find { |re, _kind| n =~ re }
      return false unless row
      who, amount, kind = $1, $2, row[1]
      family = kind == :life ? who : kind
      PokeAccess.speak(bar_text(kind, who, amount), false) unless @bars[family] && @bars[family][0] == n
      @bars[family] = [n, Graphics.frame_count]
      true
    end

    # A bar's line: the ally and the life left, the ring's charge, or whether time can still be turned back.
    def self.bar_text(kind, who, amount)
      case kind
      when :life then PokeAccess::I18n.t(:awk_pic_life, :name => who, :n => amount.to_i, :max => PARTS)
      when :sync then PokeAccess::I18n.t(:awk_pic_sync, :n => who.to_i, :max => PARTS)
      else PokeAccess::I18n.t(who == "off" ? :awk_pic_time_off : :awk_pic_time_on)
      end
    end

    # Says an achievement by its name as its notice comes up.
    def self.achievement(index)
      row = ::LOGROS[index]
      PokeAccess.speak_clean(PokeAccess::I18n.t(:awk_ach_unlocked, :name => row[0]), false) if row
    end

    # Says one of the achievements the map gives, as it is given.
    def self.slid(index, status)
      achievement(index) if status == ::LOGRO_COMPLETADO && SLID.include?(index)
    end
  end
end

PokeAccess::Caches.register(:awk_pictures) { PokeAccess::AwakeningPictures.reset }

PokeAccess::Game.define("awakening") do
  on_picture { |name, _args| PokeAccess::AwakeningPictures.shown(name) }
  kernel("setLogro", :after) { |args, _r| PokeAccess::AwakeningPictures.slid(args[0], args[1]) }
end
