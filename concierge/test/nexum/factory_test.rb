require "test_helper"

class Nexum::FactoryTest < ActiveSupport::TestCase
  test "senza configurazione si usa la NEXUM simulata (RV-14)" do
    assert_kind_of Nexum::Gateway, Nexum.gateway("azienda-uno")
  end

  test "i nomi degli adattatori compaiono solo nelle fabbriche" do
    adapters = /Simulated::|Http::|Nexum::Simulated|Nexum::Http/
    files = Rails.root.glob("{app,lib,config}/**/*.{rb,rake,erb}").reject do |file|
      path = file.relative_path_from(Rails.root).to_s
      path.start_with?("app/nexum/simulated/", "app/nexum/http/", "config/initializers/")
    end

    assert_empty files.select { |file| file.read.match?(adapters) }
  end
end
