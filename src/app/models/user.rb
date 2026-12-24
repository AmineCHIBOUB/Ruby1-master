class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

  has_many :weight_entries, dependent: :delete_all

  validates :step_goal, numericality: { only_integer: true, greater_than_or_equal_to: 1_000, less_than_or_equal_to: 50_000 }

  DEMO_DOMAINE = "@demo.invalid"
  DEMO_MAXIMUM = 200
  EXEMPLES_DE_NOTES = { 2 => "Randonnée au bord du lac", 9 => "Voyage, autre balance", 17 => "Reprise de la course", 30 => "Repas de famille" }.freeze

  # compte jetable, rempli de mesures inventées ; les anciens sont effacés
  def self.creer_demo
    demos = where("email LIKE ?", "%#{DEMO_DOMAINE}")
    demos.where("created_at < ?", 1.day.ago).destroy_all
    demos.order(:id).limit([ demos.count - DEMO_MAXIMUM + 1, 0 ].max).destroy_all
    create!(email: "visiteur-#{SecureRandom.hex(6)}#{DEMO_DOMAINE}", password: SecureRandom.hex(24)).tap(&:ajouter_exemple)
  end

  def ajouter_exemple
    hasard = Random.new(12)
    maintenant = Time.current
    lignes = (1..150).filter_map do |i|
      next if hasard.rand < 0.14 # quelques jours sans mesure, comme dans la vie

      { user_id: id, date: Date.current - i, weight: (71.5 + Math.sin(i / 19.0) * 1.1 + hasard.rand(-0.5..0.5)).round(1),
        steps: hasard.rand(3_000..12_500), note: (EXEMPLES_DE_NOTES[i] if i < 40), created_at: maintenant, updated_at: maintenant }
    end
    WeightEntry.insert_all!(lignes)
  end
end
