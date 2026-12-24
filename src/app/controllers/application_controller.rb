class ApplicationController < ActionController::Base
  before_action :fermer_les_comptes_en_demo, if: :devise_controller?
  helper_method :demo?

  private

  def demo? = Rails.configuration.x.demo

  # en démonstration, on ne demande ni adresse ni mot de passe aux visiteurs
  def fermer_les_comptes_en_demo
    return unless demo? && !(controller_name == "sessions" && %w[new destroy].include?(action_name))

    redirect_to new_user_session_path, alert: t("demo.comptes_fermes")
  end
end
