require "ISUI/ISWorldObjectContextMenu"

local function isExaminationBench(object)
    local sprite = object:getSprite()
    local name = sprite and sprite:getName()
    if not name or not string.match(name, "^location_community_medical_01_%d+$") then return false end
    local properties = sprite:getProperties()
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

local function addSleepOption(data)
    local bench
    for _, object in ipairs(data.objects) do
        if isExaminationBench(object) then
            bench = object
            break
        end
    end
    if not bench then return end
    local player = data.player
    if not player or player:getVehicle() then return end
    if isClient() and not getServerOptions():getBoolean("SleepAllowed") then return end
    if data.test then return true end

    local context = data.context
    local menu = context
    local parent = context:getOptionFromName(bench:getTileName())
    if parent and parent.subOption then
        menu = context:getSubMenu(parent.subOption) or context
    end
    local text = getText("ContextMenu_Sleep")
    if context:getOptionFromName(text) or menu:getOptionFromName(text) then return end

    local option
    if player:isSittingOnFurniture() and player:isSitOnFurnitureObject(bench) then
        option = menu:addOption(text, bench, ISWorldObjectContextMenu.onSleep, data.playerNum)
    else
        option = menu:addGetUpOption(text, bench, ISWorldObjectContextMenu.onSleep, data.playerNum)
    end
    if not option then return end
    local reason = sleepRestriction(player)
    if reason then option.notAvailable = true end
    local tooltip = ISWorldObjectContextMenu.addToolTip()
    tooltip:setName(getText("ContextMenu_Sleeping"))
    tooltip.description = getText("Tooltip_BedType", getText("Tooltip_BedType_averageBed"))
    if reason then tooltip.description = getText(reason) .. " <BR> " .. tooltip.description end
    option.toolTip = tooltip
end

-- Build 42's world-menu elements run after the Java-generated menu and receive
-- the expanded list of clicked-square objects, even if OnFill is skipped.
local function registerMenuElement()
    if not ISWorldMenuElements then return end
    ISWorldMenuElements.SleepOnExaminationBench = function()
        local element = ISMenuElement.new()
        element.zIndex = 10000
        element.createMenu = function(data)
            local ok, result = pcall(addSleepOption, data)
            if not ok then
                print("[SleepOnExaminationBench] Menu error: " .. tostring(result))
                return false
            end
            return result
        end
        print("[SleepOnExaminationBench] World menu element initialized")
        return element
    end
end

registerMenuElement()
Events.OnGameBoot.Add(registerMenuElement)
