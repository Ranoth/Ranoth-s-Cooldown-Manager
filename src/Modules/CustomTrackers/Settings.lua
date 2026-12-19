local addon_name = ...
local Addon = LibStub("AceAddon-3.0"):GetAddon(addon_name)
local Trackers = Addon:GetModule("CustomTrackers")
local Options = Addon:GetModule("Options")
local Printer = Addon:GetModule("Printer")
local settings, categories, input, marker, dragIcon, drag, nativeDrag
local menuItems = {}
local settingsRefreshPending = false
local markerTarget, markerOffset
local customInputEnabled = true

local function groupForCategory(category)
    return categories and categories[category]
end

local function entryFor(item)
    return item and item.trackerID and Trackers.db.profile.entries[item.trackerID]
end

local function canChange()
    if InCombatLockdown() then
        Printer:Print("Cooldown Manager tracker placement cannot be changed during combat.")
        return false
    end
    return true
end

local function collect(display)
    local items = {}
    for item in display.itemPool:EnumerateActive() do
        if not item:IsEmptyCategory() then items[#items + 1] = item end
    end
    table.sort(items, function(a, b) return a:GetOrderIndex() < b:GetOrderIndex() end)
    return items
end

local function orderedFor(group)
    for display in settings.categoryPool:EnumerateActive() do
        if groupForCategory(display:GetCategoryObject():GetCategory()) == group then
            local copy = {}
            for _, item in ipairs(display.rcmOrderedItems or collect(display)) do copy[#copy + 1] = item end
            return copy
        end
    end
    return {}
end

local function positionsFor(items, positions)
    positions = positions or {}
    for position, item in ipairs(items) do
        if item.trackerID then
            local following = {}
            for index = position + 1, #items do
                if not items[index].trackerID then following[#following + 1] = items[index]:GetCooldownID() end
            end
            positions[item.trackerID] = { position = position, followingCooldownIDs = following }
        end
    end
    return positions
end

local function saveOrder(items, oldItems, group, oldGroup, trackerID)
    local positions = positionsFor(items, oldGroup ~= group and positionsFor(oldItems) or nil)
    if trackerID then
        Trackers:SetEntryGroup(trackerID, group)
    else
        local spec = Trackers:GetSpecOrder(true)
        spec.nativeOrder = spec.nativeOrder or {}
        local lists = { [group] = items }
        if oldGroup and oldGroup ~= group then lists[oldGroup] = oldItems end
        for key, list in pairs(lists) do
            local order = {}
            for _, item in ipairs(list) do
                if not item.trackerID then order[#order + 1] = item:GetCooldownID() end
            end
            spec.nativeOrder[key] = order
        end
    end
    for id, value in pairs(positions) do
        local current = Trackers.db.profile.entries[id]
        if current then
            Trackers:SetPlacement(id, value.position, value.followingCooldownIDs)
        end
    end
    Trackers:Refresh()
    Options:Refresh()
end

local function hideMarker()
    if markerTarget then
        markerTarget, markerOffset = nil, nil
        marker:Hide()
    end
end

function Trackers:CancelSettingsOrderChange()
    if not drag then return end
    local source = drag.source
    drag = nil
    source.Icon:SetDesaturated(not source:IsKnown())
    dragIcon:Hide()
    hideMarker()
    input:SetScript("OnUpdate", nil)
    input:UnregisterEvent("GLOBAL_MOUSE_UP")
end

function Trackers:FinishSettingsOrderChange(target, offset)
    if not drag then return end
    local source = drag.source
    target, offset = target or drag.target, offset or drag.offset
    if not canChange() or not target or source == target then self:CancelSettingsOrderChange(); return end
    local group = groupForCategory(target:GetCategory())
    local oldGroup = groupForCategory(source:GetCategory())
    local entry = entryFor(source)
    if not entry or not entry.enabled then
        Printer:Print("This custom tracker is no longer enabled.")
        self:CancelSettingsOrderChange()
        return
    end
    if not group then
        Printer:Print("Custom trackers can only use the Essential, Utility and Buff icon viewers.")
        self:CancelSettingsOrderChange()
        return
    end
    local items, oldItems = orderedFor(group), orderedFor(oldGroup)
    for _, list in ipairs({ items, oldItems }) do
        for index, item in ipairs(list) do
            if item == source then table.remove(list, index); break end
        end
    end
    local position = #items + 1
    for index, item in ipairs(items) do
        if item == target then position = index + offset; break end
    end
    table.insert(items, position, source)
    self:CancelSettingsOrderChange()
    saveOrder(items, oldItems, group, oldGroup, source.trackerID)
end

local function moveDragIcon(x, y)
    local scale = dragIcon:GetEffectiveScale()
    if drag.cursorX == x and drag.cursorY == y and drag.cursorScale == scale then return end
    drag.cursorX, drag.cursorY, drag.cursorScale = x, y, scale
    dragIcon:ClearAllPoints()
    dragIcon:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
end

local function findTarget(x, y)
    if settings.CooldownScroll then
        local left, right, bottom, top = RegionUtil.GetSides(settings.CooldownScroll)
        if x < left or x > right or y < bottom or y > top then return end
    end
    local display
    for candidate in settings.categoryPool:EnumerateActive() do
        if candidate:IsShown() and candidate.Container:IsShown()
            and groupForCategory(candidate:GetCategoryObject():GetCategory()) then
            local left, right, bottom, top = RegionUtil.GetSides(candidate)
            if x >= left and x <= right and y >= bottom and y <= top then
                display = candidate
                break
            end
        end
    end
    if not display then return end
    local nearest, vertical, horizontal
    local items = display.rcmOrderedItems or {}
    if #items == 0 then
        for item in display.itemPool:EnumerateActive() do
            if item:IsEmptyCategory() then nearest = item; break end
        end
    end
    for _, item in ipairs(items) do
        local left, right, bottom, top = RegionUtil.GetSides(item)
        if left and right and bottom and top then
            local dx, dy = math.abs((left + right) / 2 - x), math.abs((bottom + top) / 2 - y)
            if y > bottom and y < top then dy = 0 end
            if not nearest or dy < vertical or dy == vertical and dx < horizontal then
                nearest, vertical, horizontal = item, dy, dx
            end
        end
    end
    if nearest then
        local center = nearest:GetCenter()
        if center then return display, nearest, x < center and 0 or 1 end
    end
end

local function showMarker(target, offset)
    if markerTarget == target and markerOffset == offset then return end
    markerTarget, markerOffset = target, offset
    marker:ClearAllPoints()
    marker:SetPoint("CENTER", target, offset == 0 and "LEFT" or "RIGHT", offset == 0 and -4 or 4, 0)
    marker:Show()
end

local function updateTarget()
    if not drag then return end
    local x, y = GetCursorPosition()
    moveDragIcon(x, y)
    local scale = settings:GetEffectiveScale()
    local display, target, offset = findTarget(x / scale, y / scale)
    drag.target = target
    if target then
        drag.display, drag.offset = display, offset
        showMarker(target, offset)
    else
        hideMarker()
    end
end

function Trackers:BeginSettingsOrderChange(item, display, eatNextMouseUp)
    if drag or settings:IsReordering() or not canChange() then return end
    if not item.trackerID or item:IsEmptyCategory() then return end
    drag = { source = item, target = item, offset = 0, display = display, eatNextMouseUp = eatNextMouseUp }
    dragIcon:SetSize(item:GetWidth(), item:GetHeight())
    dragIcon:SetScale(item:GetEffectiveScale() / settings:GetEffectiveScale())
    dragIcon.Icon:SetTexture(item.Icon:GetTexture())
    dragIcon.Icon:SetDesaturated(not item:IsKnown())
    moveDragIcon(GetCursorPosition())
    dragIcon:Show()
    GameTooltip:Hide()
    item.Icon:SetDesaturated(true)
    PlaySound(SOUNDKIT.UI_CURSOR_PICKUP_OBJECT)
    input:RegisterEvent("GLOBAL_MOUSE_UP")
    input:SetScript("OnUpdate", updateTarget)
end

local function mouseUp(item, display, button, upInside)
    if upInside and button == "LeftButton" then Trackers:BeginSettingsOrderChange(item, display, button) end
end

local function showTooltip(owner, item)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    local entry = entryFor(item)
    GameTooltip:SetText(item:IsEmptyCategory() and "Empty viewer"
        or entry and Trackers:GetEntryName(entry) or item:GetNameText())
    GameTooltip:AddLine("Drag to position or move between viewers. Order is saved per specialization in the RCM profile.", 1, 1, 1, true)
    GameTooltip:Show()
end

local function enterItem(owner, item)
    if not drag then showTooltip(owner, item) end
end

local function setCustomInput(enabled)
    if customInputEnabled == enabled then return end
    customInputEnabled = enabled
    for _, item in ipairs(menuItems) do
        item:SetMouseMotionEnabled(enabled)
        item:SetMouseClickEnabled(enabled)
    end
end

local function createItem(display)
    local item = CreateFrame("Frame", nil, settings.CooldownScroll.Content, "CooldownViewerSettingsItemTemplate")
    item:SetMouseMotionEnabled(customInputEnabled)
    item:SetMouseClickEnabled(customInputEnabled)
    item.IsKnown = function(self)
        local entry = entryFor(self)
        return entry ~= nil and Trackers:IsAvailable(entry)
    end
    item.GetCooldownInfo = function(self) return { category = self:GetCategory(), isKnown = self:IsKnown() } end
    item.GetCooldownID = function() return nil end
    item.GetCategory = function(self)
        local entry = entryFor(self)
        for category, group in pairs(categories) do
            if entry and entry.group == group then return category end
        end
    end
    item.IsEmptyCategory = function() return false end
    item:SetScript("OnEnter", function(self) enterItem(self, self, display) end)
    item:SetScript("OnLeave", function() GameTooltip:Hide() end)
    item:SetScript("OnDragStart", function(self) Trackers:BeginSettingsOrderChange(self, display) end)
    item:SetScript("OnMouseUp", function(self, button, upInside)
        mouseUp(self, display, button, upInside)
        if upInside and button == "RightButton" then
            MenuUtil.CreateContextMenu(self, function(_, root)
                root:CreateTitle("RCM custom tracker")
                for _, group in ipairs({ "Essential", "Utility", "BuffIcon" }) do
                    root:CreateRadio(Trackers.GROUPS[group], function()
                        local entry = entryFor(self)
                        return entry and entry.group == group
                    end, function()
                        if not canChange() then return end
                        local entry = entryFor(self)
                        if not entry or not entry.enabled then
                            Printer:Print("This custom tracker is no longer enabled.")
                            return
                        end
                        Trackers:SetEntryGroup(self.trackerID, group)
                        Trackers:Refresh()
                        Options:Refresh()
                    end)
                end
            end)
        end
    end)
    menuItems[#menuItems + 1] = item
    return item
end

local function applyFilter(display)
    if not display.rcmHasCustomItems then return end
    local text = settings:GetFilterText()
    for _, item in ipairs(display.rcmOrderedItems or {}) do
        if item.trackerID then
            local entry = entryFor(item)
            item:ApplyFilter(entry and (not text or #text <= 1
                or Trackers:GetEntryName(entry):lower():find(text, 1, true) ~= nil))
        end
    end
end

local function layoutMixed(display)
    local items = display.rcmOrderedItems
    if not items or #items == 0 then return end
    local group = groupForCategory(display:GetCategoryObject():GetCategory())
    if not display.rcmHasCustomItems and not (group and Trackers:HasNativeOrder(group)) then return end
    local container = display.Container
    local stride = container.stride or 7
    local width, height = items[1]:GetWidth(), items[1]:GetHeight()
    local xGap, yGap = container.childXPadding or 8, container.childYPadding or 8
    for index, item in ipairs(items) do
        item:ClearAllPoints()
        item:SetPoint("TOPLEFT", container, "TOPLEFT",
            (index - 1) % stride * (width + xGap), -math.floor((index - 1) / stride) * (height + yGap))
    end
    local rows, columns = math.ceil(#items / stride), math.min(#items, stride)
    container:SetSize(columns * width + (columns - 1) * xGap, rows * height + (rows - 1) * yGap)
end

local function refreshCategory(display)
    local group = groupForCategory(display:GetCategoryObject():GetCategory())
    local enabled = Trackers:IsEnabled()
    if (not group or not enabled) and not display.rcmOrderedItems then return end
    display.rcmItems = display.rcmItems or {}
    for _, item in ipairs(display.rcmItems) do item:Hide() end
    local native = collect(display)
    for item in display.itemPool:EnumerateActive() do
        if item:IsEmptyCategory() then item:SetShown(#native == 0) end
    end
    display.rcmOrderedItems = nil
    display.rcmHasCustomItems = false
    if group and enabled then
        local active = {}
        for _, item in ipairs(native) do active[#active + 1] = { frame = item } end
        local ids = {}
        for id, entry in pairs(Trackers.db.profile.entries) do
            if entry.enabled and entry.group == group then ids[#ids + 1] = id end
        end
        table.sort(ids)
        display.rcmHasCustomItems = #ids > 0
        for index, id in ipairs(ids) do
            local item = display.rcmItems[index] or createItem(display)
            display.rcmItems[index], item.trackerID = item, id
            item:SetFrameLevel(display.Container:GetFrameLevel() + 1)
            local entry = entryFor(item)
            local texture = entry.kind == "slot" and GetInventoryItemTexture("player", entry.slot)
                or (entry.kind == "item" or entry.kind == "toy") and C_Item.GetItemIconByID(entry.itemID)
                or entry.kind == "cooldown" and C_Spell.GetSpellTexture(entry.spellID)
            item.Icon:SetTexture(texture or "Interface\\Icons\\INV_Misc_QuestionMark")
            item.Icon:SetDesaturated(not item:IsKnown())
            active[#active + 1] = { frame = item }
            item:SetShown(display.Container:IsShown())
        end
        Trackers:OrderItems(active, group)
        display.rcmOrderedItems = {}
        for index, value in ipairs(active) do
            local item = value.frame
            display.rcmOrderedItems[index] = item
        end
        for item in display.itemPool:EnumerateActive() do
            if item:IsEmptyCategory() then item:SetShown(#active == 0) end
        end
        applyFilter(display)
    end
    display.Container:Layout()
    display:Layout()
end

local function hookCategory(display, refresh)
    if not display.rcmHooked then
        hooksecurefunc(display, "RefreshLayout", refreshCategory)
        hooksecurefunc(display, "ApplyFilter", applyFilter)
        hooksecurefunc(display.Container, "Layout", function() layoutMixed(display) end)
        hooksecurefunc(display, "SetCollapsed", function()
            for _, item in ipairs(display.rcmOrderedItems or {}) do
                if item.trackerID then item:SetShown(display.Container:IsShown()) end
            end
        end)
        display.rcmHooked = true
        refreshCategory(display)
    elseif refresh then
        refreshCategory(display)
    end
end

local snapshotMeta = {
    __index = { GetCooldownID = function(self) return self.cooldownID end },
}
local function snapshot(items)
    local result = {}
    for _, item in ipairs(items) do
        result[#result + 1] = setmetatable({
            trackerID = item.trackerID,
            cooldownID = not item.trackerID and item:GetCooldownID() or nil,
        }, snapshotMeta)
    end
    return result
end

local function captureNativeDrag(_, item)
    if nativeDrag and nativeDrag.active then return end
    nativeDrag = nil
    if item.trackerID or not Trackers:IsEnabled() then return end
    local group = groupForCategory(item:GetCategory())
    local lists = {}
    for _, key in pairs(categories) do lists[key] = snapshot(orderedFor(key)) end
    nativeDrag = { cooldownID = item:GetCooldownID(), group = group, lists = lists, active = true }
    -- Let Blizzard's category receive mouse input beneath the custom icons.
    setCustomInput(false)
end

local function captureNativeTarget()
    if not nativeDrag or not nativeDrag.active then return end
    local x, y = GetCursorPosition()
    local scale = settings:GetEffectiveScale()
    local display, target, offset = findTarget(x / scale, y / scale)
    nativeDrag.targetGroup = display and groupForCategory(display:GetCategoryObject():GetCategory())
    if target then
        nativeDrag.targetTrackerID = target.trackerID
        nativeDrag.targetCooldownID = not target.trackerID and target:GetCooldownID() or nil
        nativeDrag.offset = offset
        showMarker(target, offset)
        settings.ReorderMarker:Hide()
    else
        hideMarker()
    end
end

local function saveNativeDrop()
    local record = nativeDrag
    nativeDrag = nil
    setCustomInput(true)
    hideMarker()
    if not record or not record.targetGroup or InCombatLockdown() or not Trackers:IsEnabled() then return end
    if record.targetCooldownID == record.cooldownID then return end
    local found = false
    for display in settings.categoryPool:EnumerateActive() do
        if groupForCategory(display:GetCategoryObject():GetCategory()) == record.targetGroup then
            for item in display.itemPool:EnumerateActive() do
                if not item:IsEmptyCategory() and item:GetCooldownID() == record.cooldownID then found = true; break end
            end
        end
    end
    if not found then return end
    local oldItems = record.group and record.lists[record.group] or {}
    local items = record.targetGroup == record.group and oldItems or record.lists[record.targetGroup]
    local source = not record.group and setmetatable({ cooldownID = record.cooldownID }, snapshotMeta) or nil
    for index, item in ipairs(oldItems) do
        if item.cooldownID == record.cooldownID then source = table.remove(oldItems, index); break end
    end
    if not source then return end
    local position = #items + 1
    for index, item in ipairs(items) do
        if record.targetTrackerID and item.trackerID == record.targetTrackerID
            or record.targetCooldownID and item.cooldownID == record.targetCooldownID then
            position = index + record.offset
            break
        end
    end
    table.insert(items, position, source)
    saveOrder(items, oldItems, record.targetGroup, record.group)
end

function Trackers:InstallSettingsIntegration()
    if settings or not CooldownViewerSettings then return end
    local frame = CooldownViewerSettings
    if not frame.categoryPool or not frame.AddCategory then
        Printer:Print("Unable to integrate custom trackers with this version of Blizzard's Cooldown Manager menu.")
        return
    end
    settings = frame
    categories = {
        [Enum.CooldownViewerCategory.Essential] = "Essential",
        [Enum.CooldownViewerCategory.Utility] = "Utility",
        [Enum.CooldownViewerCategory.TrackedBuff] = "BuffIcon",
    }
    input = CreateFrame("Frame", nil, settings)
    input:SetScript("OnEvent", function(_, _, button)
        if not drag then return end
        if button == drag.eatNextMouseUp then drag.eatNextMouseUp = nil; return end
        if button == "LeftButton" then updateTarget(); Trackers:FinishSettingsOrderChange()
        elseif button == "RightButton" then Trackers:CancelSettingsOrderChange() end
    end)
    marker = CreateFrame("Frame", nil, settings)
    marker:SetSize(8, 52)
    marker:SetFrameLevel(settings:GetFrameLevel() + 20)
    local texture = marker:CreateTexture(nil, "ARTWORK")
    texture:SetAllPoints()
    texture:SetAtlas("CDM-vertical")
    marker:Hide()
    dragIcon = CreateFrame("Frame", nil, settings)
    dragIcon:SetFrameStrata("TOOLTIP")
    dragIcon:EnableMouse(false)
    dragIcon.Icon = dragIcon:CreateTexture(nil, "ARTWORK")
    dragIcon.Icon:SetAllPoints()
    dragIcon:Hide()
    hooksecurefunc(settings, "AddCategory", function(self) hookCategory(self.previousCategory) end)
    hooksecurefunc(settings, "ClearDisplayCategories", function()
        Trackers:CancelSettingsOrderChange()
        for _, item in ipairs(menuItems) do item:Hide() end
    end)
    EventRegistry:RegisterCallback("CooldownViewerSettings.BeginOrderChange", captureNativeDrag, Trackers)
    hooksecurefunc(settings, "UpdateReorderMarker", captureNativeTarget)
    hooksecurefunc(settings, "EndOrderChange", saveNativeDrop)
    hooksecurefunc(settings, "CancelOrderChange", function()
        if nativeDrag then nativeDrag.active = false end
        setCustomInput(true)
        hideMarker()
    end)
    settings:HookScript("OnHide", function()
        Trackers:CancelSettingsOrderChange()
        nativeDrag = nil
        setCustomInput(true)
        hideMarker()
    end)
    self:RefreshSettingsLayout()
end

function Trackers:OnSettingsAddonLoaded(_, name)
    if name == "Blizzard_CooldownViewer" then self:InstallSettingsIntegration() end
end

function Trackers:RefreshSettingsLayout()
    if InCombatLockdown() then
        if settings and settings:IsShown() then settingsRefreshPending = true end
        return
    end
    settingsRefreshPending = false
    if settings and settings:IsShown() then
        self:CancelSettingsOrderChange()
        for display in settings.categoryPool:EnumerateActive() do hookCategory(display, true) end
    end
end

function Trackers:OnSettingsCombatEnded()
    if settingsRefreshPending then self:RefreshSettingsLayout() end
end
