class User < ApplicationRecord
  belongs_to :company

  # Altrimenti si leggerebbero ancora i dati della persona collegata prima.
  before_update :forget_nexum_employee, if: -> { nexum_email_changed? || company_id_changed? }

  def nexum_employee(gateway = company.nexum)
    remember(gateway.find_employee(nexum_email)) unless nexum_id

    Nexum::Employee.new(id: nexum_id, email: nexum_email, time_zone: nexum_time_zone)
  end

  private

  def remember(employee) = update!(nexum_id: employee.id, nexum_time_zone: employee.time_zone)
  def forget_nexum_employee = assign_attributes(nexum_id: nil, nexum_time_zone: nil)
end
