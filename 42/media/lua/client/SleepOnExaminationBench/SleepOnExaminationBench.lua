require "ISUI/ISWorldObjectContextMenu"

local originalChairCheck = ISWorldObjectContextMenu.chairCheck

ISWorldObjectContextMenu.chairCheck = function(bed)
    if bed then
        local spriteName = bed:getSpriteName()
        local properties = bed:getProperties()
        if spriteName and string.match(spriteName, "^location_community_medical_01_%d+$") and properties
            and properties:get("GroupName") == "Patient" and properties:get("CustomName") == "Chair" then
            return false
        end
    end
    return originalChairCheck(bed)
end
