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
        strength = number(data.strength, 250, 0, 10000),
        frequency = number(data.frequency, 12, 1, 100),
        rotation = number(data.rotation, 60, 0, 3000),
        vertical = number(data.vertical, 0.5, 0, 10),
        fixed = data.fixed == true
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
    local state = { settings = settings, nextTick = 0, anchors = {} }
    if settings.fixed then
        for i = 0, ent:GetPhysicsObjectCount() - 1 do
            local phys = ent:GetPhysicsObjectNum(i)
            if IsValid(phys) then
                state.anchors[i] = { pos = phys:GetPos(), ang = phys:GetAngles() }
                phys:EnableMotion(true)
                phys:Wake()
            end
        end
    end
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

hook.Add("PhysgunPickup", "VibrationToolUnanchor", function(ply, ent)
    local state = active[ent]
    if state and state.settings.fixed then
        state.settings.fixed = false
        state.anchors = {}
        duplicator.StoreEntityModifier(ent, modifier, state.settings)
    end
end)

hook.Add("Think", "VibrationToolPhysics", function()
    local now = CurTime()
    for ent, state in pairs(active) do
        if not IsValid(ent) then
            active[ent] = nil
        else
            local s = state.settings
            local count = ent:GetPhysicsObjectCount()
            local hasPhysics = count > 0 and IsValid(ent:GetPhysicsObjectNum(0))
            if s.fixed and hasPhysics then
                local phase = now * s.frequency * math.pi * 2
                local amplitude = math.min(s.strength / 250, 2)
                local angular = math.min(s.rotation / 60, 5)
                for i = 0, count - 1 do
                    local phys = ent:GetPhysicsObjectNum(i)
                    local anchor = state.anchors[i]
                    if anchor and IsValid(phys) and phys:IsMotionEnabled() then
                        local offset = Vector(math.sin(phase), math.sin(phase * 0.73), math.sin(phase * 0.91) * math.min(s.vertical, 1)) * amplitude
                        local angles = Angle(
                            anchor.ang.p + math.sin(phase * 0.81) * angular,
                            anchor.ang.y + math.sin(phase * 0.67) * angular,
                            anchor.ang.r + math.sin(phase * 0.93) * angular
                        )
                        phys:Wake()
                        phys:ComputeShadowControl({
                            secondstoarrive = 0.1,
                            pos = anchor.pos + offset,
                            angle = angles,
                            maxangular = 60,
                            maxangulardamp = 1000,
                            maxspeed = 50,
                            maxspeeddamp = 1000,
                            dampfactor = 0.8,
                            teleportdistance = 0,
                            deltatime = engine.TickInterval()
                        })
                    end
                end
            end
            if not (s.fixed and hasPhysics) and now >= state.nextTick then
                local interval = math.max(1 / s.frequency, engine.TickInterval())
                state.nextTick = now + interval
                local direction = Vector(math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-1, 1) * s.vertical)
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
    end
end)
