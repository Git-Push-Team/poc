require "simplecov"

SimpleCov.start "rails" do
  enable_coverage :branch

  # Soglie del Piano di Qualifica (MPC-COV e MPC-BC). Solo in CI, dove girano
  # tutti i test: in locale un singolo file non le raggiungerebbe mai.
  minimum_coverage line: 80, branch: 70 if ENV["CI"]
end

ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "webmock/minitest"

Dir[File.join(__dir__, "{support,*/contract}", "*.rb")].reject { |file| file.end_with?("_test.rb") }.each { |file| require file }

module ActiveSupport
  class TestCase
    set_fixture_class sim_employees: "Nexum::Simulated::SimEmployee",
                      sim_leave_requests: "Nexum::Simulated::SimLeaveRequest"
    fixtures :all
  end
end
