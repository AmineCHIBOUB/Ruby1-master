# relit un fichier CSV au format de l'export : Date;Poids (kg);Pas;Note
# les jours déjà notés sont gardés tels quels
class ImportDeMesures
  MAXIMUM = 5_000

  attr_reader :ajoutees, :ignorees, :erreur

  def initialize(user, texte)
    @user = user
    @lignes = texte.dup.force_encoding("UTF-8").delete_prefix("\uFEFF").scrub("").split(/\r?\n/).reject(&:blank?)
    @ajoutees = 0
    @ignorees = 0
  end

  def enregistrer
    @lignes.shift if @lignes.first&.start_with?("Date")
    return refuser("Ce fichier ne contient aucune mesure.") if @lignes.empty?
    return refuser("Ce fichier dépasse #{MAXIMUM} lignes.") if @lignes.size > MAXIMUM

    connus = @user.weight_entries.pluck(:date).to_set
    # tout ou rien : une ligne fausse n'enregistre pas la moitié du fichier
    WeightEntry.transaction do
      @lignes.each_with_index do |ligne, i|
        date, poids, pas, note = ligne.split(";", 4)
        mesure = @user.weight_entries.new(date: date, weight: poids.to_s, steps: pas.presence, note: note.presence)
        next @ignorees += 1 if connus.include?(mesure.date)

        unless mesure.save
          refuser("Ligne #{i + 1} : #{mesure.errors.full_messages.first}")
          raise ActiveRecord::Rollback
        end
        connus << mesure.date
        @ajoutees += 1
      end
    end
    erreur.nil?
  end

  private

  def refuser(message)
    @erreur = message
    @ajoutees = 0
    false
  end
end
