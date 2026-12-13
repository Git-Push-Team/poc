class CreateSimulatedNexum < ActiveRecord::Migration[8.1]
  def change
    create_table :sim_employees do |t|
      t.string :external_id, null: false, index: { unique: true }
      t.string :company, null: false
      t.string :email, null: false
      t.string :time_zone, null: false, default: "Europe/Rome"
      t.boolean :auto_approve, null: false, default: false
      t.index [ :company, :email ], unique: true
    end

    create_table :sim_leave_requests do |t|
      t.string :external_id, null: false, index: { unique: true }
      t.references :sim_employee, null: false, foreign_key: true
      t.string :record_type, null: false
      t.string :status, null: false
      t.date :starts_on, null: false
      t.date :ends_on, null: false
      t.string :start_time
      t.string :end_time
      t.string :notes
      t.string :reject_reason
      t.string :origin, null: false, default: "employee"
      t.string :status_on_create
      t.string :idempotency_key, index: true
      t.datetime :cancelled_at
      t.timestamps
    end
  end
end
