--[[
Copyright 2020 Andrii Kotelnyk
Scrap Import is distributed under the terms of the GNU General Public License (Version 3).
As a special exception, the copyright holders of this addon do not give permission to
redistribute and/or modify it.

This addon is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with the addon. If not, see <http://www.gnu.org/licenses/gpl-3.0.txt>.

This file is part of Scrap Import.
--]]

Scrap_Import = LibStub("AceAddon-3.0"):NewAddon("Scrap_Import", "AceConsole-3.0")

local Scrap2Api = Scrap2
local Scrap2Enum = Scrap2.Enum
local AceGUI = LibStub("AceGUI-3.0")
local L = LibStub("AceLocale-3.0"):GetLocale("Scrap_Import")

--- Import item
local function importItem(id)
    if id == nil or Scrap2Api:GetTag(id) == Scrap2Enum.Merchant then
        return false
    end

    return Scrap2Api:SetTag(id, Scrap2Enum.Merchant)
end

local function importWithAsync(id)
    local item = Item:CreateFromItemID(id)
    if item:IsItemEmpty() then
        return
    end

    item:ContinueOnItemLoad(function()
        local _, _, _, _, _, _, _, _, _, _, sellPrice = C_Item.GetItemInfo(id)
        if sellPrice ~= nil then
            importItem(id)
        end
    end)
end

--- Import items
local function import(widget, event, ids)
    for id in ids:gmatch("%d+") do
        importWithAsync(tonumber(id))
    end
    --- Clear
    widget:SetText("")
end

--- Draw import frame
local function showImportFrame()
    local frame = AceGUI:Create("Frame")
    frame:SetTitle("Scrap Import")
    frame:SetStatusText(L["Insert list of IDs into the edit box and press Accept"])
    frame:SetLayout("Fill")

    local editbox = AceGUI:Create("MultiLineEditBox")
    editbox:SetLabel(L["Insert item IDs"])
    editbox:SetCallback("OnEnterPressed", import)
    frame:AddChild(editbox)
end

--- Slash commands
Scrap_Import:RegisterChatCommand("scrap_import", showImportFrame);
