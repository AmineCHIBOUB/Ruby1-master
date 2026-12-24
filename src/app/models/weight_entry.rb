class WeightEntry < ApplicationRecord
  belongs_to :user

  validates :weight, numericality: { greater_than_or_equal_to: 20, less_than_or_equal_to: 400 }
  validates :steps, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 200_000 }, allow_nil: true
  validates :note, length: { maximum: 200 }
  validates :date, presence: true, uniqueness: { scope: :user_id }
  validate :date_plausible

  # accepte la virgule française
  def weight=(valeur)
    super(valeur.is_a?(String) ? valeur.tr(",", ".") : valeur)
  end

  private

  def date_plausible
    return if date.nil?

    errors.add(:date, :future) if date > Date.current
    errors.add(:date, :trop_ancienne) if date.year < 1900
  end
end
