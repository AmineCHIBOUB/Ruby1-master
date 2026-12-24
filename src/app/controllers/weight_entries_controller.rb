class WeightEntriesController < ApplicationController
  include TableauDeBord

  before_action :authenticate_user!
  before_action :set_weight_entry, only: %i[edit update destroy]

  def index
    @mesures = current_user.weight_entries.order(date: :desc)
    respond_to do |format|
      format.html
      format.csv { send_data csv, filename: "mesures-#{Date.current}.csv" }
    end
  end

  def create
    @weight_entry = current_user.weight_entries.new(weight_entry_params)
    enregistrer(root_path) { afficher_tableau(@weight_entry, status: :unprocessable_entity) }
  end

  def edit
  end

  def update
    @weight_entry.assign_attributes(weight_entry_params)
    enregistrer(weight_entries_path) { render :edit, status: :unprocessable_entity }
  end

  def destroy
    @weight_entry.destroy
    redirect_to weight_entries_path, notice: t("mesures.supprimee"), status: :see_other
  end

  def importer
    fichier = params[:fichier]
    return redirect_to(weight_entries_path, alert: t("mesures.sans_fichier"), status: :see_other) unless fichier.respond_to?(:read) && fichier.size < 1.megabyte

    import = ImportDeMesures.new(current_user, fichier.read)
    message = import.enregistrer ? { notice: t("mesures.importees", ajoutees: import.ajoutees, ignorees: import.ignorees) } : { alert: import.erreur }
    redirect_to weight_entries_path, status: :see_other, **message
  end

  private

  def enregistrer(suite)
    if @weight_entry.save
      redirect_to suite, notice: t("mesures.enregistree"), status: :see_other
    else
      yield
    end
  rescue ActiveRecord::RecordNotUnique
    # deux envois au même instant : la base refuse le second
    @weight_entry.errors.add(:date, :taken)
    yield
  end

  def csv
    lignes = current_user.weight_entries.order(:date).map do |m|
      # une note qui commence comme une formule serait exécutée par Excel
      note = m.note.to_s.tr(";", " ").squish.sub(/\A(?=[=+\-@])/, "'")
      [ m.date, m.weight.to_s.tr(".", ","), m.steps, note ].join(";")
    end
    # marque UTF-8 pour Excel
    "\uFEFF" + [ "Date;Poids (kg);Pas;Note", *lignes ].join("\r\n")
  end

  def set_weight_entry
    @weight_entry = current_user.weight_entries.find(params[:id])
  end

  def weight_entry_params
    params.require(:weight_entry).permit(:weight, :date, :steps, :note)
  end
end
