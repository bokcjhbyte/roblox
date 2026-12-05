-- 로블록스 핵심 서비스 가져오기
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- 0. 헬퍼 함수 (무작위 문자열 생성 & Root 가져오기)
-- ==========================================
local function randomString()
	local length = math.random(10, 20)
	local array = {}
	for i = 1, length do
		array[i] = string.char(math.random(97, 122))
	end
	return table.concat(array)
end

local function getRoot(char)
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
end

-- ==========================================
-- 1. GUI 베이스 생성 (다크 테마)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RingtaScripts_Dark"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- FOV 원형 오버레이 GUI
local FovGui = Instance.new("ScreenGui")
FovGui.Name = "RingtaScripts_FOV"
FovGui.ResetOnSpawn = false
FovGui.IgnoreGuiInset = true
FovGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local FovCircle = Instance.new("Frame")
FovCircle.Name = "FovCircle"
FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FovCircle.Size = UDim2.new(0, 240, 0, 240)
FovCircle.BackgroundTransparency = 1
FovCircle.Visible = false
FovCircle.Parent = FovGui

local FovCorner = Instance.new("UICorner")
FovCorner.CornerRadius = UDim.new(1, 0)
FovCorner.Parent = FovCircle

local FovStroke = Instance.new("UIStroke")
FovStroke.Color = Color3.fromRGB(0, 220, 120)
FovStroke.Thickness = 1.5
FovStroke.Transparency = 0.2
FovStroke.Parent = FovCircle

-- 메인 프레임 (전체 창)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 580, 0, 420)
MainFrame.Position = UDim2.new(0.5, -290, 0.5, -210)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

-- 상단 전용 드래그 바 (TopBar)
local TopBarFrame = Instance.new("Frame")
TopBarFrame.Name = "TopBarFrame"
TopBarFrame.Size = UDim2.new(1, 0, 0, 45)
TopBarFrame.Position = UDim2.new(0, 0, 0, 0)
TopBarFrame.BackgroundTransparency = 1
TopBarFrame.ZIndex = 10
TopBarFrame.Parent = MainFrame

local dragging = false
local dragInput, dragStart, startPos

local function updateDrag(input)
	local delta = input.Position - dragStart
	MainFrame.Position = UDim2.new(
		startPos.X.Scale,
		startPos.X.Offset + delta.X,
		startPos.Y.Scale,
		startPos.Y.Offset + delta.Y
	)
end

TopBarFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

TopBarFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		updateDrag(input)
	end
end)

-- 최소화 플로팅 버튼
local OpenButton = Instance.new("TextButton")
OpenButton.Name = "OpenButton"
OpenButton.Size = UDim2.new(0, 120, 0, 35)
OpenButton.Position = UDim2.new(0, 20, 0, 20)
OpenButton.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
OpenButton.Text = "👁️ RINGTA"
OpenButton.TextColor3 = Color3.fromRGB(240, 240, 240)
OpenButton.Font = Enum.Font.GothamBold
OpenButton.TextSize = 13
OpenButton.BorderSizePixel = 0
OpenButton.Active = true
OpenButton.Draggable = true
OpenButton.Visible = false
OpenButton.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(0, 8)
OpenCorner.Parent = OpenButton

local OpenStroke = Instance.new("UIStroke")
OpenStroke.Color = Color3.fromRGB(50, 50, 50)
OpenStroke.Thickness = 1
OpenStroke.Parent = OpenButton

-- ==========================================
-- 2. 좌측 사이드바 (메뉴 탭 구성)
-- ==========================================
local SideBar = Instance.new("Frame")
SideBar.Name = "SideBar"
SideBar.Size = UDim2.new(0, 160, 1, 0)
SideBar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
SideBar.BorderSizePixel = 0
SideBar.Parent = MainFrame

local SideCorner = Instance.new("UICorner")
SideCorner.CornerRadius = UDim.new(0, 10)
SideCorner.Parent = SideBar

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -40, 0, 50)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.Text = "RINGTA SCRIPTS"
Title.TextColor3 = Color3.fromRGB(240, 240, 240)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.BackgroundTransparency = 1
Title.Parent = SideBar

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Name = "MinimizeBtn"
MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
MinimizeBtn.Position = UDim2.new(1, -35, 0, 10)
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Text = "—"
MinimizeBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 14
MinimizeBtn.ZIndex = 11
MinimizeBtn.Parent = MainFrame

local MenuList = Instance.new("ScrollingFrame")
MenuList.Name = "MenuList"
MenuList.Size = UDim2.new(1, 0, 1, -60)
MenuList.Position = UDim2.new(0, 0, 0, 50)
MenuList.BackgroundTransparency = 1
MenuList.BorderSizePixel = 0
MenuList.ScrollBarThickness = 2
MenuList.Parent = SideBar

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = MenuList
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 4)

local tabButtons = {}

local function createTabButton(name, text, layoutOrder)
	local Button = Instance.new("TextButton")
	Button.Name = name .. "Tab"
	Button.Size = UDim2.new(1, -20, 0, 35)
	Button.Position = UDim2.new(0, 10, 0, 0)
	Button.BackgroundTransparency = 1
	Button.Text = " " .. text
	Button.TextColor3 = Color3.fromRGB(150, 150, 150)
	Button.TextXAlignment = Enum.TextXAlignment.Left
	Button.Font = Enum.Font.GothamMedium
	Button.TextSize = 13
	Button.LayoutOrder = layoutOrder
	Button.Parent = MenuList

	local UIPadding = Instance.new("UIPadding")
	UIPadding.PaddingLeft = UDim.new(0, 10)
	UIPadding.Parent = Button

	tabButtons[name] = Button
	return Button
end

local HomeTab = createTabButton("Home", "🏠 홈", 1)
local MainTab = createTabButton("Main", "⚡ 메인", 2)
local EspTab = createTabButton("ESP", "👁️ ESP", 3)
local PlayerTab = createTabButton("Player", "👤 Player", 4)
local FpsTab = createTabButton("FPS", "🎯 FPS", 5)

-- ==========================================
-- 3. 우측 콘텐츠 영역 (페이지 시스템)
-- ==========================================
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -170, 1, -20)
ContentFrame.Position = UDim2.new(0, 165, 0, 10)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

local ContentTitle = Instance.new("TextLabel")
ContentTitle.Name = "ContentTitle"
ContentTitle.Size = UDim2.new(1, -40, 0, 30)
ContentTitle.Text = "👁️ ESP 설정"
ContentTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
ContentTitle.TextXAlignment = Enum.TextXAlignment.Left
ContentTitle.Font = Enum.Font.GothamBold
ContentTitle.TextSize = 18
ContentTitle.BackgroundTransparency = 1
ContentTitle.Parent = ContentFrame

local pages = {}

local function createPage(name)
	local ContentScroll = Instance.new("ScrollingFrame")
	ContentScroll.Name = name .. "Page"
	ContentScroll.Size = UDim2.new(1, 0, 1, -35)
	ContentScroll.Position = UDim2.new(0, 0, 0, 35)
	ContentScroll.BackgroundTransparency = 1
	ContentScroll.BorderSizePixel = 0
	ContentScroll.ScrollBarThickness = 3
	ContentScroll.Visible = false
	ContentScroll.Parent = ContentFrame

	local ContentListLayout = Instance.new("UIListLayout")
	ContentListLayout.Parent = ContentScroll
	ContentListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ContentListLayout.Padding = UDim.new(0, 8)

	pages[name] = ContentScroll
	return ContentScroll
