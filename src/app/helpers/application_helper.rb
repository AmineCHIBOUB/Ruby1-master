module ApplicationHelper
  def icone(nom) = tag.svg(tag.use(nil, href: "/icones.svg##{nom}"), class: "ico", "aria-hidden": "true")

  def kilos(valeur) = "#{number_with_precision(valeur, precision: 1)}\u00A0kg"

  def ecart(valeur) = valeur.abs < 0.3 ? "stable" : "#{valeur.positive? ? "+" : "−"}#{kilos(valeur.abs)}"

  def pluralize_fr(nombre, mot) = "#{nombre} #{mot}#{"s" if nombre > 1}"

  def envoi_de_mails? = !Rails.env.production? || ENV["SMTP_ADDRESS"].present?

  def lien_menu(texte, chemin, nom_icone)
    link_to chemin, "aria-current": (current_page?(chemin) ? "page" : nil) do
      icone(nom_icone) + tag.span(texte)
    end
  end
end
