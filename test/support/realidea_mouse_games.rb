# What Realidea's mouse minigames run on in a test: the engine's classes and functions they draw and wait with, named as
# in the engine, so that a game's own class runs on them as a stand-in does. Each game holds the thread from its
# constructor to its end, so ReaStage::Play runs it in a fiber, stopped at each frame of its loop for that frame's keys.
module ReaStage
  # The game playing now, the last one made; the keys pressed this frame; what rand draws next, before chance does; and
  # the lines said by the time each piece of music started.
  class << self
    attr_accessor :game, :keys, :draws
    attr_reader :heard
  end

  # Starts a play over, with these draws to come. A brisk one, for whole games by the hundred, runs in the frames of a
  # wait what reads a minigame's paint alone, in place of the mod's whole pulse.
  def self.open(draws, brisk)
    @brisk = brisk
    @game = nil
    @keys = []
    @draws = draws.dup
    @heard = {}
  end

  # A frame of a wait, with the map drawn under the game, which hands the info key to the map.
  def self.wait
    ::Graphics.update
    @brisk ? PokeAccess::ReaMouse.intro_poll : Input.update
    PokeAccess::Locator.refresh_info
  end

  # Makes a class's games known as they start, their constructor being the whole game.
  module Entrance
    def new(*args)
      made = allocate
      ReaStage.game = made
      made.send(:initialize, *args)
      made
    end
  end

  # A minigame being played, begun by the block.
  class Play
    def initialize(draws = [], brisk = false, &start)
      ReaStage.open(draws, brisk)
      $mouse = Mouse
      @fiber = Fiber.new do
        start.call
        @over = true
      end
      frame
    end

    # The game's scene: a Minior round that ends leaves its place to the next.
    def scene; ReaStage.game; end

    def over?; @over ? true : false; end

    # Plays on to the next frame of the game's loop, the one it stands at with these keys pressed.
    def frame(*keys)
      ReaStage.keys = keys
      trigger = Input.method(:trigger?)
      Input.define_singleton_method(:trigger?) { |key, *_rest| ReaStage.keys.include?(key) }
      @fiber.resume
    ensure
      Input.define_singleton_method(:trigger?, trigger)
    end
  end

  # The mouse, resting where nothing is, which only a game's own input asks for clicks.
  module Mouse
    def self.x; 40; end
    def self.y; 40; end
    def self.leftClick?(_sprite); raise "the game's own input ran"; end
  end

  # A frame of a game's own loop.
  module Graphics
    def self.width; 512; end
    def self.height; 384; end
    def self.update; Fiber.yield; end
  end

  class Viewport
    attr_accessor :z
    def initialize(*_place); @disposed = false; end
    def dispose; @disposed = true; end
    def disposed?; @disposed; end
  end

  # A picture on the screen, shown from the start as the engine's.
  class IconSprite
    attr_accessor :x, :y, :z, :visible, :zoom_x, :zoom_y
    attr_reader :name

    def initialize(x = 0, y = 0, _viewport = nil)
      @x = x
      @y = y
      @visible = true
      @disposed = false
    end

    def setBitmap(path); @name = path; end
    def dispose; @disposed = true; end
    def disposed?; @disposed; end
  end

  class Canvas
    def clear; end
    def dispose; end
  end

  class BitmapSprite < IconSprite
    attr_reader :bitmap

    def initialize(_width, _height)
      super()
      @bitmap = Canvas.new
    end
  end

  module PBItems
    FULLHEAL = 21
    ULTRABALL = 22
    SUPERPOTION = 23
    REVIVE = 24
    HYPERPOTION = 25
    FULLRESTORE = 26
  end

  # The engine's messages, shown as it shows them.
  module Kernel
    def self.pbMessage(text); ::Kernel.pbMessageDisplay(nil, text); end
    def self.pbReceiveItem(_item); end
  end

  def rand(sides); ReaStage.draws.shift || ::Kernel.rand(sides); end

  # The engine's wait: frames of its own, which read no key.
  def pbWait(frames)
    ReaStage.keys = []
    frames.times { ReaStage.wait }
  end

  def pbBGMPlay(tune); ReaStage.heard[tune] = SpeakCapture.lines.dup; end
  def pbBGMFade(_seconds); end
  def pbSetSystemFont(_bitmap); end
  def pbSetSystemFontPeque(_bitmap); end
  def pbItemIconFile(item); "Graphics/Icons/item#{item}"; end
  def pbFadeOutAndHide(sprites); sprites.each_value { |sp| sp.visible = false }; end

  def pbDisposeSpriteHash(sprites)
    sprites.each_value { |sp| sp.dispose }
    sprites.clear
  end

  private

  # The mansion's door, drawn over the screen or off it, 32 pixels a frame.
  def door(to)
    until @sprites["puerta"].x == to
      @sprites["puerta"].x += to == 0 ? -32 : 32
      pbWait(1)
    end
  end

  # The rounds played and won, painted over what was there.
  def counters(rounds)
    @intentos = @victorias + @derrotas
    drawTextEx(@texto.bitmap, 90, 5, 280, 10, "Intentos: #{@intentos}/#{rounds}", nil, nil)
    drawTextEx(@texto.bitmap, 300, 5, 280, 10, "Victorias: #{@victorias}", nil, nil)
  end

  # The mansion's result: the door closes, and the picture that tells it slides in with its music and stays.
  def result(least)
    door(0)
    pbWait(8)
    @sprites["resultado"] = IconSprite.new(140, -100, @viewport)
    shown = @victorias >= least ? "victoria" : "derrota"
    @sprites["resultado"].setBitmap("Graphics/Pictures/Minijuegos mansion/ganadoperdido/#{shown}")
    pbBGMPlay("resultadomansion")
    17.times do
      @sprites["resultado"].y += 8
      pbWait(1)
    end
    pbWait(226)
  end

  # A mansion game's loop, over once its rounds are.
  def rounds(count)
    loop do
      Graphics.update
      Input.update
      input
      next unless @intentos == count
      pbBGMFade(1.0)
      pbFadeOutAndHide(@sprites)
      @viewport.dispose
      pbDisposeSpriteHash(@sprites)
      break
    end
  end