end

local EspPage = createPage("ESP")
local PlayerPage = createPage("Player")
local HomePage = createPage("Home")
local MainPage = createPage("Main")
local FpsPage = createPage("FPS")

EspPage.Visible = true
EspTab.TextColor3 = Color3.fromRGB(255, 255, 255)

local function switchTab(tabName, titleText)
	for name, page in pairs(pages) do
		page.Visible = (name == tabName)
	end
	for name, btn in pairs(tabButtons) do
		btn.TextColor3 = (name == tabName) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150)
	end
	ContentTitle.Text = titleText
end

EspTab.MouseButton1Click:Connect(function() switchTab("ESP", "👁️ ESP 설정") end)
PlayerTab.MouseButton1Click:Connect(function() switchTab("Player", "👤 Player 설정") end)
HomeTab.MouseButton1Click:Connect(function() switchTab("Home", "🏠 홈") end)
MainTab.MouseButton1Click:Connect(function() switchTab("Main", "⚡ 메인") end)
FpsTab.MouseButton1Click:Connect(function() switchTab("FPS", "🎯 FPS 설정") end)

-- 카드 생성 프레임워크
local function createToggleCard(parentPage, title, description, layoutOrder)
	local Card = Instance.new("Frame")
	Card.Name = title .. "Card"
	Card.Size = UDim2.new(1, -10, 0, 65)
	Card.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
	Card.BorderSizePixel = 0
	Card.LayoutOrder = layoutOrder
	Card.Parent = parentPage

	local CardCorner = Instance.new("UICorner")
	CardCorner.CornerRadius = UDim.new(0, 6)
	CardCorner.Parent = Card

	local NameLabel = Instance.new("TextLabel")
	NameLabel.Size = UDim2.new(0.7, 0, 0, 22)
	NameLabel.Position = UDim2.new(0, 15, 0, 10)
	NameLabel.Text = title
	NameLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
	NameLabel.TextXAlignment = Enum.TextXAlignment.Left
	NameLabel.Font = Enum.Font.GothamBold
	NameLabel.TextSize = 14
	NameLabel.BackgroundTransparency = 1
	NameLabel.Parent = Card

	local DescLabel = Instance.new("TextLabel")
	DescLabel.Size = UDim2.new(0.7, 0, 0, 18)
	DescLabel.Position = UDim2.new(0, 15, 0, 32)
	DescLabel.Text = description
	DescLabel.TextColor3 = Color3.fromRGB(140, 140, 140)
	DescLabel.TextXAlignment = Enum.TextXAlignment.Left
	DescLabel.Font = Enum.Font.Gotham
	DescLabel.TextSize = 11
	DescLabel.BackgroundTransparency = 1
	DescLabel.Parent = Card

	local ToggleBtn = Instance.new("TextButton")
	ToggleBtn.Name = "Toggle"
	ToggleBtn.Size = UDim2.new(0, 45, 0, 24)
	ToggleBtn.Position = UDim2.new(1, -60, 0.5, -12)
	ToggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	ToggleBtn.Text = ""
	ToggleBtn.BorderSizePixel = 0
	ToggleBtn.Parent = Card

	local ToggleCorner = Instance.new("UICorner")
	ToggleCorner.CornerRadius = UDim.new(1, 0)
	ToggleCorner.Parent = ToggleBtn

	local ToggleBall = Instance.new("Frame")
	ToggleBall.Name = "Ball"
	ToggleBall.Size = UDim2.new(0, 18, 0, 18)
	ToggleBall.Position = UDim2.new(0, 3, 0.5, -9)
	ToggleBall.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ToggleBall.BorderSizePixel = 0
	ToggleBall.Parent = ToggleBtn

	local BallCorner = Instance.new("UICorner")
	BallCorner.CornerRadius = UDim.new(1, 0)
	BallCorner.Parent = ToggleBall

	return ToggleBtn, ToggleBall
end

-- ==========================================
-- 3-1. ESP 페이지 아이템
-- ==========================================
local BoxToggleBtn, BoxToggleBall = createToggleCard(EspPage, "플레이어 박스 ESP", "모든 플레이어의 위치를 상자로 표시합니다.", 1)
local NameToggleBtn, NameToggleBall = createToggleCard(EspPage, "이름 및 거리 표시", "플레이어 머리 위에 이름과 실시간 거리를 표시합니다.", 2)
local LineToggleBtn, LineToggleBall = createToggleCard(EspPage, "연결 선 (Tracers)", "나와 플레이어 사이를 실시간 선으로 연결합니다.", 3)
local TeamToggleBtn, TeamToggleBall = createToggleCard(EspPage, "Team Check (팀 감지)", "같은 팀 플레이어는 ESP 목록에서 제외합니다.", 4)
local RainbowToggleBtn, RainbowToggleBall = createToggleCard(EspPage, "Rainbow ESP (무지개)", "ESP 색상을 무지개 빛으로 연출합니다.", 5)

-- ==========================================
-- 3-2. Player 페이지 아이템 (WalkSpeed, NoClip, InfJump & Fly)
-- ==========================================
local PlayerCard = Instance.new("Frame")
PlayerCard.Name = "PlayerCard"
PlayerCard.Size = UDim2.new(1, -10, 0, 110)
PlayerCard.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
PlayerCard.BorderSizePixel = 0
PlayerCard.LayoutOrder = 1
PlayerCard.Parent = PlayerPage

local PlayerCorner = Instance.new("UICorner")
PlayerCorner.CornerRadius = UDim.new(0, 6)
PlayerCorner.Parent = PlayerCard

local PlayerTitle = Instance.new("TextLabel")
PlayerTitle.Size = UDim2.new(0.6, 0, 0, 22)
PlayerTitle.Position = UDim2.new(0, 15, 0, 10)
PlayerTitle.Text = "⚡ Walk Speed"
PlayerTitle.TextColor3 = Color3.fromRGB(240, 240, 240)
PlayerTitle.TextXAlignment = Enum.TextXAlignment.Left
PlayerTitle.Font = Enum.Font.GothamBold
PlayerTitle.TextSize = 14
PlayerTitle.BackgroundTransparency = 1
PlayerTitle.Parent = PlayerCard

local SpeedValLabel = Instance.new("TextLabel")
SpeedValLabel.Name = "SpeedValLabel"
SpeedValLabel.Size = UDim2.new(0.3, 0, 0, 22)
SpeedValLabel.Position = UDim2.new(0.7, -65, 0, 10)
SpeedValLabel.Text = "Speed: 16"
SpeedValLabel.TextColor3 = Color3.fromRGB(0, 180, 90)
SpeedValLabel.TextXAlignment = Enum.TextXAlignment.Right
SpeedValLabel.Font = Enum.Font.GothamBold
SpeedValLabel.TextSize = 13
SpeedValLabel.BackgroundTransparency = 1
SpeedValLabel.Parent = PlayerCard

local SpeedToggleBtn = Instance.new("TextButton")
SpeedToggleBtn.Name = "SpeedToggle"
SpeedToggleBtn.Size = UDim2.new(0, 45, 0, 24)
SpeedToggleBtn.Position = UDim2.new(1, -60, 0, 10)
SpeedToggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
SpeedToggleBtn.Text = ""
SpeedToggleBtn.BorderSizePixel = 0
SpeedToggleBtn.Parent = PlayerCard

