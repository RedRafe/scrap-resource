local scrap = data.raw.resource.scrap

-- clean invalid results
if scrap and scrap.minable then
    local results = {}
    for _, entry in pairs(scrap.minable.results or {}) do
        if data.raw.item[entry.name] ~= nil then
            table.insert(results, entry)
        end
    end

    scrap.minable.result = nil
    scrap.minable.results = results
end

-- check # of output slots if recipe is enabled
if settings.startup['sr_scrap_recycling'].value then
    local recipe = data.raw.recipe['scrap-recycling']
    if recipe then
        local categories = recipe.categories or {}
        local max_results = table_size((recipe or {}).results or {})

        for _, furnace in pairs(data.raw.furnace) do
            local upscale = false
            for _, cat in pairs(furnace.crafting_categories or {}) do
                for _, recipe_cat in pairs(categories) do
                    upscale = upscale or (cat == recipe_cat)
                end
            end

            if upscale then
                furnace.result_inventory_size = max_results
            end
        end
    end
end

if mods['janky-quality'] and scrap_recipe() then
    local id = 'jq-recycling-scrap'
    for name, recipe in pairs(data.raw.recipe) do
        if name:sub(1, #id) == id then
            data.raw.recipe[name] = nil
        end
    end
end
