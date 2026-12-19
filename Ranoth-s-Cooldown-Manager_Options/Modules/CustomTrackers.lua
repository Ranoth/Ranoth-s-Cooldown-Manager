local RanothsCooldownManager = LibStub("AceAddon-3.0"):GetAddon("Ranoth-s-Cooldown-Manager")
local Addon = RanothsCooldownManager
local Trackers = Addon:GetModule("CustomTrackers")
local Options = Addon:GetModule("Options")
local SLOTS, GROUPS = Trackers.SLOTS, Trackers.GROUPS
local draft = { spellID = "", itemID = "", kind = "cooldown", slot = 6, group = "Utility" }

function Trackers:GetOptions()
    local args = {
        description = { type = "description", order = 1,
            name = "Track spell cooldowns, equipped items, bag items, or toys by item ID. Empty equipment slots and uncollected toys hide their icons; equipped items without an on-use effect are hidden by default. Bag items stay visible and desaturated with a count of 0 when depleted. Custom buff tracking is not supported. Enabled custom icons also appear among Blizzard's icons in its Cooldown Manager menu. Drag native or custom icons to position or move between visible viewers. Native moves use Blizzard's own drag handling, allowed categories, and layout saving; combined ordering and custom placement save per specialization in the RCM profile, not Blizzard's Undo. Custom tracker group assignments remain shared. Right-click assignments remain available. Placement changes through RCM are unavailable during combat. Position is a slot in the combined icon group. Custom icons follow the group's native icon scale, spacing, and row limit; RCM compact spacing only applies when Compact icons is enabled. Extra row space stays reserved while trackers are enabled to avoid combat overlap." },
        spellID = { type = "input", name = "Spell ID", order = 2,
            hidden = function() return draft.kind ~= "cooldown" end,
            get = function() return draft.spellID end, set = function(_, value) draft.spellID = value end },
        itemID = { type = "input", name = "Item ID", order = 2,
            desc = "Enter the item ID of a bag item or toy. Uses the item cooldown, not the associated spell's cooldown.",
            hidden = function() return draft.kind ~= "item" and draft.kind ~= "toy" end,
            get = function() return draft.itemID end, set = function(_, value) draft.itemID = value end },
        slot = { type = "select", name = "Equipment slot", order = 2, values = SLOTS,
            hidden = function() return draft.kind ~= "slot" end,
            get = function() return draft.slot end, set = function(_, value) draft.slot = value end },
        kind = { type = "select", name = "Track", order = 1.5,
            values = { slot = "Equipped item cooldown", cooldown = "Spell cooldown", item = "Bag item cooldown", toy = "Toy cooldown" },
            get = function() return draft.kind end, set = function(_, value) draft.kind = value end },
        group = { type = "select", name = "Group", order = 4, values = GROUPS,
            get = function() return draft.group end, set = function(_, value) draft.group = value end },
        add = { type = "execute", name = "Add tracker", order = 5,
            func = function()
                self:Add(draft.kind == "slot" and draft.slot
                    or (draft.kind == "item" or draft.kind == "toy") and draft.itemID or draft.spellID,
                    draft.kind, draft.group)
            end },
    }
    for id, entry in pairs(self.db.profile.entries) do
        local name = self:GetEntryName(entry)
        local function set(field, value)
            if field == "position" then
                self:SetPlacement(id, value)
            elseif field == "group" then
                self:SetEntryGroup(id, value)
            else
                entry[field] = value
            end
            self:Refresh()
            Options:Refresh()
        end
        args["tracker" .. id] = { type = "group", name = name, order = 10 + id,
            args = {
                hideUnavailable = { type = "toggle", name = "Hide unavailable ability", order = 1.5,
                    hidden = entry.kind ~= "cooldown",
                    desc = "Hide unless the ability is known or in your player or current pet spellbook. Checked outside combat; the last result is kept during combat.",
                    get = function() return entry.hideUnavailable ~= false end,
                    set = function(_, value) set("hideUnavailable", value) end },
                hideWithoutUse = { type = "toggle", name = "Hide items without an on-use effect", order = 1.6,
                    hidden = entry.kind ~= "slot",
                    desc = "Hide this tracker when the equipped item has no on-use effect. Empty slots are always hidden.",
                    get = function() return entry.hideWithoutUse ~= false end,
                    set = function(_, value) set("hideWithoutUse", value) end },
                enabled = { type = "toggle", name = "Enabled", order = 1,
                    get = function() return entry.enabled end, set = function(_, value) set("enabled", value) end },
                group = { type = "select", name = "Group", order = 2, values = GROUPS,
                    get = function() return entry.group end, set = function(_, value) set("group", value) end },
                position = { type = "range", name = "Position", order = 3, min = 1, max = 100, step = 1,
                    desc = "Slot in the combined icon group. A spec without saved positions starts with the existing shared positions and Blizzard's native order. Positions past the last icon append in ascending order; ties use tracker creation order. Arranging icons in Blizzard's menu instead preserves their position relative to native icons, even when abilities are unavailable.",
                    get = function() return self:GetPlacement(id).position end, set = function(_, value) set("position", value) end },
                remove = { type = "execute", name = "Remove tracker", order = 4, confirm = true,
                    func = function()
                        self.db.profile.entries[id] = nil
                        for _, order in pairs(self.db.profile.specOrders or {}) do
                            if order.placements then order.placements[id] = nil end
                        end
                        self:Refresh()
                        Options:Refresh()
                    end },
            } }
    end
    return { type = "group", name = "Custom trackers", args = args }
end
