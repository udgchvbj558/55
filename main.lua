-- 配置参数
local MaxSendLimit = 10 -- 最大发送次数
local SendCount = 0
local IsRunning = true

-- 窗口拖动变量
local UserInputService = game:GetService("UserInputService")
local dragStart, startPos

-- 基础服务
local Players = game:GetService("Players")
local localPlr = Players.LocalPlayer
local plrGui = localPlr:WaitForChild("PlayerGui")
local StarterGui = game:GetService("StarterGui")

-- 总界面容器
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "灵动岛文字发送器"
ScreenGui.Parent = plrGui

-- 主窗口（可拖动面板）
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 340, 0, 280)
MainFrame.Position = UDim2.new(0.01, 0, 0.35, 0)
MainFrame.BackgroundColor3 = Color3.new(0.06,0.06,0.08)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
local MainRound = Instance.new("UICorner")
MainRound.CornerRadius = UDim.new(0,14)
MainRound.Parent = MainFrame
-- 灵动岛渐变底色
local Gradient = Instance.new("UIGradient")
Gradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.new(0.18,0.12,0.3)),
    ColorSequenceKeypoint.new(1, Color3.new(0.04,0.04,0.06))
}
Gradient.Rotation = 120
Gradient.Parent = MainFrame

-- 顶部拖动栏（灵动岛标题栏，按住拖动窗口）
local DragBar = Instance.new("Frame")
DragBar.Size = UDim2.new(1,0,0,38)
DragBar.BackgroundColor3 = Color3.new(0.22,0.13,0.38)
DragBar.BorderSizePixel = 0
DragBar.Parent = MainFrame
local BarRound = Instance.new("UICorner")
BarRound.CornerRadius = UDim.new(0,14)
BarRound.Parent = DragBar

-- 标题文字
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.85,0,1,0)
Title.Position = UDim2.new(0.06,0,0,0)
Title.BackgroundTransparency = 1
Title.Text = "灵动岛AI发送面板"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.TextColor3 = Color3.new(1,1,1)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = DragBar

-- 次数统计文本
local CountText = Instance.new("TextLabel")
CountText.Size = UDim2.new(0.92,0,0,26)
CountText.Position = UDim2.new(0.04,0,0.16,0)
CountText.BackgroundTransparency = 1
CountText.Text = "已发送：0 / 上限"..MaxSendLimit.."次"
CountText.Font = Enum.Font.Gotham
CountText.TextSize = 13
CountText.TextColor3 = Color3.new(0.75,0.75,0.85)
CountText.Parent = MainFrame

-- 文字输入框
local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.new(0.92,0,0,80)
InputBox.Position = UDim2.new(0.04,0,0.26,0)
InputBox.BackgroundColor3 = Color3.new(0.12,0.12,0.16)
InputBox.TextWrapped = true
InputBox.Text = ""
InputBox.PlaceholderText = "输入要发送的聊天文字"
InputBox.Font = Enum.Font.Gotham
InputBox.TextSize = 14
InputBox.TextColor3 = Color3.new(0.95,0.95,0.95)
local InputRound = Instance.new("UICorner")
InputRound.CornerRadius = UDim.new(0,8)
InputRound.Parent = InputBox
InputBox.Parent = MainFrame

-- 开启/暂停按钮
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0.43,0,0,38)
ToggleBtn.Position = UDim2.new(0.04,0,0.58,0)
ToggleBtn.BackgroundColor3 = Color3.new(0.14,0.62,0.36)
ToggleBtn.Text = "已开启"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 14
ToggleBtn.TextColor3 = Color3.new(1,1,1)
local ToggleRound = Instance.new("UICorner")
ToggleRound.CornerRadius = UDim.new(0,8)
ToggleRound.Parent = ToggleBtn
ToggleBtn.Parent = MainFrame

-- 发送按钮（真实发送聊天）
local SendBtn = Instance.new("TextButton")
SendBtn.Size = UDim2.new(0.43,0,0,38)
SendBtn.Position = UDim2.new(0.53,0,0.58,0)
SendBtn.BackgroundColor3 = Color3.new(0.3,0.22,0.72)
SendBtn.Text = "发送聊天"
SendBtn.Font = Enum.Font.GothamBold
SendBtn.TextSize = 14
SendBtn.TextColor3 = Color3.new(1,1,1)
local SendRound = Instance.new("UICorner")
SendRound.CornerRadius = UDim.new(0,8)
SendRound.Parent = SendBtn
SendBtn.Parent = MainFrame

-- 拖动窗口逻辑
DragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragStart = input.Position
        startPos = MainFrame.Position
        UserInputService.MouseMoved:Connect(function(mouse)
            local delta = mouse - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end)
    end
end)

-- 切换开启/暂停
ToggleBtn.MouseButton1Click:Connect(function()
    IsRunning = not IsRunning
    if IsRunning then
        ToggleBtn.BackgroundColor3 = Color3.new(0.14,0.62,0.36)
        ToggleBtn.Text = "已开启"
    else
        ToggleBtn.BackgroundColor3 = Color3.new(0.7,0.2,0.2)
        ToggleBtn.Text = "已暂停"
    end
end)

-- 核心：真实发送聊天逻辑
SendBtn.MouseButton1Click:Connect(function()
    -- 判断是否暂停
    if not IsRunning then
        StarterGui:SetCore("Notification",{
            Title="提示",
            Text="请先开启发送开关",
            Duration=2
        })
        return
    end
    -- 判断次数上限
    if SendCount >= MaxSendLimit then
        StarterGui:SetCore("Notification",{
            Title="发送上限",
            Text="已达到最大发送次数，无法继续发送",
            Duration=3
        })
        return
    end
    -- 获取输入文字
    local sendText = InputBox.Text
    if sendText == "" then
        StarterGui:SetCore("Notification",{
            Title="空内容",
            Text="请输入需要发送的文字",
            Duration=2
        })
        return
    end
    -- 真正发送到游戏公屏聊天
    localPlr:Say(sendText)
    -- 计数+1并更新显示
    SendCount += 1
    CountText.Text = string.format("已发送：%d / 上限%d次", SendCount, MaxSendLimit)
    -- 发送成功提示
    StarterGui:SetCore("Notification",{
        Title="发送成功",
        Text="文字已发送至游戏聊天框",
        Duration=1.5
    })
end)
