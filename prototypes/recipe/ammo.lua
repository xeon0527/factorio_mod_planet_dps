data:extend {
  {
    type = "recipe",
    name = "dps-recipe_concrete-magazine",
    icons = {
      {
        icon = "__base__/graphics/icons/firearm-magazine.png",
        icon_size = 64,
      },
      {
        icon = "__base__/graphics/icons/concrete.png",
        icon_size = 64,
        scale = 0.25,
        shift = {-10, 10},
        floating = true,
      }
    },
    enabled = false,
    energy_required = 1,
    auto_recycle = false,
    subgroup = "dps-item-subgroup_ammo",
    order = "a",
    ingredients = {
      { type = "item", name = "concrete", amount = 4 },
    },
    results = {{type="item", name="firearm-magazine", amount=1}},
    allow_quality = false,
    can_set_quality = false,
  },
  {
    type = "recipe",
    name = "dps-recipe_copper-magazine",
    icons = {
      {
        icon = "__base__/graphics/icons/firearm-magazine.png",
        icon_size = 64,
      },
      {
        icon = "__base__/graphics/icons/copper-plate.png",
        icon_size = 64,
        scale = 0.25,
        shift = {-10, 10},
        floating = true,
      }
    },
    enabled = false,
    energy_required = 1,
    auto_recycle = false,
    subgroup = "dps-item-subgroup_ammo",
    order = "b",
    ingredients = {
      { type = "item", name = "copper-plate", amount = 4 },
    },
    results = {{type="item", name="firearm-magazine", amount=1}},
    allow_quality = false,
    can_set_quality = false,
  }
}