local SpeedToggleCorner = Instance.new("UICorner")
SpeedToggleCorner.CornerRadius = UDim.new(1, 0)
SpeedToggleCorner.Parent = SpeedToggleBtn

local SpeedToggleBall = Instance.new("Frame")
SpeedToggleBall.Name = "Ball"
SpeedToggleBall.Size = UDim2.new(0, 18, 0, 18)
SpeedToggleBall.Position = UDim2.new(0, 3, 0.5, -9)
SpeedToggleBall.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SpeedToggleBall.BorderSizePixel = 0
SpeedToggleBall.Parent = SpeedToggleBtn

local SpeedBallCorner = Instance.new("UICorner")
SpeedBallCorner.CornerRadius = UDim.new(1, 0)
SpeedBallCorner.Parent = SpeedToggleBall

local SliderTrack = Instance.new("Frame")
SliderTrack.Name = "SliderTrack"
SliderTrack.Size = UDim2.new(1, -30, 0, 8)
SliderTrack.Position = UDim2.new(0, 15, 0, 75)
SliderTrack.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
SliderTrack.BorderSizePixel = 0
SliderTrack.Parent = PlayerCard

local TrackCorner = Instance.new("UICorner")
TrackCorner.CornerRadius = UDim.new(1, 0)
TrackCorner.Parent = SliderTrack

local SliderFill = Instance.new("Frame")
SliderFill.Name = "SliderFill"
SliderFill.Size = UDim2.new(0, 0, 1, 0)
SliderFill.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
SliderFill.BorderSizePixel = 0
SliderFill.Parent = SliderTrack

local FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius = UDim.new(1, 0)
FillCorner.Parent = SliderFill

local SliderKnob = Instance.new("ImageButton")
SliderKnob.Name = "SliderKnob"
SliderKnob.Size = UDim2.new(0, 18, 0, 18)
SliderKnob.Position = UDim2.new(0, -9, 0.5, -9)
SliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SliderKnob.BorderSizePixel = 0
SliderKnob.Parent = SliderTrack

local KnobCorner = Instance.new("UICorner")
KnobCorner.CornerRadius = UDim.new(1, 0)
KnobCorner.Parent = SliderKnob

-- NoClip & InfJump Cards
local NoclipToggleBtn, NoclipToggleBall = createToggleCard(PlayerPage, "👻 NoClip (벽 통과)", "모든 벽과 장애물을 통과할 수 있게 만듭니다.", 2)
local InfJumpToggleBtn, InfJumpToggleBall = createToggleCard(PlayerPage, "🦘 Infinite Jump (무한 점프)", "공중에서 점프키를 눌러 연속으로 점프합니다.", 3)

-- Fly Card
local FlyCard = Instance.new("Frame")
FlyCard.Name = "FlyCard"
FlyCard.Size = UDim2.new(1, -10, 0, 110)
FlyCard.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
FlyCard.BorderSizePixel = 0
FlyCard.LayoutOrder = 4
FlyCard.Parent = PlayerPage

local FlyCorner = Instance.new("UICorner")
FlyCorner.CornerRadius = UDim.new(0, 6)
FlyCorner.Parent = FlyCard

local FlyTitle = Instance.new("TextLabel")
FlyTitle.Size = UDim2.new(0.6, 0, 0, 22)
FlyTitle.Position = UDim2.new(0, 15, 0, 10)
FlyTitle.Text = "🕊️ Fly (자유 비행)"
FlyTitle.TextColor3 = Color3.fromRGB(240, 240, 240)
FlyTitle.TextXAlignment = Enum.TextXAlignment.Left
FlyTitle.Font = Enum.Font.GothamBold
FlyTitle.TextSize = 14
FlyTitle.BackgroundTransparency = 1
FlyTitle.Parent = FlyCard

local FlySpeedValLabel = Instance.new("TextLabel")
FlySpeedValLabel.Name = "FlySpeedValLabel"
FlySpeedValLabel.Size = UDim2.new(0.3, 0, 0, 22)
FlySpeedValLabel.Position = UDim2.new(0.7, -65, 0, 10)
FlySpeedValLabel.Text = "Fly Speed: 1"
FlySpeedValLabel.TextColor3 = Color3.fromRGB(0, 180, 90)
FlySpeedValLabel.TextXAlignment = Enum.TextXAlignment.Right
FlySpeedValLabel.Font = Enum.Font.GothamBold
FlySpeedValLabel.TextSize = 13
FlySpeedValLabel.BackgroundTransparency = 1
FlySpeedValLabel.Parent = FlyCard

local FlyToggleBtn = Instance.new("TextButton")
FlyToggleBtn.Name = "FlyToggle"
FlyToggleBtn.Size = UDim2.new(0, 45, 0, 24)
FlyToggleBtn.Position = UDim2.new(1, -60, 0, 10)
FlyToggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
FlyToggleBtn.Text = ""
FlyToggleBtn.BorderSizePixel = 0
FlyToggleBtn.Parent = FlyCard

local FlyToggleCorner = Instance.new("UICorner")
FlyToggleCorner.CornerRadius = UDim.new(1, 0)
FlyToggleCorner.Parent = FlyToggleBtn

local FlyToggleBall = Instance.new("Frame")
FlyToggleBall.Name = "Ball"
FlyToggleBall.Size = UDim2.new(0, 18, 0, 18)
FlyToggleBall.Position = UDim2.new(0, 3, 0.5, -9)
FlyToggleBall.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FlyToggleBall.BorderSizePixel = 0
FlyToggleBall.Parent = FlyToggleBtn

local FlyBallCorner = Instance.new("UICorner")
FlyBallCorner.CornerRadius = UDim.new(1, 0)
FlyBallCorner.Parent = FlyToggleBall

local FlyDescLabel = Instance.new("TextLabel")
FlyDescLabel.Size = UDim2.new(0.9, 0, 0, 18)
FlyDescLabel.Position = UDim2.new(0, 15, 0, 35)
FlyDescLabel.Text = UserInputService.TouchEnabled and "모바일: 조이스틱 이동 + 시선 처리" or "PC: WASD 이동 / E 위로 / Q 아래로"
FlyDescLabel.TextColor3 = Color3.fromRGB(140, 140, 140)
FlyDescLabel.TextXAlignment = Enum.TextXAlignment.Left
FlyDescLabel.Font = Enum.Font.Gotham
FlyDescLabel.TextSize = 11
FlyDescLabel.BackgroundTransparency = 1
FlyDescLabel.Parent = FlyCard

local FlySliderTrack = Instance.new("Frame")
FlySliderTrack.Name = "FlySliderTrack"
FlySliderTrack.Size = UDim2.new(1, -30, 0, 8)
FlySliderTrack.Position = UDim2.new(0, 15, 0, 75)
FlySliderTrack.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
FlySliderTrack.BorderSizePixel = 0
FlySliderTrack.Parent = FlyCard

local FlyTrackCorner = Instance.new("UICorner")
FlyTrackCorner.CornerRadius = UDim.new(1, 0)
FlyTrackCorner.Parent = FlySliderTrack

