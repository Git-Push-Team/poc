module Nexum
  # `id` è l'identificativo opaco di NEXUM, non la matricola (che Eggon chiama employee_id).
  Employee = Data.define(:id, :email, :time_zone)
end
