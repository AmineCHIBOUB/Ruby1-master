class PreciseWeightEntries < ActiveRecord::Migration[7.2]
  def change
    # une seule mesure par personne et par jour
    add_index :weight_entries, [ :user_id, :date ], unique: true
    change_column_null :weight_entries, :weight, false
    change_column_null :weight_entries, :date, false
    remove_index :weight_entries, column: :user_id, name: "index_weight_entries_on_user_id"
  end
end