local FlySliderFill = Instance.new("Frame")
FlySliderFill.Name = "FlySliderFill"
FlySliderFill.Size = UDim2.new(0, 0, 1, 0)
FlySliderFill.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
FlySliderFill.BorderSizePixel = 0
FlySliderFill.Parent = FlySliderTrack

local FlyFillCorner = Instance.new("UICorner")
FlyFillCorner.CornerRadius = UDim.new(1, 0)
FlyFillCorner.Parent = FlySliderFill

local FlySliderKnob = Instance.new("ImageButton")
FlySliderKnob.Name = "FlySliderKnob"
FlySliderKnob.Size = UDim2.new(0, 18, 0, 18)
FlySliderKnob.Position = UDim2.new(0, -9, 0.5, -9)
FlySliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FlySliderKnob.BorderSizePixel = 0
FlySliderKnob.Parent = FlySliderTrack

local FlyKnobCorner = Instance.new("UICorner")
FlyKnobCorner.CornerRadius = UDim.new(1, 0)
FlyKnobCorner.Parent = FlySliderKnob

-- ==========================================
-- 3-3. FPS 페이지 아이템 (Aimbot, Wall Check, Team Check, FOV & Color)
-- ==========================================
local AimbotToggleBtn, AimbotToggleBall = createToggleCard(FpsPage, "🎯 Aimbot (에임봇)", "활성화 시 FOV 원이 표시되고 원 안의 적을 추적합니다.", 1)
local WallCheckToggleBtn, WallCheckToggleBall = createToggleCard(FpsPage, "🧱 Wall Check (벽 감지)", "벽이나 장애물 뒤에 가려진 플레이어는 추적하지 않습니다.", 2)
local AimbotTeamToggleBtn, AimbotTeamToggleBall = createToggleCard(FpsPage, "🛡️ Team Check (팀 감지)", "같은 팀 플레이어는 Aimbot 추적 대상에서 제외합니다.", 3)

local FovCard = Instance.new("Frame")
FovCard.Name = "FovCard"
FovCard.Size = UDim2.new(1, -10, 0, 100)
FovCard.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
FovCard.BorderSizePixel = 0
FovCard.LayoutOrder = 4
FovCard.Parent = FpsPage

local FovCardCorner = Instance.new("UICorner")
FovCardCorner.CornerRadius = UDim.new(0, 6)
FovCardCorner.Parent = FovCard

local FovTitle = Instance.new("TextLabel")
FovTitle.Size = UDim2.new(0.55, 0, 0, 22)
FovTitle.Position = UDim2.new(0, 15, 0, 10)
FovTitle.Text = "⭕ FOV 원 크기"
FovTitle.TextColor3 = Color3.fromRGB(240, 240, 240)
FovTitle.TextXAlignment = Enum.TextXAlignment.Left
FovTitle.Font = Enum.Font.GothamBold
FovTitle.TextSize = 14
FovTitle.BackgroundTransparency = 1
FovTitle.Parent = FovCard

local FovValLabel = Instance.new("TextLabel")
FovValLabel.Name = "FovValLabel"
FovValLabel.Size = UDim2.new(0.4, 0, 0, 22)
FovValLabel.Position = UDim2.new(0.55, 0, 0, 10)
FovValLabel.Text = "FOV: 120"
FovValLabel.TextColor3 = Color3.fromRGB(0, 180, 90)
FovValLabel.TextXAlignment = Enum.TextXAlignment.Right
FovValLabel.Font = Enum.Font.GothamBold
FovValLabel.TextSize = 13
FovValLabel.BackgroundTransparency = 1
FovValLabel.Parent = FovCard

local FovDescLabel = Instance.new("TextLabel")
FovDescLabel.Size = UDim2.new(0.9, 0, 0, 18)
FovDescLabel.Position = UDim2.new(0, 15, 0, 34)
FovDescLabel.Text = "화면 중앙 기준 조준 인식 반경(px)을 조절합니다."
FovDescLabel.TextColor3 = Color3.fromRGB(140, 140, 140)
FovDescLabel.TextXAlignment = Enum.TextXAlignment.Left
FovDescLabel.Font = Enum.Font.Gotham
FovDescLabel.TextSize = 11
FovDescLabel.BackgroundTransparency = 1
FovDescLabel.Parent = FovCard

local FovSliderTrack = Instance.new("Frame")
FovSliderTrack.Name = "FovSliderTrack"
FovSliderTrack.Size = UDim2.new(1, -30, 0, 8)
FovSliderTrack.Position = UDim2.new(0, 15, 0, 68)
FovSliderTrack.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
FovSliderTrack.BorderSizePixel = 0
FovSliderTrack.Parent = FovCard

local FovTrackCorner = Instance.new("UICorner")
FovTrackCorner.CornerRadius = UDim.new(1, 0)
FovTrackCorner.Parent = FovSliderTrack

local FovSliderFill = Instance.new("Frame")
FovSliderFill.Name = "FovSliderFill"
FovSliderFill.Size = UDim2.new(0.3, 0, 1, 0)
FovSliderFill.BackgroundColor3 = Color3.fromRGB(0, 180, 90)
FovSliderFill.BorderSizePixel = 0
FovSliderFill.Parent = FovSliderTrack

local FovFillCorner = Instance.new("UICorner")
FovFillCorner.CornerRadius = UDim.new(1, 0)
FovFillCorner.Parent = FovSliderFill

local FovSliderKnob = Instance.new("ImageButton")
FovSliderKnob.Name = "FovSliderKnob"
FovSliderKnob.Size = UDim2.new(0, 18, 0, 18)
FovSliderKnob.Position = UDim2.new(0.3, -9, 0.5, -9)
FovSliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FovSliderKnob.BorderSizePixel = 0
FovSliderKnob.Parent = FovSliderTrack

local FovKnobCorner = Instance.new("UICorner")
FovKnobCorner.CornerRadius = UDim.new(1, 0)
FovKnobCorner.Parent = FovSliderKnob

-- FOV 색상 선택 카드
local FovColorCard = Instance.new("Frame")
FovColorCard.Name = "FovColorCard"
FovColorCard.Size = UDim2.new(1, -10, 0, 78)
FovColorCard.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
FovColorCard.BorderSizePixel = 0
FovColorCard.LayoutOrder = 5
FovColorCard.Parent = FpsPage

local FovColorCorner = Instance.new("UICorner")
FovColorCorner.CornerRadius = UDim.new(0, 6)
FovColorCorner.Parent = FovColorCard

local FovColorTitle = Instance.new("TextLabel")
FovColorTitle.Size = UDim2.new(0.6, 0, 0, 22)
FovColorTitle.Position = UDim2.new(0, 15, 0, 10)
FovColorTitle.Text = "🎨 FOV 원 색상"
FovColorTitle.TextColor3 = Color3.fromRGB(240, 240, 240)
FovColorTitle.TextXAlignment = Enum.TextXAlignment.Left
FovColorTitle.Font = Enum.Font.GothamBold
FovColorTitle.TextSize = 14
FovColorTitle.BackgroundTransparency = 1
FovColorTitle.Parent = FovColorCard