end

# Cockteles: four bottles, two of them mixed into the cocktail the bubble shows (@seleccion), nine rounds. The first
# bottle paints the glass; the second paints the mix, hides the bubble and, while rounds are left, carries the glass off,
# draws the next cocktail and brings an empty glass before it shows it.
class Cockteles
  include ReaStage
  extend ReaStage::Entrance

  INSTRUCTIONS = "¡Mezcla dos colores para obtener el cóctel indicado!"
  # The cocktails in the order rand(10) draws them, and each mix of two bottles.
  DRAWN = %w[azul2 amarillo2 rojo2 verde blanco2 morado naranja rosa pollo celeste]
  MIXES = { %w[rojo rojo] => "rojo2", %w[azul azul] => "azul2", %w[amarillo amarillo] => "amarillo2",
            %w[blanco blanco] => "blanco2", %w[azul rojo] => "morado", %w[amarillo rojo] => "naranja",
            %w[blanco rojo] => "rosa", %w[amarillo blanco] => "pollo", %w[azul blanco] => "celeste",
            %w[amarillo azul] => "verde" }
  PICTURES = "Graphics/Pictures/Minijuegos mansion/cock teles/"
  GLASS_X = 40

  def initialize
    pbBGMFade(1.0)
    @cerrar = 0
    @victorias = 0
    @derrotas = 0
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @sprites = { "puerta" => IconSprite.new(512, 0, @viewport), "fondo" => IconSprite.new(0, 0, @viewport),
                 "bocadillo" => IconSprite.new(380, 35, @viewport), "copa" => IconSprite.new(-120, 40, @viewport),
                 "copamuestra" => IconSprite.new(395, 45, @viewport) }
    %w[rojo azul amarillo blanco].each_with_index do |color, i|
      @sprites["botella#{color}"] = IconSprite.new(15 + 130 * i, 244, @viewport)
    end
    @sprites["copa"].setBitmap(PICTURES + "vacio")
    @sprites.each { |key, sp| sp.visible = false unless key == "puerta" }
    @player = []
    @texto = BitmapSprite.new(Graphics.width, Graphics.height)
    selecolor
    @sprites["copamuestra"].setBitmap(PICTURES + @seleccion)
    intro
    actu
  end

  def intro
    pbSEPlay("puertamansion")
    door(0)
    drawTextEx(@texto.bitmap, 140, 130, 280, 10, INSTRUCTIONS, nil, nil)
    pbWait(64)
    @sprites.each_value { |sp| sp.visible = true }
    @texto.bitmap.clear
    door(512)
    counters(9)
    carry(GLASS_X)
    pbBGMPlay("minijuegomansion")
  end

  def outro; result(5); end

  def selecolor; @seleccion = DRAWN[rand(10)]; end

  def colorescopa
    return @sprites["copa"].setBitmap(PICTURES + @player[0]) if @player.length == 1
    @resultado = MIXES[@player.sort]
    @sprites["copa"].setBitmap(PICTURES + @resultado)
    @sprites["bocadillo"].visible = false
    @sprites["copamuestra"].visible = false
    if @seleccion == @resultado
      @victorias += 1
      pbSEPlay("correcto")
    else
      @derrotas += 1
      pbSEPlay("incorrecto")
    end
    @texto.bitmap.clear
    counters(9)
    pbWait(8)
    return finish unless @intentos < 9
    carry(600)
    selecolor
    @sprites["copamuestra"].setBitmap(PICTURES + @seleccion)
    @player = []
    @sprites["copa"].setBitmap(PICTURES + "vacio")
    @sprites["copa"].x = -120
    carry(GLASS_X)
    @sprites["bocadillo"].visible = true
    @sprites["copamuestra"].visible = true
  end

  def input
    %w[rojo azul amarillo blanco].each do |color|
      next unless $mouse.leftClick?(@sprites["botella#{color}"]) && @intentos < 9
      @player.push(color)
      colorescopa
    end
    @victorias = 3 if Input.trigger?(Input::B)
    @victorias = 3 if Input.trigger?(Input::C)
  end

  def actu; rounds(9); end

  private

  # The glass slid right to a place, 20 pixels a frame.
  def carry(to)
    until @sprites["copa"].x == to
      @sprites["copa"].x += 20
      pbWait(1)
    end
  end

  def finish
    pbBGMFade(1.0)
    pbSEPlay("tiempomuerto")
    @texto.bitmap.dispose
    outro
  end
