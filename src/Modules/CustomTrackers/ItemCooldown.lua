local addon_name = ...
local Addon = LibStub("AceAddon-3.0"):GetAddon(addon_name)
local Trackers = Addon:GetModule("CustomTrackers")
local Internal = Trackers.Internal
local Printer = Addon:GetModule("Printer")
local SLOTS = Trackers.SLOTS
local setIconTexture = Internal.SetIconTexture
local function setItemCooldown(frame, start, duration, enabled, gcd, label, toy)
    if issecretvalue(start) or issecretvalue(duration) or issecretvalue(enabled) or issecretvalue(gcd) then
        if not frame.warnedCooldown then
            Printer:Print("Cooldown data for " .. label .. " is restricted and cannot be displayed.")
            frame.warnedCooldown = true
        end
    elseif start and duration and duration > 0 and (enabled == 1 or enabled == true) and not gcd then
        frame.Cooldown:SetCooldown(start, duration)
        local desaturate = start + duration > GetTime()
        if toy and desaturate then
            local global = C_Spell.GetSpellCooldown(61304)
            if issecretvalue(global) or not global
                or issecretvalue(global.startTime) or issecretvalue(global.duration)
                or global.startTime == nil or global.duration == nil then
                if not frame.warnedToyGCD then
                    Printer:Print("Global cooldown data for " .. label .. " is unavailable; its icon will remain colored.")
                    frame.warnedToyGCD = true
                end
                desaturate = false
            elseif start == global.startTime and duration == global.duration then
                desaturate = false
            end
        end
        frame.Icon:SetDesaturated(desaturate)
    end
end

function Internal.UpdateEquippedCooldown(frame, entry)
    local texture = GetInventoryItemTexture("player", entry.slot)
    setIconTexture(frame, texture)
    local itemID = GetInventoryItemID("player", entry.slot)
    if issecretvalue(itemID) then
        if not frame.warnedEquipment then
            Printer:Print("Equipped item data for " .. SLOTS[entry.slot] .. " is restricted; hiding its tracker.")
            frame.warnedEquipment = true
        end
        return false
    end
    if not itemID then
        frame.requestedItemID = nil
        return false
    end
    if entry.hideWithoutUse ~= false then
        if not C_Item.IsItemDataCachedByID(itemID) then
            if frame.requestedItemID ~= itemID then
                frame.requestedItemID = itemID
                C_Item.RequestLoadItemDataByID(itemID)
            end
            return false
        end
        frame.requestedItemID = nil
        local link = GetInventoryItemLink("player", entry.slot)
        if issecretvalue(link) then
            if not frame.warnedEquipment then
                Printer:Print("Equipped item data for " .. SLOTS[entry.slot] .. " is restricted; hiding its tracker.")
                frame.warnedEquipment = true
            end
            return false
        end
        local _, spellID = C_Item.GetItemSpell(link or itemID)
        if issecretvalue(spellID) then
            if not frame.warnedEquipment then
                Printer:Print("On-use data for " .. SLOTS[entry.slot] .. " is restricted; hiding its tracker.")
                frame.warnedEquipment = true
            end
            return false
        end
        if not spellID then return false end
    else
        frame.requestedItemID = nil
    end
    local start, duration, enabled, gcd = GetInventoryItemCooldown("player", entry.slot)
    setItemCooldown(frame, start, duration, enabled, gcd, SLOTS[entry.slot])
    return true
end

local function updateItem(frame, entry, toy)
    setIconTexture(frame, C_Item.GetItemIconByID(entry.itemID) or 134400)
    local _, spellID = C_Item.GetItemSpell(entry.itemID)
    frame.spellID = spellID
    if not C_Item.IsItemDataCachedByID(entry.itemID) and frame.requestedItemID ~= entry.itemID then
        frame.requestedItemID = entry.itemID
        C_Item.RequestLoadItemDataByID(entry.itemID)
    end
    if toy then
        local info = C_Spell.GetItemCooldown(entry.itemID)
        if issecretvalue(info) then
            setItemCooldown(frame, info, nil, nil, false, "toy " .. entry.itemID)
        elseif info then
            setItemCooldown(frame, info.startTime, info.duration, info.isEnabled, false, "toy " .. entry.itemID, true)
        end
    else
        local start, duration, enabled = C_Item.GetItemCooldown(entry.itemID)
        setItemCooldown(frame, start, duration, enabled, false, "item " .. entry.itemID)
    end
end

function Internal.UpdateBagCooldown(frame, entry)
    updateItem(frame, entry)
    local quantity = C_Item.GetItemCount(entry.itemID, false, false, false, false)
    frame.Applications.Applications:SetText(quantity)
    if not issecretvalue(quantity) and quantity == 0 then frame.Icon:SetDesaturated(true) end
end

function Internal.UpdateToyCooldown(frame, entry)
    local owned = PlayerHasToy(entry.itemID)
    if issecretvalue(owned) then
        if not frame.warnedToyOwnership then
            Printer:Print("Ownership of toy " .. entry.itemID .. " is restricted; hiding its tracker.")
            frame.warnedToyOwnership = true
        end
        return false
    end
    if not owned then return false end
    updateItem(frame, entry, true)
    return true
end
