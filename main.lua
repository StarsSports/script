-- Ayham Elite v34: Arabic Edition (النسخة العربية)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local pGui = player:WaitForChild("PlayerGui")

-- --- الحالات (States) ---
local Noclip, InfJump = false, false

-- --- إعداد الواجهة (UI Setup) ---
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AyhamElite_Arabic"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = pGui

-- --- زر الأوامر (Top Right) ---
local CMDBtn = Instance.new("TextButton")
CMDBtn.Size = UDim2.new(0, 100, 0, 40)
CMDBtn.Position = UDim2.new(1, -120, 0, 20)
CMDBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
CMDBtn.Text = "الأوامر"
CMDBtn.Font = Enum.Font.GothamBold
CMDBtn.TextColor3 = Color3.fromRGB(0, 170, 255)
CMDBtn.TextSize = 18
CMDBtn.Parent = ScreenGui
Instance.new("UICorner").CornerRadius = UDim.new(0, 8)
local BtnStroke = Instance.new("UIStroke")
BtnStroke.Color = Color3.fromRGB(0, 170, 255)
BtnStroke.Thickness = 2
BtnStroke.Parent = CMDBtn

-- --- شريط الأوامر (Top Middle) ---
local CmdFrame = Instance.new("Frame")
CmdFrame.Size = UDim2.new(0, 500, 0, 50)
CmdFrame.Position = UDim2.new(0.5, -250, 0, -100)
CmdFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
CmdFrame.BackgroundTransparency = 0.2
CmdFrame.Parent = ScreenGui
Instance.new("UICorner").Parent = CmdFrame

local TextBox = Instance.new("TextBox")
TextBox.Size = UDim2.new(1, -20, 1, 0)
TextBox.Position = UDim2.new(0, 10, 0, 0)
TextBox.BackgroundTransparency = 1
TextBox.PlaceholderText = "اكتب ;help لعرض التعليمات..."
TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TextBox.Font = Enum.Font.GothamBold
TextBox.TextSize = 18
TextBox.Text = ""
TextBox.Parent = CmdFrame

local Feedback = Instance.new("TextLabel")
Feedback.Size = UDim2.new(1, 0, 0, 25)
Feedback.Position = UDim2.new(0, 0, 1, 5)
Feedback.BackgroundTransparency = 1
Feedback.Text = ""
Feedback.Font = Enum.Font.GothamBold
Feedback.TextSize = 14
Feedback.Parent = CmdFrame

-- --- قائمة المساعدة (Help Menu) ---
local HelpMenu = Instance.new("Frame")
HelpMenu.Size = UDim2.new(0, 420, 0, 320)
HelpMenu.Position = UDim2.new(0.5, -210, 0.5, -160)
HelpMenu.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
HelpMenu.BackgroundTransparency = 0.1
HelpMenu.Visible = false
HelpMenu.Parent = ScreenGui
Instance.new("UICorner").CornerRadius = UDim.new(0, 12)

local HelpTitle = Instance.new("TextLabel")
HelpTitle.Size = UDim2.new(1, 0, 0, 50)
HelpTitle.Text = "قائمة أوامر نخبة أيهم"
HelpTitle.Font = Enum.Font.GothamBold
HelpTitle.TextColor3 = Color3.fromRGB(0, 170, 255)
HelpTitle.TextSize = 20
HelpTitle.BackgroundTransparency = 1
HelpTitle.Parent = HelpMenu

local CloseHelp = Instance.new("TextButton")
CloseHelp.Size = UDim2.new(0, 30, 0, 30)
CloseHelp.Position = UDim2.new(1, -35, 0, 10)
CloseHelp.BackgroundTransparency = 1
CloseHelp.Text = "×"
CloseHelp.TextColor3 = Color3.fromRGB(255, 50, 50)
CloseHelp.Font = Enum.Font.FredokaOne
CloseHelp.TextSize = 30
CloseHelp.Parent = HelpMenu
CloseHelp.MouseButton1Click:Connect(function() HelpMenu.Visible = false end)

