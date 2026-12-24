# les pas : quatorze derniers jours, moyenne de la semaine et calendrier d'activité
class Marche
  SEMAINES = 18

  Jour = Struct.new(:date, :pas, :niveau)

  attr_reader :objectif

  def initialize(mesures, objectif:, aujourdhui: Date.current)
    @pas = mesures.each_with_object({}) { |m, h| h[m.date] = m.steps if m.steps }
    @objectif = objectif
    @aujourdhui = aujourdhui
  end

  def quinzaine = (@aujourdhui - 13..@aujourdhui).map { |date| jour(date) }

  def maximum = [ objectif, *quinzaine.filter_map(&:pas) ].max

  # moyenne des jours notés parmi les 7 derniers ; un jour non noté ne compte pas comme zéro
  def moyenne
    notes = (@aujourdhui - 6..@aujourdhui).filter_map { |date| @pas[date] }
    notes.any? ? (notes.sum.to_f / notes.size).round : nil
  end

  def objectifs_atteints = quinzaine.count { |j| j.pas && j.pas >= objectif }

  # colonnes du lundi au dimanche, la dernière contient aujourd'hui
  def calendrier
    lundi = @aujourdhui.beginning_of_week - (SEMAINES - 1).weeks
    (lundi..@aujourdhui).map { |date| jour(date) }.each_slice(7).to_a
  end

  private

  def jour(date)
    pas = @pas[date]
    Jour.new(date, pas, pas.nil? ? nil : [ (pas.to_f / objectif * 3).floor, 3 ].min)
  end
end
