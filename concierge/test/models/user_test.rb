require "test_helper"

class UserTest < ActiveSupport::TestCase
  setup { @mario = users(:mario) }

  test "il dipendente si cerca in NEXUM una volta sola e poi si ricorda (RF-02)" do
    assert_equal sim_employees(:mario).external_id, @mario.nexum_employee.id

    gateway = Nexum.gateway("azienda-uno")
    gateway.fail_next_call_with(Nexum::Unavailable.new)

    assert_equal "Europe/Rome", @mario.reload.nexum_employee(gateway).time_zone
  end

  test "chi non è in NEXUM non diventa un dipendente (RF-105)" do
    @mario.update!(nexum_email: "sconosciuto@example.com")

    assert_raises(Nexum::EmployeeNotFound) { @mario.nexum_employee }
  end

  test "se cambia l'email di NEXUM, il dipendente di prima si dimentica (RV-06)" do
    @mario.nexum_employee
    @mario.update!(nexum_email: "anna.bianchi@example.com")

    assert_equal sim_employees(:anna).external_id, @mario.nexum_employee.id
  end

  test "se cambia l'azienda, il dipendente di prima si dimentica (RV-06)" do
    @mario.nexum_employee
    @mario.update!(company: companies(:due))

    assert_raises(Nexum::EmployeeNotFound) { @mario.nexum_employee }
  end
end
