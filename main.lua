-- RIVALS 모바일 전용 GUI 에임봇 + ESP + 닫기 버튼
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = game.Workspace.CurrentCamera

-- 설정
local aimbotEnabled = false -- 에임봇 초기 상태 (꺼짐)
local espEnabled = false -- ESP 초기 상태 (꺼짐)
local maxDistance = 500 -- 최대 타겟 거리 (스터드)
local damageAmount = 20 -- 매 샷당 데미지
local screenGui = nil -- ScreenGui 참조 저장

-- GUI 생성
local function createGUI()
    screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AimbotESPGUI"
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    screenGui.ResetOnSpawn = false

    -- 에임봇 토글 버튼
    local AimbotButton = Instance.new("TextButton")
    AimbotButton.Size = UDim2.new(0, 150, 0, 50)
    AimbotButton.Position = UDim2.new(0, 10, 0, 10) -- 왼쪽 위
    AimbotButton.Text = "Aimbot: OFF"
    AimbotButton.TextScaled = true
    AimbotButton.BackgroundColor3 = Color3.new(0, 0, 0)
    AimbotButton.TextColor3 = Color3.new(1, 1, 1)
    AimbotButton.Parent = screenGui

    -- ESP 토글 버튼
    local ESPButton = Instance.new("TextButton")
    ESPButton.Size = UDim2.new(0, 150, 0, 50)
    ESPButton.Position = UDim2.new(0, 10, 0, 70) -- 에임봇 버튼 아래
    ESPButton.Text = "ESP: OFF"
    ESPButton.TextScaled = true
    ESPButton.BackgroundColor3 = Color3.new(0, 0, 0)
    ESPButton.TextColor3 = Color3.new(1, 1, 1)
    ESPButton.Parent = screenGui

    -- 닫기 버튼
    local CloseButton = Instance.new("TextButton")
    CloseButton.Size = UDim2.new(0, 150, 0, 50)
    CloseButton.Position = UDim2.new(0, 10, 0, 130) -- ESP 버튼 아래
    CloseButton.Text = "Close GUI"
    CloseButton.TextScaled = true
    CloseButton.BackgroundColor3 = Color3.new(1, 0, 0) -- 빨간색
    CloseButton.TextColor3 = Color3.new(1, 1, 1)
    CloseButton.Parent = screenGui

    -- 에임봇 버튼 이벤트
    AimbotButton.MouseButton1Click:Connect(function()
        aimbotEnabled = not aimbotEnabled
        AimbotButton.Text = "Aimbot: " .. (aimbotEnabled and "ON" or "OFF")
        AimbotButton.BackgroundColor3 = aimbotEnabled and Color3.new(0, 1, 0) or Color3.new(0, 0, 0)
        print("Aimbot " .. (aimbotEnabled and "Enabled" or "Disabled"))
    end)

    -- ESP 버튼 이벤트
    ESPButton.MouseButton1Click:Connect(function()
        espEnabled = not espEnabled
        ESPButton.Text = "ESP: " .. (espEnabled and "ON" or "OFF")
        ESPButton.BackgroundColor3 = espEnabled and Color3.new(0, 1, 0) or Color3.new(0, 0, 0)
        print("ESP " .. (espEnabled and "Enabled" or "Disabled"))
        updateESP()
    end)

    -- 닫기 버튼 이벤트
    CloseButton.MouseButton1Click:Connect(function()
        if screenGui then
            screenGui:Destroy() -- GUI 제거
            screenGui = nil
            print("GUI Closed")
        end
    end)
end

-- 가장 가까운 적 찾기
local function getClosestEnemy()
    local closestEnemy = nil
    local closestDistance = maxDistance
    local localCharacter = LocalPlayer.Character
    if not localCharacter then return nil end
    local localPosition = localCharacter:FindFirstChild("Head") and localCharacter.Head.Position

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") then
            local enemyHead = player.Character:FindFirstChild("Head")
            if enemyHead then
                local distance = (enemyHead.Position - localPosition).Magnitude
                if distance < closestDistance then
                    closestDistance = distance
                    closestEnemy = player.Character
                end
            end
        end
    end
    return closestEnemy
end

-- 카메라를 적 머리로 조준 (에임봇)
local function aimAtTarget(target)
    if not target then return end
    local head = target:FindFirstChild("Head")
    if head then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
    end
end

-- 데미지 강제 적용 (에임봇)
local function applyDamage(target)
    if not target then return end
    local humanoid = target:FindFirstChild("Humanoid")
    if humanoid then
        humanoid:TakeDamage(damageAmount)
        local damageEvent = game.ReplicatedStorage:FindFirstChild("DamageEvent")
        if damageEvent then
            damageEvent:FireServer(target, damageAmount)
        end
    end
end

-- ESP 생성
local function createESP(player)
    if player == LocalPlayer or not player.Character then return end
    local character = player.Character
    local head = character:FindFirstChild("Head")
    if not head then return end

    -- 기존 ESP 제거
    local existingESP = head:FindFirstChild("ESP")
    if existingESP then existingESP:Destroy() end

    if not espEnabled then return end

    -- BillboardGui 생성
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 100, 0, 80)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true

    -- 이름 레이블
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 30)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.new(1, 0, 0)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.SourceSansBold
    nameLabel.Parent = billboard

    -- 체력바
    local healthBar = Instance.new("Frame")
    healthBar.Size = UDim2.new(1, 0, 0, 10)
    healthBar.Position = UDim2.new(0, 0, 0, 35)
    healthBar.BackgroundColor3 = Color3.new(0, 1, 0)
    healthBar.BorderSizePixel = 0
    healthBar.Parent = billboard

    local healthBorder = Instance.new("Frame")
    healthBorder.Size = UDim2.new(1, 0, 0, 10)
    healthBorder.Position = UDim2.new(0, 0, 0, 35)
    healthBorder.BackgroundTransparency = 1
    healthBorder.BorderColor3 = Color3.new(0, 0, 0)
    healthBorder.BorderSizePixel = 2
    healthBorder.Parent = billboard

    billboard.Parent = head

    -- 체력 업데이트
    local humanoid = character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.HealthChanged:Connect(function(health)
            local healthPercent = health / humanoid.MaxHealth
            healthBar.Size = UDim2.new(healthPercent, 0, 0, 10)
            healthBar.BackgroundColor3 = Color3.fromRGB(255 * (1 - healthPercent), 255 * healthPercent, 0)
        end)
    end
end

-- ESP 업데이트
local function updateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character then
            createESP(player)
        end
    end
end

-- 터치 입력 처리 (에임봇)
UserInputService.TouchTapInWorld:Connect(function(touchPos, processed)
    if processed or not aimbotEnabled then return end
    local target = getClosestEnemy()
    if target then
        aimAtTarget(target)
        applyDamage(target)
    end
end)

-- 플레이어 추가/캐릭터 재생성 시 ESP 적용
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        wait(0.5)
        createESP(player)
    end)
end)

-- 주기적 ESP 갱신
RunService.RenderStepped:Connect(function()
    if espEnabled then
        updateESP()
    end
end)

-- 캐릭터 재생성 시 초기화
LocalPlayer.CharacterAdded:Connect(function(character)
    wait(0.5)
end)

-- GUI 초기화
createGUI()