local FovColorStatusLabel = Instance.new("TextLabel")
FovColorStatusLabel.Name = "FovColorStatusLabel"
FovColorStatusLabel.Size = UDim2.new(0.35, 0, 0, 22)
FovColorStatusLabel.Position = UDim2.new(0.6, 0, 0, 10)
FovColorStatusLabel.Text = "초록"
FovColorStatusLabel.TextColor3 = Color3.fromRGB(0, 220, 120)
FovColorStatusLabel.TextXAlignment = Enum.TextXAlignment.Right
FovColorStatusLabel.Font = Enum.Font.GothamBold
FovColorStatusLabel.TextSize = 12
FovColorStatusLabel.BackgroundTransparency = 1
FovColorStatusLabel.Parent = FovColorCard

local PaletteContainer = Instance.new("Frame")
PaletteContainer.Name = "PaletteContainer"
PaletteContainer.Size = UDim2.new(1, -30, 0, 26)
PaletteContainer.Position = UDim2.new(0, 15, 0, 40)
PaletteContainer.BackgroundTransparency = 1
PaletteContainer.Parent = FovColorCard

local PaletteLayout = Instance.new("UIListLayout")
PaletteLayout.FillDirection = Enum.FillDirection.Horizontal
PaletteLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
PaletteLayout.VerticalAlignment = Enum.VerticalAlignment.Center
PaletteLayout.Padding = UDim.new(0, 8)
PaletteLayout.Parent = PaletteContainer

-- ==========================================
-- 4. 백엔드 변수 & Aimbot / Fly 로직
-- ==========================================
local espBoxActive = false
local espNameActive = false
local espLineActive = false
local teamCheckActive = false
local rainbowActive = false

local speedActive = false
local noclipActive = false
local infJumpActive = false
local aimbotActive = false
local wallCheckActive = false
local aimbotTeamCheckActive = false

local minFovRadius = 40
local maxFovRadius = 300
local fovRadius = 120
local fovColor = Color3.fromRGB(0, 220, 120)
local fovRainbowActive = false
local fovHue = 0

local fovColorPresets = {
	{name = "초록", color = Color3.fromRGB(0, 220, 120), rainbow = false},
	{name = "빨강", color = Color3.fromRGB(255, 65, 65), rainbow = false},
	{name = "파랑", color = Color3.fromRGB(65, 155, 255), rainbow = false},
	{name = "노랑", color = Color3.fromRGB(255, 215, 55), rainbow = false},
	{name = "보라", color = Color3.fromRGB(175, 95, 255), rainbow = false},
	{name = "흰색", color = Color3.fromRGB(245, 245, 245), rainbow = false},
	{name = "레인보우", rainbow = true}
}

local infJumpConnection = nil
local infJumpDebounce = false

-- Fly 시스템 변수
local FLYING = false
local QEfly = true
local iyflyspeed = 1
local vehicleflyspeed = 1
local flyKeyDown = nil
local flyKeyUp = nil
local previousCameraType = nil

local velocityHandlerName = randomString()
local gyroHandlerName = randomString()
local mfly1 = nil
local mfly2 = nil

local minFlySpeed = 1
local maxFlySpeed = 10

local hue = 0
local targetSpeed = 16
local originalSpeed = 16
local minSpeed = 16
local maxSpeed = 250

local activeHighlights = {}
local activeBillboards = {}
local activeTracers = {}
local connections = {}

local function getBaseColor()
	return Color3.fromRGB(255, 50, 50)
end

local function updateFovVisual()
	FovCircle.Visible = aimbotActive
	FovCircle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
	if not fovRainbowActive then
		FovStroke.Color = fovColor
		FovColorStatusLabel.TextColor3 = fovColor
	end
end

-- 색상 프리셋 버튼 생성
for _, preset in ipairs(fovColorPresets) do
	local SwatchBtn = Instance.new("TextButton")
	SwatchBtn.Name = preset.name .. "Swatch"
	SwatchBtn.Size = preset.rainbow and UDim2.new(0, 64, 0, 24) or UDim2.new(0, 24, 0, 24)
	SwatchBtn.BackgroundColor3 = preset.rainbow and Color3.fromRGB(40, 40, 40) or preset.color
	SwatchBtn.Text = preset.rainbow and "🌈 Rainbow" or ""
	SwatchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	SwatchBtn.Font = Enum.Font.GothamBold
	SwatchBtn.TextSize = 10
	SwatchBtn.BorderSizePixel = 0
	SwatchBtn.Parent = PaletteContainer

	local SwatchCorner = Instance.new("UICorner")
	SwatchCorner.CornerRadius = UDim.new(1, 0)
	SwatchCorner.Parent = SwatchBtn

	local SwatchStroke = Instance.new("UIStroke")
	SwatchStroke.Color = Color3.fromRGB(255, 255, 255)
	SwatchStroke.Thickness = 1
	SwatchStroke.Transparency = 0.65
	SwatchStroke.Parent = SwatchBtn

	if preset.rainbow then
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 70)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 210, 60)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(70, 235, 130)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(70, 175, 255)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(175, 100, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 175))
		})
		gradient.Parent = SwatchBtn
	end

	SwatchBtn.MouseButton1Click:Connect(function()
		fovRainbowActive = preset.rainbow or false
		if preset.color then
			fovColor = preset.color
		end
		FovColorStatusLabel.Text = preset.name
		updateFovVisual()
	end)
end

local function isVisibleFromCamera(camera, targetPart, targetCharacter)
	if not wallCheckActive then return true end

	local origin = camera.CFrame.Position
	local direction = targetPart.Position - origin

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.IgnoreWater = true

	local ignoreList = {}
	if LocalPlayer.Character then
		table.insert(ignoreList, LocalPlayer.Character)
	end
	if targetCharacter then
		table.insert(ignoreList, targetCharacter)
	end
	rayParams.FilterDescendantsInstances = ignoreList

	local result = workspace:Raycast(origin, direction, rayParams)
	return result == nil
end

local function isValidAimbotTarget(player, camera)
	if not player or player == LocalPlayer then return false end
	if aimbotTeamCheckActive and player.Team ~= nil and player.Team == LocalPlayer.Team then
		return false
	end

	local char = player.Character
	if not char then return false end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end

	local aimPart = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	if not aimPart then return false end

	if not isVisibleFromCamera(camera, aimPart, char) then
		return false
	end

	return true, aimPart
end

local function getClosestTargetInFov(camera)
	local viewportSize = camera.ViewportSize
	local centerScreen = Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.5)
	local closestPart = nil
	local shortestDist = fovRadius

	for _, player in ipairs(Players:GetPlayers()) do
		local valid, aimPart = isValidAimbotTarget(player, camera)
		if valid and aimPart then
			local screenPos, onScreen = camera:WorldToViewportPoint(aimPart.Position)
			if onScreen and screenPos.Z > 0 then
				local distFromCenter = (Vector2.new(screenPos.X, screenPos.Y) - centerScreen).Magnitude
				if distFromCenter <= shortestDist then
					shortestDist = distFromCenter
					closestPart = aimPart
				end
			end
		end
	end

	return closestPart
end

local function restoreCameraType()
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = previousCameraType or Enum.CameraType.Custom
		end
	end)
	previousCameraType = nil
end

-- Mobile Fly 해제
local function unmobilefly(speaker)
	pcall(function()
		FLYING = false
		local char = speaker.Character
		if char then
			local root = getRoot(char)
			if root then
				local bv = root:FindFirstChild(velocityHandlerName)
				local bg = root:FindFirstChild(gyroHandlerName)
				if bv then bv:Destroy() end
				if bg then bg:Destroy() end
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then hum.PlatformStand = false end
		end
		if mfly1 then mfly1:Disconnect() mfly1 = nil end
		if mfly2 then mfly2:Disconnect() mfly2 = nil end
	end)
