# compte local pour essayer l'application : rails db:seed
if Rails.env.development?
  user = User.find_or_create_by!(email: "demo@example.com") { |u| u.password = "motdepasse" }
  user.ajouter_exemple if user.weight_entries.none?
end
