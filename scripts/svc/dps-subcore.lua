local _STOR_NAME = "dps-subcore-list"

local function _entity_created(entity)
  local c = __LIB__.entity.ensure(entity.surface, { name = "dps-building_dps-subcore-container", position = entity.position, hidden = true})
  if not c then
    error("dps-building_dps-subcore-container create error")
  end

  entity.proxy_target_entity = c
  entity.proxy_target_inventory = defines.inventory.chest

  local inv = c.get_inventory(defines.inventory.chest)
  for i = 1, 20 do
    inv.set_filter(i,       {name = "dps-item_dps-credit_n"})
    inv.set_filter(i + 20,  {name = "dps-item_dps-credit_k"})
    inv.set_filter(i + 40,  {name = "dps-item_dps-credit_m"})
    inv.set_filter(i + 60,  {name = "dps-item_dps-credit_g"})
    inv.set_filter(i + 80,  {name = "dps-item_dps-credit_t"})
  end
  
  local entities = DRV_STORAGE_get(_STOR_NAME, {})

  if entities[entity.unit_number] then
    if entity ~= entities[entity.unit_number].entity then
      error("dps-building_dps-subcore-container dup error")
    end
  end

  entities[entity.unit_number] = {
    entity = entity,
    container = c,
    dps_enable = false,
    dps_queue = {},
    dps_queue_idx = 1,
    display_tick = 0,
  }

  for i = 1, 60, 1 do
    entities[entity.unit_number].dps_queue[i] = 0
  end

  DRV_STORAGE_set(_STOR_NAME, entities)
end

DRV_EVENT_register_built_entity_handler(function(event)
  if not event.is_ghost and
      event.entity.surface.name == "dps-planet_dps" and
      util.string_starts_with(event.entity.name, "dps-building_dps-subcore") then
    _entity_created(event.entity)
  end
end)

DRV_EVENT_register_destroy_entity_handler(function(event)
  if event.entity.surface.name == "dps-planet_dps" and
      util.string_starts_with(event.entity.name, "dps-building_dps-subcore") then

    local entities = DRV_STORAGE_get(_STOR_NAME, {})
    
    if entities[event.entity.unit_number] then
      entities[event.entity.unit_number].container.destroy()
      entities[event.entity.unit_number] = nil
    end
    
    DRV_STORAGE_set(_STOR_NAME, entities)

    if event.entity.health <= 0 and event.entity.name == "dps-building_dps-subcore" then
      local c = __LIB__.entity.ensure(event.entity.surface, {
        name = "dps-building_dps-subcore-2",
        position = event.entity.position,
        force = "enemy",
      })
      _entity_created(c)
    end
  end
end)

DRV_EVENT_register_handler(defines.events.on_chunk_generated, function(event)
  if event.surface.name == "dps-planet_dps" then
    for _, entity in pairs(event.surface.find_entities_filtered{area = event.area, name = "dps-building_dps-subcore"}) do
      _entity_created(entity)
    end
  end
end)

script.on_event(defines.events.on_entity_damaged, function(_event)
    _event.entity.health = 0.0000000000000000000001
end, {
  {
    filter = "name",
    name = "dps-building_dps-subcore-2",
    mode = "and",
  },
  {
    filter = "final-health",
    comparison = "≤",
    value = 0,
    mode = "and",
  }
})

DRV_TIMER_create_static_tick_60_handler(function()
  local _trigger_dps_credit_translator = false
  local _trigger_dps_credit_exchange = false
  local _trigger_dps_data_pack = false

  for _, item in pairs(DRV_STORAGE_get(_STOR_NAME, {})) do
    local entity = item.entity
    if entity.valid then
      local damage = entity.max_health - entity.health
      if damage >= 1 then
        entity.health = entity.max_health
      end

      local credit = damage
      if entity.name == "dps-building_dps-subcore-2" then
        damage = damage * 1000.0
        credit = damage * 2
      end

      if damage >= 1 then
        rendering.draw_text {
          text = math.floor(damage),
          surface = entity.surface,
          target = { type = "entity", entity = entity },
          color = { 1.0, 0.66, 0.66,},
          scale = 2.0,
          time_to_live = 60,
          forces = nil,
          players = nil,
          alignment = "center",
          vertical_alignment = "middle",
        }

        _trigger_dps_credit_translator = true
        if damage >= 1000 then
          _trigger_dps_credit_exchange = true
          if damage >= 5000 then
            _trigger_dps_data_pack = true
          end
        end

        local container = item.container
        if credit >= 1000000000000 then
          container.insert { name = "dps-item_dps-credit_t", count = credit / 1000000000000 }
          credit = credit % 1000000000000
        end

        if credit >= 1000000000 then
          container.insert { name = "dps-item_dps-credit_g", count = credit / 1000000000 }
          credit = credit % 1000000000
        end
        
        if credit >= 1000000 then
          container.insert { name = "dps-item_dps-credit_m", count = credit / 1000000 }
          credit = credit % 1000000
        end
        
        if credit >= 1000 then
          container.insert { name = "dps-item_dps-credit_k", count = credit / 1000 }
          credit = credit % 1000
        end
        
        if credit >= 1 then
          container.insert { name = "dps-item_dps-credit_n", count = credit }
        end
      end
    end
  end

  if _trigger_dps_credit_translator then
    local pf = game.forces["player"]
    pf.script_trigger_research("dps-tech_dps-credit-translator")

    if _trigger_dps_credit_exchange then
      pf.script_trigger_research("dps-tech_dps-credit-exchange")
    end

    if _trigger_dps_data_pack then
      pf.script_trigger_research("dps-tech_dps-data-pack")
    end
  end
end)