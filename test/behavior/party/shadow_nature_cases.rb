# Shared cases of shadow_nature_test and shadow_nature_gd_test: whether the stats page tells a Shadow Pokemon's nature is
# told by the labels it paints, since the heart stage that hides it is not the same in every version.
module ShadowNatureCases
  # A colour as the game hands it to the text it paints.
  Shade = Struct.new(:red, :green, :blue)
  LIGHT = Shade.new(248, 248, 248)
  PLAIN = Shade.new(104, 104, 104)
  RAISED = Shade.new(136, 96, 72)
  LOWERED = Shade.new(64, 120, 152)

  # The five labels of the stock stats page, one under another beside their figures, the raised and lowered stats' in
  # their shadows when tinted.
  def self.labels(tinted)
    shades = tinted ? [RAISED, PLAIN, PLAIN, LOWERED, PLAIN] : [PLAIN] * 5
    rows = [["HP", 292, 76, 2, LIGHT, PLAIN]]
    %w[Attack Defense Sp.Atk Sp.Def Speed].each_with_index do |label, i|
      rows.push([label, 248, 120 + 32 * i, 0, LIGHT, shades[i]], ["30", 456, 120 + 32 * i, 1, LIGHT, RAISED])
    end
    rows
  end

  # Defines the shared cases on base, the test class of one engine's pass, which answers stats(pk, painted), what the
  # stats page of pk says once it painted painted, and natured(shadow, stage), a Pokemon of a nature that changes two
  # stats, a Shadow one at that heart stage when shadow.
  def self.define(base)
    base.class_eval do
      test "a Shadow Pokemon's nature is said where the stats page tints its labels, at any stage of its heart" do
        [2, 5].each do |stage|
          pk = natured(true, stage)
          assert_includes stats(pk, ShadowNatureCases.labels(true)), effect, "tinted at stage #{stage}"
          refute_includes stats(pk, ShadowNatureCases.labels(false)), effect, "not tinted at stage #{stage}"
        end
      end

      test "with labels that tell nothing, a Shadow Pokemon's nature is said up to heart stage 3" do
        [nil, [["Attack", 248, 120, 0, LIGHT, RAISED], ["Defense", 248, 152, 0, LIGHT, PLAIN]],
         ShadowNatureCases.labels(true).map { |row| row[0, 4] }].each do |painted|
          assert_includes stats(natured(true, 3), painted), effect, painted.inspect
          refute_includes stats(natured(true, 4), painted), effect, painted.inspect
        end
      end

      test "any other Pokemon's nature is said, whatever its labels tell" do
        assert_includes stats(natured(false, 5), ShadowNatureCases.labels(false)), effect
      end
    end
  end
end
