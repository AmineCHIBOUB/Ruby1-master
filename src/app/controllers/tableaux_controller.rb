class TableauxController < ApplicationController
  include TableauDeBord

  before_action :authenticate_user!

  def show = afficher_tableau
end
