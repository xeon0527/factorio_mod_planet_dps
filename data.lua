require("global/_hdr")
lib = require("lib/_hdr")

require("prototypes/_hdr")
require("tips-and-tricks/_hdr")

require("compatibility/any-planet-start").data()

local function _setup_technologies()
  for _, tech in pairs(data.raw["technology"]) do
    if util.string_starts_with(tech.name, "dps-tech_") then
      tech.allows_productivity = true
      tech.ignore_tech_cost_multiplier = false
    end
  end
end

_setup_technologies()