end

-- Mobile Fly 실행
local function mobilefly(speaker, vfly)
	unmobilefly(speaker)
	FLYING = true

	local char = speaker.Character or speaker.CharacterAdded:Wait()
	local root = getRoot(char)
	if not root then return end

	local camera = workspace.CurrentCamera
	if camera and not previousCameraType then
		previousCameraType = camera.CameraType
	end

	local v3inf = Vector3.new(9e9, 9e9, 9e9)
	local controlModule
	pcall(function()
		controlModule = require(speaker.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
	end)

	local bv = Instance.new("BodyVelocity")
	bv.Name = velocityHandlerName
	bv.Parent = root
	bv.MaxForce = v3inf
	bv.Velocity = Vector3.new(0, 0, 0)

	local bg = Instance.new("BodyGyro")
	bg.Name = gyroHandlerName
	bg.Parent = root
	bg.MaxTorque = v3inf
	bg.P = 1000
	bg.D = 50

	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = true end

	mfly1 = RunService.RenderStepped:Connect(function()
		if FLYING and root and char:FindFirstChildOfClass("Humanoid") then
			local speed = (vfly and vehicleflyspeed or iyflyspeed) * 50
			bg.CFrame = camera.CFrame

			local moveVector = Vector3.new(0, 0, 0)
			if controlModule then
				moveVector = controlModule:GetMoveVector()
			end

			if moveVector.Magnitude > 0 then
				bv.Velocity = (camera.CFrame.LookVector * -moveVector.Z + camera.CFrame.RightVector * moveVector.X) * speed
			else
				bv.Velocity = Vector3.new(0, 0, 0)
			end
		else
			unmobilefly(speaker)
		end
	end)
end

-- PC Fly 실행
local function sFLY(vfly)
	local plr = Players.LocalPlayer
	local char = plr.Character or plr.CharacterAdded:Wait()
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		repeat task.wait() until char:FindFirstChildOfClass("Humanoid")
		humanoid = char:FindFirstChildOfClass("Humanoid")
	end

	if flyKeyDown then flyKeyDown:Disconnect() end
	if flyKeyUp then flyKeyUp:Disconnect() end

	local T = getRoot(char)
	if not T then return end

	if workspace.CurrentCamera and not previousCameraType then
		previousCameraType = workspace.CurrentCamera.CameraType
	end

	local CONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
	local lCONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
	local SPEED = 0

	local function FLY()
		FLYING = true
		local BG = Instance.new("BodyGyro")
		local BV = Instance.new("BodyVelocity")
		BG.P = 9e4
		BG.Parent = T
		BV.Parent = T
		BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		BG.CFrame = T.CFrame
		BV.Velocity = Vector3.new(0, 0, 0)
		BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)

		task.spawn(function()
			repeat task.wait()
				local camera = workspace.CurrentCamera
				local activeFlySpeed = (vfly and vehicleflyspeed or iyflyspeed)

				if not vfly and humanoid then
					humanoid.PlatformStand = true
				end

				if CONTROL.L + CONTROL.R ~= 0 or CONTROL.F + CONTROL.B ~= 0 or CONTROL.Q + CONTROL.E ~= 0 then
					SPEED = 50 * activeFlySpeed
				elseif SPEED ~= 0 then
					SPEED = 0
				end

				if (CONTROL.L + CONTROL.R) ~= 0 or (CONTROL.F + CONTROL.B) ~= 0 or (CONTROL.Q + CONTROL.E) ~= 0 then
					BV.Velocity = ((camera.CFrame.LookVector * (CONTROL.F + CONTROL.B)) + ((camera.CFrame * CFrame.new(CONTROL.L + CONTROL.R, (CONTROL.F + CONTROL.B + CONTROL.Q + CONTROL.E) * 0.2, 0).p) - camera.CFrame.p)) * SPEED
					lCONTROL = {F = CONTROL.F, B = CONTROL.B, L = CONTROL.L, R = CONTROL.R}
				elseif (CONTROL.L + CONTROL.R) == 0 and (CONTROL.F + CONTROL.B) == 0 and (CONTROL.Q + CONTROL.E) == 0 and SPEED ~= 0 then
					BV.Velocity = ((camera.CFrame.LookVector * (lCONTROL.F + lCONTROL.B)) + ((camera.CFrame * CFrame.new(lCONTROL.L + lCONTROL.R, (lCONTROL.F + lCONTROL.B + lCONTROL.Q + lCONTROL.E) * 0.2, 0).p) - camera.CFrame.p)) * SPEED
				else
					BV.Velocity = Vector3.new(0, 0, 0)
				end
				BG.CFrame = camera.CFrame
			until not FLYING

			CONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
			lCONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
			SPEED = 0
			BG:Destroy()
			BV:Destroy()

			if humanoid then humanoid.PlatformStand = false end
		end)
	end

	flyKeyDown = UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		local mult = (vfly and vehicleflyspeed or iyflyspeed)
		if input.KeyCode == Enum.KeyCode.W then
			CONTROL.F = mult
		elseif input.KeyCode == Enum.KeyCode.S then
			CONTROL.B = -mult
		elseif input.KeyCode == Enum.KeyCode.A then
			CONTROL.L = -mult
		elseif input.KeyCode == Enum.KeyCode.D then
			CONTROL.R = mult
		elseif input.KeyCode == Enum.KeyCode.E and QEfly then
			CONTROL.Q = mult * 2
		elseif input.KeyCode == Enum.KeyCode.Q and QEfly then
			CONTROL.E = -mult * 2
		end
		pcall(function() workspace.CurrentCamera.CameraType = Enum.CameraType.Track end)
	end)

	flyKeyUp = UserInputService.InputEnded:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.W then
			CONTROL.F = 0
		elseif input.KeyCode == Enum.KeyCode.S then
			CONTROL.B = 0
		elseif input.KeyCode == Enum.KeyCode.A then
			CONTROL.L = 0
		elseif input.KeyCode == Enum.KeyCode.D then
			CONTROL.R = 0
		elseif input.KeyCode == Enum.KeyCode.E then
			CONTROL.Q = 0
		elseif input.KeyCode == Enum.KeyCode.Q then
			CONTROL.E = 0
		end
	end)

	FLY()
end

-- 비행 중단 (PC & Mobile 공통)
local function NOFLY()
	FLYING = false
	unmobilefly(LocalPlayer)
	if flyKeyDown then flyKeyDown:Disconnect() flyKeyDown = nil end
	if flyKeyUp then flyKeyUp:Disconnect() flyKeyUp = nil end
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
		LocalPlayer.Character:FindFirstChildOfClass("Humanoid").PlatformStand = false
	end
	restoreCameraType()
end

-- ==========================================
-- 5. ESP 시스템 구현
-- ==========================================
local function removeESP(player)
	if activeHighlights[player] then
		activeHighlights[player]:Destroy()
		activeHighlights[player] = nil
	end
	if activeBillboards[player] then
		activeBillboards[player]:Destroy()
		activeBillboards[player] = nil
	end
	if activeTracers[player] then
		if activeTracers[player].Beam then activeTracers[player].Beam:Destroy() end
		if activeTracers[player].Attachment then activeTracers[player].Attachment:Destroy() end
		if activeTracers[player].LocalAttachment then activeTracers[player].LocalAttachment:Destroy() end
		activeTracers[player] = nil
	end
	if connections[player] then
		connections[player]:Disconnect()
		connections[player] = nil
	end
