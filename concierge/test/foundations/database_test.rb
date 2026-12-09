require "test_helper"

class DatabaseTest < ActiveSupport::TestCase
  test "il database confronta vettori con pgvector" do
    distance = ActiveRecord::Base.connection.select_value("SELECT '[1,0]'::vector <-> '[1,2]'::vector")

    assert_equal 2.0, distance
  end
end
