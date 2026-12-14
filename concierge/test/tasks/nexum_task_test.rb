require "test_helper"
require "rake"

class NexumTaskTest < ActiveSupport::TestCase
  test "nexum:prova percorre lettura, inserimento e cancellazione senza lasciare tracce" do
    Rails.application.load_tasks unless Rake::Task.task_defined?("nexum:prova")

    nexum = Nexum.gateway("azienda-uno")
    mario = nexum.find_employee("mario.rossi@example.com")
    before = nexum.leave_requests(mario).map(&:id)

    output, = capture_io { Rake::Task["nexum:prova"].execute }

    assert_equal before, nexum.leave_requests(mario).map(&:id)
    assert_match "mario.rossi@example.com", output
    assert_match "una sola richiesta", output
    assert_match "cancellata", output
  end
end
