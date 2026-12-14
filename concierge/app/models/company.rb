class Company < ApplicationRecord
  def nexum = Nexum.gateway(nexum_credential_ref)
end