end

# Tresenraya: a 3x3 board, rows and columns 1 to 3, the player's crosses in @playpos and the rival's circles in
# @enempos; the rival starts eight games in ten. comprobar sets @resultado: 1 with the board full, 2 on a line of
# crosses, 3 on one of circles. turnoenemigo waits eight frames, then closes the last row that holds two crosses, or
# takes the centre, or the first free cell, and hands the turn back.
class Tresenraya
  include ReaStage
  extend ReaStage::Entrance

  CELLS = [1, 2, 3].product([1, 2, 3])
  LINES = [1, 2, 3].map { |i| [[i, 1], [i, 2], [i, 3]] } + [1, 2, 3].map { |j| [[1, j], [2, j], [3, j]] } +
          [[[1, 1], [2, 2], [3, 3]], [[3, 1], [2, 2], [1, 3]]]
  ENDINGS = { 1 => "Es un empate.", 2 => "¡Has ganado!", 3 => "Has perdido..." }

  def initialize
    @seleccion = 1
    @cerrar = 0
    @turno = rand(10) > 7 ? 0 : 1
    @resultado = 0
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @sprites = {}
    @playpos, @enempos = [0, 1].map { [nil] + Array.new(3) { [nil, false, false, false] } }
    CELLS.each do |i, j|
      @sprites["hueco#{i}_#{j}"] = IconSprite.new(95 + 105 * (j - 1), 35 + 105 * (i - 1), @viewport)
      @sprites["hueco#{i}_#{j}"].setBitmap("Graphics/Pictures/Tresenraya/blanco")
    end
    actu
  end

  def input
    CELLS.each do |i, j|
      next unless $mouse.leftClick?(@sprites["hueco#{i}_#{j}"]) && @turno == 0 && !@enempos[i][j] && !@playpos[i][j]
      @sprites["hueco#{i}_#{j}"].setBitmap("Graphics/Pictures/Tresenraya/cruz")
      @playpos[i][j] = true
      comprobar
      @turno = 1
    end
    turnoenemigo if @turno == 1 && @resultado == 0
    @cerrar = 1 if Input.trigger?(Input::B)
  end

  def comprobar
    @resultado = 1 if CELLS.all? { |i, j| @playpos[i][j] || @enempos[i][j] }
    @resultado = 2 if LINES.any? { |line| line.all? { |i, j| @playpos[i][j] } }
    @resultado = 3 if LINES.any? { |line| line.all? { |i, j| @enempos[i][j] } }
  end

  def turnoenemigo
    pbWait(8)
    row = [1, 2, 3].reverse.find { |i| [1, 2, 3].count { |j| @playpos[i][j] } >= 2 }
    cells = (row ? [1, 2, 3].map { |j| [row, j] } : []) + [[2, 2]] + CELLS
    i, j = cells.find { |r, c| !@playpos[r][c] && !@enempos[r][c] }
    return unless i
    @sprites["hueco#{i}_#{j}"].setBitmap("Graphics/Pictures/Tresenraya/circulo")
    @enempos[i][j] = true
    comprobar
    @turno = 0
  end

  def actu
    loop do
      Graphics.update
      Input.update
      input
      next unless @cerrar == 1 || @resultado > 0
      Kernel.pbMessage(ENDINGS[@resultado]) if @resultado > 0
      $game_variables[118] = @resultado if @resultado > 0
      pbFadeOutAndHide(@sprites)
      @viewport.dispose
      pbDisposeSpriteHash(@sprites)
      break
    end
  end
