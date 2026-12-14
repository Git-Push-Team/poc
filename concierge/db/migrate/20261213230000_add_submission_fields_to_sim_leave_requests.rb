class AddSubmissionFieldsToSimLeaveRequests < ActiveRecord::Migration[8.1]
  def change
    add_column :sim_leave_requests, :origin, :string, null: false, default: "employee", if_not_exists: true
    add_column :sim_leave_requests, :status_on_create, :string, if_not_exists: true
    add_column :sim_leave_requests, :idempotency_key, :string, if_not_exists: true
    add_column :sim_leave_requests, :cancelled_at, :datetime, if_not_exists: true
    add_index :sim_leave_requests, :idempotency_key, if_not_exists: true
  end
end
