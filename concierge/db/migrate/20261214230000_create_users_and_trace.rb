class CreateUsersAndTrace < ActiveRecord::Migration[8.1]
  def change
    create_table :companies do |t|
      t.string :name, null: false
      t.string :nexum_credential_ref, null: false
      t.timestamps
    end

    create_table :users do |t|
      t.references :company, null: false, foreign_key: true
      t.string :email, null: false, index: { unique: true }
      t.string :nexum_email, null: false
      t.string :nexum_id
      t.string :nexum_time_zone
      t.timestamps
    end

    create_table :interactions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :company, null: false, foreign_key: true
      t.string :tool, null: false
      t.string :outcome, null: false
      t.string :error_code
      t.string :nexum_request_id
      t.integer :latency_ms, null: false
      t.datetime :created_at, null: false
    end
  end
end
