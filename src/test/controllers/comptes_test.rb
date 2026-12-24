require "test_helper"

class ComptesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "inscription, déconnexion puis connexion" do
    post user_registration_url, params: { user: { email: "claire@example.com", password: "motdepasse", password_confirmation: "motdepasse" } }
    assert_redirected_to root_url
    delete destroy_user_session_url
    get weight_entries_url
    assert_redirected_to new_user_session_url
    post user_session_url, params: { user: { email: "claire@example.com", password: "motdepasse" } }
    assert_redirected_to weight_entries_url # la page demandée avant la connexion
  end

  test "refuse un mot de passe court" do
    assert_no_difference("User.count") do
      post user_registration_url, params: { user: { email: "claire@example.com", password: "court", password_confirmation: "court" } }
    end
    assert_includes response.body, "au moins 8 caractères"
  end

  test "supprimer son compte efface ses mesures, pas celles des autres" do
    sign_in users(:alice)
    delete user_registration_url
    assert_equal [ users(:bruno).id ], WeightEntry.distinct.pluck(:user_id)
  end

  test "mot de passe oublié : même réponse que l'adresse existe ou non" do
    reponses = %w[alice@example.com inconnu@example.com].map do |email|
      post user_password_url, params: { user: { email: email } }
      follow_redirect!
      css_select(".message").text
    end
    assert_equal 1, reponses.uniq.size
  end

  test "la démonstration est fermée par défaut" do
    post demo_url
    assert_response :not_found
  end

  test "en démonstration, chaque visiteur a son carnet et aucun compte ne se crée" do
    Rails.configuration.x.demo = true
    ancien = User.creer_demo
    ancien.update_columns(created_at: 2.days.ago)

    post demo_url
    assert_redirected_to root_url
    follow_redirect!
    assert_includes response.body, "Calendrier d’activité"
    assert_not User.exists?(ancien.id)
    assert User.exists?(users(:alice).id)

    reset!
    assert_no_difference("User.count") do
      post user_registration_url, params: { user: { email: "claire@example.com", password: "motdepasse", password_confirmation: "motdepasse" } }
    end
  ensure
    Rails.configuration.x.demo = false
  end
end
