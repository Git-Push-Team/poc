# Riporta la NEXUM simulata ai dati di partenza, gli stessi dei test.
ActiveRecord::FixtureSet.create_fixtures(Rails.root.join("test/fixtures"), %w[sim_employees sim_leave_requests companies users])
