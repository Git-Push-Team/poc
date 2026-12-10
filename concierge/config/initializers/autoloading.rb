# Rails tratta ogni cartella di app/ come radice: senza un namespace dichiarato
# app/nexum/gateway.rb dovrebbe definire Gateway e non Nexum::Gateway.
module Nexum; end

Rails.autoloaders.main.push_dir(Rails.root.join("app/nexum"), namespace: Nexum)
Rails.autoloaders.main.collapse(Rails.root.join("app/nexum/errors"))
