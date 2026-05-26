local groups = {
    GROUP_LZ_INFANTRY_1,
    GROUP_LZ_INFANTRY_2,
    GROUP_LZ_INFANTRY_3,
    GROUP_LZ_INFANTRY_4
}

for _, groupName in ipairs(groups) do
    if isGroupDead(groupName) then
        respawnGroup(groupName)
    end
end
