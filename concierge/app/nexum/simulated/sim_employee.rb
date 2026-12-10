module Nexum
  module Simulated
    class SimEmployee < ApplicationRecord
      has_many :sim_leave_requests

      def to_domain = Employee.new(id: external_id, email:, time_zone:)
    end
  end
end