end

# Menuminior: the difficulty menu, rows 0 to 2 in @selec, moved by up and down and wrapping. A shows the help over it, on
# a dark sheet; back takes the help away, and the accept key takes its picture away but leaves the menu as if it were
# still up (@info), deaf to every key but back. The accept key on a row plays it, and back closes the menu.
class Menuminior
  include ReaStage
  extend ReaStage::Entrance

  HELP = "¡Haz click sobre los Miniors que estén al lado de otros del mismo color!"

  def initialize
    @selec = 0
    @reset = 0
    @info = 0
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @sprites = { "selec" => IconSprite.new(164, 127, @viewport), "negro" => IconSprite.new(0, 0, @viewport) }
    @sprites["negro"].visible = false
    @overlay = BitmapSprite.new(Graphics.width, Graphics.height)
    updateloop
  end

  def input
    @sprites["selec"].y = [127, 188, 251][@selec]
    @selec = (@selec + 1) % 3 if Input.trigger?(Input::DOWN) && @info == 0
    @selec = (@selec - 1) % 3 if Input.trigger?(Input::UP) && @info == 0
    if Input.trigger?(Input::C)
      @close = 1 if @info == 0
      @overlay.bitmap.clear
      @sprites["negro"].visible = false
    end
    if Input.trigger?(Input::B)
      @salir = 1 if @info == 0
      @info = 0
      @overlay.bitmap.clear
      @sprites["negro"].visible = false
    end
    return unless Input.trigger?(Input::A)
    @info = 1
    @sprites["negro"].visible = true
    drawTextEx(@overlay.bitmap, 130, 15, 280, 11, HELP, nil, nil)
  end

  def updateloop
    loop do
      Graphics.update
      Input.update
      input
      next unless @salir == 1 || @close == 1
      pbFadeOutAndHide(@sprites)
      @viewport.dispose
      @overlay.dispose
      pbDisposeSpriteHash(@sprites)
      Miniorgame.new.diff(@selec) unless @salir == 1
      break
    end
  end
