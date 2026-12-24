require "test_helper"

class WeightEntryTest < ActiveSupport::TestCase
  def mesure(**attributs)
    users(:alice).weight_entries.new({ weight: "70,4", date: Date.current }.merge(attributs))
  end

  test "accepte la virgule" do
    assert mesure.valid?
    assert_equal 70.4, mesure.weight
  end

  test "refuse les valeurs impossibles" do
    [ { weight: nil }, { weight: "abc" }, { weight: -3 }, { weight: 1000 }, { steps: -1 }, { steps: 12.5 }, { date: nil },
      { date: Date.current + 1 }, { date: Date.new(26, 1, 1) } ].each do |attributs|
      assert_not mesure(**attributs).valid?, attributs.inspect
    end
  end

  test "une seule mesure par jour et par personne" do
    jour = weight_entries(:mesure_alice).date
    assert_not mesure(date: jour).valid?
    assert_raises(ActiveRecord::RecordNotUnique) { mesure(date: jour).save(validate: false) }
    assert users(:bruno).weight_entries.new(weight: 80, date: jour + 1).valid?
  end
end
