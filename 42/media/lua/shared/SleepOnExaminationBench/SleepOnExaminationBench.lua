local function enableExaminationBenchSleep(spriteManager)
    local gurney = spriteManager:getSprite("location_community_medical_01_72")
    if not gurney then return end

    local gurneyProperties = gurney:getProperties()
    local bedType = gurneyProperties:get("BedType")
    if not bedType or bedType == "" then return end

    -- Match the furniture name rather than assuming specific bench tile offsets.
    for i = 0, 127 do
        local sprite = spriteManager:getSprite("location_community_medical_01_" .. i)
        if sprite then
            local properties = sprite:getProperties()
            local name = properties:get("CustomName") or ""
            local group = properties:get("GroupName") or ""
            if name == "Examination Bench" or group .. " " .. name == "Examination Bench" then
                properties:set("bed")
                properties:set("BedType", bedType)
                properties:CreateKeySet()
            end
        end
    end
end

Events.OnLoadedTileDefinitions.Add(enableExaminationBenchSleep)
