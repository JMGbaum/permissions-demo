class CreateRoleAssignments < ActiveRecord::Migration[8.0]
  def change
    create_table :role_assignments do |t|
      t.timestamps
      t.belongs_to(:role, null: false, foreign_key: { on_delete: :cascade })
      t.belongs_to(:assignee, null: false, polymorphic: true, index: true)
      t.index([ :assignee_type, :assignee_id, :role_id ], unique: true)
    end
  end
end
