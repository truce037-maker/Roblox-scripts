local Truce = loadstring(game:HttpGet('https://sirius.menu/truce'))()

local Window = Truce:CreateWindow({
   Name = "Truce Script Hub",
   LoadingTitle = "Initializing Truce Admin...",
   LoadingSubtitle = "by Gaji",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "TruceSettings"
   }
})

-- VARIABLES PARA SA TRUCE AIMBOT
local AimbotEnabled = false
local TeamCheck = true
local AimPart = "Head" 
local Sensitivity = 0.05 --
local FOVEnabled = true
local FOVRadius = 150

-- FOV CIRCLE SETTINGS (Para sa Visuals)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Color = Color3.fromRGB(0, 255, 255) -- 
FOVCircle.Filled = false
FOVCircle.Transparency = 0.6

local CombatTab = Window:CreateTab("Truce Combat", 4483362458)
local Section = CombatTab:CreateSection("Aimbot Settings")

local Toggle1 = CombatTab:CreateToggle({
   Name = "Master Aimbot",
   CurrentValue = false,
   Flag = "AimbotToggle", 
   Callback = function(Value)
       AimbotEnabled = Value
   end,
})

local Dropdown = CombatTab:CreateDropdown({
   Name = "Aim Target",
   Options = {"Head", "HumanoidRootPart"},
   CurrentOption = {"Head"},
   MultipleOptions = false,
   Flag = "AimPartDropdown",
   Callback = function(Option)
       AimPart = Option[1]
   end,
})

local Slider = CombatTab:CreateSlider({
   Name = "Aimbot Range (FOV)",
   Range = {50, 800},
   Increment = 10,
   Suffix = "px",
   CurrentValue = 150,
   Flag = "FOVSlider", 
   Callback = function(Value)
       FOVRadius = Value
   end,
})

-- TRUCE AIMBOT LOGIC (MOBILE COMPATIBLE)
local Camera = workspace.CurrentCamera
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local function GetClosestPlayer()
    local Target = nil
    local ShortestDistance = FOVRadius

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild(AimPart) and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            if TeamCheck and v.Team == LocalPlayer.Team then continue end
            
            local ScreenPoint, OnScreen = Camera:WorldToScreenPoint(v.Character[AimPart].Position)
            local MouseDistance = (Vector2.new(ScreenPoint.X, ScreenPoint.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude
            
            if OnScreen and MouseDistance < ShortestDistance then
                Target = v
                ShortestDistance = MouseDistance
            end
        end
    end
    return Target
end

RunService.RenderStepped:Connect(function()
    -- Update FOV Circle Position
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    FOVCircle.Visible = FOVEnabled and AimbotEnabled
    FOVCircle.Radius = FOVRadius

    if AimbotEnabled then
        local Target = GetClosestPlayer()
        if Target then
            -- Smooth CFrame Interpolation (Best for Mobile)
            local TargetPos = Target.Character[AimPart].Position
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, TargetPos), Sensitivity)
        end
    end
end)

local VisualTab = Window:CreateTab("Truce Visuals", 4483362458)
local ButtonESP = VisualTab:CreateButton({
   Name = "Enable Player Chams (ESP)",
   Callback = function()
       for _, v in pairs(Players:GetPlayers()) do
           if v ~= LocalPlayer and v.Character then
               local Highlight = Instance.new("Highlight")
               Highlight.Parent = v.Character
               Highlight.FillColor = Color3.fromRGB(0, 255, 255)
               Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
               Highlight.FillTransparency = 0.5
           end
       end
       Rayfield:Notify({
           Title = "Truce ESP",
           Content = "Player Highlights Enabled!",
           Duration = 3,
           Image = 4483362458,
       })
   end,
})

