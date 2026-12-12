-- Estudant Project X v1.0.1
if not getgenv then
	function getgenv()
		return _G
	end
end

if not gethui then
	function gethui()
		return game:GetService("CoreGui")
	end
end

if not cloneref then
	function cloneref(instance)
		return instance
	end
end

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")

local Custom = {} do
  Custom.ColorRGB = Color3.fromRGB(250, 7, 7)

  function Custom:Create(Name, Properties, Parent)
    local _instance = Instance.new(Name)

    for i, v in pairs(Properties) do
      _instance[i] = v
    end

    if Parent then
      _instance.Parent = Parent
    end

    return _instance
  end

  function Custom:EnabledAFK()
    Player.Idled:Connect(function()
      VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
      task.wait(1)
      VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    end)
  end
end

Custom:EnabledAFK()

local function OpenClose()
  local ScreenGui = Custom:Create("ScreenGui", {
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
  }, RunService:IsStudio() and Player.PlayerGui or (gethui() or cloneref(game:GetService("CoreGui")) or game:GetService("CoreGui")))

  local Close_ImageButton = Custom:Create("ImageButton", {
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BorderColor3 = Color3.fromRGB(255, 0, 0),
    BackgroundTransparency = 1,
    Position = UDim2.new(0.1021, 0, 0.0743, 0),
    Size = UDim2.new(0, 59, 0, 49),
    Image = "rbxassetid://136890595976124",
    Visible = false,
  }, ScreenGui)

  local UICorner = Custom:Create("UICorner", {
    Name = "MainCorner",
    CornerRadius = UDim.new(0, 9),
  }, Close_ImageButton)

  local dragging, dragStart, startPos = false, nil, nil

  local function UpdateDraggable(input)
    local delta = input.Position - dragStart
    Close_ImageButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
  end

  Close_ImageButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
      dragging = true
      dragStart = input.Position
      startPos = Close_ImageButton.Position

      input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
          dragging = false
        end
      end)
    end
  end)

  Close_ImageButton.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
      UpdateDraggable(input)
    end
  end)

  return Close_ImageButton
end

local Open_Close = OpenClose()

local function MakeDraggable(topbarobject, object)
  local dragging, dragStart, startPos = false, nil, nil

  local function UpdatePos(input)
    local scale = 1
    local parent = object.Parent
    local uiScale = parent and parent:FindFirstChildOfClass("UIScale")
    if uiScale then scale = uiScale.Scale end
    local delta = (input.Position - dragStart) / scale
    local newPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    object.Position = newPos
  end

  topbarobject.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      dragging = true
      dragStart = input.Position
      startPos = object.Position

      input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
          dragging = false
        end
      end)
    end
  end)

  topbarobject.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
      UpdatePos(input)
    end
  end)
end

