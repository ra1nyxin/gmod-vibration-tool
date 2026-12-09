TOOL.Category = "Construction"
TOOL.Name = "#tool.vibration.name"
TOOL.Command = nil
TOOL.ConfigName = ""
TOOL.ClientConVar["strength"] = "250"
TOOL.ClientConVar["frequency"] = "12"
TOOL.ClientConVar["rotation"] = "60"
TOOL.ClientConVar["vertical"] = "0.5"
TOOL.ClientConVar["fixed"] = "0"
TOOL.Information = { { name = "left" }, { name = "right" } }

if CLIENT then
    language.Add("tool.vibration.name", "震动附加")
    language.Add("tool.vibration.desc", "为物体附加可调节的物理震动")
    language.Add("tool.vibration.left", "附加震动或更新参数")
    language.Add("tool.vibration.right", "移除震动")
end

local function eligible(ent)
    return IsValid(ent) and not ent:IsWorld() and not ent:IsPlayer()
end

function TOOL:LeftClick(trace)
    local ent = trace.Entity
    if not eligible(ent) then return false end
    if CLIENT then return true end
    if not VibrationTool.CanVibrate(ent) then
        self:GetOwner():ChatPrint("震动附加：此实体没有支持的物理或移动接口。")
        return false
    end

    local settings = {
        strength = self:GetClientNumber("strength"),
        frequency = self:GetClientNumber("frequency"),
        rotation = self:GetClientNumber("rotation"),
        vertical = self:GetClientNumber("vertical"),
        fixed = self:GetClientNumber("fixed") == 1
    }
    local previous = VibrationTool.GetSettings(ent)
    local current = VibrationTool.Apply(ent, settings)
    undo.Create("Vibration")
        undo.AddFunction(function(_, target, old, applied)
            if IsValid(target) and VibrationTool.IsCurrent(target, applied) then
                if old then VibrationTool.Apply(target, old) else VibrationTool.Remove(target) end
            end
        end, ent, previous, current)
        undo.SetPlayer(self:GetOwner())
    undo.Finish("震动附加")
    return true
end

function TOOL:RightClick(trace)
    if not eligible(trace.Entity) then return false end
    if CLIENT then return true end
    return VibrationTool.Remove(trace.Entity)
end

function TOOL.BuildCPanel(panel)
    panel:Help("左键附加或更新，右键移除。物理枪抓起会解除位置固定。")
    panel:CheckBox("固定震动（自动解冻）", "vibration_fixed")
    panel:NumSlider("震动强度", "vibration_strength", 0, 10000, 0)
    panel:NumSlider("频率 (次/秒)", "vibration_frequency", 1, 100, 0)
    panel:NumSlider("旋转强度", "vibration_rotation", 0, 3000, 0)
    panel:NumSlider("垂直方向比例", "vibration_vertical", 0, 10, 2)
end
