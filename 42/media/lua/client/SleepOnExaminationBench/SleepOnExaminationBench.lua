require "ISUI/ISWorldObjectContextMenu"

local function isExaminationBench(object)
    if not object or not instanceof(object, "IsoObject") then return false end
    local name = tostring(object:getSpriteName())
    if name == "location_community_medical_01_4" or name == "location_community_medical_01_6" or name == "location_community_medical_01_7" then
        return true
    end
    if not string.match(name, "^location_community_medical_01_%d+$") then return false end
    local properties = object:getProperties()
    return properties and properties:get("GroupName") == "Patient" and properties:get("CustomName") == "Chair"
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

local function addSleepOption(context, playerIndex)
    local player = getSpecificPlayer(playerIndex)
    if not player or player:getVehicle() then return end
    if isClient() and not getServerOptions():getBoolean("SleepAllowed") then return end
    local sleepText = getText("ContextMenu_Sleep")
    if context:getOptionFromName(sleepText) then return end

    -- Use the object already selected by vanilla doBedMenu, not the clicked tile list.
    for _, parent in ipairs(context.options) do
        local menu = parent.subOption and context:getSubMenu(parent.subOption)
        local rest = menu and menu:getOptionFromName(getText("ContextMenu_Rest"))
        if rest then
            -- addGetUpOption stores the original object in param2 and player in param3.
            local bench = rest.param2
            if isExaminationBench(bench) and not menu:getOptionFromName(sleepText) then
                local reason = sleepRestriction(player)
                local option = menu:addGetUpOption(sleepText, bench, ISWorldObjectContextMenu.onSleep, playerIndex)
                if not option then return end
                if reason then option.notAvailable = true end
                local tooltip = ISWorldObjectContextMenu.addToolTip()
                tooltip:setName(getText("ContextMenu_Sleeping"))
                tooltip.description = getText("Tooltip_BedType", getText("Tooltip_BedType_averageBed"))
                if reason then tooltip.description = getText(reason) .. " <BR> " .. tooltip.description end
                option.toolTip = tooltip
                print("[SleepOnExaminationBench] Added Sleep for " .. tostring(bench:getSpriteName()))
                return
            end
        end
    end
end

-- Inspect the completed vanilla menu, regardless of OnFill event dispatch.
local originalCreateMenu = ISWorldObjectContextMenu.createMenu
ISWorldObjectContextMenu.createMenu = function(player, worldobjects, x, y, test)
    local context = originalCreateMenu(player, worldobjects, x, y, test)
    if not test and type(context) == "table" then
        local ok, err = pcall(addSleepOption, context, player)
        if not ok then print("[SleepOnExaminationBench] Menu error: " .. tostring(err)) end
    end
    return context
end

print("[SleepOnExaminationBench] Rest-target menu hook loaded")
