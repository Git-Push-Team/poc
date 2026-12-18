# Rails tratta ogni cartella di app/ come radice: senza un namespace dichiarato
# app/nexum/gateway.rb dovrebbe definire Gateway e non Nexum::Gateway.
module Nexum; end
module Llm; end
module Mcp; end
module Trace; end
module Knowledge; end

{ "nexum" => Nexum, "llm" => Llm, "mcp" => Mcp, "trace" => Trace, "knowledge" => Knowledge }.each do |folder, namespace|
  Rails.autoloaders.main.push_dir(Rails.root.join("app", folder), namespace:)
  Rails.autoloaders.main.collapse(Rails.root.join("app", folder, "errors"))
end
