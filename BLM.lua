---@module 'types'

local Shared = require("shared");
local CommonSets = require("common_sets");
local Tracking = require("tracking");
local events = require("events").profile;
local ui = require("ui");
local SetBuilder = require("setbuilder")
local JSE = CommonSets.JSE.BLM;

---@type LAC.Profile
local profile = {
    Sets = T {},
    Packer = T {},
};
local sets = profile.Sets;
CommonSets.applyCommonMagicSets(sets);

sets.AutoRefresh_Priority = T {
    Body = { JSE.RelicPlus1.Body },
};

sets.Resting = T {
    Main = Shared.getElementalStaff:bind1("Dark"),
    Head = "Hydra Beret",
    Neck = "Beak Necklace +1",
    Body = "Errant Hpl.",
    Waist = "Qiqirn Sash +1",
    Legs = "Hydra Brais",
    Ear1 = "Relaxing Earring",
    Ear2 = "Antivenom Earring",
};

sets.Precast = T {
    Ear1 = "Loquac. Earring",
    Feet = "Rostrum Pumps",
};

-- This set is the base set overridden by other more specialized sets
-- This should mainly include the following:
-- Haste (reduce cooldown timers)
-- Conserve MP
-- Spell Interruption rate
sets.Midcast = T {
    Head = "Nashira Turban",
    Body = "Igqira Weskit",
    Hands = "Nashira Gages",
    Waist = "Swift Belt",
    Legs = "Nashira Seraweels",
    Feet = JSE.Relic.Feet,
};

-- This set should be considered the default set.
sets.MagicAttack_Priority = T {
    Ammo = { "Phtm. Tathlum" },
    Head = { JSE.ArtifactPlus1.Head, JSE.RelicPlus1.Head },
    Neck = { "Philomath Stole" },
    Ear1 = { "Moldavite Earring" },
    Ear2 = { "Morion Earring" },
    Body = { "Igqira weskit", "Black Cotehardie" },
    Hands = { "Zenith Mitts", "Wizard's gloves" },
    Ring1 = { "Snow Ring", "Kshama Ring No.5" },
    Ring2 = { "Snow Ring", "Windurstian Ring" },
    Back = { "Red Cape +1" },
    Waist = { "Sorcerer's Belt", "Penitent's Rope" },
    Legs = { "Errant slops", JSE.Artifact.Legs, "Seer's Slacks +1" },
    Feet = { "Rostrum Pumps", JSE.Artifact.Feet },
};

-- Equipped when we find and equip an elemental staff.
sets.StaffStrap = T {
    Sub = "Bugard Strap +1",
};

-- Maximizes -Enmity
sets.MinusEnmity = T {
    Head = JSE.ArtifactPlus1.Head,
    Body = "Hydra Doublet",
    Hands = JSE.RelicPlus1.Hands,
    Waist = "Penitent's Rope",
    Legs = JSE.Relic.Legs,
    Feet = JSE.Artifact.Feet,
};

-- Maximizes INT
sets.MaxInt = T {
    Head = JSE.ArtifactPlus1.Head,
    Neck = "Philomath Stole",
    Ear2 = "Morion Earring",
    Body = "Errant Hpl.",
    Hands = "Mycophile Cuffs", -- Hands af+1 when we get it
    Ring1 = "Snow Ring",
    Ring2 = "Snow Ring",
    Back = "Red Cape +1",
    Waist = JSE.Relic.Waist,
    Legs = "Errant Slops",
    Feet = "Rostrum Pumps",
}

-- Maximizes +Elemental Magic Skill
sets.ElementalMagic = T {
    Head = JSE.RelicPlus1.Head,
    Body = JSE.Relic.Body,
    Hands = JSE.Artifact.Hands,
    Back = "Merciful Cape",
};

-- Maximizes +Enfeebling Magic Skill
sets.EnfeeblingMagic = T {
    Head = JSE.RelicPlus1.Head,
    Body = JSE.Artifact.Body,
    Back = "Altruistic Cape",
    Legs = "Nashira Seraweels",
};

-- Maximizes +Dark Magic Skill
sets.DarkMagic = T {
    Main = Shared.getElementalStaff:bind1("Dark"),
    Hands = JSE.RelicPlus1.Hands,
    Legs = "Wizard's Tonban",
    Back = "Merciful Cape",
};

-- Maximizes +Enhancing Magic Skill
sets.EnhancingMagic = T {
    Back = "Merciful Cape",
};

-- A list of gear that only gets equipped while the magic burst window is open on the target
sets.MagicBurst = T {
    Hands = JSE.RelicPlus1.Hands,
};


-------------------------
-- Spell specific gear
-------------------------

-- Maximizes MND.
sets.MA_Stoneskin = T {
    Main = "Kirin's Pole",
    Sub = "Bugard Strap +1",
    Body = "Errant Hpl.",
    Neck = "Faith Torque",
    Hands = "Savage Gauntlets",
    Waist = "Penitent's Rope",
    Back = "Red Cape +1",
    Legs = "Errant Slops",
    Feet = "Rostrum Pumps",
}

