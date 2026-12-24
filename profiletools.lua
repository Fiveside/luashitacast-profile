local events = require("events").profile;

---Wrapps a job specific profiles with hooks common to all jobs/
---@param jobSpecificProfile LAC.Profile
---@param options any
---@return LAC.Profile
local function createProfile(jobSpecificProfile, options)
    ---@type LAC.Profile
    local profile = {
        Sets = jobSpecificProfile.Sets,
        Packer = jobSpecificProfile.Packer,
    };

    profile.OnLoad = function()
        events.onProfileLoad();
        events.mainJobChange:on(function(job, lvl)
            gFunc.EvaluateLevels(jobSpecificProfile.Sets, lvl);
        end);
        jobSpecificProfile.OnLoad();
    end

    profile.OnUnload = function()
        jobSpecificProfile.OnUnload();
        events.onProfileUnload();
    end

    profile.HandleCommand = function(args)
        jobSpecificProfile.HandleCommand(args)
    end

    profile.HandleAbility = jobSpecificProfile.HandleAbility;
    profile.HandleDefault = jobSpecificProfile.HandleDefault;
    profile.HandleItem = jobSpecificProfile.HandleItem;
    profile.HandleMidcast = jobSpecificProfile.HandleMidcast;
    profile.HandlePrecast = jobSpecificProfile.HandlePrecast;
    profile.HandlePreshot = jobSpecificProfile.HandlePreshot;
    profile.HandleMidshot = jobSpecificProfile.HandleMidcast;
    profile.HandleWeaponskill = jobSpecificProfile.HandleWeaponskill;

    return profile;
end

return {
    createProfile = createProfile,
}