function CircleClick(Button, X, Y)
	task.spawn(function()
		Button.ClipsDescendants = true
		
		local Circle = Instance.new("ImageLabel")
		Circle.Image = "rbxassetid://106471194043211"
		Circle.ImageColor3 = Color3.fromRGB(80, 80, 80)
		Circle.ImageTransparency = 0.8999999761581421
		Circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Circle.BackgroundTransparency = 1
		Circle.ZIndex = 10
		Circle.Name = "Circle"
		Circle.Parent = Button
		
		local NewX = X - Button.AbsolutePosition.X
		local NewY = Y - Button.AbsolutePosition.Y
		Circle.Position = UDim2.new(0, NewX, 0, NewY)

		local Size = math.max(Button.AbsoluteSize.X, Button.AbsoluteSize.Y) * 1.5

		local Time = 0.5
		local TweenInfo = TweenInfo.new(Time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

		local Tween = TweenService:Create(Circle, TweenInfo, {
			Size = UDim2.new(0, Size, 0, Size),
			Position = UDim2.new(0.5, -Size/2, 0.5, -Size/2)
		})
		
		Tween:Play()
		
		Tween.Completed:Connect(function()
			for i = 1, 10 do
				Circle.ImageTransparency = Circle.ImageTransparency + 0.01
				wait(Time / 10)
			end
			Circle:Destroy()
		end)
	end)
end

local Speed_Library, Notification = {}, {}

Speed_Library.Unloaded = false

function Speed_Library:SetNotification(Config)
  local Title = Config[1] or Config.Title or ""
  local Description = Config[2] or Config.Description or ""
	local Content = Config[3] or Config.Content or ""
  local Time = Config[5] or Config.Time or 0.5
  local Delay = Config[6] or Config.Delay or 5

  local NotificationGui = Custom:Create("ScreenGui", {
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
  }, RunService:IsStudio() and Player.PlayerGui or (gethui() or cloneref(game:GetService("CoreGui")) or game:GetService("CoreGui")))

  local NotificationLayout = Custom:Create("Frame", {
    AnchorPoint = Vector2.new(1, 1),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.999,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(1, -30, 1, -30),
    Size = UDim2.new(0, 320, 1, 0),
    Name = "NotificationLayout"
  }, NotificationGui)

  local Count = 0

  NotificationLayout.ChildRemoved:Connect(function()
    Count = 0
    local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
    
    for _, v in ipairs(NotificationLayout:GetChildren()) do
      local NewPOS = UDim2.new(0, 0, 1, -((v.Size.Y.Offset + 12) * Count))
      local tween = TweenService:Create(v, tweenInfo, {Position = NewPOS})
      tween:Play()
      Count = Count + 1
    end
  end)

  local _Count = 0
  for _, v in ipairs(NotificationLayout:GetChildren()) do
    _Count = -(v.Position.Y.Offset) + v.Size.Y.Offset + 12
  end

  local NotificationFrame = Custom:Create("Frame", {
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 150),
    Name = "NotificationFrame",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 0, 1, -(_Count))
  }, NotificationLayout)

  local NotificationFrameReal = Custom:Create("Frame", {
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(0, 400, 0, 0),
    Size = UDim2.new(1, 0, 1, 0),
    Name = "NotificationFrameReal"
  }, NotificationFrame)

  Custom:Create("UICorner", {
    CornerRadius = UDim.new(0, 8)
  }, NotificationFrameReal)

  local DropShadowHolder = Custom:Create("Frame", {
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 0,
    Name = "DropShadowHolder",
    Parent = NotificationFrameReal
  })

  local DropShadow = Custom:Create("ImageLabel", {
    Image = "",
    ImageColor3 = Color3.fromRGB(0, 0, 0),
    ImageTransparency = 0.5,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(49, 49, 450, 450),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(1, 47, 1, 47),
    ZIndex = 0,
    Name = "DropShadow",
    Parent = DropShadowHolder
  })
 
  local Top = Custom:Create("Frame", {
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.999,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 36),
    Name = "Top",
    Parent = NotificationFrameReal
  })

  local TextLabel = Custom:Create("TextLabel", {
    Font = Enum.Font.GothamBold,
    Text = Title,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.999,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.new(0, 10, 0, 0),
    Parent = Top
  })

  Custom:Create("UIStroke", {
    Color = Color3.fromRGB(255, 255, 255),
    Thickness = 0.3,
    Parent = TextLabel
  })

  Custom:Create("UICorner", {
    Parent = Top,
    CornerRadius = UDim.new(0, 5)
  })

  local TextLabel1 = Custom:Create("TextLabel", {
    Font = Enum.Font.GothamBold,
    Text = Description,
    TextColor3 = Custom.ColorRGB,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.999,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.new(0, TextLabel.TextBounds.X + 15, 0, 0),
    Parent = Top
  })

  Custom:Create("UIStroke", {
    Color = Custom.ColorRGB,
    Thickness = 0.4,
    Parent = TextLabel1
  })

  local Close = Custom:Create("TextButton", {
    Font = Enum.Font.SourceSans,
    Text = "X",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 18,
    AnchorPoint = Vector2.new(1, 0.5),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.999,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(1, -5, 0.5, 0),
    Size = UDim2.new(0, 25, 0, 25),
    Name = "Close",
    Parent = Top
  })

  local TextLabel2 = Custom:Create("TextLabel", {
    Font = Enum.Font.GothamBold,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 13,
    Text = Content,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.999,
    TextColor3 = Color3.fromRGB(150, 150, 150),
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(0, 10, 0, 27),
    Size = UDim2.new(1, -20, 0, 13),
    Parent = NotificationFrameReal
  })

  TextLabel2.Size = UDim2.new(1, -20, 0, 13 + (13 * (TextLabel2.TextBounds.X // TextLabel2.AbsoluteSize.X)))
  TextLabel2.TextWrapped = true

  if TextLabel2.AbsoluteSize.Y < 27 then
    NotificationFrame.Size = UDim2.new(1, 0, 0, 65)
  else
    NotificationFrame.Size = UDim2.new(1, 0, 0, TextLabel2.AbsoluteSize.Y + 40)
  end

  local Waitted = false

  function Notification:Close()
    if Waitted then return false end
    Waitted = true

    local tween = TweenService:Create(NotificationFrameReal,TweenInfo.new(tonumber(Time), Enum.EasingStyle.Back, Enum.EasingDirection.InOut),{Position = UDim2.new(0, 400, 0, 0)})
    tween:Play()

    task.wait(tonumber(Time) / 1.2)

    NotificationFrame:Destroy()

    Waitted = false
  end

  Close.Activated:Connect(function()
    Notification:Close()
	end)

  TweenService:Create(NotificationFrameReal, TweenInfo.new(tonumber(Time), Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {Position = UDim2.new(0, 0, 0, 0)} ):Play()
  task.wait(tonumber(Delay))
  Notification:Close()

  return Notification
end

function Speed_Library:CreateWindow(Config)
  local Title = Config[1] or Config.Title or ""
  local Description = Config[2] or Config.Description or ""
  local TabWidth = Config[3] or Config["Tab Width"] or 120
  local SizeUi = Config[4] or Config.SizeUi or UDim2.fromOffset(550, 315)

  local Funcs = {}

  local SpeedHubXGui = Custom:Create("ScreenGui", {
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
  }, RunService:IsStudio() and Player.PlayerGui or (gethui() or cloneref(game:GetService("CoreGui")) or game:GetService("CoreGui")))

  local DropShadowHolder = Custom:Create("Frame", {
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 455, 0, 350),
    ZIndex = 0,
    Name = "DropShadowHolder",
    Position = UDim2.new(0, (SpeedHubXGui.AbsoluteSize.X // 2 - 455 // 2), 0, (SpeedHubXGui.AbsoluteSize.Y // 2 - 350 // 2))
  }, SpeedHubXGui)

  local DropShadow = Custom:Create("ImageLabel", {
    Image = "",
    ImageColor3 = Color3.fromRGB(15, 15, 15),
    ImageTransparency = 0.5,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(49, 49, 450, 450),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = SizeUi,
    ZIndex = 0,
    Name = "DropShadow"
  }, DropShadowHolder)

  local Main = Custom:Create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(15, 15, 15),
    BackgroundTransparency = 0.1,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = SizeUi,
    Name = "Main"
  }, DropShadow)

  Custom:Create("UICorner", {}, Main)

  Custom:Create("UIStroke", {
    Color = Color3.fromRGB(50, 50, 50),
    Thickness = 1.6
  }, Main)

  local Top = Custom:Create("Frame", {
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 38),
    Name = "Top"
  }, Main)

  local TextLabel = Custom:Create("TextLabel", {
    Font = Enum.Font.GothamBold,
    Text = Title,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Size = UDim2.new(1, -100, 1, 0),
    Position = UDim2.new(0, 10, 0, 0)
  }, Top)

  Custom:Create("UICorner", {}, Top)

  local TextLabel1 = Custom:Create("TextLabel", {
    Font = Enum.Font.GothamBold,
    Text = Description,
    TextColor3 = Custom.ColorRGB,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Size = UDim2.new(1, -(TextLabel.TextBounds.X + 104), 1, 0),
    Position = UDim2.new(0, TextLabel.TextBounds.X + 15, 0, 0)
  }, Top)

  Custom:Create("UIStroke", {
    Color = Custom.ColorRGB,
    Thickness = 0.4
  }, TextLabel1)

  local Close = Custom:Create("TextButton", {
    Font = Enum.Font.SourceSans,
    Text = "X",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 18,
    AnchorPoint = Vector2.new(1, 0.5),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(1, -8, 0.5, 0),
    Size = UDim2.new(0, 25, 0, 25),
    Name = "Close"
  }, Top)

  local Min = Custom:Create("TextButton", {
    Font = Enum.Font.SourceSans,
    Text = "-", 
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 18,
    AnchorPoint = Vector2.new(1, 0.5),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(1, -42, 0.5, 0),
    Size = UDim2.new(0, 25, 0, 25),
    Name = "Min"
}, Top)

  local LayersTab = Custom:Create("Frame", {
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(0, 9, 0, 50),
    Size = UDim2.new(0, TabWidth, 1, -59),
    Name = "LayersTab"
  }, Main)

  Custom:Create("UICorner", {
    CornerRadius = UDim.new(0, 2)
  }, LayersTab)

  Custom:Create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.85,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(0.5, 0, 0, 38),
    Size = UDim2.new(1, 0, 0, 1),
    Name = "DecideFrame"
  }, Main)

  local Layers = Custom:Create("Frame", {
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Position = UDim2.new(0, TabWidth + 18, 0, 50),
    Size = UDim2.new(1, -(TabWidth + 9 + 18), 1, -59),
    Name = "Layers"
  }, Main)

  Custom:Create("UICorner", {
    CornerRadius = UDim.new(0, 2)
  }, Layers)

  local NameTab = Custom:Create("TextLabel", {
    Font = Enum.Font.GothamBold,
    Text = "",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 24,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 30),
    Name = "NameTab"
  }, Layers)

  local LayersReal = Custom:Create("Frame", {
    AnchorPoint = Vector2.new(0, 1),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Position = UDim2.new(0, 0, 1, 0),
    Size = UDim2.new(1, 0, 1, -33),
    Name = "LayersReal"
  }, Layers)

  local LayersFolder = Custom:Create("Folder", {
    Name = "LayersFolder"
  }, LayersReal)

  local LayersPageLayout = Custom:Create("UIPageLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Name = "LayersPageLayout",
    TweenTime = 0.5,
    EasingDirection = Enum.EasingDirection.InOut,
    EasingStyle = Enum.EasingStyle.Quad
  }, LayersFolder)

  local ScrollTab = Custom:Create("ScrollingFrame", {
    CanvasSize = UDim2.new(0, 0, 2.10000002, 0),
    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
    ScrollBarThickness = 0,
    Active = true,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9990000128746033,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, -10),
    Name = "ScrollTab"
  }, LayersTab)

  local UIListLayout = Custom:Create("UIListLayout", {
    Padding = UDim.new(0, 0),
    SortOrder = Enum.SortOrder.LayoutOrder
  }, ScrollTab)

  local function UpdateSize()
    local _Total = 0

		for _, v in pairs(ScrollTab:GetChildren()) do
			if v.Name ~= "UIListLayout" then
				_Total = _Total + 3 + v.Size.Y.Offset
			end
		end

		ScrollTab.CanvasSize = UDim2.new(0, 0, 0, _Total)
  end

  ScrollTab.ChildAdded:Connect(UpdateSize)
  ScrollTab.ChildRemoved:Connect(UpdateSize)

  Min.Activated:Connect(function()
		CircleClick(Min, Player:GetMouse().X, Player:GetMouse().Y)
		DropShadowHolder.Visible = false

		if not Open_Close.Visible then Open_Close.Visible = true end
	end)

  Open_Close.Activated:Connect(function()
		DropShadowHolder.Visible = true
		if Open_Close.Visible then Open_Close.Visible = false end
	end)

  Close.Activated:Connect(function()
		CircleClick(Close, Player:GetMouse().X, Player:GetMouse().Y)
		DropShadowHolder.Visible = false
		Open_Close.Visible = true
	end)

  DropShadowHolder.Size = UDim2.new(0, 115 + TextLabel.TextBounds.X + 1 + TextLabel1.TextBounds.X, 0, 350)
	MakeDraggable(Top, DropShadowHolder)


  -- /// Blur

  local MoreBlur = Custom:Create("Frame", {
    AnchorPoint = Vector2.new(1, 1),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 1,
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Position = UDim2.new(1, 8, 1, 8),
    Size = UDim2.new(1, 154, 1, 54),
    Visible = false,
    Name = "MoreBlur"
  }, Layers)

  local DropShadowHolder1 = Custom:Create("Frame", {
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 0,
    Name = "DropShadowHolder"
  }, MoreBlur)

  local DropShadow1 = Custom:Create("ImageLabel", {
    Image = "",
    ImageColor3 = Color3.fromRGB(0, 0, 0),
    ImageTransparency = 0.5,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(49, 49, 450, 450),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(1, 35, 1, 35),
    ZIndex = 0,
    Name = "DropShadow"
  }, DropShadowHolder1)

  Custom:Create("UICorner", {}, MoreBlur)

  local ConnectButton = Custom:Create("TextButton", {
		Font = Enum.Font.SourceSans,
		Text = "",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextSize = 14,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.999,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		Name = "ConnectButton",
	}, MoreBlur)

  local DropdownSelect = Custom:Create("Frame", {
    AnchorPoint = Vector2.new(1, 0.5),
    BackgroundColor3 = Color3.fromRGB(30, 30, 30),
    BorderColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    LayoutOrder = 1,
    Position = UDim2.new(1, 172, 0.5, 0),
    Size = UDim2.new(0, 160, 1, -16),
    Name = "DropdownSelect",
    ClipsDescendants = true,
  }, MoreBlur)

  ConnectButton.Activated:Connect(function()
    if MoreBlur.Visible then
      local tweenInfo = TweenInfo.new(0.2)

      local _Hide = TweenService:Create(MoreBlur, tweenInfo, {BackgroundTransparency = 0.999})
      local _Move = TweenService:Create(DropdownSelect, tweenInfo, {Position = UDim2.new(1, 172, 0.5, 0)})

      _Hide:Play()
      _Move:Play()
        
      task.wait(0.2)
      MoreBlur.Visible = false
    end
  end)

  Custom:Create("UICorner", {
    CornerRadius = UDim.new(0, 3),
    Parent = DropdownSelect
  })

  Custom:Create("UIStroke", {
    Color = Color3.fromRGB(255, 255, 255),
    Thickness = 2.5,
    Transparency = 0.8,
    Parent = DropdownSelect
  })

  local DropdownSelectReal = Custom:Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.999,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, -10, 1, -10),
		Name = "DropdownSelectReal",
		Parent = DropdownSelect
	})

  local DropdownFolder = Custom:Create("Folder", {
		Name = "DropdownFolder",
		Parent = DropdownSelectReal
	})

  local DropPageLayout = Custom:Create("UIPageLayout", {
    EasingDirection = Enum.EasingDirection.InOut,
    EasingStyle = Enum.EasingStyle.Quad,
    TweenTime = 0.01,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Archivable = false,
    Name = "DropPageLayout",
    Parent = DropdownFolder
  })

  -- /// Create Tab

  local Tabs = {}
  local CountTab = 0
  local CountDropdown = 0
  function Tabs:CreateTab(Config)
    local _Name = Config[1] or Config.Name or "" 
    local Icon = Config[2] or Config.Icon or ""
    
    local ScrolLayers = Custom:Create("ScrollingFrame", {
			ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80),
			ScrollBarThickness = 0,
			Active = true,
			LayoutOrder = CountTab,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.999,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Name = "ScrolLayers",
			Parent = LayersFolder
		})

    Custom:Create("UIListLayout", {
      Padding = UDim.new(0, 3),
      SortOrder = Enum.SortOrder.LayoutOrder,
      Parent = ScrolLayers
    })

    local Tab = Custom:Create("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = CountTab == 0 and 0.92 or 0.999,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			LayoutOrder = CountTab,
			Size = UDim2.new(1, 0, 0, 30),
			Name = "Tab",
			Parent = ScrollTab
		})

    Custom:Create("UICorner", {
      CornerRadius = UDim.new(0, 4),
      Parent = Tab
    })

    local TabButton = Custom:Create("TextButton", {
      Font = Enum.Font.GothamBold,
      Text = "",
      TextColor3 = Color3.fromRGB(255, 255, 255),
      TextSize = 13,
      TextXAlignment = Enum.TextXAlignment.Left,
      BackgroundColor3 = Color3.fromRGB(255, 255, 255),
      BackgroundTransparency = 0.999,
      BorderColor3 = Color3.fromRGB(0, 0, 0),
      BorderSizePixel = 0,
      Size = UDim2.new(1, 0, 1, 0),
      Name = "TabButton",
    }, Tab)

    Custom:Create("TextLabel", {
      Font = Enum.Font.GothamBold,
      Text = _Name,
      TextColor3 = Color3.fromRGB(255, 255, 255),
      TextSize = 13,
      TextXAlignment = Enum.TextXAlignment.Left,
      BackgroundColor3 = Color3.fromRGB(255, 255, 255),
      BackgroundTransparency = 0.999,
      BorderColor3 = Color3.fromRGB(0, 0, 0),
      BorderSizePixel = 0,
      Size = UDim2.new(1, 0, 1, 0),
      Position = UDim2.new(0, 30, 0, 0),
      Name = "TabName",
    }, Tab)

    Custom:Create("ImageLabel", {
      Image = Icon,
      BackgroundColor3 = Color3.fromRGB(255, 255, 255),
      BackgroundTransparency = 0.999,
      BorderColor3 = Color3.fromRGB(0, 0, 0),
      BorderSizePixel = 0,
      Position = UDim2.new(0, 9, 0, 7),
      Size = UDim2.new(0, 16, 0, 16),
      Name = "FeatureImg",
    }, Tab)

    if CountTab == 0 then
      LayersPageLayout:JumpToIndex(0)
      NameTab.Text = _Name
  
      local ChooseFrame = Custom:Create("Frame", {
        BackgroundColor3 = Custom.ColorRGB,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        Position = UDim2.new(0, 2, 0, 9),
        Size = UDim2.new(0, 1, 0, 12),
        Name = "ChooseFrame",
      }, Tab)
  
      Custom:Create("UIStroke", {
        Color = Custom.ColorRGB,
        Thickness = 1.6,
      }, ChooseFrame)
  
      Custom:Create("UICorner", {}, ChooseFrame)
    end

    TabButton.Activated:Connect(function()
      CircleClick(TabButton, Player:GetMouse().X, Player:GetMouse().Y)
      local FrameChoose = nil

      for _, s in pairs(ScrollTab:GetChildren()) do
        for _, v in pairs(s:GetChildren()) do
          if v.Name == "ChooseFrame" then
            FrameChoose = v
            break
          end
        end

        if FrameChoose then break end
      end
  
      if FrameChoose and Tab.LayoutOrder ~= LayersPageLayout.CurrentPage.LayoutOrder then
        for _, TabFrame in pairs(ScrollTab:GetChildren()) do
          if TabFrame.Name == "Tab" then
            TweenService:Create(TabFrame, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.999}):Play()
          end
        end
  
        local _TabT = TweenService:Create(Tab, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.92})
        local _FTween = TweenService:Create(FrameChoose, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { Position = UDim2.new(0, 2, 0, 9 + (33 * Tab.LayoutOrder)) })

        _TabT:Play()
        _FTween:Play()
  
        LayersPageLayout:JumpToIndex(Tab.LayoutOrder)
  
        task.wait(0.05)
        NameTab.Text = _Name
  
        TweenService:Create(FrameChoose, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Size = UDim2.new(0, 1, 0, 20)}):Play()
  
        task.wait(0.2)
        TweenService:Create(FrameChoose, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Size = UDim2.new(0, 1, 0, 12)}):Play()
      end
    end)

    --- /// Section
   
    local Sections, CountSection = {}, 0

    function Sections:AddSection(Title, OpenSection)
      local Title = Title or ""
      local OpenSection = OpenSection or false
  
      local Section = Custom:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.999,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = CountSection,
        Size = UDim2.new(1, 0, 0, 30),
        Name = "Section"
      }, ScrolLayers)
  
      local SectionReal = Custom:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.935,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        LayoutOrder = 1,
        Position = UDim2.new(0.5, 0, 0, 0),
        Size = UDim2.new(1, 1, 0, 30),
        Name = "SectionReal"
      }, Section)
  
      Custom:Create("UICorner", {
        CornerRadius = UDim.new(0, 4)
      }, SectionReal)
  
      local SectionButton = Custom:Create("TextButton", {
        Font = Enum.Font.SourceSans,
        Text = "",
        TextColor3 = Color3.fromRGB(0, 0, 0),
        TextSize = 14,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.9990000128746033,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        Name = "SectionButton"
      }, SectionReal)
  
      local FeatureFrame = Custom:Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.9990000128746033,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        Position = UDim2.new(1, -5, 0.5, 0),
        Size = UDim2.new(0, 20, 0, 20),
        Name = "FeatureFrame"
      }, SectionReal)
  
      local FeatureImg = Custom:Create("ImageLabel", {
        Image = "rbxassetid://125609963478878",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.9990000128746033,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Rotation = -90,
        Size = UDim2.new(1, 6, 1, 6),
        Name = "FeatureImg"
      }, FeatureFrame)
  
      local SectionTitle = Custom:Create("TextLabel", {
        Font = Enum.Font.GothamBold,
        Text = Title,
        TextColor3 = Color3.fromRGB(230, 230, 230),
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.9990000128746033,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        Position = UDim2.new(0, 10, 0.5, 0),
        Size = UDim2.new(1, -50, 0, 13),
        Name = "SectionTitle"
      }, SectionReal)
  
      local SectionDecideFrame = Custom:Create("Frame", {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 33),
        Size = UDim2.new(0, 0, 0, 2),
        Name = "SectionDecideFrame"
      }, Section)
      Custom:Create("UICorner", {}, SectionDecideFrame)
      Custom:Create("UIGradient", {
        Color = ColorSequence.new{
          ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 20)),
          ColorSequenceKeypoint.new(0.5, Custom.ColorRGB),
          ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
        }
      }, SectionDecideFrame)
  
      local SectionAdd = Custom:Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.9990000128746033,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = 1,
        Position = UDim2.new(0.5, 0, 0, 38),
        Size = UDim2.new(1, 0, 0, 100),
        Name = "SectionAdd"
      }, Section)
  
      Custom:Create("UICorner", {
        CornerRadius = UDim.new(0, 2)
      }, SectionAdd)
    
      Custom:Create("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder
      }, SectionAdd)
  
      local function UpdateSizeScroll()
        local OffsetY = 0
  
        for _, child in pairs(ScrolLayers:GetChildren()) do
          if child.Name ~= "UIListLayout" then
            OffsetY = OffsetY + 3 + child.Size.Y.Offset
          end
        end
        
        ScrolLayers.CanvasSize = UDim2.new(0, 0, 0, OffsetY)
      end
    
      local function UpdateSizeSection()
        if OpenSection then
          local SectionSizeYWitdh = 38
  
          for _, v in pairs(SectionAdd:GetChildren()) do
            if v.Name ~= "UIListLayout" and v.Name ~= "UICorner" then
              SectionSizeYWitdh = SectionSizeYWitdh + v.Size.Y.Offset + 3
            end
          end
    
          TweenService:Create(FeatureFrame, TweenInfo.new(0.1), {Rotation = 90}):Play()
          TweenService:Create(Section, TweenInfo.new(0.1), {Size = UDim2.new(1, 1, 0, SectionSizeYWitdh)}):Play()
          TweenService:Create(SectionAdd, TweenInfo.new(0.1), {Size = UDim2.new(1, 0, 0, SectionSizeYWitdh - 38)}):Play()
          TweenService:Create(SectionDecideFrame, TweenInfo.new(0.1), {Size = UDim2.new(1, 0, 0, 2)}):Play()
            
          task.wait(0.5)
          UpdateSizeScroll()
        end
      end
    
      local function ToggleSection()
        CircleClick(SectionButton, Player:GetMouse().X, Player:GetMouse().Y)
        
        if OpenSection then
          TweenService:Create(FeatureFrame, TweenInfo.new(0.1), {Rotation = 0}):Play()
          TweenService:Create(Section, TweenInfo.new(0.1), {Size = UDim2.new(1, 1, 0, 30)}):Play()
          TweenService:Create(SectionDecideFrame, TweenInfo.new(0.1), {Size = UDim2.new(0, 0, 0, 2)}):Play()
    
          OpenSection = false
          task.wait(0.1)
          UpdateSizeScroll()
        else
          OpenSection = true
          UpdateSizeSection()
        end
      end
    
      SectionButton.Activated:Connect(ToggleSection)
      SectionAdd.ChildAdded:Connect(UpdateSizeSection)
      SectionAdd.ChildRemoved:Connect(UpdateSizeSection)
    
      UpdateSizeScroll()

      local Item, ItemCount = {}, 0
      function Item:AddParagraph(Config)
        local Title = Config[1] or Config.Title or ""
        local Content = Config[2] or Config.Content or ""
        local SettingFuncs = {}

        local Paragraph = Custom:Create("Frame", {
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.935,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          LayoutOrder = ItemCount,
          Size = UDim2.new(1, 0, 0, 35),
          Name = "Paragraph",
        }, SectionAdd)
      
        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 4),
        }, Paragraph)

        local ParagraphTitle = Custom:Create("TextLabel", {
          Font = Enum.Font.GothamBold,
          Text = Title,
          TextColor3 = Color3.fromRGB(231, 231, 231),
          TextSize = 13,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextYAlignment = Enum.TextYAlignment.Top,
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderSizePixel = 0,
          Position = UDim2.new(0, 10, 0, 10),
          Size = UDim2.new(1, -16, 0, 13),
          Name = "ParagraphTitle",
        }, Paragraph)
      
        local ParagraphContent = Custom:Create("TextLabel", {
          Font = Enum.Font.GothamBold,
          Text = Content,
          TextColor3 = Color3.fromRGB(255, 255, 255),
          TextSize = 12,
          TextTransparency = 0.6,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextYAlignment = Enum.TextYAlignment.Bottom,
          BackgroundTransparency = 0.999,
          BorderSizePixel = 0,
          Position = UDim2.new(0, 10, 0, 23),
          Name = "ParagraphContent",
        }, Paragraph)

        local function UpdateParagraphSize()
          ParagraphContent.TextWrapped = false
          local lineCount = math.ceil(ParagraphContent.TextBounds.X / ParagraphContent.AbsoluteSize.X)

          ParagraphContent.Size = UDim2.new(1, -16, 0, 12 + (12 * lineCount))
          Paragraph.Size = UDim2.new(1, 0, 0, ParagraphContent.AbsoluteSize.Y + 33)
          ParagraphContent.TextWrapped = true

          UpdateSizeSection()
        end

        UpdateParagraphSize()

        ParagraphContent:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateParagraphSize)

        function SettingFuncs:Set(Config)
          local Title = Config[1] or Config.Title or ""
          local Content = Config[2] or Config.Content or ""

          ParagraphTitle.Text = Title
          ParagraphContent.Text = Content

          UpdateParagraphSize()
        end

        return SettingFuncs
      end

      function Item:AddSeperator(Config)
        local Title = Config[1] or Config.Title or ""
        local Sep_Funcs = {}

        local Seperator = Custom:Create("Frame", {
          BackgroundColor3 = Color3.fromRGB(70, 70, 70),
          BackgroundTransparency = 0.1,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 1,
          LayoutOrder = ItemCount,
          Size = UDim2.new(1, 0, 0, 30),
          Name = "Seperator",
        }, SectionAdd)
      
        local SeperatorTitle = Custom:Create("TextLabel", {
          Font = Enum.Font.GothamBold,
          Text = Title,
          TextColor3 = Color3.fromRGB(231, 231, 231),
          TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
          TextStrokeTransparency = 0.8,
          TextSize = 14,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextYAlignment = Enum.TextYAlignment.Center,
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          Position = UDim2.new(0, 12, 0, 0),
          Size = UDim2.new(1, -16, 1, 0),
          Name = "SeperatorTitle",
        }, Seperator)
        
        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 6),
        }, Seperator)
        
        local Gradient = Custom:Create("UIGradient", {
          Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 120, 120)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 120, 120))
          },
          Rotation = 90,
        }, Seperator)
  
        function Sep_Funcs:Set(Config)
          local Title = Config[1] or Config.Title or ""

          SeperatorTitle.Text = Title
        end

        ItemCount += 1
        return Sep_Funcs
      end

      function Item:AddLine()
        local LineFuncs = {}
    
        local Line = Custom:Create("Frame", {
          BackgroundColor3 = Color3.fromRGB(90, 90, 90),
          BackgroundTransparency = 0.2,
          BorderSizePixel = 0,
          LayoutOrder = ItemCount,
          Size = UDim2.new(1, 0, 0, 7),
          Name = "Line",
        }, SectionAdd)
    
        Custom:Create("UICorner", {CornerRadius = UDim.new(0, 3)}, Line)
    
        Custom:Create("UIGradient", {
          Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 80, 80)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 80, 80))
          },
          Rotation = 0,
        }, Line)
    
        ItemCount += 1
        return LineFuncs
     end

      function Item:AddButton(Config)
        local Title = Config[1] or Config.Title or ""
        local Content = Config[2] or Config.Content or ""
        local Icon = Config[3] or Config.Icon or "rbxassetid://7734010488"
        local Callback = Config[4] or Config.Callback or function() end
        local Funcs_Button = {}

        local Button = Custom:Create("Frame", {
					Name = "Button",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.935,
					BorderSizePixel = 0,
					LayoutOrder = ItemCount,
					Size = UDim2.new(1, 0, 0, 35)
				}, SectionAdd)

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 4)
        }, Button)

        Custom:Create("TextLabel", {
					Name = "ButtonTitle",
					Font = Enum.Font.GothamBold,
					Text = Title,
					TextColor3 = Color3.fromRGB(231, 231, 231),
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.999,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 10, 0, 10),
					Size = UDim2.new(1, -100, 0, 13)
				}, Button)

        local ButtonContent = Custom:Create("TextLabel", {
					Name = "ButtonContent",
					Font = Enum.Font.GothamBold,
					Text = Content,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 12,
					TextTransparency = 0.6,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Bottom,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.999,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 10, 0, 23),
					Size = UDim2.new(1, -100, 0, 12)
				}, Button)

        local function UpdateButtonSize()
          local _Height = 12 + (12 * (ButtonContent.TextBounds.X // ButtonContent.AbsoluteSize.X))
          ButtonContent.Size = UDim2.new(1, -100, 0, _Height)
          
          Button.Size = UDim2.new(1, 0, 0, ButtonContent.AbsoluteSize.Y + 33)
        end
      
        ButtonContent.TextWrapped = true
        UpdateButtonSize()
      
        ButtonContent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
          ButtonContent.TextWrapped = false
          UpdateButtonSize()
          ButtonContent.TextWrapped = true
          UpdateSizeSection()
        end)

        local ButtonButton = Custom:Create("TextButton", {
					Name = "ButtonButton",
					Font = Enum.Font.SourceSans,
					Text = "",
					TextColor3 = Color3.fromRGB(0, 0, 0),
					TextSize = 14,
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 0.999,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0)
				}, Button)

        local FeatureFrame1 = Custom:Create("Frame", {
					Name = "FeatureFrame",
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 0.999,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -15, 0.5, 0),
					Size = UDim2.new(0, 25, 0, 25)
				}, Button)

        Custom:Create("ImageLabel", {
          Name = "FeatureImg",
          Image = Icon,
          AnchorPoint = Vector2.new(0.5, 0.5),
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderSizePixel = 0,
          Position = UDim2.new(0.5, 0, 0.5, 0),
          Size = UDim2.new(1, 0, 1, 0)
        }, FeatureFrame1)

        ButtonButton.Activated:Connect(function()
					CircleClick(ButtonButton, Player:GetMouse().X, Player:GetMouse().Y)

					Callback()
				end)

        ItemCount += 1
				return Funcs_Button
      end

      function Item:AddToggle(Config)
        local Title = Config[1] or Config.Title or ""
        local Content = Config[2] or Config.Content or ""
        local Default = Config[3] or Config.Default or false
        local Callback = Config[4] or Config.Callback or function() end

				local Funcs_Toggle = {Value = Default}

        local Toggle = Custom:Create("Frame", {
					Name = "Toggle",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.935,
					BorderSizePixel = 0,
					LayoutOrder = ItemCount,
					Size = UDim2.new(1, 0, 0, 35)
				}, SectionAdd)

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 4)
        }, Toggle)

        local ToggleTitle = Custom:Create("TextLabel", {
					Name = "ToggleTitle",
					Font = Enum.Font.GothamBold,
					Text = Title,
					TextSize = 13,
					TextColor3 = Color3.fromRGB(231, 231, 231),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.999,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 10, 0, 10),
					Size = UDim2.new(1, -100, 0, 13)
				}, Toggle)

        local ToggleContent = Custom:Create("TextLabel", {
					Name = "ToggleContent",
					Font = Enum.Font.GothamBold,
					Text = Content,
					TextSize = 12,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextTransparency = 0.6,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Bottom,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.999,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 10, 0, 23),
					Size = UDim2.new(1, -100, 0, 12)
				}, Toggle)
				
        local function UpdateToggleSize()
          ToggleContent.TextWrapped = false
          local Ratio = ToggleContent.TextBounds.X / ToggleContent.AbsoluteSize.X

          ToggleContent.Size = UDim2.new(1, -100, 0, 12 + (12 * math.ceil(Ratio)))
          Toggle.Size = UDim2.new(1, 0, 0, ToggleContent.AbsoluteSize.Y + 33)
          ToggleContent.TextWrapped = true
        end
      
        UpdateToggleSize()
      
        ToggleContent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
          UpdateToggleSize()
          UpdateSizeSection()
        end)

        local ToggleButton = Custom:Create("TextButton", {
          Name = "ToggleButton",
          Font = Enum.Font.SourceSans,
          Text = "",
          TextColor3 = Color3.fromRGB(0, 0, 0),
          TextSize = 14,
          BackgroundColor3 = Color3.fromRGB(0, 0, 0),
          BackgroundTransparency = 0.999,
          BorderSizePixel = 0,
          Size = UDim2.new(1, 0, 1, 0)
        }, Toggle)

        
				local FeatureFrame2 = Custom:Create("Frame", {
					Name = "FeatureFrame2",
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.92,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -15, 0.5, 0),
					Size = UDim2.new(0, 30, 0, 15)
				}, Toggle)

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 4)
        }, FeatureFrame2)
      
        local UIStroke8 = Custom:Create("UIStroke", {
          Color = Color3.fromRGB(255, 255, 255),
          Thickness = 2,
          Transparency = 0.9
        }, FeatureFrame2)

        local ToggleCircle = Custom:Create("Frame", {
					Name = "ToggleCircle",
					BackgroundColor3 = Color3.fromRGB(230, 230, 230),
					BorderSizePixel = 0,
					Size = UDim2.new(0, 14, 0, 14),
					Position = UDim2.new(0, 0, 0, 0)
				}, FeatureFrame2)

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 15)
        }, ToggleCircle)

        local function ToggleAnimation(isOn)          
          local TitleColor = isOn and Custom.ColorRGB or Color3.fromRGB(230, 230, 230)
          local CirclePosition = isOn and UDim2.new(0, 15, 0, 0) or UDim2.new(0, 0, 0, 0)
          local StrokeColor = isOn and Custom.ColorRGB or Color3.fromRGB(255, 255, 255)
          local StrokeTransparency = isOn and 0 or 0.9
          local FrameColor = isOn and Custom.ColorRGB or Color3.fromRGB(255, 255, 255)
          local FrameTransparency = isOn and 0 or 0.92

          local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
      
          TweenService:Create(ToggleTitle, tweenInfo, {TextColor3 = TitleColor}):Play()
          TweenService:Create(ToggleCircle, tweenInfo, {Position = CirclePosition}):Play()
          TweenService:Create(UIStroke8, tweenInfo, {Color = StrokeColor, Transparency = StrokeTransparency}):Play()
          TweenService:Create(FeatureFrame2, tweenInfo, {BackgroundColor3 = FrameColor, BackgroundTransparency = FrameTransparency}):Play()
        end
      
        ToggleButton.Activated:Connect(function()
          CircleClick(ToggleButton, Player:GetMouse().X, Player:GetMouse().Y)
          Funcs_Toggle.Value = not Funcs_Toggle.Value
          Funcs_Toggle:Set(Funcs_Toggle.Value)
        end)
      
        function Funcs_Toggle:Set(Value)
          Callback(Value)
          ToggleAnimation(Value)
        end
        Funcs_Toggle:Set(Funcs_Toggle.Value)

        ItemCount += 1
				return Funcs_Toggle
      end

      function Item:AddSlider(Config)
        local Title = Config[1] or Config.Title or ""
        local Content = Config[2] or Config.Content or ""
        local Increment = Config[3] or Config.Increment or 1
        local Min = Config[4] or Config.Min or 0
        local Max = Config[5] or Config.Max or 100
        local Default = Config[6] or Config.Default or 50
        local Callback = Config[7] or Config.Callback or function() end

				local Funcs_Slider = {Value = Default}
        
        local Slider = Custom:Create("Frame", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.9350000023841858,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					LayoutOrder = ItemCount,
					Size = UDim2.new(1, 0, 0, 35),
					Name = "Slider",
				}, SectionAdd)

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 4),
        }, Slider)

        Custom:Create("TextLabel", {
					Font = Enum.Font.GothamBold,
					Text = Title,
					TextColor3 = Color3.fromRGB(230, 230, 230),
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.9990000128746033,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 10, 0, 10),
					Size = UDim2.new(1, -180, 0, 13),
					Name = "SliderTitle",
				}, Slider)

				local SliderContent = Custom:Create("TextLabel", {
					Font = Enum.Font.GothamBold,
					Text = Content,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 12,
					TextTransparency = 0.6000000238418579,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Bottom,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.9990000128746033,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 10, 0, 23),
					Size = UDim2.new(1, -180, 0, 12),
					Name = "SliderContent",
				}, Slider)

        local function UpdateSliderSize()
          SliderContent.TextWrapped = false
          SliderContent.Size = UDim2.new(1, -180, 0, 12 + (12 * math.floor(SliderContent.TextBounds.X / SliderContent.AbsoluteSize.X)))
          Slider.Size = UDim2.new(1, 0, 0, SliderContent.AbsoluteSize.Y + 33)
          SliderContent.TextWrapped = true
        end

        SliderContent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
          UpdateSliderSize()
          UpdateSizeSection()
        end)
        UpdateSliderSize()

        local SliderInput = Custom:Create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = Custom.ColorRGB,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.new(1, -155, 0.5, 0),
					Size = UDim2.new(0, 28, 0, 20),
					Name = "SliderInput",
				}, Slider)

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 2),
        }, SliderInput)

         
				local TextBox = Custom:Create("TextBox", {
					Font = Enum.Font.GothamBold,
					Text = "90",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 13,
					TextWrapped = true,
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 0.9990000128746033,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.new(0, -1, 0, 0),
					Size = UDim2.new(1, 0, 1, 0),
				}, SliderInput)

        local SliderFrame = Custom:Create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.800000011920929,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.new(1, -20, 0.5, 0),
					Size = UDim2.new(0, 100, 0, 3),
					Name = "SliderFrame",
				}, Slider)

        Custom:Create("UICorner", {}, SliderFrame)

        local SliderDraggable = Custom:Create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = Custom.ColorRGB,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(0.899999976, 0, 0, 1),
					Name = "SliderDraggable",
				}, SliderFrame)

        Custom:Create("UICorner", {}, SliderDraggable)

        local SliderCircle = Custom:Create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Custom.ColorRGB,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.new(1, 4, 0.5, 0),
					Size = UDim2.new(0, 8, 0, 8),
					Name = "SliderCircle",
				}, SliderDraggable)

        Custom:Create("UICorner", {}, SliderCircle)

        Custom:Create("UIStroke", {
          Color = Custom.ColorRGB,
        }, SliderCircle)

        local Dragging = false

        local function Round(Number, Factor)
          local Result = math.floor(Number / Factor + (math.sign(Number) * 0.5)) * Factor
          if Result < 0 then 
            Result = Result + Factor 
          end
          return Result
        end
        
        function Funcs_Slider:Set(Value)
          Value = math.clamp(Round(Value, Increment), Min, Max)
          Funcs_Slider.Value = Value
          TextBox.Text = tostring(Value)
            
          TweenService:Create(SliderDraggable, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale((Value - Min) / (Max - Min), 1) }):Play()
        end
        
        SliderFrame.InputBegan:Connect(function(Input)
          if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            Dragging = true
          end
        end)
      
        SliderFrame.InputEnded:Connect(function(Input)
          if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            Dragging = false
            Callback(Funcs_Slider.Value)
          end
        end)
      
        local _LastX = nil
        UserInputService.InputChanged:Connect(function(Input)
          if Dragging then
            local CurrPosX = Input.Position.X
            if CurrPosX ~= _LastX then
              _LastX = CurrPosX
      
              local SizeScale = math.clamp((CurrPosX - SliderFrame.AbsolutePosition.X) / SliderFrame.AbsoluteSize.X, 0, 1)
              Funcs_Slider:Set(Min + ((Max - Min) * SizeScale))
            end
          end
        end)
        
        TextBox:GetPropertyChangedSignal("Text"):Connect(function()
          local Valid = TextBox.Text:gsub("[^%d]", "")
          if Valid ~= "" then
            local ValidNumber = math.min(tonumber(Valid), Max)
            TextBox.Text = tostring(ValidNumber)
          else
            TextBox.Text = "0"
          end
        end)
        
        TextBox.FocusLost:Connect(function()
          if TextBox.Text ~= "" then
            Funcs_Slider:Set(tonumber(TextBox.Text))
            Callback(Funcs_Slider.Value)
          else
            Funcs_Slider:Set(0)
            Callback(Funcs_Slider.Value)
          end
        end)
        
        Funcs_Slider:Set(tonumber(Default))
        Callback(Funcs_Slider.Value)

        ItemCount += 1
				return Funcs_Slider
      end

      function Item:AddInput(Config)
        local Title = Config[1] or Config.Title or ""
        local Content = Config[2] or Config.Content or ""
        local Default = Config[3] or Config.Default or ""
        local Callback = Config[4] or Config.Callback or function() end
				local Funcs_Input = {Value = Default}

        local Input = Custom:Create("Frame", {
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.935,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          LayoutOrder = ItemCount,
          Size = UDim2.new(1, 0, 0, 35),
          Name = "Input",
        }, SectionAdd)

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 4),
        }, Input)

        local InputTitle = Custom:Create("TextLabel", {
          Font = Enum.Font.GothamBold,
          Text = Title,
          TextColor3 = Color3.fromRGB(230, 230, 230),
          TextSize = 13,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextYAlignment = Enum.TextYAlignment.Top,
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Position = UDim2.new(0, 10, 0, 10),
          Size = UDim2.new(1, -180, 0, 13),
          Name = "InputTitle",
        }, Input)

        local InputContent = Custom:Create("TextLabel", {
          Font = Enum.Font.GothamBold,
          Text = Content,
          TextColor3 = Color3.fromRGB(255, 255, 255),
          TextSize = 12,
          TextTransparency = 0.6,
          TextWrapped = true,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextYAlignment = Enum.TextYAlignment.Bottom,
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Position = UDim2.new(0, 10, 0, 23),
          Size = UDim2.new(1, -180, 0, 12),
          Name = "InputContent",
          Parent = Input
        })

        local function UpdateInputSize()
          local Ratio = InputContent.TextBounds.X / InputContent.AbsoluteSize.X
          local Calculated = 12 + (12 * math.floor(Ratio))

          InputContent.Size = UDim2.new(1, -180, 0, Calculated)
          Input.Size = UDim2.new(1, 0, 0, InputContent.AbsoluteSize.Y + 33)
        end
      
        UpdateInputSize()
      
        InputContent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
          InputContent.TextWrapped = false
          UpdateInputSize()
          InputContent.TextWrapped = true
          UpdateSizeSection()
        end)

        local InputFrame = Custom:Create("Frame", {
          AnchorPoint = Vector2.new(1, 0.5),
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.95,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          ClipsDescendants = true,
          Position = UDim2.new(1, -7, 0.5, 0),
          Size = UDim2.new(0, 148, 0, 30),
          Name = "InputFrame"
        }, Input)
    

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 4)
        }, InputFrame)

        local InputTextBox = Custom:Create("TextBox", {
          CursorPosition = -1,
          Font = Enum.Font.GothamBold,
          PlaceholderColor3 = Color3.fromRGB(120, 120, 120),
          PlaceholderText = "Write your input there",
          Text = "",
          TextColor3 = Color3.fromRGB(255, 255, 255),
          TextSize = 12,
          TextXAlignment = Enum.TextXAlignment.Left,
          AnchorPoint = Vector2.new(0, 0.5),
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Position = UDim2.new(0, 5, 0.5, 0),
          Size = UDim2.new(1, -10, 1, -8),
          Name = "InputTextBox"
        }, InputFrame)

        function Funcs_Input:Set(Value)
					InputTextBox.Text = Value
					Funcs_Input.Value = Value
					Callback(Value)
				end

				InputTextBox.FocusLost:Connect(function()
					Funcs_Input:Set(InputTextBox.Text)
				end)

				Funcs_Input:Set(Default)

        ItemCount += 1
				return Funcs_Input
      end

      function Item:AddDropdown(Config)
        local Title = Config[1] or Config.Title or ""
        local Content = Config[2] or Config.Content or ""
        local Multi = Config[3] or Config.Multi or false
        local Options = Config[4] or Config.Options or {}
        local Default = Config[5] or Config.Default or {}
        local Callback = Config[6] or Config.Callback or function() end

        local Funcs_Dropdown = {Value = Default, Options = Options}

        local Dropdown = Custom:Create("Frame", {
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.935,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          LayoutOrder = ItemCount,
          Size = UDim2.new(1, 0, 0, 35),
          Name = "Dropdown"
        }, SectionAdd)

        local DropdownButton = Custom:Create("TextButton", {
          Font = Enum.Font.SourceSans,
          Text = "",
          TextColor3 = Color3.fromRGB(0, 0, 0),
          TextSize = 14,
          BackgroundColor3 = Color3.fromRGB(0, 0, 0),
          BackgroundTransparency = 0.999,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Size = UDim2.new(1, 0, 1, 0),
          Name = "ToggleButton"
        }, Dropdown)

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 4)
        }, Dropdown)

        local DropdownTitle = Custom:Create("TextLabel", {
          Font = Enum.Font.GothamBold,
          Text = Title,
          TextColor3 = Color3.fromRGB(230, 230, 230),
          TextSize = 13,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextYAlignment = Enum.TextYAlignment.Top,
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Position = UDim2.new(0, 10, 0, 10),
          Size = UDim2.new(1, -180, 0, 13),
          Name = "DropdownTitle",
          Parent = Dropdown
        })

        local DropdownContent = Custom:Create("TextLabel", {
          Font = Enum.Font.GothamBold,
          Text = Content,
          TextColor3 = Color3.fromRGB(255, 255, 255),
          TextSize = 12,
          TextTransparency = 0.6,
          TextWrapped = true,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextYAlignment = Enum.TextYAlignment.Bottom,
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Position = UDim2.new(0, 10, 0, 23),
          Size = UDim2.new(1, -180, 0, 12),
          Name = "DropdownContent",
          Parent = Dropdown
        })
        
				DropdownContent.Size = UDim2.new(1, -180, 0, 12 + (12 * (DropdownContent.TextBounds.X // DropdownContent.AbsoluteSize.X)))
				DropdownContent.TextWrapped = true
				Dropdown.Size = UDim2.new(1, 0, 0, DropdownContent.AbsoluteSize.Y + 33)
        
        DropdownContent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
          DropdownContent.TextWrapped = false
            
					DropdownContent.Size = UDim2.new(1, -180, 0, 12 + (12 * (DropdownContent.TextBounds.X // DropdownContent.AbsoluteSize.X)))
					Dropdown.Size = UDim2.new(1, 0, 0, DropdownContent.AbsoluteSize.Y + 33)
            
          DropdownContent.TextWrapped = true

          UpdateSizeSection()
        end)

        local SelectOptionsFrame = Custom:Create("Frame", {
          AnchorPoint = Vector2.new(1, 0.5),
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.95,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Position = UDim2.new(1, -7, 0.5, 0),
          Size = UDim2.new(0, 148, 0, 30),
          Name = "SelectOptionsFrame",
          LayoutOrder = CountDropdown
        }, Dropdown)

        Custom:Create("UICorner", {
          CornerRadius = UDim.new(0, 4)
        }, SelectOptionsFrame)

        DropdownButton.Activated:Connect(function()
          if not MoreBlur.Visible then
            MoreBlur.Visible = true
              
            local tweenInfo = TweenInfo.new(0.1)

            DropPageLayout:JumpToIndex(SelectOptionsFrame.LayoutOrder)
                            
            local BlurTween = TweenService:Create(MoreBlur, tweenInfo, {BackgroundTransparency = 0.7})
            local DropdownTween = TweenService:Create(DropdownSelect, tweenInfo, {Position = UDim2.new(1, -11, 0.5, 0)})
              
            BlurTween:Play()
            DropdownTween:Play()
          end
        end)

        local OptionSelecting = Custom:Create("TextLabel", {
          Font = Enum.Font.GothamBold,
          Text = "",
          TextColor3 = Color3.fromRGB(255, 255, 255),
          TextSize = 12,
          TextTransparency = 0.6,
          TextWrapped = true,
          TextXAlignment = Enum.TextXAlignment.Left,
          AnchorPoint = Vector2.new(0, 0.5),
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Position = UDim2.new(0, 5, 0.5, 0),
          Size = UDim2.new(1, -30, 1, -8),
          Name = "OptionSelecting",
        }, SelectOptionsFrame)

        local OptionImg = Custom:Create("ImageLabel", {
          Image = "rbxassetid://90200523188815",
          ImageColor3 = Color3.fromRGB(231, 231, 231),
          AnchorPoint = Vector2.new(1, 0.5),
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Position = UDim2.new(1, 0, 0.5, 0),
          Size = UDim2.new(0, 25, 0, 25),
          Name = "OptionImg",
        }, SelectOptionsFrame)

        local ScrollSelect = Custom:Create("ScrollingFrame", {
          CanvasSize = UDim2.new(0, 0, 0, 0),
          ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
          ScrollBarThickness = 0,
          Active = true,
          LayoutOrder = CountDropdown,
          BackgroundColor3 = Color3.fromRGB(255, 255, 255),
          BackgroundTransparency = 0.999,
          BorderColor3 = Color3.fromRGB(0, 0, 0),
          BorderSizePixel = 0,
          Size = UDim2.new(1, 0, 1, 0),
          Name = "ScrollSelect",
        }, DropdownFolder)

        Custom:Create("UIListLayout", {
          Padding = UDim.new(0, 3),
          SortOrder = Enum.SortOrder.LayoutOrder,
        }, ScrollSelect)

        local SearchBar = Custom:Create("TextBox", {
          Font = Enum.Font.GothamBold,
          PlaceholderText = "Search",
          PlaceholderColor3 = Color3.fromRGB(120, 120, 120),
          Text = "",
          TextColor3 = Color3.fromRGB(255, 255, 255),
          TextSize = 12,
          BackgroundColor3 = Color3.fromRGB(0, 0, 0),
          BackgroundTransparency = 0.9,
          BorderColor3 = Color3.fromRGB(255, 0, 0),
          BorderSizePixel = 1,
          Size = UDim2.new(1, 0, 0, 20),
          Name = "SearchBar"
        }, ScrollSelect)

        SearchBar:GetPropertyChangedSignal("Text"):Connect(function()
          local SearchText = string.lower(SearchBar.Text)

          for _, v in pairs(ScrollSelect:GetChildren()) do
            if v:IsA("Frame") and v.Name == "Option" and v.Name ~= "SearchBar" then
              local OptionText = v:FindFirstChild("OptionText")
              if OptionText then
                v.Visible = string.find(string.lower(OptionText.Text), SearchText) ~= nil
              end
            end
          end
        end)

        local DropCount = 0

        function Funcs_Dropdown:Clear()
          for _, DropFrame in pairs(ScrollSelect:GetChildren()) do
            if DropFrame.Name == "Option" then
              Funcs_Dropdown.Value = {}
              Funcs_Dropdown.Options = {}
              OptionSelecting.Text = "Select Options"
              DropFrame:Destroy()
            end
          end
        end
        
        function Funcs_Dropdown:Set(Value)
          Funcs_Dropdown.Value = Value or Funcs_Dropdown.Value

          for _, Drop in pairs(ScrollSelect:GetChildren()) do
            if Drop.Name ~= "UIListLayout" and Drop.Name ~= "SearchBar" then
              local isTextFound = table.find(Funcs_Dropdown.Value, Drop.OptionText.Text)
              local tweenInfoInOut = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

              local Size = isTextFound and UDim2.new(0, 1, 0, 12) or UDim2.new(0, 0, 0, 0)
              local BackgroundTransparency = isTextFound and 0.935 or 0.999
              local Transparency = isTextFound and 0 or 0.999
          
              TweenService:Create(Drop.ChooseFrame, tweenInfoInOut, {Size = Size}):Play()
              TweenService:Create(Drop.ChooseFrame.UIStroke, tweenInfoInOut, {Transparency = Transparency}):Play()
              TweenService:Create(Drop, tweenInfoInOut, {BackgroundTransparency = BackgroundTransparency}):Play()
            end
          end
        
          local DropdownValueTable = table.concat(Funcs_Dropdown.Value, ", ")
          OptionSelecting.Text = DropdownValueTable ~= "" and DropdownValueTable or "Select Options"
          Callback(Funcs_Dropdown.Value)
        end

        function Funcs_Dropdown:AddOption(OptionName)
          OptionName = OptionName or "Option"
  
          local Option = Custom:Create("Frame", {
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.999,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            BorderSizePixel = 0,
            LayoutOrder = DropCount,
            Size = UDim2.new(1, 0, 0, 30),
            Name = "Option"
          }, ScrollSelect)
  
          Custom:Create("UICorner", {
            CornerRadius = UDim.new(0, 3)
          }, Option)
  
          local OptionButton = Custom:Create("TextButton", {
            Font = Enum.Font.GothamBold,
            Text = "",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.999,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            Name = "OptionButton"
          }, Option)
  
          Custom:Create("TextLabel", {
            Font = Enum.Font.GothamBold,
            Text = OptionName,
            TextSize = 13,
            TextColor3 = Color3.fromRGB(230, 230, 230),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.999,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            BorderSizePixel = 0,
            Position = UDim2.new(0, 8, 0, 8),
            Size = UDim2.new(1, -100, 0, 13),
            Name = "OptionText"
          }, Option)
  
          local ChooseFrame = Custom:Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = Custom.ColorRGB,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            BorderSizePixel = 0,
            Position = UDim2.new(0, 2, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 0),
            Name = "ChooseFrame"
          }, Option)
  
          Custom:Create("UIStroke", {
            Color = Custom.ColorRGB,
            Thickness = 1.6,
            Transparency = 0.999
          }, ChooseFrame)
  
          Custom:Create("UICorner", {}, ChooseFrame)
  
          OptionButton.Activated:Connect(function()

            CircleClick(OptionButton, Player:GetMouse().X, Player:GetMouse().Y)
        
            local isOptionSelected = Option.BackgroundTransparency > 0.95

            if Multi then
              if isOptionSelected then
                if not table.find(Funcs_Dropdown.Value, OptionName) then
                  table.insert(Funcs_Dropdown.Value, OptionName)
                end
              else
                for i, value in ipairs(Funcs_Dropdown.Value) do
                  if value == OptionName then
                    table.remove(Funcs_Dropdown.Value, i)
                    break
                  end
                end
              end
            else
              Funcs_Dropdown.Value = {OptionName}
            end

            Funcs_Dropdown:Set(Funcs_Dropdown.Value)
          end)
        
          local function UpdateCanvasSize()
            local OffsetY = 0

            for _, child in ipairs(ScrollSelect:GetChildren()) do
              if child.Name ~= "UIListLayout" and child.Name ~= "SearchBar" then
                OffsetY = OffsetY + 5 + child.Size.Y.Offset
              end
            end

            ScrollSelect.CanvasSize = UDim2.new(0, 0, 0, OffsetY)
          end
        
          UpdateCanvasSize()

          DropCount += 1
        end

        function Funcs_Dropdown:Refresh(RefreshList, Selecting)
          RefreshList = RefreshList or {}
          Selecting = Selecting or {}
          
          Funcs_Dropdown:Clear()
          
          for _, Drop in ipairs(RefreshList) do
            Funcs_Dropdown:AddOption(Drop)
          end
      
          Funcs_Dropdown.Options = RefreshList
          Funcs_Dropdown:Set(Selecting)
        end
      
        Funcs_Dropdown:Refresh(Funcs_Dropdown.Options, Funcs_Dropdown.Value)
      
        ItemCount += 1
        CountDropdown += 1
        return Funcs_Dropdown
      end

      ItemCount += 1
      return Item
    end

    CountTab += 1
    return Sections
  end

  return Tabs
end


local G = getgenv()
local MultiHub = {
	Version = "1.0.0",
	Title = "Estudant Project X",
	Alive = true,
	Games = {},
	GameList = {},
}
G.EstudantX = MultiHub

local HPlayers = game:GetService("Players")
local HPlayer = HPlayers.LocalPlayer
local HTeleport = game:GetService("TeleportService")
local HHttp = game:GetService("HttpService")
local HLighting = game:GetService("Lighting")
local HUIS = game:GetService("UserInputService")

local function guiRoot()
	return (gethui and gethui()) or game:GetService("CoreGui")
end

local function cleanupOld()
	if G.EstudantX and G.EstudantX ~= MultiHub then
		G.EstudantX.Alive = false
	end
	if type(G.EstudantXDisconnect) == "function" then
		pcall(G.EstudantXDisconnect)
		G.EstudantXDisconnect = nil
	end
	pcall(function()
		for _, gui in ipairs(guiRoot():GetChildren()) do
			if gui:IsA("ScreenGui") and (gui.Name == "EstudantXScreen" or gui.Name == "EstudantXFloat" or gui.Name == "EstudantXESP") then
				gui:Destroy()
			end
		end
	end)
end
cleanupOld()

pcall(function()
	if Open_Close and Open_Close.Parent then
		Open_Close.Parent.Name = "EstudantXFloat"
	end
end)

local function doRequest(options)
	local fn = (syn and syn.request) or (http and http.request) or http_request or _G.request
	if not fn then
		return nil
	end
	local ok, res = pcall(fn, options)
	if not ok or type(res) ~= "table" then
		return nil
	end
	return res.Body or res.body
end

function MultiHub.HttpGet(url)
	return request({ Url = url, Method = "GET" })
end

function MultiHub.HasHttp()
	local fn = (syn and syn.request) or (http and http.request) or http_request or request
	return type(fn) == "function"
end

function MultiHub.HasHttp()
	local fn = (syn and syn.request) or (http and http.request) or http_request or _G.request
	return type(fn) == "function"
end

function MultiHub.Notify(title, content)
	pcall(function()
		Speed_Library:SetNotification({
			Title = title,
			Description = "Estudant Project X",
			Content = content,
			Time = 0.4,
			Delay = 4,
		})
	end)
end

local function copyText(text)
	local ok = false
	if type(setclipboard) == "function" then
		ok = pcall(setclipboard, tostring(text))
	end
	if not ok and type(toclipboard) == "function" then
		ok = pcall(toclipboard, tostring(text))
	end
	return ok
end

local function rejoin()
	MultiHub.Notify("Server", "Rejoining current server")
	pcall(function()
		HTeleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, HPlayer)
	end)
end

local function serverHop()
	MultiHub.Notify("Server Hop", "Looking for a server...")
	local body = MultiHub.HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?limit=100&sortOrder=Desc")
	if not body then
		MultiHub.Notify("Server Hop", "Your executor blocked HTTP. Use Rejoin.")
		return
	end
	local ok, data = pcall(function()
		return HHttp:JSONDecode(body)
	end)
	if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
		MultiHub.Notify("Server Hop", "Failed to list servers")
		return
	end
	local jobs = {}
	for _, server in ipairs(data.data) do
		if type(server) == "table" and server.id and server.id ~= game.JobId and (server.playing or 0) < (server.maxPlayers or 0) then
			table.insert(jobs, server.id)
		end
	end
	if #jobs == 0 then
		MultiHub.Notify("Server Hop", "No free server found")
		return
	end
	pcall(function()
		HTeleport:TeleportToPlaceInstance(game.PlaceId, jobs[math.random(#jobs)], HPlayer)
	end)
end

local fullbrightOriginal
local function setFullbright(on)
	if on then
		if not fullbrightOriginal then
			fullbrightOriginal = {
				Brightness = HLighting.Brightness,
				Ambient = HLighting.Ambient,
				OutdoorAmbient = HLighting.OutdoorAmbient,
				FogEnd = HLighting.FogEnd,
			}
		end
		HLighting.Brightness = 2
		HLighting.Ambient = Color3.fromRGB(180, 180, 180)
		HLighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
		HLighting.FogEnd = 1000000
	elseif fullbrightOriginal then
		HLighting.Brightness = fullbrightOriginal.Brightness
		HLighting.Ambient = fullbrightOriginal.Ambient
		HLighting.OutdoorAmbient = fullbrightOriginal.OutdoorAmbient
		HLighting.FogEnd = fullbrightOriginal.FogEnd
		fullbrightOriginal = nil
	end
end

local Window = Speed_Library:CreateWindow({
	"Estudant Project X",
	"v" .. MultiHub.Version .. " • Multi Game",
	132,
	UDim2.fromOffset(570, 350),
})

local function findHubGui()
	local root = guiRoot()
	for _, gui in ipairs(root:GetChildren()) do
		if gui:IsA("ScreenGui") and gui:FindFirstChild("DropShadowHolder") then
			return gui
		end
	end
end

local hubGui = findHubGui()
if hubGui then
	hubGui.Name = "EstudantXScreen"
	local holder = hubGui.DropShadowHolder
	local wrapper = Instance.new("Frame")
	wrapper.Name = "EstudantXRoot"
	wrapper.BackgroundTransparency = 1
	wrapper.Size = UDim2.fromScale(1, 1)
	wrapper.Parent = hubGui
	local uiScale = Instance.new("UIScale")
	uiScale.Name = "EstudantXScale"
	uiScale.Parent = wrapper
	holder.Parent = wrapper
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)

	local function computeScale()
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local touch = HUIS.TouchEnabled and not HUIS.KeyboardEnabled
		local baseW, baseH = 570, 350
		local s
		if touch then
			s = math.min(vp.X * 0.94 / baseW, vp.Y * 0.84 / baseH)
		elseif vp.X < 700 then
			s = math.min(vp.X * 0.94 / baseW, 1)
		else
			s = 1
		end
		return math.clamp(s, 0.6, 2.4)
	end

	uiScale.Scale = computeScale()
	task.spawn(function()
		while hubGui.Parent do
			task.wait(1)
			pcall(function()
				uiScale.Scale = computeScale()
			end)
		end
	end)
end

local HomeTab = Window:CreateTab({ Name = "Home" })
local homeStatus = HomeTab:AddSection("Status", true)
local homeGamePara = homeStatus:AddParagraph({ Title = "Detected Game", Content = "Checking..." })
local homeProjectPara = homeStatus:AddParagraph({ Title = "Project", Content = "Estudant Project X • v" .. MultiHub.Version })
local homeList = HomeTab:AddSection("Supported Games", true)
local homeListPara = homeList:AddParagraph({ Title = "List", Content = "Loading..." })
local homeActions = HomeTab:AddSection("Quick Actions", true)
homeActions:AddButton({ Title = "Rejoin", Content = "Back to the same server", Callback = rejoin })
homeActions:AddButton({ Title = "Copy PlaceId", Content = "This game id", Callback = function()
	if copyText(game.PlaceId) then
		MultiHub.Notify("Copied", tostring(game.PlaceId))
	else
		MultiHub.Notify("PlaceId", tostring(game.PlaceId))
	end
end })

local UnivTab = Window:CreateTab({ Name = "Universal" })
local uniServer = UnivTab:AddSection("Server", true)
uniServer:AddButton({ Title = "Rejoin", Content = "Back to the same server", Callback = rejoin })
uniServer:AddButton({ Title = "Server Hop", Content = "Switch servers", Callback = serverHop })
uniServer:AddButton({ Title = "Copy JobId", Content = "Current server id", Callback = function()
	if copyText(game.JobId) then
		MultiHub.Notify("Copied", "JobId copied")
	else
		MultiHub.Notify("JobId", tostring(game.JobId))
	end
end })

local uniVisual = UnivTab:AddSection("Visual", true)
uniVisual:AddToggle({ Title = "Fullbright", Content = "Brighten the map", Default = false, Callback = setFullbright })
uniVisual:AddSlider({ Title = "FPS Cap", Content = "frame limit", Increment = 10, Min = 30, Max = 360, Default = 60, Callback = function(v)
	if type(setfpscap) == "function" then
		pcall(setfpscap, v)
	end
end })

local uniInfo = UnivTab:AddSection("Info", true)
uniInfo:AddParagraph({ Title = "PlaceId", Content = tostring(game.PlaceId) })
uniInfo:AddParagraph({ Title = "GameId", Content = tostring(game.GameId) })
uniInfo:AddParagraph({ Title = "Executor HTTP", Content = MultiHub.HasHttp() and "Available" or "Blocked" })

function MultiHub.CurrentDef()
	local byPlace = MultiHub.Games[tostring(game.PlaceId)]
	if byPlace then
		return byPlace
	end
	return MultiHub.Games["gid:" .. tostring(game.GameId)]
end

function MultiHub.IsCurrent(def)
	local pid = tostring(game.PlaceId)
	for _, id in ipairs(def.PlaceIds or {}) do
		if tostring(id) == pid then
			return true
		end
	end
	local gid = tostring(game.GameId)
	for _, id in ipairs(def.GameIds or {}) do
		if tostring(id) == gid then
			return true
		end
	end
	return false
end

function MultiHub.RefreshHome()
	pcall(function()
		local def = MultiHub.CurrentDef()
		if def then
			homeGamePara:Set({ Title = "Detected Game", Content = def.Name .. " • PlaceId " .. tostring(game.PlaceId) .. " • GameId " .. tostring(game.GameId) })
		else
			homeGamePara:Set({ Title = "Detected Game", Content = "Not registered • PlaceId " .. tostring(game.PlaceId) .. " • GameId " .. tostring(game.GameId) })
		end
		local names = {}
		for _, g in ipairs(MultiHub.GameList) do
			table.insert(names, "• " .. g.Name)
		end
		homeListPara:Set({ Title = "List", Content = #names > 0 and table.concat(names, "\n") or "No games registered yet" })
	end)
end

function MultiHub.RegisterGame(placeIds, def)
	if type(placeIds) == "number" then
		placeIds = { placeIds }
	end
	def = def or {}
	def.Name = def.Name or "Game"
	def.PlaceIds = placeIds
	def.GameIds = def.GameIds or {}
	for _, id in ipairs(placeIds) do
		MultiHub.Games[tostring(id)] = def
	end
	for _, id in ipairs(def.GameIds) do
		MultiHub.Games["gid:" .. tostring(id)] = def
	end
	table.insert(MultiHub.GameList, def)
	if MultiHub.IsCurrent(def) and not def.Tab then
		local tab = Window:CreateTab({ Name = def.Name })
		def.Tab = tab
		if def.Build then
			local ok, err = pcall(def.Build, tab, MultiHub)
			if not ok then
				warn("[EstudantX] " .. def.Name .. ": " .. tostring(err))
				MultiHub.Notify(def.Name, "Error: " .. tostring(err))
			end
		end
	end
	MultiHub.RefreshHome()
	return def
end

MultiHub.RefreshHome()

local DRPlayers = game:GetService("Players")
local DRPlayer = DRPlayers.LocalPlayer
local DRRun = game:GetService("RunService")
local DRUIS = game:GetService("UserInputService")
local DRWorkspace = workspace
local DRTeleport = game:GetService("TeleportService")
local DRRS = game:GetService("ReplicatedStorage")

local DRConns = {}
local function bind(signal, fn)
	local conn = signal:Connect(fn)
	table.insert(DRConns, conn)
	return conn
end

local function drChar()
	return DRPlayer.Character
end

local function drHum()
	local c = drChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function drHRP()
	local c = drChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end

local DRState = {
	speed = 32,
	speedOn = false,
	jump = 100,
	jumpOn = false,
	infJump = false,
	fly = false,
	flySpeed = 120,
	flyVertical = 0,
	noclip = false,
	aimbot = false,
	aimFov = 220,
	aimSmooth = 0.35,
	aimPart = "Head",
	killAura = false,
	auraRange = 15,
	weaponAura = false,
	weaponRange = 20,
	espPlayers = false,
	espNpcs = false,
	espItems = false,
	itemMagnet = false,
	magnetRange = 30,
	autoPrompts = false,
	autoBond = false,
	bringAuto = false,
	bringDistance = 30,
	bringHeight = 3,
	spawnItem = "bond",
	spawnLoop = false,
	tpName = "",
}

local DRRemotes = {}

local function resolveRemotes()
	local shared = DRRS:FindFirstChild("Shared")
	local universe = shared and shared:FindFirstChild("Universe")
	local network = universe and universe:FindFirstChild("Network")
	local remoteEvent = network and network:FindFirstChild("RemoteEvent")
	if remoteEvent then
		DRRemotes.Actionable = remoteEvent:FindFirstChild("Actionable")
		DRRemotes.Store = remoteEvent:FindFirstChild("Store")
		DRRemotes.Pickup = remoteEvent:FindFirstChild("Pickup")
		DRRemotes.SwingMelee = remoteEvent:FindFirstChild("SwingMelee")
	end
	local sharedNetwork = shared and shared:FindFirstChild("Network")
	local promise = sharedNetwork and sharedNetwork:FindFirstChild("RemotePromise")
	local oldRemotes = promise and promise:FindFirstChild("Remotes")
	if oldRemotes then
		DRRemotes.C_ActivateObject = oldRemotes:FindFirstChild("C_ActivateObject")
	end
	local sharedRemotes = shared and shared:FindFirstChild("Remotes")
	if sharedRemotes then
		DRRemotes.RequestStartDrag = sharedRemotes:FindFirstChild("RequestStartDrag")
	end
	local rootRemotes = DRRS:FindFirstChild("Remotes")
	local weapon = rootRemotes and rootRemotes:FindFirstChild("Weapon")
	if weapon then
		DRRemotes.Shoot = weapon:FindFirstChild("Shoot")
		DRRemotes.Reload = weapon:FindFirstChild("Reload")
	end
end
resolveRemotes()

local ITEM_FOLDERS = { "RuntimeItems", "ObjectModels" }

local function itemModels()
	local list = {}
	local seen = {}
	for _, folderName in ipairs(ITEM_FOLDERS) do
		local folder = DRWorkspace:FindFirstChild(folderName)
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				if (m:IsA("Model") or m:IsA("BasePart")) and not seen[m] then
					seen[m] = true
					table.insert(list, m)
				end
			end
		end
	end
	return list
end

local function itemRoot(m)
	if m:IsA("BasePart") then
		return m
	end
	return m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true) or m:FindFirstChild("Handle")
end

local function entityId(m)
	local id = m:GetAttribute("serverEntity")
	if id == nil then
		local root = itemRoot(m)
		if root then
			id = root:GetAttribute("serverEntity")
		end
	end
	if id == nil and m.PrimaryPart then
		id = m.PrimaryPart:GetAttribute("serverEntity")
	end
	return id
end

local function findSack()
	local char = drChar()
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") and t.Name:lower():find("sack", 1, true) then
				return t
			end
		end
	end
	local backpack = DRPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, t in ipairs(backpack:GetChildren()) do
			if t:IsA("Tool") and t.Name:lower():find("sack", 1, true) then
				return t
			end
		end
	end
	return nil
end

local function equipSack()
	local sack = findSack()
	local hum = drHum()
	if sack and hum and sack.Parent ~= drChar() then
		pcall(function()
			hum:EquipTool(sack)
		end)
	end
	return sack
end

local function bondList()
	local list = {}
	for _, m in ipairs(itemModels()) do
		local name = m.Name:lower()
		if name == "bond" or name:find("bond", 1, true) then
			table.insert(list, m)
		end
	end
	return list
end

local function touchPart(part)
	local hrp0 = drHRP()
	if part and hrp0 and type(firetouchinterest) == "function" then
		pcall(firetouchinterest, hrp0, part, 0)
		pcall(firetouchinterest, hrp0, part, 1)
	end
end

local function storeEntity(id)
	if id == nil then
		return 0
	end
	local fired = 0
	if DRRemotes.Store then
		pcall(function()
			DRRemotes.Store:FireServer(id)
		end)
		fired = fired + 1
	end
	if DRRemotes.Pickup then
		pcall(function()
			DRRemotes.Pickup:FireServer(id)
		end)
		fired = fired + 1
	end
	if DRRemotes.Actionable then
		pcall(function()
			DRRemotes.Actionable:FireServer(id)
		end)
		fired = fired + 1
	end
	if DRRemotes.C_ActivateObject then
		pcall(function()
			DRRemotes.C_ActivateObject:FireServer(id)
		end)
		fired = fired + 1
	end
	return fired
end

local function collectBondItem(m)
	local hrp0 = drHRP()
	local root = itemRoot(m)
	if not hrp0 or not root then
		return false
	end
	hrp0.CFrame = root.CFrame + Vector3.new(0, 3, 0)
	task.wait(0.12)
	touchPart(root)
	storeEntity(entityId(m))
	return true
end

local function collectBondsOnce()
	local sack = equipSack()
	local n = 0
	for _, m in ipairs(bondList()) do
		if collectBondItem(m) then
			n = n + 1
		end
	end
	return n, sack ~= nil
end

local function bondLoop()
	while DRState.autoBond and MultiHub.Alive do
		local bonds = bondList()
		if #bonds == 0 then
			task.wait(1)
		else
			equipSack()
			for _, m in ipairs(bonds) do
				if not DRState.autoBond or not MultiHub.Alive then
					break
				end
				collectBondItem(m)
			end
			task.wait(0.3)
		end
	end
end

local npcCache = {}

local function isNPC(model)
	if not model:IsA("Model") then
		return false
	end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return false
	end
	if DRPlayers:GetPlayerFromCharacter(model) then
		return false
	end
	return model:FindFirstChild("HumanoidRootPart") ~= nil or model:FindFirstChild("Head") ~= nil
end

local function targetPart(model, partName)
	if partName == "Head" then
		return model:FindFirstChild("Head")
	elseif partName == "Torso" then
		return model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
	end
	return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
end

task.spawn(function()
	while MultiHub.Alive do
		task.wait(0.5)
		local ok, list = pcall(function()
			local found = {}
			for _, m in ipairs(DRWorkspace:GetDescendants()) do
				if m:IsA("Model") and isNPC(m) then
					table.insert(found, m)
				end
			end
			return found
		end)
		if ok then
			npcCache = list
		end
	end
end)

local function closestNPCByDistance(maxDist)
	local hrp0 = drHRP()
	if not hrp0 then
		return nil
	end
	local best, bestDist
	for _, m in ipairs(npcCache) do
		if m.Parent then
			local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")
			if root then
				local d = (root.Position - hrp0.Position).Magnitude
				if d <= maxDist and (not bestDist or d < bestDist) then
					bestDist = d
					best = m
				end
			end
		end
	end
	return best
end

local function closestNPCOnScreen(fov, partName)
	local hrp0 = drHRP()
	local cam = DRWorkspace.CurrentCamera
	if not hrp0 or not cam then
		return nil
	end
	local center = cam.ViewportSize / 2
	local best, bestDist
	for _, m in ipairs(npcCache) do
		if m.Parent then
			local p = targetPart(m, partName)
			if p then
				local sp, onScreen = cam:WorldToViewportPoint(p.Position)
				if onScreen then
					local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if sd <= fov and (not bestDist or sd < bestDist) then
						bestDist = sd
						best = m
					end
				end
			end
		end
	end
	return best
end

local function killAllNPCs()
	local n = 0
	for _, m in ipairs(npcCache) do
		if m.Parent then
			pcall(function()
				m:BreakJoints()
			end)
			n = n + 1
		end
	end
	return n
end

local function equippedTool()
	local char = drChar()
	if not char then
		return nil
	end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then
		return nil
	end
	if not tool:FindFirstChild("Handle") then
		return nil
	end
	return tool
end

local function aimAtPosition(position)
	local cam = DRWorkspace.CurrentCamera
	if cam then
		cam.CFrame = CFrame.lookAt(cam.CFrame.Position, position)
	end
end

local function swingTool(tool)
	pcall(function()
		tool:Activate()
	end)
	if DRRemotes.SwingMelee then
		local cam = DRWorkspace.CurrentCamera
		if cam then
			pcall(function()
				DRRemotes.SwingMelee:FireServer(tool, os.clock(), cam.CFrame.LookVector)
			end)
		end
	end
end

task.spawn(function()
	while MultiHub.Alive do
		task.wait(0.05)
		if DRState.weaponAura then
			local tool = equippedTool()
			if tool then
				local npc = closestNPCByDistance(DRState.weaponRange)
				if npc then
					local target = targetPart(npc, "HumanoidRootPart") or targetPart(npc, "Head")
					if target then
						aimAtPosition(target.Position)
					end
					for _ = 1, 5 do
						if not DRState.weaponAura or not MultiHub.Alive then
							break
						end
						swingTool(tool)
					end
				end
			end
		end
	end
end)

local TRAIN_NAMES = { "Train", "ghost", "presidential", "default", "yeat", "christmas_event_2025", "dracula", "frost", "wooden", "armor", "passenger", "cattle", "locomotive" }

local function isTrainModel(m)
	if not m:IsA("Model") then
		return false
	end
	return m:FindFirstChild("ConductorSeat", true) ~= nil or m:FindFirstChild("TrainControls", true) ~= nil
end

local function findTrain()
	local direct = DRWorkspace:FindFirstChild("Train")
	if direct and direct:IsA("Model") then
		return direct
	end
	for _, name in ipairs(TRAIN_NAMES) do
		local m = DRWorkspace:FindFirstChild(name)
		if m and isTrainModel(m) then
			return m
		end
	end
	for _, m in ipairs(DRWorkspace:GetChildren()) do
		if isTrainModel(m) then
			return m
		end
	end
	return nil
end

local function modelCFrame(m)
	local ok, cf = pcall(function()
		return m:GetPivot()
	end)
	if ok and cf then
		return cf
	end
	local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
	return part and part.CFrame
end

local function moveItemTo(m, cf)
	if m:IsA("BasePart") then
		m.CFrame = cf
		return true
	end
	local ok = pcall(function()
		m:PivotTo(cf)
	end)
	if ok then
		return true
	end
	local root = itemRoot(m)
	if root then
		root.CFrame = cf
		return true
	end
	return false
end

local function bringItemsToTrain()
	local train = findTrain()
	if not train then
		return 0, false
	end
	local base = modelCFrame(train)
	if not base then
		return 0, false
	end
	local target = base * CFrame.new(0, DRState.bringHeight, DRState.bringDistance)
	local moved = 0
	local index = 0
	for _, m in ipairs(itemModels()) do
		local root = itemRoot(m)
		if root and m.Name:lower() ~= "chair" then
			index = index + 1
			local offset = CFrame.new(((index - 1) % 8) * 3, 0, math.floor((index - 1) / 8) * 3)
			local dest = target * offset
			if (root.Position - dest.Position).Magnitude > 25 then
				local id = entityId(m)
				if DRRemotes.RequestStartDrag and id ~= nil then
					pcall(function()
						DRRemotes.RequestStartDrag:FireServer(id)
					end)
				end
				if moveItemTo(m, dest) then
					moved = moved + 1
				end
			end
		end
	end
	return moved, true
end

local function bringLoop()
	while DRState.bringAuto and MultiHub.Alive do
		bringItemsToTrain()
		task.wait(5)
	end
end

local KNOWN_ITEMS = {
	"bond", "money_bag", "coal", "bandage", "snake_oil", "gold_bar", "silver_bar",
	"mauser", "crossbow", "elephant_rifle", "shotgun", "bolt_action_rifle", "blunderbuss",
	"firework_gun", "revolver", "flintlock", "springfield", "sawed_off_shotgun",
	"revolver_rifle", "rifle", "navy_revolver",
}

local function findItemEntity(name)
	name = tostring(name):lower()
	for _, m in ipairs(itemModels()) do
		local n = m.Name:lower()
		if n == name or n:find(name, 1, true) then
			local id = entityId(m)
			if id ~= nil then
				return m, id
			end
		end
	end
end

local function spawnAttempt(name)
	local model, id = findItemEntity(name)
	if not id then
		return 0, false
	end
	local fires = 0
	if DRRemotes.Store then
		for _ = 1, 5 do
			pcall(function()
				DRRemotes.Store:FireServer(id)
			end)
			fires = fires + 1
		end
	end
	if DRRemotes.Pickup then
		pcall(function()
			DRRemotes.Pickup:FireServer(id)
		end)
		fires = fires + 1
	end
	if DRRemotes.Actionable then
		pcall(function()
			DRRemotes.Actionable:FireServer(id)
		end)
		fires = fires + 1
	end
	return fires, model ~= nil
end

local function spawnLoop()
	while DRState.spawnLoop and MultiHub.Alive do
		spawnAttempt(DRState.spawnItem)
		task.wait(0.35)
	end
end

local espScale = 1
local EspStore = { npcs = {}, players = {}, items = {} }
local EspGui

local function getEspGui()
	if EspGui and EspGui.Parent then
		return EspGui
	end
	EspGui = Instance.new("ScreenGui")
	EspGui.Name = "EstudantXESP"
	EspGui.ResetOnSpawn = false
	EspGui.IgnoreGuiInset = true
	EspGui.DisplayOrder = 10
	EspGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	return EspGui
end

local function calcEspScale()
	local cam = DRWorkspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if DRUIS.TouchEnabled and not DRUIS.KeyboardEnabled then
		return math.clamp(vp.Y / 720, 1, 1.6)
	end
	return 1
end

local function makeTag(adornee, color)
	local bb = Instance.new("BillboardGui")
	bb.Name = "EstudantXTag"
	bb.Adornee = adornee
	bb.AlwaysOnTop = true
	bb.MaxDistance = 400
	bb.Size = UDim2.fromOffset(math.floor(190 * espScale), math.floor(34 * espScale))
	bb.StudsOffset = Vector3.new(0, 2.5, 0)
	local label = Instance.new("TextLabel")
	label.Name = "Info"
	label.BackgroundTransparency = 0.35
	label.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextSize = math.floor(12 * espScale)
	label.TextColor3 = color
	label.Text = ""
	label.Parent = bb
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = label
	bb.Parent = getEspGui()
	return bb
end

local function updateGroup(store, enabled, color, prefix, includePlayers)
	local hrp0 = drHRP()
	local seen = {}
	local function handle(model)
		local part = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
		local hum = model:FindFirstChildOfClass("Humanoid")
		if not part or not hum then
			return
		end
		seen[part] = true
		local bb = store[part]
		if not bb or not bb.Parent then
			bb = makeTag(part, color)
			store[part] = bb
		end
		local label = bb:FindFirstChild("Info")
		if label then
			local dist = hrp0 and math.floor((part.Position - hrp0.Position).Magnitude) or 0
			label.Text = prefix .. model.Name .. " • " .. math.floor(hum.Health) .. "hp • " .. dist .. "m"
		end
	end
	if enabled then
		for _, m in ipairs(npcCache) do
			if m.Parent then
				handle(m)
			end
		end
		if includePlayers then
			for _, plr in ipairs(DRPlayers:GetPlayers()) do
				if plr ~= DRPlayer and plr.Character then
					handle(plr.Character)
				end
			end
		end
	end
	for part, bb in pairs(store) do
		if not seen[part] then
			bb:Destroy()
			store[part] = nil
		end
	end
end

local function updateItemESP()
	local hrp0 = drHRP()
	local seen = {}
	if DRState.espItems then
		for _, m in ipairs(itemModels()) do
			local part = itemRoot(m)
			if part then
				seen[part] = true
				local bb = EspStore.items[part]
				if not bb or not bb.Parent then
					bb = makeTag(part, Color3.fromRGB(255, 200, 80))
					EspStore.items[part] = bb
				end
				local label = bb:FindFirstChild("Info")
				if label then
					local dist = hrp0 and math.floor((part.Position - hrp0.Position).Magnitude) or 0
					label.Text = "[Item] " .. m.Name .. " • " .. dist .. "m"
				end
			end
		end
	end
	for part, bb in pairs(EspStore.items) do
		if not seen[part] then
			bb:Destroy()
			EspStore.items[part] = nil
		end
	end
end

task.spawn(function()
	while MultiHub.Alive do
		task.wait(0.35)
		pcall(function()
			espScale = calcEspScale()
			updateGroup(EspStore.npcs, DRState.espNpcs, Color3.fromRGB(255, 80, 120), "", false)
			updateGroup(EspStore.players, DRState.espPlayers, Color3.fromRGB(80, 200, 255), "[P] ", true)
			updateItemESP()
		end)
	end
end)

local function applyMovement()
	local hum = drHum()
	if not hum then
		return
	end
	hum.UseJumpPower = true
	hum.WalkSpeed = DRState.speedOn and DRState.speed or 16
	hum.JumpPower = DRState.jumpOn and DRState.jump or 50
end

local function setFly(on)
	DRState.fly = on
	if DRState.flyBV then
		DRState.flyBV:Destroy()
		DRState.flyBV = nil
	end
	if DRState.flyBG then
		DRState.flyBG:Destroy()
		DRState.flyBG = nil
	end
	local hrp0 = drHRP()
	if on and hrp0 then
		local bv = Instance.new("BodyVelocity")
		bv.Name = "EstudantFly"
		bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
		bv.Velocity = Vector3.new(0, 0, 0)
		bv.Parent = hrp0
		local bg = Instance.new("BodyGyro")
		bg.Name = "EstudantFlyGyro"
		bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
		bg.P = 9000
		bg.Parent = hrp0
		DRState.flyBV = bv
		DRState.flyBG = bg
	end
end

local function flyVertical(dir)
	DRState.flyVertical = dir
	task.delay(0.8, function()
		if DRState.flyVertical == dir then
			DRState.flyVertical = 0
		end
	end)
end

bind(DRRun.RenderStepped, function()
	if not DRState.fly then
		return
	end
	local hrp0 = drHRP()
	if not hrp0 then
		return
	end
	if not DRState.flyBV or DRState.flyBV.Parent ~= hrp0 then
		setFly(true)
	end
	local cam = DRWorkspace.CurrentCamera
	if not cam or not DRState.flyBV then
		return
	end
	local mv = DRUIS:GetMoveVector()
	local dir = Vector3.new(0, 0, 0)
	if mv.Magnitude > 0 then
		dir = cam.CFrame.LookVector * -mv.Z + cam.CFrame.RightVector * mv.X
	end
	local vertical = DRState.flyVertical or 0
	if DRUIS:IsKeyDown(Enum.KeyCode.Space) then
		vertical = 1
	end
	if DRUIS:IsKeyDown(Enum.KeyCode.LeftShift) or DRUIS:IsKeyDown(Enum.KeyCode.LeftControl) then
		vertical = -1
	end
	dir = dir + Vector3.new(0, vertical, 0)
	if dir.Magnitude > 0 then
		dir = dir.Unit
	end
	DRState.flyBV.Velocity = dir * DRState.flySpeed
	DRState.flyBG.CFrame = cam.CFrame
end)

bind(DRUIS.JumpRequest, function()
	if DRState.infJump then
		local hum = drHum()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

bind(DRPlayer.CharacterAdded, function()
	task.wait(1)
	pcall(applyMovement)
	if DRState.fly then
		setFly(true)
	end
end)

bind(DRRun.Heartbeat, function()
	local char = drChar()
	if DRState.noclip and char then
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then
				p.CanCollide = false
			end
		end
	end
	if DRState.aimbot then
		local npc = closestNPCOnScreen(DRState.aimFov, DRState.aimPart)
		if npc then
			local part = targetPart(npc, DRState.aimPart)
			local cam = DRWorkspace.CurrentCamera
			if part and cam then
				local goal = CFrame.lookAt(cam.CFrame.Position, part.Position)
				cam.CFrame = cam.CFrame:Lerp(goal, 1 - DRState.aimSmooth)
			end
		end
	end
	if DRState.killAura then
		local npc = closestNPCByDistance(DRState.auraRange)
		if npc then
			pcall(function()
				npc:BreakJoints()
			end)
		end
	end
end)

local function magnetLoop()
	while DRState.itemMagnet and MultiHub.Alive do
		local hrp0 = drHRP()
		if hrp0 then
			pcall(function()
				for _, m in ipairs(itemModels()) do
					local root = itemRoot(m)
					if root then
						local d = (root.Position - hrp0.Position).Magnitude
						if d <= DRState.magnetRange then
							moveItemTo(m, hrp0.CFrame + hrp0.CFrame.LookVector * 3)
						end
					end
				end
			end)
		end
		task.wait(0.2)
	end
end

local function promptLoop()
	while DRState.autoPrompts and MultiHub.Alive do
		for _, p in ipairs(DRWorkspace:GetDescendants()) do
			if p:IsA("ProximityPrompt") and p.Enabled then
				if type(fireproximityprompt) == "function" then
					pcall(fireproximityprompt, p)
				else
					pcall(function()
						p:InputHoldBegin()
						task.wait(0.05)
						p:InputHoldEnd()
					end)
				end
			end
		end
		task.wait(2)
	end
end

local function collectAllItems()
	local hrp0 = drHRP()
	if not hrp0 then
		return 0
	end
	local n = 0
	for _, m in ipairs(itemModels()) do
		if moveItemTo(m, hrp0.CFrame + hrp0.CFrame.LookVector * 3) then
			n = n + 1
		end
	end
	return n
end

G.EstudantXDisconnect = function()
	for _, conn in ipairs(DRConns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(DRConns)
end

MultiHub.RegisterGame({ 100070210717024 }, {
	Name = "Dead Rails OLD",
	GameIds = { 10206111727 },
	Build = function(tab)
		local statusPara

		local function detectionText()
			local parts = {}
			if DRWorkspace:FindFirstChild("RuntimeItems") then
				table.insert(parts, "RuntimeItems")
			end
			if DRWorkspace:FindFirstChild("ObjectModels") then
				table.insert(parts, "ObjectModels")
			end
			if findTrain() then
				table.insert(parts, "Train")
			end
			if DRRemotes.Store then
				table.insert(parts, "Store")
			end
			if DRRemotes.Actionable then
				table.insert(parts, "Actionable")
			end
			if DRRemotes.SwingMelee then
				table.insert(parts, "SwingMelee")
			end
			return #parts > 0 and table.concat(parts, ", ") or "nothing detected yet"
		end

		local function updateStatus()
			statusPara:Set({ Title = "Detection", Content = detectionText() })
		end

		local bonds = tab:AddSection("Bonds", true)
		statusPara = bonds:AddParagraph({ Title = "Detection", Content = detectionText() })
		bonds:AddParagraph({
			Title = "Auto Bond",
			Content = "Teleports to every bond, equips the Sack and stores it",
		})
		bonds:AddToggle({
			Title = "Auto Bond",
			Content = "Collect bonds continuously",
			Default = false,
			Callback = function(v)
				DRState.autoBond = v
				if v then
					task.spawn(bondLoop)
				end
			end,
		})
		bonds:AddButton({
			Title = "Collect Bonds Now",
			Content = "One full pass",
			Callback = function()
				local n, hasSack = collectBondsOnce()
				MultiHub.Notify("Bonds", n .. " bonds collected" .. (hasSack and "" or " (Sack not found)"))
			end,
		})
		bonds:AddButton({
			Title = "Rescan",
			Content = "Reload remotes and detection",
			Callback = function()
				resolveRemotes()
				updateStatus()
				MultiHub.Notify("Rescan", detectionText())
			end,
		})

		local items = tab:AddSection("Items", true)
		items:AddToggle({
			Title = "Item Magnet",
			Content = "Pull nearby items to you",
			Default = false,
			Callback = function(v)
				DRState.itemMagnet = v
				if v then
					task.spawn(magnetLoop)
				end
			end,
		})
		items:AddSlider({
			Title = "Magnet Range",
			Content = "studs",
			Increment = 5,
			Min = 10,
			Max = 150,
			Default = 30,
			Callback = function(v)
				DRState.magnetRange = v
			end,
		})
		items:AddToggle({
			Title = "Auto Prompts",
			Content = "Fire ProximityPrompts automatically",
			Default = false,
			Callback = function(v)
				DRState.autoPrompts = v
				if v then
					task.spawn(promptLoop)
				end
			end,
		})
		items:AddButton({
			Title = "Collect All Items",
			Content = "Bring every item to you",
			Callback = function()
				local n = collectAllItems()
				MultiHub.Notify("Items", n .. " items moved")
			end,
		})

		local train = tab:AddSection("Train", true)
		train:AddParagraph({
			Title = "Bring Items To Train",
			Content = "Moves far items to behind the train",
		})
		train:AddToggle({
			Title = "Auto Bring To Train",
			Content = "Keep pulling items behind the train",
			Default = false,
			Callback = function(v)
				DRState.bringAuto = v
				if v then
					task.spawn(bringLoop)
				end
			end,
		})
		train:AddSlider({
			Title = "Behind Distance",
			Content = "studs behind train",
			Increment = 1,
			Min = 10,
			Max = 120,
			Default = 30,
			Callback = function(v)
				DRState.bringDistance = v
			end,
		})
		train:AddSlider({
			Title = "Height",
			Content = "studs above ground",
			Increment = 1,
			Min = 1,
			Max = 20,
			Default = 3,
			Callback = function(v)
				DRState.bringHeight = v
			end,
		})
		train:AddButton({
			Title = "Bring Items Now",
			Content = "One pass to the train",
			Callback = function()
				local n, found = bringItemsToTrain()
				if found then
					MultiHub.Notify("Train", n .. " items moved behind the train")
				else
					MultiHub.Notify("Train", "Train not found")
				end
			end,
		})

		local spawner = tab:AddSection("Item Spawner (Beta)", true)
		spawner:AddParagraph({
			Title = "Experimental",
			Content = "Tries server duplication with Store/Pickup. May not work on OLD.",
		})
		local itemDropdown
		local function buildOptions()
			local set = {}
			local options = {}
			for _, name in ipairs(KNOWN_ITEMS) do
				if not set[name] then
					set[name] = true
					table.insert(options, name)
				end
			end
			for _, m in ipairs(itemModels()) do
				local n = m.Name:lower()
				if #n > 0 and not set[n] then
					set[n] = true
					table.insert(options, n)
				end
			end
			table.sort(options)
			return options
		end
		itemDropdown = spawner:AddDropdown({
			Title = "Item",
			Content = "select item to spawn",
			Options = buildOptions(),
			Default = { "bond" },
			Callback = function(v)
				if v and v[1] then
					DRState.spawnItem = v[1]
				end
			end,
		})
		spawner:AddButton({
			Title = "Refresh Item List",
			Content = "Reload dropdown options",
			Callback = function()
				local options = buildOptions()
				itemDropdown:Clear()
				for _, name in ipairs(options) do
					itemDropdown:AddOption(name)
				end
				local keep = DRState.spawnItem
				itemDropdown:Set({ keep })
				MultiHub.Notify("Item List", #options .. " items available")
			end,
		})
		spawner:AddToggle({
			Title = "Infinite Spawn",
			Content = "Keep spawning the selected item",
			Default = false,
			Callback = function(v)
				DRState.spawnLoop = v
				if v then
					task.spawn(spawnLoop)
				end
			end,
		})
		spawner:AddButton({
			Title = "Spawn Once",
			Content = "Single duplication attempt",
			Callback = function()
				local fires, found = spawnAttempt(DRState.spawnItem)
				if found then
					MultiHub.Notify("Spawn", "Tried " .. fires .. " calls for " .. DRState.spawnItem)
				else
					MultiHub.Notify("Spawn", "No " .. DRState.spawnItem .. " found in the world")
				end
			end,
		})

		local combat = tab:AddSection("Combat", true)
		combat:AddToggle({
			Title = "Weapon Aura",
			Content = "Spam-attacks with the tool in your hand",
			Default = false,
			Callback = function(v)
				DRState.weaponAura = v
			end,
		})
		combat:AddSlider({
			Title = "Weapon Range",
			Content = "studs",
			Increment = 1,
			Min = 5,
			Max = 60,
			Default = 20,
			Callback = function(v)
				DRState.weaponRange = v
			end,
		})
		combat:AddToggle({
			Title = "Aimbot",
			Content = "Lock camera on closest NPC",
			Default = false,
			Callback = function(v)
				DRState.aimbot = v
			end,
		})
		combat:AddSlider({
			Title = "Aimbot FOV",
			Content = "field of view",
			Increment = 10,
			Min = 40,
			Max = 800,
			Default = 220,
			Callback = function(v)
				DRState.aimFov = v
			end,
		})
		combat:AddSlider({
			Title = "Aimbot Smoothness",
			Content = "%",
			Increment = 1,
			Min = 1,
			Max = 99,
			Default = 35,
			Callback = function(v)
				DRState.aimSmooth = v / 100
			end,
		})
		combat:AddDropdown({
			Title = "Aim Part",
			Content = "target part",
			Options = { "Head", "Torso", "HumanoidRootPart" },
			Default = { "Head" },
			Callback = function(v)
				if v and v[1] then
					DRState.aimPart = v[1]
				end
			end,
		})
		combat:AddToggle({
			Title = "NPC Aura",
			Content = "BreakJoints nearby NPCs",
			Default = false,
			Callback = function(v)
				DRState.killAura = v
			end,
		})
		combat:AddSlider({
			Title = "NPC Aura Range",
			Content = "studs",
			Increment = 1,
			Min = 5,
			Max = 80,
			Default = 15,
			Callback = function(v)
				DRState.auraRange = v
			end,
		})
		combat:AddButton({
			Title = "Kill All NPCs",
			Content = "BreakJoints on every NPC",
			Callback = function()
				local n = killAllNPCs()
				MultiHub.Notify("Combat", n .. " NPCs hit")
			end,
		})

		local visual = tab:AddSection("Visual", true)
		visual:AddToggle({
			Title = "ESP Players",
			Content = "Name, health and distance",
			Default = false,
			Callback = function(v)
				DRState.espPlayers = v
			end,
		})
		visual:AddToggle({
			Title = "ESP NPCs",
			Content = "Zombies and enemies",
			Default = false,
			Callback = function(v)
				DRState.espNpcs = v
			end,
		})
		visual:AddToggle({
			Title = "ESP Items",
			Content = "Items on the ground",
			Default = false,
			Callback = function(v)
				DRState.espItems = v
			end,
		})

		local move = tab:AddSection("Movement", true)
		move:AddToggle({
			Title = "Speed",
			Content = "Extra walkspeed",
			Default = false,
			Callback = function(v)
				DRState.speedOn = v
				applyMovement()
			end,
		})
		move:AddSlider({
			Title = "WalkSpeed",
			Content = "studs/s",
			Increment = 2,
			Min = 16,
			Max = 200,
			Default = 32,
			Callback = function(v)
				DRState.speed = v
				applyMovement()
			end,
		})
		move:AddToggle({
			Title = "Jump Boost",
			Content = "Higher jump",
			Default = false,
			Callback = function(v)
				DRState.jumpOn = v
				applyMovement()
			end,
		})
		move:AddSlider({
			Title = "JumpPower",
			Content = "power",
			Increment = 5,
			Min = 50,
			Max = 300,
			Default = 100,
			Callback = function(v)
				DRState.jump = v
				applyMovement()
			end,
		})
		move:AddToggle({
			Title = "Infinite Jump",
			Content = "Jump in mid-air",
			Default = false,
			Callback = function(v)
				DRState.infJump = v
			end,
		})
		move:AddToggle({
			Title = "Fly",
			Content = "Joystick/WASD to move, camera to steer",
			Default = false,
			Callback = setFly,
		})
		move:AddSlider({
			Title = "Fly Speed",
			Content = "studs/s",
			Increment = 10,
			Min = 50,
			Max = 500,
			Default = 120,
			Callback = function(v)
				DRState.flySpeed = v
			end,
		})
		move:AddButton({
			Title = "Fly Up",
			Content = "Go up while flying",
			Callback = function()
				flyVertical(1)
			end,
		})
		move:AddButton({
			Title = "Fly Down",
			Content = "Go down while flying",
			Callback = function()
				flyVertical(-1)
			end,
		})
		move:AddToggle({
			Title = "Noclip",
			Content = "Walk through walls",
			Default = false,
			Callback = function(v)
				DRState.noclip = v
			end,
		})

		local util = tab:AddSection("Utilities", true)
		local savedPara = util:AddParagraph({ Title = "Saved Position", Content = "None" })
		util:AddButton({
			Title = "Save Position",
			Content = "Store your current spot",
			Callback = function()
				local hrp0 = drHRP()
				if hrp0 then
					DRState.savedPos = hrp0.CFrame
					savedPara:Set({ Title = "Saved Position", Content = "Saved" })
					MultiHub.Notify("Position", "Saved")
				end
			end,
		})
		util:AddButton({
			Title = "Return Position",
			Content = "Teleport back",
			Callback = function()
				local hrp0 = drHRP()
				if hrp0 and DRState.savedPos then
					hrp0.CFrame = DRState.savedPos
					MultiHub.Notify("Position", "Returned")
				else
					MultiHub.Notify("Position", "No saved position")
				end
			end,
		})
		util:AddInput({
			Title = "Player Name",
			Content = "to teleport to",
			Default = "",
			Callback = function(v)
				DRState.tpName = v
			end,
		})
		util:AddButton({
			Title = "Teleport To Player",
			Content = "Uses the name above",
			Callback = function()
				local name = tostring(DRState.tpName or ""):lower()
				for _, plr in ipairs(DRPlayers:GetPlayers()) do
					if plr ~= DRPlayer and plr.Character and plr.Name:lower():find(name, 1, true) then
						local part = plr.Character:FindFirstChild("HumanoidRootPart")
						local hrp0 = drHRP()
						if part and hrp0 then
							hrp0.CFrame = part.CFrame
							MultiHub.Notify("Teleport", "Moved to " .. plr.Name)
						end
						return
					end
				end
				MultiHub.Notify("Teleport", "Player not found")
			end,
		})
		util:AddButton({
			Title = "Respawn",
			Content = "Respawn now",
			Callback = function()
				local hum = drHum()
				if hum then
					hum.Health = 0
				end
			end,
		})
		util:AddButton({
			Title = "Rejoin",
			Content = "Back to the same server",
			Callback = function()
				pcall(function()
					DRTeleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, DRPlayer)
				end)
			end,
		})
	end,
})

function MultiHub.Finish()
	local about = Window:CreateTab({ Name = "About" })
	local info = about:AddSection("Estudant Project X", true)
	info:AddParagraph({ Title = "Version", Content = MultiHub.Version })
	info:AddParagraph({ Title = "UI", Content = "Speed Hub X 5.0.0" })
	info:AddParagraph({ Title = "Games", Content = "Dead Rails OLD" })
	local games = about:AddSection("Supported Games", true)
	for _, def in ipairs(MultiHub.GameList) do
		local ids = {}
		for _, id in ipairs(def.PlaceIds or {}) do
			table.insert(ids, tostring(id))
		end
		games:AddParagraph({ Title = def.Name, Content = "PlaceId " .. table.concat(ids, ", ") })
	end
	MultiHub.RefreshHome()
	local current = MultiHub.CurrentDef()
	if current then
		MultiHub.Notify("Estudant Project X", "Loaded in " .. current.Name)
	else
		MultiHub.Notify("Estudant Project X", "Not supported yet • PlaceId " .. tostring(game.PlaceId) .. " • GameId " .. tostring(game.GameId))
	end
end

MultiHub.Finish()
