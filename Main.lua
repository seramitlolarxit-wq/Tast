local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Создание кнопки-звездочки, которая не пропадает
local OpenToggle = Instance.new("TextButton", ScreenGui)
OpenToggle.Size = UDim2.new(0, 45, 0, 45)
OpenToggle.Position = UDim2.new(0, 15, 0, 15)
OpenToggle.Text = "⭐"
OpenToggle.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
OpenToggle.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", OpenToggle).CornerRadius = UDim.new(1, 0)

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 400, 0, 450)
Main.Position = UDim2.new(0.5, -200, 0.5, -225)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
Main.Visible = false
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
Main.Active = true
Main.Draggable = true

OpenToggle.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

-- Кнопка закрытия (сворачивает меню, не удаляет)
local CloseBtn = Instance.new("TextButton", Main)
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(220, 60, 60)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

local Scrolling = Instance.new("ScrollingFrame", Main)
Scrolling.Size = UDim2.new(1, -10, 1, -40)
Scrolling.Position = UDim2.new(0, 5, 0, 35)
Scrolling.BackgroundTransparency = 1
Instance.new("UIListLayout", Scrolling).Padding = UDim.new(0, 5)

-- ФУНКЦИИ MM2 (KILLAURA + SELECT KILL)
local KillAuraActive = false
local TargetPlayer = nil

local function CreateBtn(text, func)
    local b = Instance.new("TextButton", Scrolling)
    b.Size = UDim2.new(1, 0, 0, 35)
    b.Text = text
    b.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    b.TextColor3 = Color3.new(1,1,1)
    b.MouseButton1Click:Connect(func)
    return b
end

CreateBtn("Включить KillAura (Убивает всех)", function()
    KillAuraActive = not KillAuraActive
    task.spawn(function()
        while KillAuraActive do
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= game.Players.LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local args = { [1] = p.Character.HumanoidRootPart }
                    workspace.KnifeLocal.RemoteEvent:FireServer(unpack(args))
                end
            end
            task.wait(0.1)
        end
    end)
end)

CreateBtn("Выбрать цель для убийства", function()
    local plrs = game.Players:GetPlayers()
    TargetPlayer = plrs[math.random(1, #plrs)]
    print("Цель выбрана: " .. TargetPlayer.Name)
end)

CreateBtn("Убить выбранную цель", function()
    if TargetPlayer and TargetPlayer.Character then
        local args = { [1] = TargetPlayer.Character.HumanoidRootPart }
        workspace.KnifeLocal.RemoteEvent:FireServer(unpack(args))
    end
end)

-- АИМБОТ
local AimbotActive = false
CreateBtn("Аимбот (ВКЛ/ВЫКЛ)", function()
    AimbotActive = not AimbotActive
end)

game:GetService("RunService").RenderStepped:Connect(function()
    if AimbotActive then
        local target = nil
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= game.Players.LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                target = p.Character.Head
            end
        end
        if target then
            workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, target.Position)
        end
    end
end)

-- Лаг и прочее (восстановление всего)
CreateBtn("Лаг сервера/игрока", function()
    -- Базовая функция лага, как ты просил
    workspace.ItemSpawn:InvokeServer("Lag", workspace.CurrentCamera.CFrame, 9e9, nil, true)
end)

-- Спид и Джамп
local SpeedBox = Instance.new("TextBox", Scrolling)
SpeedBox.PlaceholderText = "Введите скорость и нажми Enter"
SpeedBox.Size = UDim2.new(1, 0, 0, 35)
SpeedBox.FocusLost:Connect(function(enter) if enter then game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = tonumber(SpeedBox.Text) end end)
