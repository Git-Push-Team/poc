module Knowledge
  class ImportJob < ApplicationJob
    def perform(version) = Importer.new.import(version)
  end
end
