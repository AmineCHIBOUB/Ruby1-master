class AddNotesAndStepGoal < ActiveRecord::Migration[7.2]
  def change
    add_column :weight_entries, :note, :string
    add_column :users, :step_goal, :integer, null: false, default: 8000
  end
end
