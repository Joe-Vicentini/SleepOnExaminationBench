local function enableExaminationBenchSleep(spriteManager)
    -- The Examination Bench uses the internal moveable name "Patient Chair".
    -- Limit the search to its medical tilesheet to avoid changing other furniture.
    for i = 0, 255 do
        local sprite = spriteManager:getSprite("location_community_medical_01_" .. i)
        if sprite then
            local properties = sprite:getProperties()
            if properties:get("GroupName") == "Patient" and properties:get("CustomName") == "Chair" then
                properties:set(IsoFlagType.bed)
                properties:set("BedType", "averageBed")
                properties:CreateKeySet()
            end
        end
    end
end

Events.OnLoadedTileDefinitions.Add(enableExaminationBenchSleep)