end

# A minior of the board: its colour, its picture, and whether a burst marked it.
class Minior
  include ReaStage

  attr_reader :sprite, :color
  attr_accessor :selected, :deleted

  def initialize(color, viewport)
    @color = color
    @sprite = IconSprite.new(0, 0, viewport)
    @sprite.setBitmap("Graphics/Pictures/Miniorgame/#{@color}")
    @selected = false
    @deleted = false
  end
end

# Miniorgame: the 10x9 board of miniors, row 0 at the top, drawn at random from a difficulty's colours, as is its reward
# (variables 77 to 79). Each frame of repetir paints the round's goal and both counters, reads the input, takes marked
# miniors away, lets the ones above a gap fall one cell and the columns beside an empty one move left, and ends the round
# once no group is left. deleteselected counts the board again in the variables it walks it with, so that after a minior
# goes it carries on along the bottom row: a frame takes the first marked minior of each row and those of the bottom row
# past it, and one that falls meanwhile is made anew, unmarked, and stays.
class Miniorgame
  include ReaStage
  extend ReaStage::Entrance

  COLORS = %w[miniorrojo minioramarillo miniorverde miniorazul miniorlila]
  GOALS = ["¡Puedes dejarte hasta 5 Minior!", "¡Puedes dejarte hasta 15 Minior!", "¡Puedes dejarte hasta 10 Minior!"]
  MOST = [5, 15, 10]
  REWARDS = [[PBItems::FULLHEAL, PBItems::ULTRABALL], [PBItems::SUPERPOTION, PBItems::REVIVE],
             [PBItems::HYPERPOTION, PBItems::FULLRESTORE]]

  def initialize
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @sprites = {}
    @xinicial = 28
    @yinicial = 20
    @overlay = BitmapSprite.new(Graphics.width, Graphics.height)
    @total = 0
    @count = 90
  end

  def diff(dificultad)
    @dificultad = dificultad
    @colors = COLORS.first(3 + dificultad)
    @miniorsmatrix = Array.new(10) { Array.new(9) { Minior.new(@colors[rand(@colors.length)], @viewport) } }
    @miniorsselected = 0
    @recompensa = rand(2)
    $game_variables[77 + dificultad] = REWARDS[dificultad][@recompensa]
    @sprites["item"] = IconSprite.new(400, 225, @viewport)
    @sprites["item"].setBitmap(pbItemIconFile($game_variables[77 + dificultad]))
    repetir
  end

  def input
    @cerrar = 1 if Input.trigger?(Input::B)
    @reset = 1 if Input.trigger?(Input::A)
    return unless defined?($mouse)
    (0...10).each do |i|
      (0...9).each do |j|
        m = @miniorsmatrix[i][j]
        next unless m && $mouse.leftClick?(m.sprite)
        buscarvecinos(i, j, m.color) if contar_vecinos(i, j, m.color) > 1
      end
    end
  end

  def buscarvecinos(i, j, color, visited = [])
    m = @miniorsmatrix[i][j]
    return if m.nil? || visited.include?(m)
    visited.push(m)
    return if m.color != color
    m.selected = true
    @miniorsselected += 1
    around(i, j) { |r, c| buscarvecinos(r, c, color, visited) }
  end

  def contar_vecinos(i, j, color, visited = [])
    m = @miniorsmatrix[i][j]
    return 0 if m.nil? || visited.include?(m)
    visited.push(m)
    return 0 if m.color != color
    count = 1
    around(i, j) { |r, c| count += contar_vecinos(r, c, color, visited) }
    count
  end

  def deleteselected
    contador = 200
    for i in 0...10
      for j in 0...9
        next unless @miniorsmatrix[i][j] && @miniorsmatrix[i][j].selected
        @miniorsmatrix[i][j].sprite.dispose
        @miniorsmatrix[i][j] = nil
        contador *= 2
        @total += contador
        @count = 0
        for i in 0...10
          for j in 0...9
            @count += 1 if @miniorsmatrix[i][j]
          end
        end
      end
    end
    @miniorsselected = 0
  end

  def comprobarGO
    left = (0...10).any? do |i|
      (0...9).any? { |j| (m = @miniorsmatrix[i][j]) && contar_vecinos(i, j, m.color) > 1 }
    end
    @gameover = 1 unless left
  end

  def swapminiors
    9.downto(1) do |i|
      8.downto(0) { |j| move(i - 1, j, i, j) if @miniorsmatrix[i][j].nil? }
    end
  end

  def swapminiorstoleft
    (0...8).each do |j|
      next if (0...10).any? { |i| @miniorsmatrix[i][j] }
      (0...10).each { |i| move(i, j + 1, i, j) }
    end
  end

  def repetir
    loop do
      Graphics.update
      Input.update
      @overlay.bitmap.clear
      drawTextEx(@overlay.bitmap, 365, 20, 150, 2, GOALS[@dificultad], nil, nil)
      drawTextEx(@overlay.bitmap, 365, 95, 100, 2, "Pts: #{@total}", nil, nil)
      drawTextEx(@overlay.bitmap, 365, 125, 120, 1, "Restantes: #{@count}", nil, nil)
      input
      deleteselected
      swapminiors
      swapminiorstoleft
      comprobarGO
      if @reset == 1
        close
        Miniorgame.new.diff(@dificultad)
      elsif @cerrar == 1
        close
        Menuminior.new
      elsif @gameover == 1
        won = @count <= MOST[@dificultad]
        Kernel.pbMessage(won ? "¡Genial!" : "¡No hay más combinaciones!")
        Kernel.pbReceiveItem($game_variables[77 + @dificultad]) if won
        close
        Miniorgame.new.diff(@dificultad)
      else
        next
      end
      pbWait(2)
      break
    end
  end

  private

  # The cells above, below, left and right of one, in the order the game walks them.
  def around(i, j)
    yield i - 1, j if i > 0
    yield i + 1, j if i < 9
    yield i, j - 1 if j > 0
    yield i, j + 1 if j < 8
  end

  # A minior carried to an empty cell, where the game makes another of its colour.
  def move(i, j, to_i, to_j)
    return unless @miniorsmatrix[i][j]
    @miniorsmatrix[to_i][to_j] = Minior.new(@miniorsmatrix[i][j].color, @viewport)
    @miniorsmatrix[i][j].sprite.dispose
    @miniorsmatrix[i][j] = nil
  end

  def close
    @overlay.dispose
    @viewport.dispose
    pbDisposeSpriteHash(@sprites)
  end
