local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local pGui = player:WaitForChild("PlayerGui")

-- --- STATES ---
local Noclip, InfJump = false, false

-- --- UI SETUP ---
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AyhamElite_v33"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = pGui

-- --- CMDS BUTTON (TOP RIGHT) ---
local CMDBtn = Instance.new("TextButton")
CMDBtn.Size = UDim2.new(0, 90, 0, 38)
CMDBtn.Position = UDim2.new(1, -110, 0, 20)
CMDBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
CMDBtn.Text = "CMDS"
CMDBtn.Font = Enum.Font.FredokaOne
CMDBtn.TextColor3 = Color3.fromRGB(0, 170, 255)
CMDBtn.TextSize = 18
CMDBtn.Parent = ScreenGui
Instance.new("UICorner").CornerRadius = UDim.new(0, 8)
local BtnStroke = Instance.new("UIStroke")
BtnStroke.Color = Color3.fromRGB(0, 170, 255)
BtnStroke.Thickness = 2
BtnStroke.Parent = CMDBtn

-- --- COMMAND BAR (TOP MIDDLE) ---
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
TextBox.PlaceholderText = "Type ;help to see all commands..."
TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TextBox.Font = Enum.Font.Code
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

-- --- HELP MENU (CENTER) ---
local HelpMenu = Instance.new("Frame")
HelpMenu.Size = UDim2.new(0, 420, 0, 320)
HelpMenu.Position = UDim2.new(0.5, -210, 0.5, -160)
HelpMenu.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
HelpMenu.BackgroundTransparency = 0.1
HelpMenu.Visible = false
HelpMenu.ClipsDescendants = true
HelpMenu.Parent = ScreenGui
Instance.new("UICorner").CornerRadius = UDim.new(0, 12)
local HelpStroke = Instance.new("UIStroke")
HelpStroke.Color = Color3.fromRGB(0, 170, 255)
HelpStroke.Transparency = 0.5
HelpStroke.Parent = HelpMenu

-- --- X BUTTON (CLOSE) ---
local CloseHelp = Instance.new("TextButton")
CloseHelp.Size = UDim2.new(0, 30, 0, 30)
CloseHelp.Position = UDim2.new(1, -35, 0, 5)
CloseHelp.BackgroundTransparency = 1
CloseHelp.Text = "×"
CloseHelp.TextColor3 = Color3.fromRGB(255, 50, 50)
CloseHelp.Font = Enum.Font.FredokaOne
CloseHelp.TextSize = 28
CloseHelp.Parent = HelpMenu

CloseHelp.MouseButton1Click:Connect(function()
	HelpMenu.Visible = false
end)

local HelpTitle = Instance.new("TextLabel")
HelpTitle.Size = UDim2.new(1, 0, 0, 40)
HelpTitle.Text = "AYHAM ELITE CMDS"
HelpTitle.Font = Enum.Font.FredokaOne
HelpTitle.TextColor3 = Color3.fromRGB(0, 170, 255)
HelpTitle.TextSize = 18
HelpTitle.BackgroundTransparency = 1
HelpTitle.Parent = HelpMenu

local HelpList = Instance.new("ScrollingFrame")
HelpList.Size = UDim2.new(1, -20, 1, -60)
HelpList.Position = UDim2.new(0, 10, 0, 50)
HelpList.BackgroundTransparency = 1
HelpList.CanvasSize = UDim2.new(0, 0, 2.5, 0)
HelpList.ScrollBarThickness = 3
HelpList.Parent = HelpMenu
Instance.new("UIListLayout").Parent = HelpList

-- --- DATA & LOGIC ---
local Commands = {
	{c = ";speed [n]", d = "Changes WalkSpeed"},
	{c = ";jump [n]", d = "Changes JumpPower"},
	{c = ";noclip", d = "Walk through walls"},
	{c = ";infjump", d = "Jump in mid-air"},
	{c = ";fov [n]", d = "Field of View"},
	{c = ";gravity [n]", d = "World Gravity"},
	{c = ";hip [n]", d = "Hip Height"},
	{c = ";fbright", d = "Full Brightness"},
	{c = ";re", d = "Respawn"},
	{c = ";reset", d = "Reset All Mods"},
	{c = ";clr", d = "Clear Feedback"}
}

for _, data in ipairs(Commands) do
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 28)
	l.BackgroundTransparency = 1
	l.Text = "  " .. data.c .. " - " .. data.d
	l.TextColor3 = Color3.fromRGB(200, 200, 200)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 12
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = HelpList
end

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
		notify("Help Menu Opened", Color3.fromRGB(255, 255, 0))
	elseif cmd == ";speed" and args[2] then
		if hum then hum.WalkSpeed = tonumber(args[2]) end
		notify("Speed: " .. args[2], Color3.fromRGB(0, 255, 100))
	elseif cmd == ";jump" and args[2] then
		if hum then hum.JumpPower = tonumber(args[2]) end
		notify("Jump: " .. args[2], Color3.fromRGB(0, 255, 100))
	elseif cmd == ";noclip" then
		Noclip = not Noclip
		notify("Noclip: " .. tostring(Noclip), Noclip and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0))
	elseif cmd == ";infjump" then
		InfJump = not InfJump
		notify("InfJump: " .. tostring(InfJump), Color3.fromRGB(0, 200, 255))
	elseif cmd == ";reset" then
		Noclip, InfJump = false, false
		workspace.Gravity = 196.2
		if hum then hum.WalkSpeed = 16 hum.JumpPower = 50 end
		notify("SYSTEM RESET", Color3.fromRGB(255, 0, 0))
	end
	TextBox.Text = ""
end

-- --- INPUTS ---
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
