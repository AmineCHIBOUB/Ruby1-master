require "test_helper"

class WeightEntriesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "demande une connexion" do
    get weight_entries_url
    assert_redirected_to new_user_session_url
  end

  test "affiche seulement ses propres mesures" do
    sign_in users(:alice)
    get weight_entries_url

    assert_response :success
    assert_includes response.body, "61,5"
    assert_not_includes response.body, "82,5"

    get weight_entries_url(format: :csv)
    assert_includes response.body, "2025-01-23;61,5;8000;"
    assert_not_includes response.body, "82,5"
  end

  test "refuse de lire, modifier ou supprimer la mesure d'un autre" do
    sign_in users(:alice)
    autre = weight_entries(:mesure_bruno)
    get weight_entries_url # la session est ouverte avant les pages introuvables

    get edit_weight_entry_url(autre)
    assert_response :not_found
    patch weight_entry_url(autre), params: { weight_entry: { weight: 1 } }
    assert_response :not_found
    assert_no_difference("WeightEntry.count") { delete weight_entry_url(autre) }
    assert_equal 82.5, autre.reload.weight
  end

  test "modifie et supprime sa propre mesure" do
    sign_in users(:alice)
    mesure = weight_entries(:mesure_alice)

    patch weight_entry_url(mesure), params: { weight_entry: { weight: 60 } }
    assert_redirected_to weight_entries_url
    assert_equal 60, mesure.reload.weight
    assert_difference("WeightEntry.count", -1) { delete weight_entry_url(mesure) }
  end

  test "ajoute une mesure, puis refuse la même journée en gardant la saisie" do
    sign_in users(:alice)
    mesure = { weight: "63,2", date: Date.current, steps: 4000 }

    assert_difference("WeightEntry.count", 1) { post weight_entries_url, params: { weight_entry: mesure } }
    assert_no_difference("WeightEntry.count") { post weight_entries_url, params: { weight_entry: mesure.merge(weight: "64,9") } }
    assert_response :unprocessable_entity
    assert_includes response.body, "64,9"
    assert_includes response.body, "a déjà une mesure"
  end

  test "ignore un propriétaire envoyé par le formulaire" do
    sign_in users(:alice)
    post weight_entries_url, params: { weight_entry: { weight: 60, date: Date.current, user_id: users(:bruno).id } }
    assert_equal users(:alice), WeightEntry.order(:id).last.user
  end

  test "l'export se réimporte à l'identique, sans toucher aux jours déjà notés" do
    sign_in users(:alice)
    users(:alice).weight_entries.create!(date: Date.current, weight: 62.3, note: "=1+1; suite")
    get weight_entries_url(format: :csv)
    export = response.body
    assert_includes export, "'=1+1 suite"

    fichier = ->(texte) { { fichier: Rack::Test::UploadedFile.new(StringIO.new(texte), "text/csv", original_filename: "mesures.csv") } }
    users(:alice).weight_entries.find_by(date: Date.current).destroy
    assert_difference("users(:alice).weight_entries.count", 1) { post importer_weight_entries_url, params: fichier.call(export) }
    assert_equal 62.3, users(:alice).weight_entries.find_by(date: Date.current).weight

    # une ligne fausse : rien n'est enregistré
    assert_no_difference("WeightEntry.count") { post importer_weight_entries_url, params: fichier.call("2024-01-01;60;\n2024-01-02;abc;") }
    follow_redirect!
    assert_includes response.body, "Ligne 2"
    post importer_weight_entries_url
    assert_redirected_to weight_entries_url
  end

  test "change l'objectif de pas dans des limites raisonnables" do
    sign_in users(:alice)
    patch objectif_url, params: { user: { step_goal: 9500 } }
    assert_equal 9500, users(:alice).reload.step_goal
    patch objectif_url, params: { user: { step_goal: 5 } }
    assert_equal 9500, users(:alice).reload.step_goal
    patch objectif_url
    assert_response :see_other
  end

  test "le tableau de bord s'affiche sans aucune mesure" do
    users(:alice).weight_entries.delete_all
    sign_in users(:alice)
    get root_url
    assert_response :success
    get weight_entries_url
    assert_includes response.body, "Votre carnet est vide"
  end
end
