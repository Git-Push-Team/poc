require "test_helper"

class BackgroundJobsTest < ActiveSupport::TestCase
  ROOT = Rails.root.join("..").expand_path

  test "il database ha le tabelle di Solid Queue per i lavori in sottofondo (RF-71)" do
    assert ActiveRecord::Base.connection.table_exists?("solid_queue_jobs")
  end

  test "docker compose avvia anche il worker che esegue i lavori in sottofondo (RF-71)" do
    worker = YAML.load_file(ROOT.join("docker-compose.yml")).dig("services", "worker")

    assert_equal "bin/jobs", worker&.fetch("command")
  end

  test "i documenti importati in sviluppo restano fuori da git" do
    stored = Rails.root.join("storage", "ab", "cd", "abcdef")

    assert system("git", "check-ignore", "--quiet", stored.to_s, chdir: ROOT.to_s), "git non ignora #{stored}"
  end
end