end

local function applyESP(player, character)
	if not character or not character:FindFirstChild("HumanoidRootPart") or not character:FindFirstChild("Head") then return end

	if teamCheckActive and player.Team ~= nil and player.Team == LocalPlayer.Team then
		removeESP(player)
		return
	end

	removeESP(player)

	if espBoxActive then
		local highlight = Instance.new("Highlight")
		highlight.Name = "ESP_Box"
		highlight.FillColor = getBaseColor()
		highlight.FillTransparency = 0.5
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		highlight.OutlineTransparency = 0
		highlight.Adornee = character
		highlight.Parent = character
		activeHighlights[player] = highlight
	end

	if espNameActive then
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "ESP_NameTag"
		billboard.Adornee = character:FindFirstChild("Head")
		billboard.Size = UDim2.new(0, 150, 0, 30)
		billboard.StudsOffset = Vector3.new(0, 2.5, 0)
		billboard.AlwaysOnTop = true

		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "InfoLabel"
		textLabel.Size = UDim2.new(1, 0, 1, 0)
		textLabel.BackgroundTransparency = 1
		textLabel.Text = player.DisplayName .. " [0m]"
		textLabel.TextColor3 = getBaseColor()
		textLabel.TextStrokeTransparency = 0
		textLabel.Font = Enum.Font.GothamBold
		textLabel.TextSize = 13
		textLabel.Parent = billboard

		billboard.Parent = character
		activeBillboards[player] = billboard
	end

	if espLineActive then
		local targetHRP = character:FindFirstChild("HumanoidRootPart")
		local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if targetHRP and myHRP then
			local targetAttachment = Instance.new("Attachment")
			targetAttachment.Parent = targetHRP

			local localAttachment = Instance.new("Attachment")
			localAttachment.Position = Vector3.new(0, -2, 0)
			localAttachment.Parent = myHRP

			local beam = Instance.new("Beam")
			beam.Name = "ESP_Tracer"
			beam.Attachment0 = localAttachment
			beam.Attachment1 = targetAttachment
			beam.Width0 = 0.08
			beam.Width1 = 0.08
			beam.Color = ColorSequence.new(getBaseColor())
			beam.FaceCamera = true
			beam.Parent = character

			activeTracers[player] = {
				Beam = beam,
				Attachment = targetAttachment,
				LocalAttachment = localAttachment
			}
		end
	end
end

local function addESP(player)
	if player == LocalPlayer then return end

	if player.Character then
		applyESP(player, player.Character)
	end

	connections[player] = player.CharacterAdded:Connect(function(newCharacter)
		task.wait(0.2)
		applyESP(player, newCharacter)
	end)
end

local function refreshAllESP()
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			if espBoxActive or espNameActive or espLineActive then
				addESP(player)
			else
				removeESP(player)
			end
		end
	end
end

-- ==========================================
-- 6. 실시간 업데이트 및 슬라이더 로직
-- ==========================================
local function processNoclip()
	if not noclipActive then return end
	local myChar = LocalPlayer.Character
	if not myChar then return end

	for _, part in ipairs(myChar:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end
end

RunService.Stepped:Connect(processNoclip)

RunService.RenderStepped:Connect(function(deltaTime)
	local myChar = LocalPlayer.Character
	local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local myHumanoid = myChar and myChar:FindFirstChildOfClass("Humanoid")
	local camera = workspace.CurrentCamera

	if fovRainbowActive then
		fovHue = (fovHue + deltaTime * 0.45) % 1
		local currentFovColor = Color3.fromHSV(fovHue, 0.85, 1)
		FovStroke.Color = currentFovColor
		FovColorStatusLabel.TextColor3 = currentFovColor
	end

	if myHumanoid and speedActive then
		myHumanoid.WalkSpeed = targetSpeed
	end

	if aimbotActive and camera then
		local targetPart = getClosestTargetInFov(camera)
		if targetPart then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, targetPart.Position)
		end
	end

	local currentColor = getBaseColor()
	if rainbowActive then
		hue = (hue + deltaTime * 0.4) % 1
		currentColor = Color3.fromHSV(hue, 0.8, 1)
	end

	for player, billboard in pairs(activeBillboards) do
		if billboard and billboard:FindFirstChild("InfoLabel") and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			local label = billboard.InfoLabel
			if myHRP then
				local dist = math.floor((myHRP.Position - player.Character.HumanoidRootPart.Position).Magnitude)
				label.Text = string.format("%s [%dm]", player.DisplayName, dist)
			end
			if rainbowActive then
				label.TextColor3 = currentColor
			end
		end
	end

	if rainbowActive then
		for _, highlight in pairs(activeHighlights) do
			if highlight then highlight.FillColor = currentColor end
		end
		for _, tracerData in pairs(activeTracers) do
			if tracerData and tracerData.Beam then
				tracerData.Beam.Color = ColorSequence.new(currentColor)
			end
		end
	end
end)

-- 슬라이더 핸들링
local isSliding = false
local isFlySliding = false
local isFovSliding = false

local function updateSlider(input)
	local trackAbsPos = SliderTrack.AbsolutePosition.X
	local trackAbsSize = SliderTrack.AbsoluteSize.X
	if trackAbsSize <= 0 then return end

	local scale = math.clamp((input.Position.X - trackAbsPos) / trackAbsSize, 0, 1)
	SliderFill.Size = UDim2.new(scale, 0, 1, 0)
	SliderKnob.Position = UDim2.new(scale, -9, 0.5, -9)

	targetSpeed = math.floor(minSpeed + (scale * (maxSpeed - minSpeed)))
	SpeedValLabel.Text = "Speed: " .. tostring(targetSpeed)

	if speedActive and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
		LocalPlayer.Character.Humanoid.WalkSpeed = targetSpeed
	end
end

SliderTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isSliding = true
		updateSlider(input)
	end
end)

SliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isSliding = true
		updateSlider(input)
	end
end)

local function updateFlySlider(input)
	local trackAbsPos = FlySliderTrack.AbsolutePosition.X
	local trackAbsSize = FlySliderTrack.AbsoluteSize.X
	if trackAbsSize <= 0 then return end

	local scale = math.clamp((input.Position.X - trackAbsPos) / trackAbsSize, 0, 1)
	FlySliderFill.Size = UDim2.new(scale, 0, 1, 0)
	FlySliderKnob.Position = UDim2.new(scale, -9, 0.5, -9)

	local speedVal = math.floor(minFlySpeed + (scale * (maxFlySpeed - minFlySpeed)))
	iyflyspeed = speedVal
	vehicleflyspeed = speedVal
	FlySpeedValLabel.Text = "Fly Speed: " .. tostring(speedVal)
end

FlySliderTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isFlySliding = true
		updateFlySlider(input)
	end
end)

FlySliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isFlySliding = true
		updateFlySlider(input)
	end
end)

