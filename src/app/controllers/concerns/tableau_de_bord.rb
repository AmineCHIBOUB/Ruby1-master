# prépare l'écran d'accueil, affiché aussi quand une saisie est refusée
module TableauDeBord
  PERIODES = { "30" => "30 jours", "90" => "3 mois", "365" => "1 an", "tout" => "Tout" }.freeze

  private

  def afficher_tableau(mesure = nil, status: :ok)
    @periode = PERIODES.key?(params[:periode]) ? params[:periode] : "90"
    mesures = current_user.weight_entries.order(:date).to_a
    @courbe = Courbe.new(mesures, depuis: (Date.current - @periode.to_i unless @periode == "tout"))
    @mois = Courbe.new(mesures, depuis: Date.current - 30)
    @marche = Marche.new(mesures, objectif: current_user.step_goal)
    @regularite = mesures.count { |m| m.date > Date.current - 30 }
    @du_jour = mesures.last if mesures.last&.date == Date.current
    @weight_entry = mesure || WeightEntry.new(date: Date.current)
    render "tableaux/show", status: status
  end
end
