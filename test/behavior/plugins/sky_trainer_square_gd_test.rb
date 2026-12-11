# The Trainer Sensor of La Base de Sky 1.3 with its :SQUARE shape (plugins/sky_trainer_sensor.rb): it paints a frame
# round the screen on @frame and leaves the bars' sprites bare, so its coming in is said the first frame the frame can
# be seen, as with the bars.
class SkyTrainerSquareGdTest < PokeAccessTest
  Bars = PokeAccess::SkyTrainerBars

  # A sprite down to its bitmap.
  Sprite = Struct.new(:bitmap)

  # A bitmap down to the colour of its first pixel and whether it was disposed.
  class Canvas
    Pixel = Struct.new(:alpha)
    attr_accessor :alpha, :gone
    def initialize(alpha); @alpha = alpha; @gone = false; end
    def get_pixel(_x, _y); Pixel.new(@alpha); end
    def disposed?; @gone; end
  end

  # The sensor as Sky 1.3 keeps it with the :SQUARE shape: bars with no bitmap, the frame with one, a trainer in range.
  class SquareSensor
    attr_reader :frame
    def initialize(alpha)
      @top = Sprite.new(nil)
      @bottom = Sprite.new(nil)
      @frame = Sprite.new(Canvas.new(alpha))
    end
    def triggered?; true; end
  end

  test "a frame still clear says nothing, and is said once the frame it paints can be seen" do
    got = fresh do
      sensor = SquareSensor.new(0)
      Bars.tick(sensor)
      clear = SpeakCapture.log.dup
      sensor.frame.bitmap.alpha = 40
      2.times { Bars.tick(sensor) }
      [clear, SpeakCapture.log]
    end
    assert_equal [[], [[PokeAccess::I18n.t(:trainer_near), false]]], got
  end

  test "the bars are still read where they hold a bitmap, and a disposed one is not read" do
    bars = SquareSensor.new(0)
    bars.instance_variable_set(:@top, Sprite.new(Canvas.new(255)))
    gone = SquareSensor.new(255)
    gone.instance_variable_set(:@top, Sprite.new(Canvas.new(0).tap { |c| c.gone = true }))
    assert_equal [true, true], [Bars.opaque?(bars), Bars.opaque?(gone)]
  end

  private

  # The block's value with the sensor not yet said, and so again after.
  def fresh
    Bars.instance_variable_set(:@said, false)
    yield
  ensure
    Bars.instance_variable_set(:@said, false)
  end
end
