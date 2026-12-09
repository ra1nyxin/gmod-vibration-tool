VibrationTool = VibrationTool or {}
local active = {}
local modifier = "vibration_tool"

local function number(value, default, minimum, maximum)
    value = tonumber(value)
    if not value or value ~= value then value = default end
    return math.Clamp(value, minimum, maximum)
end

local function sanitize(data)
    data = istable(data) and data or {}
    return {
        strength = number(data.strength, 250, 0, 2000),
        frequency = number(data.frequency, 12, 1, 30),
        rotation = number(data.rotation, 60, 0, 500),
        vertical = number(data.vertical, 0.5, 0, 2)
    }
end

function VibrationTool.CanVibrate(ent)
    if not IsValid(ent) or ent:IsWorld() or ent:IsPlayer() then return false end
    if ent:GetPhysicsObjectCount() > 0 and IsValid(ent:GetPhysicsObjectNum(0)) then return true end
    return ent:IsNPC() or ent:IsNextBot()
end

function VibrationTool.GetSettings(ent)
    local state = active[ent]
    return state and table.Copy(state.settings) or nil
end

function VibrationTool.IsCurrent(ent, state)
    return active[ent] == state
end

function VibrationTool.Apply(ent, data)
    if not VibrationTool.CanVibrate(ent) then return nil end
    local settings = sanitize(data)
    local state = { settings = settings, nextTick = 0 }
    active[ent] = state
    duplicator.StoreEntityModifier(ent, modifier, settings)
    return state
end

function VibrationTool.Remove(ent)
    if not active[ent] then return false end
    active[ent] = nil
    duplicator.ClearEntityModifier(ent, modifier)
    return true
end

duplicator.RegisterEntityModifier(modifier, function(ply, ent, data)
    VibrationTool.Apply(ent, data)
end)

hook.Add("EntityRemoved", "VibrationToolCleanup", function(ent)
    active[ent] = nil
end)

hook.Add("Think", "VibrationToolPhysics", function()
    local now = CurTime()
    for ent, state in pairs(active) do
        if not IsValid(ent) then
            active[ent] = nil
        elseif now >= state.nextTick then
            local s = state.settings
            local interval = 1 / s.frequency
            state.nextTick = now + interval
            local direction = Vector(math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-1, 1) * s.vertical)
            local count = ent:GetPhysicsObjectCount()
            local hasPhysics = count > 0 and IsValid(ent:GetPhysicsObjectNum(0))
            if hasPhysics then
                for i = 0, count - 1 do
                    local phys = ent:GetPhysicsObjectNum(i)
                    if IsValid(phys) and phys:IsMotionEnabled() then
                        phys:Wake()
                        phys:ApplyForceCenter(direction * (phys:GetMass() * s.strength * interval))
                        phys:AddAngleVelocity(VectorRand() * (s.rotation * interval))
                    end
                end
            elseif ent:IsNextBot() and ent.loco then
                ent.loco:SetVelocity(ent.loco:GetVelocity() + direction * (s.strength * interval))
            elseif ent:IsNPC() then
                ent:SetVelocity(direction * (s.strength * interval))
            end
        end
    end
end)