end

# Unowngame: seventeen Roman-numeral Unown strewn at random, to balance across the split at x 225 (@limite), the sum on
# the right in @puntuacion1 and the one on the left in @puntuacion2, both painted. A click takes a piece, which each frame
# then follows the mouse, and another lets it go, puntuacion carrying its value over if it crossed. The game is over
# once the sums are equal, or with back.
class Unowngame
  include ReaStage
  extend ReaStage::Entrance

  VALUES = { "M" => 1000, "C" => 100, "D" => 500, "L" => 50, "I" => 1, "V" => 5, "X" => 10 }
  PIECES = { "M" => 3, "C" => 4, "D" => 4, "L" => 2, "I" => 2, "V" => 2 }.map do |letter, n|
    (0...n).map { |i| "#{letter}#{i}" }
  end.flatten.push("X")

  def initialize
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @sprites = {}
    @puntuacion1 = 0
    @puntuacion2 = 0
    @sprites["fondo"] = IconSprite.new(0, 0, @viewport)
    @guardarx = 0
    @limite = 225
    PIECES.each do |key|
      @sprites[key] = IconSprite.new(0, 0, @viewport)
      @sprites[key].setBitmap("Graphics/Pictures/Unowngame/#{key[0, 1]}")
      @sprites[key].x = rand(Graphics.width - 30)
      @sprites[key].y = rand(Graphics.height - 30)
    end
    @info = BitmapSprite.new(Graphics.width, Graphics.height)
    @info1 = BitmapSprite.new(Graphics.width, Graphics.height)
    puntuacion1
    pbWait(8)
    actu
  end

  def input
    if !@seleccion
      PIECES.each { |key| @seleccion = @sprites[key] if $mouse.leftClick?(@sprites[key]) }
      @guardarx = @seleccion.x if @seleccion
    elsif $mouse.leftClick?(@seleccion)
      puntuacion if (@guardarx < @limite) != (@seleccion.x < @limite)
      @seleccion = nil
    end
  end

  def puntuacion1
    PIECES.each do |key|
      if @sprites[key].x >= @limite
        @puntuacion1 += VALUES[key[0, 1]]
      else
        @puntuacion2 += VALUES[key[0, 1]]
      end
    end
    sums
  end

  def puntuacion
    PIECES.each do |key|
      next unless @seleccion == @sprites[key]
      value = @sprites[key].x >= @limite ? VALUES[key[0, 1]] : -VALUES[key[0, 1]]
      @puntuacion1 += value
      @puntuacion2 -= value
    end
    @puntuacion1 = 0 if @puntuacion1 < 0
    @puntuacion2 = 0 if @puntuacion2 < 0
    sums
  end

  def actu
    loop do
      if @seleccion
        @seleccion.x = $mouse.x - 25
        @seleccion.y = $mouse.y - 25
      end
      Graphics.update
      Input.update
      input
      next unless Input.trigger?(Input::B) || @puntuacion2 == @puntuacion1
      pbSEPlay("correcto") if @puntuacion2 == @puntuacion1
      $game_switches[425] = true if @puntuacion2 == @puntuacion1
      pbFadeOutAndHide(@sprites)
      @info.dispose
      @info1.dispose
      @viewport.dispose
      pbDisposeSpriteHash(@sprites)
      break
    end
  end

  private

  def sums
    drawTextEx(@info.bitmap, 370, 20, 280, 10, @puntuacion1.to_s, nil, nil)
    drawTextEx(@info1.bitmap, 80, 20, 280, 10, @puntuacion2.to_s, nil, nil)
  end