local HelpList = Instance.new("ScrollingFrame")
HelpList.Size = UDim2.new(1, -20, 1, -70)
HelpList.Position = UDim2.new(0, 10, 0, 60)
HelpList.BackgroundTransparency = 1
HelpList.CanvasSize = UDim2.new(0, 0, 2.5, 0)
HelpList.Parent = HelpMenu
Instance.new("UIListLayout").Parent = HelpList

-- --- قائمة الأوامر المتاحة ---
local Commands = {
	{c = ";speed [الرقم]", d = "تغيير سرعة المشي"},
	{c = ";jump [الرقم]", d = "تغيير قوة القفز"},
	{c = ";noclip", d = "المشي عبر الجدران"},
	{c = ";infjump", d = "قفز لا نهائي في الهواء"},
	{c = ";fov [الرقم]", d = "توسيع مدى الرؤية"},
	{c = ";gravity [الرقم]", d = "تغيير جاذبية العالم"},
	{c = ";re", d = "إعادة رسبون"},
	{c = ";reset", d = "إلغاء كل المودات"},
	{c = ";fbright", d = "إضاءة كاملة (FullBright)"}
}

for _, data in ipairs(Commands) do
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 30)
	l.BackgroundTransparency = 1
	l.Text = "  " .. data.c .. " : " .. data.d
	l.TextColor3 = Color3.fromRGB(200, 200, 200)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 13
	l.TextXAlignment = Enum.TextXAlignment.Right -- محاذاة لليمين
	l.Parent = HelpList
end

-- --- معالج الأوامر ---
local function notify(msg, color)
	Feedback.Text = msg
	Feedback.TextColor3 = color
	task.delay(3, function() if Feedback.Text == msg then Feedback.Text = "" end end)
end

local function runCommand(input)
	local args = string.split(input:lower(), " ")
	local cmd = args[1]
	local char = player.Character
	local hum = char and char:FindFirstChild("Humanoid")

	if cmd == ";help" then
		HelpMenu.Visible = true
		notify("تم فتح قائمة المساعدة", Color3.fromRGB(255, 255, 0))
	elseif cmd == ";speed" and args[2] then
		if hum then hum.WalkSpeed = tonumber(args[2]) end
		notify("تم ضبط السرعة إلى: " .. args[2], Color3.fromRGB(0, 255, 100))
	elseif cmd == ";jump" and args[2] then
		if hum then hum.JumpPower = tonumber(args[2]) end
		notify("تم ضبط القفز إلى: " .. args[2], Color3.fromRGB(0, 255, 100))
	elseif cmd == ";noclip" then
		Noclip = not Noclip
		notify("اختراق الجدران: " .. (Noclip and "مفعل" or "معطل"), Noclip and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0))
	elseif cmd == ";infjump" then
		InfJump = not InfJump
		notify("القفز اللانهائي: " .. (InfJump and "مفعل" or "معطل"), Color3.fromRGB(0, 200, 255))
	elseif cmd == ";reset" then
		Noclip, InfJump = false, false
		workspace.Gravity = 196.2
		if hum then hum.WalkSpeed = 16 hum.JumpPower = 50 end
		notify("تمت إعادة ضبط كل شيء", Color3.fromRGB(255, 0, 0))
	end
	TextBox.Text = ""
end

-- --- التفاعلات ---
TextBox.FocusLost:Connect(function(enter) if enter then runCommand(TextBox.Text) end end)

local open = false
CMDBtn.MouseButton1Click:Connect(function()
	open = not open
	local target = open and UDim2.new(0.5, -250, 0, 60) or UDim2.new(0.5, -250, 0, -100)
	TweenService:Create(CmdFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quart), {Position = target}):Play()
	if open then task.wait(0.1) TextBox:CaptureFocus() end
end)

RunService.Stepped:Connect(function()
	if Noclip and player.Character then
		for _, v in pairs(player.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end
	end
end)

UserInputService.JumpRequest:Connect(function()
	if InfJump and player.Character then player.Character.Humanoid:ChangeState("Jumping") end
end)

print("Ayham Elite Admin v34 Loaded - Arabic Version")
