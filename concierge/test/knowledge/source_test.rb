require "test_helper"

class Knowledge::SourceTest < ActiveSupport::TestCase
  test "una fonte appartiene sempre a un'azienda (RF-21)" do
    assert_raises(ActiveRecord::RecordInvalid) { Knowledge::Source.create!(title: "Regolamento ferie e permessi") }
  end
end
