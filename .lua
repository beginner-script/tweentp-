local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local mouse = player:GetMouse()

local originPosition = humanoidRootPart.CFrame
local targetPosition = nil
local isMoving = false
local isPaused = false
local repeatMovement = false
local positionSelectEnabled = false

local tweenDuration = 2 -- 기본 속도(초)
local tweenInfo = TweenInfo.new(tweenDuration, Enum.EasingStyle.Linear)

-- GUI 만들기 (버튼 3개 + 속도 입력)
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGui.Name = "MoveControlGui"

local function createButton(name, text, pos)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(0, 120, 0, 40)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Text = text
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 18
    btn.Parent = screenGui
    return btn
end

local function createTextbox(name, placeholder, pos)
    local box = Instance.new("TextBox")
    box.Name = name
    box.Size = UDim2.new(0, 120, 0, 40)
    box.Position = pos
    box.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    box.TextColor3 = Color3.new(1,1,1)
    box.PlaceholderText = placeholder
    box.Text = tostring(tweenDuration)
    box.Font = Enum.Font.SourceSansBold
    box.TextSize = 18
    box.ClearTextOnFocus = false
    box.Parent = screenGui
    return box
end

-- 버튼 위치 오른쪽으로 120px 이동 (기존 20 → 140)
local btnReset = createButton("ResetButton", "위치 리셋", UDim2.new(0, 140, 0, 20))
local btnToggle = createButton("ToggleButton", "정지", UDim2.new(0, 140, 0, 70))
local btnSelect = createButton("SelectButton", "위치 지정 OFF", UDim2.new(0, 140, 0, 120))

-- 속도 입력 박스 (버튼 아래)
local speedInput = createTextbox("SpeedInput", "속도(초)", UDim2.new(0, 140, 0, 170))

-- 위치 리셋 버튼 클릭
btnReset.MouseButton1Click:Connect(function()
    originPosition = humanoidRootPart.CFrame
    print("원래 위치를 현재 위치로 리셋했습니다.")
end)

-- 정지/계속 토글
btnToggle.MouseButton1Click:Connect(function()
    isPaused = not isPaused
    btnToggle.Text = isPaused and "계속" or "정지"
    if not isPaused and targetPosition then
        repeatMovement = true
        coroutine.wrap(function()
            while repeatMovement and targetPosition and not isPaused do
                isMoving = true
                local tweenTo = TweenService:Create(humanoidRootPart, tweenInfo, {CFrame = targetPosition})
                tweenTo:Play()
                tweenTo.Completed:Wait()

                if isPaused then break end

                local tweenBack = TweenService:Create(humanoidRootPart, tweenInfo, {CFrame = originPosition})
                tweenBack:Play()
                tweenBack.Completed:Wait()

                if isPaused then break end
            end
            isMoving = false
        end)()
    elseif isPaused then
        repeatMovement = false
        isMoving = false
    end
end)

-- 위치 지정 모드 토글
btnSelect.MouseButton1Click:Connect(function()
    positionSelectEnabled = not positionSelectEnabled
    btnSelect.Text = positionSelectEnabled and "위치 지정 ON" or "위치 지정 OFF"
    if positionSelectEnabled then
        print("위치 지정 모드 ON")
    else
        print("위치 지정 모드 OFF")
    end
end)

-- 마우스 클릭으로 위치 지정
mouse.Button1Down:Connect(function()
    if not positionSelectEnabled then return end
    if isMoving then return end

    local target = mouse.Hit
    if target then
        targetPosition = target + Vector3.new(0, 3, 0)
        print("이동 목표 위치 설정:", targetPosition)

        if not isPaused then
            repeatMovement = true
            coroutine.wrap(function()
                while repeatMovement and targetPosition and not isPaused do
                    isMoving = true
                    local tweenTo = TweenService:Create(humanoidRootPart, tweenInfo, {CFrame = targetPosition})
                    tweenTo:Play()
                    tweenTo.Completed:Wait()

                    if isPaused then break end

                    local tweenBack = TweenService:Create(humanoidRootPart, tweenInfo, {CFrame = originPosition})
                    tweenBack:Play()
                    tweenBack.Completed:Wait()

                    if isPaused then break end
                end
                isMoving = false
            end)()
        end
    end
end)

-- 속도 입력 변경시 처리
speedInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        local val = tonumber(speedInput.Text)
        if val and val > 0 then
            tweenDuration = val
            tweenInfo = TweenInfo.new(tweenDuration, Enum.EasingStyle.Linear)
            print("이동 속도 설정됨:", tweenDuration, "초")
        else
            print("유효한 숫자를 입력하세요 (0보다 커야함).")
            speedInput.Text = tostring(tweenDuration)
        end
    end
end)
