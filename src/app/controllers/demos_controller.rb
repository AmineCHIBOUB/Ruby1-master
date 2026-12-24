class DemosController < ApplicationController
  def create
    return head :not_found unless demo?

    sign_in User.creer_demo unless user_signed_in?
    redirect_to root_path
  end
end
