require "ISUI/ISWorldObjectContextMenu"

local function isExaminationBench(object)
    local spriteName = object:getSpriteName()
    if not spriteName or not string.match(spriteName, "^location_community_medical_01_%d+$") then return false end
    local properties = object:getProperties()
    return properties and properties:get("GroupName") == "Patient" and properties:get("CustomName") == "Chair"
end

local function findBench(worldobjects)
    for _, object in ipairs(worldobjects) do
        if isExaminationBench(object) then return object end
    end
    -- Right-click may return a different object on the same square.
    for _, object in ipairs(worldobjects) do
        local square = object:getSquare()
        if square then
            local objects = square:getObjects()
            for i = 0, objects:size() - 1 do
                local candidate = objects:get(i)
                if isExaminationBench(candidate) then return candidate end
            end
        end
    end
end

local function sleepRestriction(player)
    local stats = player:getStats()
    local fatigue = stats:get(CharacterStat.FATIGUE)
    if not isClient() or getServerOptions():getBoolean("SleepNeeded") then
        if fatigue <= 0.3 then return "IGUI_Sleep_NotTiredEnough" end
        if stats:getNumVisibleZombies() > 0 or stats:getNumChasingZombies() > 0 or stats:getNumVeryCloseZombies() > 0 then
            return "IGUI_Sleep_NotSafe"
        end
        if player:getHoursSurvived() - player:getLastHourSleeped() <= 1 then return "ContextMenu_NoSleepTooEarly" end
    end
    if player:getSleepingTabletEffect() < 2000 then
        local moodles = player:getMoodles()
        if moodles:getMoodleLevel(MoodleType.PAIN) >= 2 and fatigue <= 0.85 then return "ContextMenu_PainNoSleep" end
        if moodles:getMoodleLevel(MoodleType.PANIC) >= 1 then return "ContextMenu_PanicNoSleep" end
        if MoodleType.NOXIOUS_SMELL and moodles:getMoodleLevel(MoodleType.NOXIOUS_SMELL) >= 1 then return "ContextMenu_SmellNoSleep" end
    end
end

local function addSleepOption(playerIndex, context, worldobjects, test)
    if test then return end
    local bench = findBench(worldobjects)
    if not bench then return end
    local player = getSpecificPlayer(playerIndex)
    if not player or player:getVehicle() then return end
    if isClient() and not getServerOptions():getBoolean("SleepAllowed") then return end

    -- Use the existing furniture submenu when present; otherwise use the main menu.
    local menu = context
    local parent = context:getOptionFromName(bench:getTileName())
    if parent and parent.subOption then
        menu = context:getSubMenu(parent.subOption) or context
    end
    local text = getText("ContextMenu_Sleep")
    -- Prefer an existing vanilla Sleep option, even if it is disabled.
    if context:getOptionFromName(text) or menu:getOptionFromName(text) then return end

    local option
    if player:isSittingOnFurniture() and player:isSitOnFurnitureObject(bench) then
        option = menu:addOption(text, bench, ISWorldObjectContextMenu.onSleep, playerIndex)
    else
        option = menu:addGetUpOption(text, bench, ISWorldObjectContextMenu.onSleep, playerIndex)
    end
    local reason = sleepRestriction(player)
    if reason then option.notAvailable = true end
    local tooltip = ISWorldObjectContextMenu.addToolTip()
    tooltip:setName(getText("ContextMenu_Sleeping"))
    tooltip.description = getText("Tooltip_BedType", getText("Tooltip_BedType_averageBed"))
    if reason then tooltip.description = getText(reason) .. " <BR> " .. tooltip.description end
    option.toolTip = tooltip
end

Events.OnFillWorldObjectContextMenu.Add(addSleepOption)
