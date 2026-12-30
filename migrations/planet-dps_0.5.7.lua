local _STOR_NAME = "dps-dorax-appers"
local appers = DRV_STORAGE_get(_STOR_NAME, {})

if appers.landed and (appers.entity == nil or appers.entity.valid == false) then
  appers.entity = nil
  appers.position = nil
  appers.landed = false
end