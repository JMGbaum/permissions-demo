class CreateRoles < ActiveRecord::Migration[8.0]
  def change
    create_table :roles do |t|
      t.timestamps
      t.string(:name, null: false, index: { unique: true })
      t.integer(:sort, null: false, default: 0, index: true)
      t.bit_varying(:permissions, null: false, default: '0', limit: 64)
      t.bit_varying(:negated_permissions, null: false, default: '0', limit: 64)
    end
  end
end
