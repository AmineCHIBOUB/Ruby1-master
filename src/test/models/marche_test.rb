require "test_helper"

class MarcheTest < ActiveSupport::TestCase
  def marche(pas)
    jour = Date.new(2026, 3, 18) # un mercredi
    mesures = pas.map { |recul, nombre| WeightEntry.new(date: jour - recul, weight: 70, steps: nombre) }
    Marche.new(mesures, objectif: 9000, aujourdhui: jour)
  end

  test "un jour non noté ne baisse pas la moyenne" do
    assert_equal 8000, marche({ 0 => 6000, 3 => 10_000, 4 => nil, 7 => 1 }).moyenne
    assert_nil marche({}).moyenne
  end

  test "compte les objectifs atteints et garde la barre d'objectif dans le cadre" do
    m = marche({ 0 => 9000, 1 => 8999, 2 => 20_000 })
    assert_equal 2, m.objectifs_atteints
    assert_equal 20_000, m.maximum
    assert_equal 9000, marche({}).maximum
  end

  test "le calendrier commence un lundi et finit aujourd'hui" do
    semaines = marche({ 0 => 100, 1 => 6000 }).calendrier
    assert_equal Marche::SEMAINES, semaines.size
    assert semaines.first.first.date.monday?
    assert_equal [ 7, 3 ], [ semaines.first.size, semaines.last.size ]
    assert_equal [ nil, 2, 0 ], semaines.last.map(&:niveau)
  end
end