local function updateFovSlider(input)
	local trackAbsPos = FovSliderTrack.AbsolutePosition.X
	local trackAbsSize = FovSliderTrack.AbsoluteSize.X
	if trackAbsSize <= 0 then return end

	local scale = math.clamp((input.Position.X - trackAbsPos) / trackAbsSize, 0, 1)
	FovSliderFill.Size = UDim2.new(scale, 0, 1, 0)
	FovSliderKnob.Position = UDim2.new(scale, -9, 0.5, -9)

	fovRadius = math.floor(minFovRadius + (scale * (maxFovRadius - minFovRadius)))
	FovValLabel.Text = "FOV: " .. tostring(fovRadius)
	updateFovVisual()
end

FovSliderTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isFovSliding = true
		updateFovSlider(input)
	end
end)

FovSliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isFovSliding = true
		updateFovSlider(input)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if isSliding then updateSlider(input)
		elseif isFlySliding then updateFlySlider(input)
		elseif isFovSliding then updateFovSlider(input) end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isSliding = false
		isFlySliding = false
		isFovSliding = false
	end
end)

-- ==========================================
-- 7. 토글 애니메이션 & 이벤트 연결
-- ==========================================
local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function animateToggle(btn, ball, state)
	if state then
		TweenService:Create(btn, tweenInfo, {BackgroundColor3 = Color3.fromRGB(0, 180, 90)}):Play()
		TweenService:Create(ball, tweenInfo, {Position = UDim2.new(1, -21, 0.5, -9)}):Play()
	else
		TweenService:Create(btn, tweenInfo, {BackgroundColor3 = Color3.fromRGB(50, 50, 50)}):Play()
		TweenService:Create(ball, tweenInfo, {Position = UDim2.new(0, 3, 0.5, -9)}):Play()
	end
end

BoxToggleBtn.MouseButton1Click:Connect(function()
	espBoxActive = not espBoxActive
	animateToggle(BoxToggleBtn, BoxToggleBall, espBoxActive)
	refreshAllESP()
end)

NameToggleBtn.MouseButton1Click:Connect(function()
	espNameActive = not espNameActive
	animateToggle(NameToggleBtn, NameToggleBall, espNameActive)
	refreshAllESP()
end)

LineToggleBtn.MouseButton1Click:Connect(function()
	espLineActive = not espLineActive
	animateToggle(LineToggleBtn, LineToggleBall, espLineActive)
	refreshAllESP()
end)

TeamToggleBtn.MouseButton1Click:Connect(function()
	teamCheckActive = not teamCheckActive
	animateToggle(TeamToggleBtn, TeamToggleBall, teamCheckActive)
	refreshAllESP()
end)

RainbowToggleBtn.MouseButton1Click:Connect(function()
	rainbowActive = not rainbowActive
	animateToggle(RainbowToggleBtn, RainbowToggleBall, rainbowActive)
	if not rainbowActive then
		local stdColor = getBaseColor()
		for _, h in pairs(activeHighlights) do if h then h.FillColor = stdColor end end
		for _, b in pairs(activeBillboards) do if b and b:FindFirstChild("InfoLabel") then b.InfoLabel.TextColor3 = stdColor end end
		for _, t in pairs(activeTracers) do if t and t.Beam then t.Beam.Color = ColorSequence.new(stdColor) end end
	end
end)

AimbotToggleBtn.MouseButton1Click:Connect(function()
	aimbotActive = not aimbotActive
	animateToggle(AimbotToggleBtn, AimbotToggleBall, aimbotActive)
	updateFovVisual()
end)

WallCheckToggleBtn.MouseButton1Click:Connect(function()
	wallCheckActive = not wallCheckActive
	animateToggle(WallCheckToggleBtn, WallCheckToggleBall, wallCheckActive)
end)

AimbotTeamToggleBtn.MouseButton1Click:Connect(function()
	aimbotTeamCheckActive = not aimbotTeamCheckActive
	animateToggle(AimbotTeamToggleBtn, AimbotTeamToggleBall, aimbotTeamCheckActive)
end)

SpeedToggleBtn.MouseButton1Click:Connect(function()
	speedActive = not speedActive
	animateToggle(SpeedToggleBtn, SpeedToggleBall, speedActive)
	local myHumanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if speedActive then
		if myHumanoid then
			originalSpeed = myHumanoid.WalkSpeed
			myHumanoid.WalkSpeed = targetSpeed
		end
	else
		if myHumanoid then myHumanoid.WalkSpeed = originalSpeed end
	end
end)

NoclipToggleBtn.MouseButton1Click:Connect(function()
	noclipActive = not noclipActive
	animateToggle(NoclipToggleBtn, NoclipToggleBall, noclipActive)
	if not noclipActive and LocalPlayer.Character then
		for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				part.CanCollide = true
			end
		end
	end
end)

InfJumpToggleBtn.MouseButton1Click:Connect(function()
	infJumpActive = not infJumpActive
	animateToggle(InfJumpToggleBtn, InfJumpToggleBall, infJumpActive)
	if infJumpConnection then infJumpConnection:Disconnect() infJumpConnection = nil end
	infJumpDebounce = false

	if infJumpActive then
		infJumpConnection = UserInputService.JumpRequest:Connect(function()
			if not infJumpDebounce then
				local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					infJumpDebounce = true
					hum:ChangeState(Enum.HumanoidStateType.Jumping)
					task.wait(0.1)
					infJumpDebounce = false
				end
			end
		end)
	end
end)

-- Fly 토글 버튼 이벤트 (기기 타입 자동 처리)
FlyToggleBtn.MouseButton1Click:Connect(function()
	if FLYING then
		NOFLY()
		animateToggle(FlyToggleBtn, FlyToggleBall, false)
	else
		if UserInputService.TouchEnabled then
			mobilefly(LocalPlayer, false)
		else
			sFLY(false)
		end
		animateToggle(FlyToggleBtn, FlyToggleBall, true)
	end
end)

-- 창 최소화 / 복원
local animInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local originalSize = UDim2.new(0, 580, 0, 420)

MinimizeBtn.MouseButton1Click:Connect(function()
	local tween = TweenService:Create(MainFrame, animInfo, {Size = UDim2.new(0, 580, 0, 0)})
	tween:Play()
	tween.Completed:Connect(function()
		MainFrame.Visible = false
		OpenButton.Visible = true
	end)
end)

OpenButton.MouseButton1Click:Connect(function()
	OpenButton.Visible = false
	MainFrame.Size = UDim2.new(0, 580, 0, 0)
	MainFrame.Visible = true
	TweenService:Create(MainFrame, animInfo, {Size = originalSize}):Play()
end)

-- 플레이어 / 캐릭터 이벤트 핸들러
Players.PlayerAdded:Connect(function(player)
	player:GetPropertyChangedSignal("Team"):Connect(function() refreshAllESP() end)
end)

Players.PlayerRemoving:Connect(function(player)
	removeESP(player)
end)

LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
	if teamCheckActive then refreshAllESP() end
end)

LocalPlayer.CharacterAdded:Connect(function(newChar)
	task.wait(0.5)
	refreshAllESP()

	local hum = newChar:FindFirstChildOfClass("Humanoid")
	if hum then
		if speedActive then
			hum.WalkSpeed = targetSpeed
		else
			originalSpeed = hum.WalkSpeed
		end
	end

	infJumpDebounce = false

	if FLYING then
		NOFLY()
		animateToggle(FlyToggleBtn, FlyToggleBall, false)
	end
end)
