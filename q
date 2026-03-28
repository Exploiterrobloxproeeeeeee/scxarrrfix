local Workspace = game:GetService("Workspace")
local itemsFolder = Workspace:WaitForChild("Items")

-- Configuration
local MODEL_ID = "rbxassetid://105457847601703" 
local MODEL_NAME = "CustomModelAsset"
local TARGET_MODEL_NAME = "SCAR-H"
local ATTACH_TARGET_NAME = "Lower" 
local MODEL_SCALE = 0.745
local MODEL_OFFSET = CFrame.new(0, -0.3586, 0.01) * CFrame.Angles(0, math.rad(0), 186.94)

-- Theme Colors (Only for M82 Barrett parts)
local LIGHT_BLUE = Color3.fromRGB(35, 35, 35)
local BOLT_COLOR = Color3.fromRGB(35, 35, 35)

-- Helper: Strips SurfaceAppearance textures (Only called on M82 parts)
local function stripTextures(part)
    for _, child in pairs(part:GetChildren()) do
        if child:IsA("SurfaceAppearance") then
            child.ColorMap = ""; child.MetalnessMap = ""; child.NormalMap = ""; child.RoughnessMap = ""
            child.AlphaMode = Enum.AlphaMode.Overlay
        end
    end
end

-- Helper: Sets styling for M82 parts
local function applyPartStyle(part, color, material)
    part.Color = color
    part.Material = material
    part.Transparency = 0
    part.LocalTransparencyModifier = 0
    stripTextures(part)
end

-- Helper: Welds parts
local function weldModelInternally(model)
    local parts = {}
    for _, v in pairs(model:GetDescendants()) do if v:IsA("BasePart") then table.insert(parts, v) end end
    if #parts > 1 then
        local root = model.PrimaryPart or parts[1]
        for _, part in pairs(parts) do
            if part ~= root then
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = root; weld.Part1 = part; weld.Parent = root
            end
        end
        return root
    end
    return model:IsA("BasePart") and model or model:FindFirstChildWhichIsA("BasePart", true)
end

local function processPythonModel(mainModel)
    task.wait(1.5)
    local targetPart = mainModel:FindFirstChild(ATTACH_TARGET_NAME, true)
    
    if targetPart and targetPart:IsA("BasePart") then
        targetPart.CanCollide = true
        
        -- 1. Process M82 Internal Parts
        local partsFolder = mainModel:FindFirstChild("Parts")
        if partsFolder then
            for _, part in pairs(partsFolder:GetDescendants()) do
                if part:IsA("BasePart") then
                    
                    -- Handle Lens Decals (ScopeLens and EndLens)
                    if part.Name == "ScopeLens" or part.Name == "ScopeRing" or part.Name == "EndLens" then
                        local decal = part:FindFirstChildWhichIsA("Decal")
                        if decal then
                            decal.Texture = "rbxassetid://0"
                        end
                    end

                    if part.Name == "Mag" or part.Name == "ChargeHandle" or part.Name == "Bolt" then
                        applyPartStyle(part, BOLT_COLOR, Enum.Material.Metal)
                    elseif (part.Name == "Bar" or part.Name == "Barrel" or part.Name == "Main" or part.Name == "SightDot" or part.Name:lower():find("bullets")) then
                        part.Transparency = 1
                        part.CanCollide = true
                        if part.Name:lower():find("bullets") then
                            applyPartStyle(part, LIGHT_BLUE, Enum.Material.Neon)
                        end
                    else
                        -- Make other original M82 parts invisible
                        part.Transparency = 1
                        part.CanCollide = false
                    end
                end
            end
        end
        
        -- 2. Custom Model Setup
        local customModel = mainModel:FindFirstChild(MODEL_NAME)
        if not customModel then
            local success, objects = pcall(function() return game:GetObjects(MODEL_ID) end)
            if success and objects and #objects > 0 then
                customModel = objects[1]; customModel.Name = MODEL_NAME
                if customModel:IsA("Model") then customModel:ScaleTo(MODEL_SCALE) end
                
                for _, p in pairs(customModel:GetDescendants()) do
                    if p:IsA("BasePart") then 
                        p.Anchored = false
                        p.CanCollide = false
                        p.Massless = true 
                    end
                end
                
                customModel.Parent = mainModel
                local mainPart = weldModelInternally(customModel)
                if mainPart then
                    customModel:PivotTo(targetPart.CFrame * MODEL_OFFSET)
                    local mainWeld = Instance.new("WeldConstraint")
                    mainWeld.Part0 = mainPart; mainWeld.Part1 = targetPart; mainWeld.Parent = mainPart
                end
            end
        end
    end
end

itemsFolder.ChildAdded:Connect(function(child) if child.Name == TARGET_MODEL_NAME then processPythonModel(child) end end)
for _, child in pairs(itemsFolder:GetChildren()) do if child.Name == TARGET_MODEL_NAME then processPythonModel(child) end end
