require "test_helper"

class CourbeTest < ActiveSupport::TestCase
  def mesures(*couples)
    couples.map { |jour, poids| WeightEntry.new(date: Date.new(2026, 3, 1) + jour, weight: poids) }
  end

  test "sans mesure" do
    courbe = Courbe.new([])
    assert courbe.vide?
    assert_nil courbe.evolution
    assert_nil courbe.moyenne
  end

  test "la moyenne porte sur 7 jours, pas sur 7 mesures" do
    courbe = Courbe.new(mesures([ 0, 70 ], [ 6, 72 ], [ 7, 74 ], [ 30, 80 ]))
    assert_equal [ 70.0, 71.0, 73.0, 80.0 ], courbe.points.map(&:moyenne)
    assert_equal 10.0, courbe.evolution
  end

  test "la période cache des points sans fausser la moyenne" do
    courbe = Courbe.new(mesures([ 0, 70 ], [ 6, 72 ]), depuis: Date.new(2026, 3, 5))
    assert_equal 1, courbe.points.size
    assert_equal 71.0, courbe.moyenne
  end

  test "les points restent dans le cadre" do
    courbe = Courbe.new(mesures([ 0, 70 ], [ 90, 64.2 ], [ 400, 91 ]))
    courbe.points.each do |point|
      assert_includes 0..Courbe::LARGEUR, point.x
      assert_includes 0..Courbe::HAUTEUR, point.y
    end
    assert_operator courbe.mois.size, :<, 14
    assert_operator courbe.graduations.size, :<=, 7
  end
end
