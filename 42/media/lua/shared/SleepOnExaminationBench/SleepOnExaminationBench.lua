local function furnitureName(properties)
    local name = properties:get("CustomName") or ""
    local group = properties:get("GroupName") or ""
    if group ~= "" then
        return string.lower(group .. " " .. name), string.lower(name)
    end
    return string.lower(name), string.lower(name)
end

local function enableExaminationBenchSleep(spriteManager)
    local benches = {}
    local bedType

    local function inspectSprite(sprite)
        if not sprite then return end
        local properties = sprite:getProperties()
        local fullName, name = furnitureName(properties)
        if fullName == "examination bench" or name == "examination bench" then
            benches[sprite] = properties
        elseif fullName == "hospital gurney" or fullName == "medical gurney" or name == "gurney" or name == "hospital gurney" then
            local quality = properties:get("BedType")
            if properties:has(IsoFlagType.bed) and quality and quality ~= "" then
                bedType = quality
            end
        end
    end

    -- Find the furniture in the loaded sprites, regardless of its tile offset.
    local enumerated = pcall(function()
        local iterator = spriteManager:getNamedMap():values():iterator()
        while iterator:hasNext() do
            inspectSprite(iterator:next())
        end
    end)

    -- Some game versions do not expose Java map iterators to Lua.
    if not enumerated or not next(benches) or not bedType then
        for sheet = 1, 4 do
            local prefix = string.format("location_community_medical_%02d_", sheet)
            for i = 0, 255 do
                inspectSprite(spriteManager:getSprite(prefix .. i))
            end
        end
    end

    -- Never skip the bed flag just because the gurney lookup failed.
    bedType = bedType or "average"
    for _, properties in pairs(benches) do
        properties:set(IsoFlagType.bed)
        properties:set("BedType", bedType)
        properties:CreateKeySet()
    end
end

Events.OnLoadedTileDefinitions.Add(enableExaminationBenchSleep)
