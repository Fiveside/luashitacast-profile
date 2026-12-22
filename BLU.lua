local Ui = require("ui");
local Utils = require("util");
local events = require("events").profile;
local Xi = require("xi");
local Magic = require("magic");
local Common = require("common_sets");
local Shared = require("shared");
local SetBuilder = require("setbuilder");

local JSE = Common.JSE;

---@type LAC.Profile
local profile = {
    Sets = {},
    Packer = {},
};
local sets = profile.Sets;

sets.TP_Priority = {
    -- Main = "Kilij",
    -- Sub = "Immortal's Scimitar",
    Ammo = { "Civet Sachet" },
    Head = { "Optical Hat", "Voyager Sallet", "Emperor Hairpin" },
     Neck = "Peacock Amulet",
    Ear1 = { "Morion Earring" },
     Ear2 = "Moldavite Earring",
    Body = { "Assault Jerkin", "Scorpion Harness" },
    Hands = { JSE.BLU.Artifact.Hands, "Savage Gauntlets" },
    Ring1 = "Rajas Ring",
    Ring2 = { "Toreador's Ring", "Kshama Ring No.2" },
    Back = { "Amemet Mantle +1", "Jaguar Mantle" },
    Waist = "Life Belt",
    Legs = JSE.BLU.Artifact.Legs,
    Feet = JSE.BLU.Artifact.Feet,
};

sets.Resting = T {
    Head = "displaced",
    Ear1 = "Relaxing Earring",
    Neck = "Grandiose Chain",
    Body = "Vermillion Cloak",
    Waist = "Qiqirn Sash +1",
    Legs = "Baron's Slops",
};

sets.PhysicalBlueSpell_Prioirty = T {
    Ammo = "Tiphia Sting",
    Ear1 = "Spike Earring",
    Ear2 = { "Ethereal Earring", "Spike Earring" },
    Body = { JSE.BLU.Artifact.Body, "Scorpion Harness" },
    Hands = "Battle Gloves",
    Feet = "Savage Gaiters",
};

sets.MagicalBlueSpell_Priority = T {
    Head = { JSE.BLU.Artifact.Head },
    Ammo = { "Phtm. Tathlum" },
    Body = { JSE.BLU.Artifact.Body },
    Ear1 = { "Moldavite Earring" },
    Ear2 = { "Morion Earring" },
}

-- sets["MA_Bludgeon_Priority"] = physDamageSet:copy(true)
-- sets["MA_Jet Stream_Priority"] = physDamageSet:copy(true)
-- sets["MA_Quad. Continuum_Priority"] = physDamageSet:copy(true)
-- sets["MA_Sickle Slash_Priority"] = physDamageSet:copy(true)
-- sets["MA_Death Scissors_Priority"] = physDamageSet:copy(true)
-- sets["MA_Death Scissors_Priority"] = physDamageSet:copy(true)

local state = {
    combatSet = nil,
};

profile.OnLoad = function()
    -- gSettings.AllowAddSet = true;
    state.combatSet = Utils.SetSelector.new("Combat", "p", profile.Sets);
    state.combatSet:addSet("set1", "Thing1");
    state.combatSet:addSet("set2", "Thing2");
    state.combatSet:addSet("override1", "Override1");

    state.combatSet:use("set1");

    Ui.onProfileLoad({
        selectors = {
            state.combatSet,
        }
    });

    events.onProfileLoad();
    gFunc.EvaluateLevels(sets, gData.GetPlayer().MainJobLevel)
    events.mainJobChange:on(function(job, lvl)
        gFunc.EvaluateLevels(sets, lvl);
    end);
end

profile.OnUnload = function()
    events.onProfileUnload();
    Ui.onProfileUnload();
end

profile.HandleCommand = function(args)
    Ui.onSlashCommand(args);
end

profile.HandleDefault = function()
    local layers = SetBuilder.new({ replaceUsable = false });
    layers:add(Shared.autoRegen:getSet())
    layers:add(Shared.autoRefresh:getSet());

    local target = gData.GetTarget()
    if target ~= nil and target.Id % 2 > 0 then
        state.combatSet:override("override1");
    else
        state.combatSet:override();
    end
    local player = gData.GetPlayer();
    if player.Status == "Resting" then
        layers:add(sets.Resting);
    elseif player.Status == "Engaged" then
        layers:add(sets.TP);
    end

    layers:add(Shared.autoRegain:getSet());
    layers:add(Shared.movementSpeed:getSet());

    gFunc.EquipSet(layers:finalize());
end

profile.HandleAbility = function()
end

profile.HandleItem = function()
end

profile.HandlePrecast = function()
end

---@type BlueMagicType[]
local physicalSpellTypes = T { "Slashing", "Piercing", "Blunt", "Hand-to-Hand" }
profile.HandleMidcast = function()
    local layers = SetBuilder.new();
    local action = gData.GetAction();
    ---@cast action -?

    if action.Skill == "Blue Magic" then
        local spell = Magic.BlueMagic[action.Name];

        if physicalSpellTypes:contains(spell.type) then
            layers:add(sets.PhysicalBlueSpell)
        elseif spell.type == "Ranged" then
            -- TODO
        else
            layers:add(sets.MagicalBlueSpell);
        end
    end

    local setName = "MA_" .. action.Name;
    if sets[setName] ~= nil then
        layers:add(sets[setName]);
    end

    gFunc.EquipSet(layers:finalize());
end

profile.HandlePreshot = function()
end

profile.HandleMidshot = function()
end

profile.HandleWeaponskill = function()
end

return profile;
