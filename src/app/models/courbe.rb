# place les mesures sur un graphique et calcule la moyenne des 7 derniers jours,
# plus parlante que la mesure d'un seul jour
class Courbe
  LARGEUR = 1000
  HAUTEUR = 360
  JOURS_MOYENNE = 7

  Point = Struct.new(:mesure, :x, :y, :moyenne, :y_moyenne)

  attr_reader :points, :minimum, :maximum

  # mesures : toutes celles de la personne, pour que la moyenne soit juste dès le bord gauche
  def initialize(mesures, depuis: nil)
    mesures = mesures.sort_by(&:date)
    moyennes = calculer_moyennes(mesures)
    visibles = mesures.zip(moyennes).select { |mesure, _| depuis.nil? || mesure.date >= depuis }
    @points = []
    return if visibles.empty?

    poids = visibles.flat_map { |mesure, moyenne| [ mesure.weight.to_f, moyenne ] }
    @minimum = poids.min.floor
    @maximum = [ poids.max.ceil, @minimum + 2 ].max
    @debut = visibles.first.first.date
    @duree = [ (visibles.last.first.date - @debut).to_i, 1 ].max
    @points = visibles.map do |mesure, moyenne|
      Point.new(mesure, abscisse(mesure.date), ordonnee(mesure.weight), moyenne, ordonnee(moyenne))
    end
  end

  def vide? = points.empty?

  def ligne = points.map { |p| "#{p.x},#{p.y_moyenne}" }.join(" ")

  def moyenne = points.last&.moyenne

  # évolution de la moyenne sur la période affichée
  def evolution = vide? ? nil : (points.last.moyenne - points.first.moyenne).round(1)

  def graduations
    pas = [ ((maximum - minimum) / 5.0).ceil, 1 ].max
    minimum.step(maximum, pas).map { |kilos| [ kilos, ordonnee(kilos) ] }
  end

  def mois
    premier = @debut.beginning_of_month.next_month
    pas = [ (@duree / 240.0).ceil, 1 ].max
    dates = []
    while premier <= @debut + @duree
      dates << premier
      premier = premier >> pas
    end
    dates.map { |date| [ date, abscisse(date) ] }
  end

  private

  def calculer_moyennes(mesures)
    debut = 0
    somme = 0.0
    mesures.each_with_index.map do |mesure, i|
      somme += mesure.weight.to_f
      while mesures[debut].date <= mesure.date - JOURS_MOYENNE
        somme -= mesures[debut].weight.to_f
        debut += 1
      end
      (somme / (i - debut + 1)).round(1)
    end
  end

  def abscisse(date) = ((date - @debut).to_f / @duree * LARGEUR).round(1)

  def ordonnee(kilos) = (HAUTEUR - (kilos.to_f - minimum) / (maximum - minimum) * HAUTEUR).round(1)
end