end

# Perlita: three bags over their pearls, five rounds. cerrarsaquitos hides the bubble, leaves the pearls in sight for 64
# frames, drops them into the bags and only then draws the one to find, which the bubble, up from the first frame of
# input after the shuffles, shows. moversaquitos crosses two bags drawn at random. abrirsaquito lifts the pearls from the
# bags where these stand, counts the bag in @respuesta against the pearl and, while rounds are left, closes the bags and
# crosses them two to five times by the wins.
class Perlita
  include ReaStage
  extend ReaStage::Entrance

  INSTRUCTIONS = "¡Presta atención y escoge el saquito con la perla indicada!"
  # The pearls in the order rand(3) draws them, each with its bag, and the bags each draw of a shuffle crosses.
  PEARLS = %w[azul amarilla roja]
  BAGS = { "azul" => "sacoazul", "amarilla" => "sacoamarillo", "roja" => "sacorojo" }
  CROSSINGS = [%w[sacorojo sacoazul], %w[sacorojo sacoamarillo], %w[sacoazul sacoamarillo]]
  SHUFFLES = [2, 3, 4, 5, 5]
  PICTURES = "Graphics/Pictures/Minijuegos mansion/perlita/"

  def initialize
    pbBGMFade(1.0)
    @seleccion = 1
    @cerrar = 0
    @victorias = 0
    @derrotas = 0
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @sprites = { "puerta" => IconSprite.new(512, 0, @viewport), "fondo" => IconSprite.new(0, 0, @viewport),
                 "bocadillo" => IconSprite.new(200, 240, @viewport),
                 "bolabocadillo" => IconSprite.new(295, 270, @viewport) }
    PEARLS.each_with_index do |pearl, i|
      @sprites["perla#{pearl}"] = IconSprite.new(90 + 150 * i, 40, @viewport)
      @sprites[BAGS[pearl]] = IconSprite.new(60 + 150 * i, 100, @viewport)
      @sprites[BAGS[pearl]].setBitmap(PICTURES + "sacocerrado")
    end
    @sprites.each { |key, sp| sp.visible = false unless key == "puerta" }
    @texto = BitmapSprite.new(Graphics.width, Graphics.height)
    intro
    cerrarsaquitos
    2.times { moversaquitos }
    actu
  end

  def escogersaquito
    @saquito = PEARLS[rand(3)]
    @sprites["bolabocadillo"].setBitmap("#{PICTURES}perla#{@saquito}")
  end

  def intro
    pbSEPlay("puertamansion")
    door(0)
    drawTextEx(@texto.bitmap, 140, 130, 280, 10, INSTRUCTIONS, nil, nil)
    pbWait(64)
    @sprites["fondo"].visible = true
    pearls { |pearl, bag| pearl.visible = bag.visible = true }
    @texto.bitmap.clear
    door(512)
    counters(5)
    pbBGMPlay("minijuegomansion")
  end

  def outro; result(3); end

  def cerrarsaquitos
    @sprites["bocadillo"].visible = false
    @sprites["bolabocadillo"].visible = false
    pbWait(64)
    lift(40, 150)
    pearls do |pearl, bag|
      bag.setBitmap(PICTURES + "sacoabierto")
      pearl.visible = false
    end
    pbWait(16)
    escogersaquito
  end

  def abrirsaquito
    pearls do |pearl, bag|
      pearl.x = bag.x + 30
      pearl.visible = true
      bag.setBitmap(PICTURES + "sacocerrado")
    end
    lift(150, 40)
    pbWait(16)
    if @respuesta == @saquito
      pbSEPlay("correcto")
      @victorias += 1
    else
      pbSEPlay("incorrecto")
      @derrotas += 1
    end
    @texto.bitmap.clear
    counters(5)
    pbWait(8)
    return finish unless @intentos < 5
    cerrarsaquitos
    pbWait(16)
    SHUFFLES[@victorias].times { moversaquitos }
  end

  def input
    @sprites["bocadillo"].visible = true
    @sprites["bolabocadillo"].visible = true
    %w[azul roja amarilla].each do |pearl|
      next unless $mouse.leftClick?(@sprites[BAGS[pearl]])
      @respuesta = pearl
      abrirsaquito
    end
    @victorias = 3 if Input.trigger?(Input::C)
  end

  def moversaquitos
    @sprites["bocadillo"].visible = false
    @sprites["bolabocadillo"].visible = false
    kind = rand(3)
    a, b = CROSSINGS[kind].map { |key| @sprites[key] }
    to = b.x
    step = kind == 2 && a.x < b.x ? 10 : 5
    step = -step if a.x > b.x
    until a.x == to
      a.x += step
      b.x -= step
      pbWait(1)
    end
  end

  def actu; rounds(5); end

  private

  # Each pearl with its bag.
  def pearls
    PEARLS.each { |pearl| yield @sprites["perla#{pearl}"], @sprites[BAGS[pearl]] }
  end

  # The pearls moved from a height to another, 5 pixels a frame.
  def lift(from, to)
    y = from
    until y == to
      y += from < to ? 5 : -5
      pearls { |pearl, _bag| pearl.y = y }
      pbWait(1)
    end
  end

  def finish
    pbBGMFade(1.0)
    pbSEPlay("tiempomuerto")
    @texto.bitmap.dispose
    outro
  end
end

# The Gastly photos' outro, which slides in the picture of the result (five shots in variable 96 win).
def outrogastly; end