---Specific gear along with functions that return true when they it should be equipped
---Equip happens during midcast
local CONDITIONAL_GEAR = T {
    [T { Legs = "Sorcerer's Tonban" }] = function()
        local action = gData.GetAction()
        local env = gData.GetEnvironment()
        return action.Element == env.DayElement;
    end,

    [T { Ring2 = "Diabolos's Ring" }] = function()
        -- The ring adds -15% mp, which sucks.  So only do this if our mp is already low.
        local me = gData.GetPlayer();
        local mpWithinRange = me.MPP < 85;
        local isDarksday = gData.GetEnvironment().DayElement == "Dark";
        local isDarkMagic = gData.GetAction().Skill == "Dark Magic";
        return isDarksday and isDarkMagic and mpWithinRange;
    end,

    [T { Neck = "Uggalepih Pendant" }] = function()
        local action = gData.GetAction();
        local me = gData.GetPlayer();

        -- The mp threshold calculation conditions are actually somewhat intricate, but
        -- a straight 50% check covers 99.9% of cases.  Good enough.
        return me.MPP < 50 and action.Skill == "Elemental Magic";
    end,

    [T { Main = "Diabolos's Pole", Sub = "Bugard Strap +1" }] = function()
        local actionName = gData.GetAction().Name;
        if actionName ~= "Drain" and actionName ~= "Aspir" then
            return false;
        end
        local weather = gData.GetEnvironment().Weather;
        return weather == "Dark" or weather == "Dark x2";
    end,

};

-- A list of spells that we should ignore the active set for
-- Instead, these will use the ElementalMagic set.
local FORCED_ELEMENTAL_SPELLS = T {
    "Burn", "Frost", "Choke", "Rasp", "Shock", "Drown",
};

local state = {
    -- Used to handle magic burst switching
    currentSpell = nil,
    currentTargetId = nil,
};

local function onSkillchain(targetId, chainInfo)
    -- This is called when a skillchain appears nearby
    local action = gData.GetAction();
    local target = gData.GetActionTarget();
    if action == nil or target == nil then
        return;
    end
    if target.Id ~= targetId then
        return;
    end

    -- we are currently casting on the target that the skillchain occurred on.
    -- perform emergency gear swap outside of normal midcast callback.
    -- We need to use ForceEquipSet because normal EquipSet is tied to the
    -- LAC managed profile lifecycle. If you call EquipSet outside of a
    -- lifecycle call, it doesn't do anything.
    if chainInfo.Elements:contains(action.Element) then
        gFunc.ForceEquipSet(sets.MagicBurst);
    end
end

profile.OnLoad = function()
    gSettings.AllowAddSet = false;
    events.onProfileLoad();
    events.skillchain:on(onSkillchain);
    events.mainJobChange:on(function(job, lvl)
        gFunc.EvaluateLevels(sets, lvl);
    end);
    gFunc.EvaluateLevels(sets, gData.GetPlayer().MainJobLevel);

    ui.onProfileLoad()
end

profile.OnUnload = function()
    ui.onProfileUnload();
    events.onProfileUnload();
end

profile.HandleCommand = function(args)
    ui.onSlashCommand(args);
end

profile.HandleDefault = function()
    local layers = SetBuilder.new({ replaceUsable = false });
    layers:add(Shared.autoRegen:getSet());
    layers:add(Shared.autoRefresh:getSet(sets.AutoRefresh));

    local player = gData.GetPlayer();
    if (player.Status == "Resting") then
        layers:add(sets.Resting);
    end

    layers:add(Shared.movementSpeed:getSet());

    gFunc.EquipSet(layers:finalize());
end

profile.HandleAbility = function()
end

profile.HandleItem = function()
end

profile.HandlePrecast = function()
    gFunc.EquipSet(SetBuilder.resolveLazy(sets.Precast));
end

profile.HandleMidcast = function()
    local layers = SetBuilder.new();
    local action = gData.GetAction();
    local target = gData.GetActionTarget();
    local me = gData.GetPlayer();

    ---@cast target -?
    ---@cast action -?

    layers:add(sets.Midcast);

    if target.Type ~= "PC" then
        if FORCED_ELEMENTAL_SPELLS:contains(action.Name) then
            layers:add(sets.ElementalMagic);
        elseif action.Skill == "Dark Magic" then
            layers:add(sets.DarkMagic)
        elseif action.Skill == "Elemental Magic" then
            layers:add(sets.MagicAttack)
        elseif action.Skill == "Enfeebling Magic" then
            layers:add(sets.EnfeeblingMagic)
        end
    end

    -- Staff and Obi set.
    local staff = Shared.getElementalStaff();
    if staff ~= nil then
        layers:add(sets.StaffStrap);
    end
    layers:add(T {
        Main = staff,
        Waist = Shared.getElementalObi(),
    });

    -- Sets with complex activation conditions.
    for conditionalSet, condition in pairs(CONDITIONAL_GEAR) do
        if condition() then
            layers:add(conditionalSet)
        end
    end

    -- Sets that only apply to one spell.
    local spellSpecificSet = sets["MA_" .. action.Name];
    if spellSpecificSet ~= nil then
        layers:add(spellSpecificSet);
    end

    -- If a burst window is open, equip that set too.
    local chain = Tracking.getSkillchain(gData.GetActionTarget().Id);
    if chain ~= nil and chain.Elements:contains(action.Element) then
        layers:add(sets.MagicBurst);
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
