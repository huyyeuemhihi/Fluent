local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Camera = game:GetService("Workspace").CurrentCamera
local Mouse = LocalPlayer:GetMouse()
local httpService = game:GetService("HttpService")

local RenderStepped = RunService.RenderStepped

local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end

local Skin = {
    Id = "Glass",
    Width = 610,
    Height = 406,
    Font = "rbxasset://fonts/families/GothamSSm.json",
    RowPadding = 9,
    DefaultTheme = "Nightfall",
    Palettes = {
        {
            Name = "Nightfall",
            Accent = "37C0FF",
            Main = "0C1422",
            Panel = "141824",
            Card = "202737",
            Input = "252D3D",
            Line = "3C4558",
            Text = "F3F6FB",
            Muted = "B4B9CA",
            Light = false,
            OnAccent = "FFFFFF",
        },
        {
            Name = "Deep Teal",
            Accent = "62DFC4",
            Main = "0D1A1E",
            Panel = "101F24",
            Card = "1E3237",
            Input = "253C40",
            Line = "3D5356",
            Text = "EEFBF8",
            Muted = "ABD1C9",
            Light = false,
            OnAccent = "FFFFFF",
        },
        {
            Name = "Amethyst",
            Accent = "BE9BFF",
            Main = "171323",
            Panel = "201B30",
            Card = "2A2439",
            Input = "342D47",
            Line = "514359",
            Text = "F7F3FC",
            Muted = "CAC0DA",
            Light = false,
            OnAccent = "FFFFFF",
        },
    },
}
local function MakePalette(Spec)
    local function Color(Hex) return Color3.fromHex(Hex) end
    local Accent, Main, Panel = Color(Spec.Accent), Color(Spec.Main), Color(Spec.Panel)
    local Card, Input, Line = Color(Spec.Card), Color(Spec.Input), Color(Spec.Line)
    local Text, Muted = Color(Spec.Text), Color(Spec.Muted)
    local Selected = Panel:Lerp(Accent, Spec.Light and 0.12 or 0.19)
    local Border = Line:Lerp(Accent, 0.12)
    return {
        Name = Spec.Name, Light = Spec.Light == true,
        Accent = Accent, Tint = Accent, Text = Text, SubText = Muted,
        Main = Main, Panel = Panel, Card = Card, Border = Line,
        Selected = Selected, PrimaryText = Main, OnAccent = Color(Spec.OnAccent or "FFFFFF"),
        LogoPlate = Color(Spec.LogoPlate or "20242C"),
        Positive = Color(Spec.Positive or (Spec.Light and "237951" or "72D9AE")),
        DarkGlassMain = Main, DarkGlassBorder = Line,
        DarkGlassGradient = ColorSequence.new(Main, Panel),
        DarkGlassGlow = Accent, SidebarGlassGradient = ColorSequence.new(Panel), DarkGlassNoise = 1,
        TitleBarLine = Line, Tab = Text,
        Element = Card,
        ElementBorder = Line, InElementBorder = Border, ElementTransparency = Skin.Id == "Glass" and 0.43 or 0,
        ToggleTrack = Line, ToggleSlider = Accent, ToggleToggled = Border,
        ToggleThumb = Color3.new(1, 1, 1), TransparenToggle = 0,
        SliderRail = Line, DropdownFrame = Input, DropdownHolder = Card,
        DropdownBorder = Border, DropdownOption = Selected,
        Keybind = Input, Input = Input, InputFocused = Selected,
        InputIndicator = Line, InputIndicatorFocus = Accent,
        Dialog = Card, DialogHolder = Panel, DialogHolderLine = Line,
        DialogButton = Selected, DialogButtonBorder = Border, DialogBorder = Line,
        DialogInput = Input, DialogInputLine = Accent,
        Hover = Selected, HoverChange = 0.06,
    }
end

local Themes = { Names = {} }
for _, Spec in ipairs(Skin.Palettes) do
    Themes.Names[#Themes.Names + 1] = Spec.Name
    Themes[Spec.Name] = MakePalette(Spec)
end
Themes.Dark = Themes[Skin.DefaultTheme]

function Skin.ResolveTheme(Value)
    for _, Name in ipairs(Themes.Names) do
        if type(Value) == "string" and Name:lower() == Value:lower() then return Name end
    end
    return Skin.DefaultTheme
end

local Library = {
	Version = "2.0.0-glass",
    Style = Skin.Id,
    ReducedMotion = false,

	OpenFrames = {},
	Options = {},
	Themes = Themes.Names,

	Window = nil,
	WindowFrame = nil,
	Unloaded = false,

	Creator = nil,

	-- Theme mac dinh cho Dwac Hub.
	Theme = Skin.DefaultTheme,
	-- Lite mode avoids decorative image/gradient layers on frequently repeated controls.
	PerformanceMode = true,

	DialogOpen = false,
	Transparency = true,
	-- Numeric Roblox BackgroundTransparency values (0 = opaque, 1 = invisible).
	GlassTransparencyValue = 0.04,
	SidebarTransparencyValue = 0.05,
	MinimizeKeybind = nil,
	MinimizerIcon = nil,
	MinimizeKey = Enum.KeyCode.LeftControl,
}

local function isMotor(value)
	local motorType = tostring(value):match("^Motor%((.+)%)$")

	if motorType then
		return true, motorType
	else
		return false
	end
end

local Connection = {}

Connection.__index = Connection

function Connection.new(signal, handler)
	return setmetatable({
		signal = signal,
		connected = true,
		_handler = handler,
	}, Connection)
end

function Connection:disconnect()
	if self.connected then
		self.connected = false

		for index, connection in pairs(self.signal._connections) do
			if connection == self then
				table.remove(self.signal._connections, index)
				return
			end
		end
	end
end

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_connections = {},
		_threads = {},
	}, Signal)
end

function Signal:fire(...)
	for _, connection in pairs(self._connections) do
		connection._handler(...)
	end

	for _, thread in pairs(self._threads) do
		coroutine.resume(thread, ...)
	end

	self._threads = {}
end

function Signal:connect(handler)
	local connection = Connection.new(self, handler)
	table.insert(self._connections, connection)
	return connection
end

function Signal:wait()
	table.insert(self._threads, coroutine.running())
	return coroutine.yield()
end

local Linear = {}
Linear.__index = Linear

function Linear.new(targetValue, options)
	assert(targetValue, "Missing argument #1: targetValue")

	options = options or {}

	return setmetatable({
		_targetValue = targetValue,
		_velocity = options.velocity or 1,
	}, Linear)
end

function Linear:step(state, dt)
	local position = state.value
	local velocity = self._velocity -- Linear motion ignores the state's velocity
	local goal = self._targetValue

	local dPos = dt * velocity

	local complete = dPos >= math.abs(goal - position)
	position = position + dPos * (goal > position and 1 or -1)
	if complete then
		position = self._targetValue
		velocity = 0
	end

	return {
		complete = complete,
		value = position,
		velocity = velocity,
	}
end

local Instant = {}
Instant.__index = Instant

function Instant.new(targetValue)
	return setmetatable({
		_targetValue = targetValue,
	}, Instant)
end

function Instant:step()
	return {
		complete = true,
		value = self._targetValue,
	}
end

local VELOCITY_THRESHOLD = 0.001
local POSITION_THRESHOLD = 0.001

local EPS = 0.0001

local Spring = {}
Spring.__index = Spring

function Spring.new(targetValue, options)
	assert(targetValue, "Missing argument #1: targetValue")
	options = options or {}

	return setmetatable({
		_targetValue = targetValue,
		_frequency = options.frequency or 4,
		_dampingRatio = options.dampingRatio or 1,
	}, Spring)
end

function Spring:step(state, dt)
	-- Cache frequently used values and operations
	local d = self._dampingRatio
	local f = self._frequency * 2 * math.pi
	local g = self._targetValue
	local p0 = state.value
	local v0 = state.velocity or 0
	local offset = p0 - g
	local decay = math.exp(-d * f * dt)
	local p1, v1

	-- Pre-calculate common products
	local f_dt = f * dt
	local f_squared = f * f

	-- Move conditional branches outside for better prediction
	if d == 1 then -- Critically damped
		p1 = (offset * (1 + f_dt) + v0 * dt) * decay + g
		v1 = (v0 * (1 - f_dt) - offset * (f_squared * dt)) * decay
	elseif d < 1 then -- Underdamped
		local c = math.sqrt(1 - d * d)
		local c_squared = c * c
		local f_c = f * c
		local f_c_dt = f_c * dt

		local i = math.cos(f_c_dt)
		local j = math.sin(f_c_dt)

		-- Optimize z calculation
		local z
		if c > EPS then
			z = j / c
		else
			local a = dt * f
			local a_squared = a * a
			local a_cubed = a_squared * a
			local c_squared_squared = c_squared * c_squared
			z = a + ((a_squared * c_squared_squared / 20 - c_squared) * a_cubed) / 6
		end

		-- Optimize y calculation
		local y
		if f_c > EPS then
			y = j / f_c
		else
			local b = f_c
			local b_squared = b * b
			local dt_squared = dt * dt
			local dt_cubed = dt_squared * dt
			y = dt + ((dt_squared * b_squared * b_squared / 20 - b_squared) * dt_cubed) / 6
		end

		p1 = (offset * (i + d * z) + v0 * y) * decay + g
		v1 = (v0 * (i - z * d) - offset * (z * f)) * decay
	else -- Overdamped
		local c = math.sqrt(d * d - 1)
		local r1 = -f * (d - c)
		local r2 = -f * (d + c)
		local co2 = (v0 - offset * r1) / (2 * f * c)
		local co1 = offset - co2
		local e1 = co1 * math.exp(r1 * dt)
		local e2 = co2 * math.exp(r2 * dt)
		p1 = e1 + e2 + g
		v1 = e1 * r1 + e2 * r2
	end

	-- Combine the threshold check for early returns
	if math.abs(v1) < VELOCITY_THRESHOLD and math.abs(p1 - g) < POSITION_THRESHOLD then
		return {
			complete = true,
			value = g,
			velocity = v1,
		}
	end

	return {
		complete = false,
		value = p1,
		velocity = v1,
	}
end

local noop = function() end

local BaseMotor = {}
BaseMotor.__index = BaseMotor

function BaseMotor.new()
	return setmetatable({
		_onStep = Signal.new(),
		_onStart = Signal.new(),
		_onComplete = Signal.new(),
	}, BaseMotor)
end

function BaseMotor:onStep(handler)
	return self._onStep:connect(handler)
end

function BaseMotor:onStart(handler)
	return self._onStart:connect(handler)
end

function BaseMotor:onComplete(handler)
	return self._onComplete:connect(handler)
end

function BaseMotor:start()
	if not self._connection then
		self._connection = RunService.RenderStepped:Connect(function(deltaTime)
			self:step(deltaTime)
		end)
	end
end

function BaseMotor:stop()
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
end

BaseMotor.destroy = BaseMotor.stop

BaseMotor.step = noop
BaseMotor.getValue = noop
BaseMotor.setGoal = noop

function BaseMotor:__tostring()
	return "Motor"
end

local SingleMotor = setmetatable({}, BaseMotor)
SingleMotor.__index = SingleMotor

function SingleMotor.new(initialValue, useImplicitConnections)
	assert(initialValue, "Missing argument #1: initialValue")
	assert(typeof(initialValue) == "number", "initialValue must be a number!")

	local self = setmetatable(BaseMotor.new(), SingleMotor)

	if useImplicitConnections ~= nil then
		self._useImplicitConnections = useImplicitConnections
	else
		self._useImplicitConnections = true
	end

	self._goal = nil
	self._state = {
		complete = true,
		value = initialValue,
	}

	return self
end

function SingleMotor:step(deltaTime)
	if self._state.complete then
		return true
	end

	local newState = self._goal:step(self._state, deltaTime)

	self._state = newState
	self._onStep:fire(newState.value)

	if newState.complete then
		if self._useImplicitConnections then
			self:stop()
		end

		self._onComplete:fire()
	end

	return newState.complete
end

function SingleMotor:getValue()
	return self._state.value
end

function SingleMotor:setGoal(goal)
	self._state.complete = false
	self._goal = goal

	self._onStart:fire()

	if self._useImplicitConnections then
		self:start()
	end
end

function SingleMotor:__tostring()
	return "Motor(Single)"
end

local GroupMotor = setmetatable({}, BaseMotor)
GroupMotor.__index = GroupMotor

local function toMotor(value)
	if isMotor(value) then
		return value
	end

	local valueType = typeof(value)

	if valueType == "number" then
		return SingleMotor.new(value, false)
	elseif valueType == "table" then
		return GroupMotor.new(value, false)
	end

	error(("Unable to convert %q to motor; type %s is unsupported"):format(value, valueType), 2)
end

function GroupMotor.new(initialValues, useImplicitConnections)
	assert(initialValues, "Missing argument #1: initialValues")
	assert(typeof(initialValues) == "table", "initialValues must be a table!")
	assert(
		not initialValues.step,
		'initialValues contains disallowed property "step". Did you mean to put a table of values here?'
	)

	local self = setmetatable(BaseMotor.new(), GroupMotor)

	if useImplicitConnections ~= nil then
		self._useImplicitConnections = useImplicitConnections
	else
		self._useImplicitConnections = true
	end

	self._complete = true
	self._motors = {}

	for key, value in pairs(initialValues) do
		self._motors[key] = toMotor(value)
	end

	return self
end

function GroupMotor:step(deltaTime)
	if self._complete then
		return true
	end

	local allMotorsComplete = true

	for _, motor in pairs(self._motors) do
		local complete = motor:step(deltaTime)
		if not complete then
			-- If any of the sub-motors are incomplete, the group motor will not be complete either
			allMotorsComplete = false
		end
	end

	self._onStep:fire(self:getValue())

	if allMotorsComplete then
		if self._useImplicitConnections then
			self:stop()
		end

		self._complete = true
		self._onComplete:fire()
	end

	return allMotorsComplete
end

function GroupMotor:setGoal(goals)
	assert(not goals.step, 'goals contains disallowed property "step". Did you mean to put a table of goals here?')

	self._complete = false
	self._onStart:fire()

	for key, goal in pairs(goals) do
		local motor = assert(self._motors[key], ("Unknown motor for key %s"):format(key))
		motor:setGoal(goal)
	end

	if self._useImplicitConnections then
		self:start()
	end
end

function GroupMotor:getValue()
	local values = {}

	for key, motor in pairs(self._motors) do
		values[key] = motor:getValue()
	end

	return values
end

function GroupMotor:__tostring()
	return "Motor(Group)"
end

local Flipper = {
	SingleMotor = SingleMotor,
	GroupMotor = GroupMotor,

	Instant = Instant,
	Linear = Linear,
	Spring = Spring,

	isMotor = isMotor,
}

local Creator = {
	Registry = {},
	Signals = {},
	TransparencyMotors = {},
    Motors = setmetatable({}, { __mode = "k" }),
	DefaultProperties = {
		ScreenGui = {
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		},
		Frame = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		},
		ScrollingFrame = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			ScrollBarImageColor3 = Color3.new(0, 0, 0),
		},
		TextLabel = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,
			TextSize = 14,
			AutoLocalize = false,
		},
		TextButton = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			AutoButtonColor = false,
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			TextSize = 14,
		},
		TextBox = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			ClearTextOnFocus = false,
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			TextSize = 14,
		},
		ImageLabel = {
			BackgroundTransparency = 1,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		},
		ImageButton = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			AutoButtonColor = false,
		},
		CanvasGroup = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		},
	},
}

local function ApplyCustomProps(Object, Props)
	if Props.ThemeTag then
		Creator.AddThemeObject(Object, Props.ThemeTag)
	end
end

function Creator.AddSignal(Signal, Function)
	local Connected = Signal:Connect(Function)
	table.insert(Creator.Signals, Connected)
	return Connected
end

function Creator.Disconnect()
	for Idx = #Creator.Signals, 1, -1 do
		local Connection = table.remove(Creator.Signals, Idx)
		if Connection.Disconnect then
			Connection:Disconnect()
		end
	end
end

function Creator.UpdateTheme()
	for Object, Data in next, Creator.Registry do
		-- Don entry cua instance DA BI XOA. Truoc day Registry chi lon them:
		-- moi element bi Destroy van de lai mot entry, va moi lan doi theme lai
		-- ghi thuoc tinh vao cac instance da huy. Voi script tao/xoa element
		-- lien tuc (rebuild danh sach) day la ro ri that.
		--
		-- `Seen` la de khong don oan: Creator.New goi AddThemeObject NGAY khi
		-- tao, luc do object co the chua duoc gan Parent (no la phan tu trong
		-- danh sach Children cua cha, se duoc parent ngay sau do).
		if Data.Seen and Object.Parent == nil then
			Creator.Registry[Object] = nil
		else
			if Object.Parent ~= nil then
				Data.Seen = true
			end
			for Property, ColorIdx in next, Data.Properties do
				local Theme_Property = Creator.GetThemeProperty(ColorIdx)
				-- `~= nil` chu khong phai truthy: ElementTransparency = 0 la
				-- gia tri THAT (theme VSC Dark High Contrast, Dark Typewriter).
				-- Kiem tra kieu `if X then` se bo qua no -> element o cac theme
				-- do giu nguyen do trong cua theme truoc.
				if Theme_Property ~= nil then
					-- UIGradient.Color bat buoc la ColorSequence; cac theme dinh
					-- nghia gia tri don le dang Color3 thi tu dong boc lai.
					if Object:IsA("UIGradient") and Property == "Color" and typeof(Theme_Property) == "Color3" then
						Theme_Property = ColorSequence.new(Theme_Property)
					end
					Object[Property] = Theme_Property
				end
			end
		end
	end

	for _, Motor in next, Creator.TransparencyMotors do
		Motor:setGoal(Flipper.Instant.new(Creator.GetThemeProperty("ElementTransparency")))
	end
end

function Creator.AddThemeObject(Object, Properties)
	Creator.Registry[Object] = {
		Properties = Properties,
		-- Da bo 2 truong `Object` va `Idx`: `Object` chinh la KHOA cua bang nay
		-- (tu tham chieu), con `Idx` = #Registry + 1 khong bao gio duoc doc va
		-- con sai vi Registry dung khoa la instance nen `#` luon = 0.
		Seen = Object.Parent ~= nil,
	}
	-- Apply the active theme to this one object only. Calling UpdateTheme() here
	-- made every new GUI instance re-theme the entire registry (quadratic build cost).
	for Property, ColorIdx in next, Properties do
		local Theme_Property = Creator.GetThemeProperty(ColorIdx)
		if Theme_Property ~= nil then
			-- UIGradient.Color bat buoc la ColorSequence; gia tri Color3 don le
			-- (vi du DarkGlassGlow cho corner glow) duoc boc lai tu dong.
			if Object:IsA("UIGradient") and Property == "Color" and typeof(Theme_Property) == "Color3" then
				Theme_Property = ColorSequence.new(Theme_Property)
			end
			Object[Property] = Theme_Property
		end
	end
	return Object
end

function Creator.OverrideTag(Object, Properties)
	-- Tao entry neu chua co, thay vi index nil (Object khong nhat thiet phai
	-- tung duoc AddThemeObject - vd frame tao thu cong khong co ThemeTag).
	local Data = Creator.Registry[Object]
	if Data then
		Data.Properties = Properties
		Creator.UpdateTheme()
	else
		Creator.AddThemeObject(Object, Properties)
	end
end

function Creator.GetThemeProperty(Property)
	local Theme = Themes[Library.Theme] or Themes[Skin.DefaultTheme]
	if Theme and Theme[Property] ~= nil then
		return Theme[Property]
	end
	return Themes[Skin.DefaultTheme][Property]
end
function Creator.New(Name, Properties, Children)
	local Object = Instance.new(Name)

	-- Default properties
	for Name, Value in next, Creator.DefaultProperties[Name] or {} do
		Object[Name] = Value
	end

	-- Properties
	for Name, Value in next, Properties or {} do
		if Name ~= "ThemeTag" then
			Object[Name] = Value
		end
	end

	-- Children
	for _, Child in next, Children or {} do
		Child.Parent = Object
	end

	ApplyCustomProps(Object, Properties)
	return Object
end

function Creator.SpringMotor(Initial, Instance, Prop, IgnoreDialogCheck, ResetOnThemeChange)
	IgnoreDialogCheck = IgnoreDialogCheck or false
	ResetOnThemeChange = ResetOnThemeChange or false
	local Motor = Flipper.SingleMotor.new(Initial)
    Creator.Motors[Motor] = true
	Motor:onStep(function(value)
		Instance[Prop] = value
	end)

	if ResetOnThemeChange then
		table.insert(Creator.TransparencyMotors, Motor)
	end

	local function SetValue(Value, Ignore)
		Ignore = Ignore or false
		if not IgnoreDialogCheck then
			if not Ignore then
				if Prop == "BackgroundTransparency" and Library.DialogOpen then
					return
				end
			end
		end
		Motor:setGoal(Flipper.Spring.new(Value, { frequency = 8 }))
	end

	return Motor, SetValue
end

Library.Creator = Creator

local New = Creator.New


local LibraryID = "DwacUI/" .. Skin.Id
local Shared = getgenv and getgenv() or _G
Shared.DwacUILibraries = Shared.DwacUILibraries or {}
local Previous = Shared.DwacUILibraries[Skin.Id]
if Previous and Previous.Destroy then pcall(function() Previous:Destroy() end) end
Shared.DwacUILibraries[Skin.Id] = Library

local PanelParent = game:GetService("CoreGui")
if type(gethui) == "function" then
    local OK, Parent = pcall(gethui)
    if OK and typeof(Parent) == "Instance" then PanelParent = Parent end
elseif RunService:IsStudio() then
    PanelParent = LocalPlayer:WaitForChild("PlayerGui")
end
local Panel = PanelParent:FindFirstChild(LibraryID)
if Panel then
	Panel:Destroy()
end

local GUI = New("ScreenGui", {
	Parent = PanelParent,
	Name = LibraryID,
})

GUI.DisplayOrder = 100
Library.GUI = GUI
ProtectGui(GUI)

-- Bao loi callback. 2 diem da sua so voi ban cu:
--   * `Event:find(...)` gia dinh loi luon la CHUOI. Neu callback goi
--     `error({ code = 1 })` (hop le trong Lua) thi Event la mot bang ->
--     ban than trinh bao loi lai nem loi, va loi that bi mat hoan toan.
--   * Cat bo phan "file:dong:" cho gon, nhung neu khong khop mau thi giu
--     nguyen toan van thay vi bo trong.
local function FormatCallbackError(Event)
	if type(Event) ~= "string" then
		return tostring(Event)
	end
	local _, i = Event:find(":%d+: ")
	return i and Event:sub(i + 1) or Event
end

function Library:SafeCallbackToggles(Title, Function, ...)
	if not Function then
		return
	end

	local Success, Event = pcall(Function, ...)
	if not Success then
		return Library:Notify({
			Title = "Interface",
			Content = "Callback error",
			-- Ten element + noi dung loi. Ban cu chi hien ten element o CA HAI
			-- nhanh if/else giong nhau, nen khong bao gio thay loi la gi.
			SubContent = tostring(Title) .. ": " .. FormatCallbackError(Event),
			Duration = 5,
		})
	end
end
function Library:SafeCallback(Function, ...)
	if not Function then
		return
	end

	local Success, Event = pcall(Function, ...)
	if not Success then
		return Library:Notify({
			Title = "Interface",
			Content = "Callback error",
			SubContent = FormatCallbackError(Event),
			Duration = 5,
		})
	end
end

function Library:Round(Number, Factor)
	Number = tonumber(Number) or 0
	if not Factor or Factor <= 0 then
		return math.floor(Number + 0.5)
	end
	-- Lam tron THAT bang luy thua 10 thay vi cat chuoi. Ban cu:
	--   Number = tostring(Number); Number:sub(1, find(".") + Factor)
	-- co 2 loi: (1) khi so khong co dau "." no tra ve CHUOI, nen
	-- Slider.Value / callback nhan string thay vi number; (2) no CAT bo
	-- chu khong lam tron (1.999 voi Factor = 2 ra 1.99).
	local Mult = 10 ^ Factor
	return math.floor(Number * Mult + 0.5) / Mult
end

-- Dwac Dark Glass uses normal 2D GUI surfaces only. No camera blur or 3D glass plane.

local Components = {
	Assets = {
		Close = "rbxassetid://9886659671",
		Min = "rbxassetid://9886659276",
		Max = "rbxassetid://9886659406",
		Restore = "rbxassetid://9886659001",
	},
}

local New = Creator.New
local Spring = Flipper.Spring.new
local Instant = Flipper.Instant.new
local AddSignal = Creator.AddSignal

-- ─────────────────────────────────────────────────────────────────────
-- DWAC STYLE A — SMOKED GLASS
-- Dark teal/forest translucent 2D surfaces, thin pale rim, and a quiet sidebar tint.
-- No legacy Liquid Glass renderer, refraction, specular, frost overlays, or camera blur.
function Skin.Round(Parent, Radius)
    return New("UICorner", { Parent = Parent, CornerRadius = UDim.new(0, Radius) })
end

function Skin.Stroke(Parent, Tag, Alpha)
    return New("UIStroke", {
        Parent = Parent, Thickness = 1, Transparency = Alpha or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        ThemeTag = { Color = Tag or "Border" },
    })
end

function Skin.Text(Parent, Text, Size, Tag, Weight)
    return New("TextLabel", {
        Parent = Parent, Text = Text or "", TextSize = Size or 14,
        BackgroundTransparency = 1, BorderSizePixel = 0,
        FontFace = Font.new(Skin.Font, Weight or Enum.FontWeight.Medium),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, AutoLocalize = false,
        ThemeTag = { TextColor3 = Tag or "Text" },
    })
end

Skin.Tweens = setmetatable({}, { __mode = "k" })
function Skin.Animate(Object, Goals, Duration)
    if Skin.Tweens[Object] then Skin.Tweens[Object]:Cancel() end
    local Tween = TweenService:Create(Object,
        TweenInfo.new(Library.ReducedMotion and 0 or (Duration or 0.18),
            Enum.EasingStyle.Quint, Enum.EasingDirection.Out), Goals)
    Skin.Tweens[Object] = Tween
    Tween:Play()
    return Tween
end

function Skin.Button(Parent, Icon, Tooltip, Callback)
    local Button = New("TextButton", {
        Parent = Parent, Name = Tooltip, Text = "", Size = UDim2.fromOffset(30, 30),
        BackgroundTransparency = 1, ThemeTag = { BackgroundColor3 = "Selected" },
    })
    Skin.Round(Button, Skin.Id == "Glass" and 9 or 15)
    local Glyph = New("ImageLabel", {
        Parent = Button, Image = Library:GetIcon(Icon) or Icon,
        BackgroundTransparency = 1, Size = UDim2.fromOffset(16, 16),
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        ThemeTag = { ImageColor3 = "SubText" },
    })
    AddSignal(Button.MouseEnter, function() Skin.Animate(Button, { BackgroundTransparency = 0 }) end)
    AddSignal(Button.MouseLeave, function() Skin.Animate(Button, { BackgroundTransparency = 1 }) end)
    AddSignal(Button.Activated, Callback)
    return Button, Glyph
end

function Skin.Reserve(Element, Width)
    local Inset = Element.LabelHolder.Position.X.Offset
    Element.LabelHolder.Size = UDim2.new(1, -Inset - 12 - Width, 0, 0)
    Element.TitleLabel.Size = UDim2.new(1, 0, 0, 18)
    Element.DescLabel.Size = UDim2.new(1, 0, 0, 16)
end

function Skin.Accessory(Element, Accessory, Width, CanStack)
    local Padding = Element.LabelHolder:FindFirstChildOfClass("UIPadding")
    local function Layout()
        local Stacked = CanStack and (Skin.Id == "Deck" or Element.Frame.AbsoluteSize.X < 325)
        Skin.Reserve(Element, Stacked and 0 or Width + 12)
        Accessory.AnchorPoint = Vector2.new(1, Stacked and 1 or 0.5)
        Accessory.Position = Stacked and UDim2.new(1, -12, 1, -12) or UDim2.new(1, -12, 0.5, 0)
        Accessory.Size = Stacked and UDim2.new(1, -24, 0, 32) or UDim2.fromOffset(Width, 30)
        Padding.PaddingBottom = UDim.new(0, Stacked and 56 or Skin.RowPadding)
    end
    AddSignal(Element.Frame:GetPropertyChangedSignal("AbsoluteSize"), Layout)
    Layout()
end

function Skin.StyleControl(Element, Kind, Config)
    if Skin.Id == "Glass" then
        local Symbols = { Button = "arrow-right", Toggle = "zap", Dropdown = "list", Slider = "sliders-horizontal",
            Input = "type", Keybind = "keyboard", Colorpicker = "palette", Paragraph = "file-text" }
        local Key = Config.Icon
        local Image = type(Key) == "number" and "rbxassetid://" .. Key
            or type(Key) == "string" and (Library:GetIcon(Key) or (Key:match("^rbxasset") and Key))
            or Library:GetIcon(Symbols[Kind]) or Components.Assets.Max
        local Plate = New("Frame", { Name = "ControlIcon", Parent = Element.Frame,
            AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,9,0.5,0), Size = UDim2.fromOffset(28,28),
            ZIndex = 2, BackgroundTransparency = 0.48, ThemeTag = { BackgroundColor3 = "InElementBorder" } })
        Skin.Round(Plate,6)
        New("ImageLabel", { Parent = Plate, Image = Image, BackgroundTransparency = 1,
            Position = UDim2.fromOffset(7,7), Size = UDim2.fromOffset(14,14), ThemeTag = { ImageColor3 = "SubText" } })
        Element.LabelHolder.Position = UDim2.fromOffset(46,0)
        Skin.Reserve(Element, Kind == "Button" and 27 or 0)
    elseif Kind == "Button" then
        Element.Frame:SetAttribute("PairAction", Config.FullWidth ~= true)
        local Primary = Config.Primary == true
        Creator.AddThemeObject(Element.Frame, { BackgroundColor3 = Primary and "Accent" or "Input" })
        Creator.AddThemeObject(Element.TitleLabel, { TextColor3 = Primary and "PrimaryText" or "Text" })
        Element.TitleLabel.TextXAlignment = Enum.TextXAlignment.Center
        Skin.Reserve(Element, 20)
        Element.Border.Transparency = Primary and 0.85 or 0.08
    end
end

function Skin.ClosePopovers()
    for _, Option in pairs(Library.Options) do
        if Option.Type == "Dropdown" and Option.Opened then Option:Close() end
    end
end

function Skin.Drag(Handle, Window)
    local ActiveInput, Start, Origin
    AddSignal(Handle.InputBegan, function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1
            or Input.UserInputType == Enum.UserInputType.Touch then
            ActiveInput, Start, Origin = Input, Input.Position, Window.Root.Position
        end
    end)
    AddSignal(UserInputService.InputChanged, function(Input)
        if not ActiveInput then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input ~= ActiveInput then return end
        local Delta = Input.Position - Start
        local View = game:GetService("Workspace").CurrentCamera.ViewportSize
        local HalfW, HalfH = Window.Root.AbsoluteSize.X / 2, Window.Root.AbsoluteSize.Y / 2
        Window.Root.Position = UDim2.fromOffset(
            math.clamp(Origin.X.Offset + Delta.X, HalfW + 8, math.max(HalfW + 8, View.X - HalfW - 8)),
            math.clamp(Origin.Y.Offset + Delta.Y, HalfH + 8, math.max(HalfH + 8, View.Y - HalfH - 8)))
    end)
    AddSignal(UserInputService.InputEnded, function(Input)
        if Input == ActiveInput then ActiveInput = nil end
    end)
end

local Glass = {
    Radius = {
        Window = Skin.Id == "Deck" and 16 or 11,
        Card = Skin.Id == "Deck" and 12 or 8,
        Element = Skin.Id == "Deck" and 9 or 7,
        Control = Skin.Id == "Deck" and 10 or 8,
        Chip = 6,
        Pill = 999,
    },
}

function Glass.Rim(Props)
    Props = Props or {}
    return New("UIStroke", {
        Thickness = Props.Thickness or 1,
        Transparency = Props.Transparency ~= nil and Props.Transparency or 0.30,
        ApplyStrokeMode = Props.Mode or Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(220, 232, 224),
        ThemeTag = { Color = Props.Tag or "DarkGlassBorder" },
    })
end

-- LayoutOrder duy nhat cho moi element/section.
-- Truoc day tat ca deu = 7 -> UIListLayout phai dua vao thu tu child de xep,
-- khi search di chuyen element sang khung ket qua roi tra ve (re-parent ve cuoi
-- danh sach child) thi thu tu bi xao tron. Danh so tang dan de thu tu luon
-- co dinh theo luc tao, khong phu thuoc thu tu re-parent.
local ElementLayoutOrder = 0
local function NextLayoutOrder()
	ElementLayoutOrder = ElementLayoutOrder + 1
	return ElementLayoutOrder
end

-- "Nha" goc cua tung element/section: parent va layout order ngay luc tao.
-- Search se di chuyen element sang khung ket qua; khi xoa search ta tra ve
-- dua tren bang nay nen thu tu LUON dung, khong phu thuoc vao danh sach tam
-- (danh sach tam co the bi lech neu search doi lien tuc / doi tab giua chung).
-- KHONG dung weak table: neu Lua GC don key thi mat "nha" -> element ve sai cho.
-- Entry duoc xoa thu cong trong Element:Destroy.
local ElementHomes = {}

local function RememberHome(Object, Parent, Order)
	if not Object then
		return
	end
	ElementHomes[Object] = { Parent = Parent, LayoutOrder = Order }
end

local function ForgetHome(Object)
	if Object then
		ElementHomes[Object] = nil
	end
end

local function RestoreHome(Object)
	local Home = ElementHomes[Object]
	if not Home then
		return false
	end

	local HomeParent = Home.Parent
	if not HomeParent or not HomeParent:IsDescendantOf(game) then
		return false
	end

	Object.LayoutOrder = Home.LayoutOrder
	if Object.Parent ~= HomeParent then
		Object.Parent = HomeParent
	end
	-- set lai lan nua sau khi doi parent de chac chan layout dung
	Object.LayoutOrder = Home.LayoutOrder
	return true
end

Components.Element = function(Title, Desc, Parent, Hover, Options)
	local Element = { Original = { Text = "" } }
	local Options = Options or {}

	Element.TitleLabel = New("TextLabel", {
		FontFace = Font.new(Skin.Font, Enum.FontWeight.Medium, Enum.FontStyle.Normal),
		Text = Title,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 13,
        TextWrapped = true,
        AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		AutoLocalize = false,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	Element.DescLabel = New("TextLabel", {
		FontFace = Font.new(Skin.Font),
		Text = Desc,
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		AutoLocalize = false,
		ThemeTag = {
			TextColor3 = "SubText",
		},
	})

	Element.LabelHolder = New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -32, 0, 0),
		ZIndex = 2,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 3),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, Skin.RowPadding),
			PaddingTop = UDim.new(0, Skin.RowPadding),
		}),
		Element.TitleLabel,
		Element.DescLabel,
	})

	Element.Border = New("UIStroke", {
		Thickness = 1,
		Transparency = 0.35,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Color3.fromRGB(255, 255, 255),
		ThemeTag = { Color = "ElementBorder" },
	})

	Element.HoverOverlay = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Interactable = false,
		ZIndex = 1,
		ThemeTag = { BackgroundColor3 = "Hover" },
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, Glass.Radius.Element),
		}),
	})

	local ElementOrder = NextLayoutOrder()

	Element.Frame = New("TextButton", {
		Visible = Options.Visible ~= false,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 0.06,
		BackgroundColor3 = Color3.fromRGB(16, 17, 21),
		Parent = Parent,
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		LayoutOrder = ElementOrder,
		ThemeTag = {
			BackgroundColor3 = "Element",
			BackgroundTransparency = "ElementTransparency",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, Glass.Radius.Element),
		}),
		Element.Border,
		Element.HoverOverlay,
		Element.LabelHolder,
	})

	RememberHome(Element.Frame, Parent, ElementOrder)
    Element.Frame:SetAttribute("DwacControl", true)
    Element.Border.Transparency = Skin.Id == "Glass" and 1 or 0.45

	function Element:SetTitle(Set)
		Element.TitleLabel.Text = tostring(Set or "")
        Element.Frame:SetAttribute("SearchTitle", tostring(Set or ""))
	end

	function Element:Visible(Bool)
		if Library.Window then Library.Window:SetControlVisible(Element.Frame, Bool)
        else Element.Frame.Visible = Bool end
	end

	function Element:SetDesc(Set)
		if Set == nil then
			Set = ""
		end
		if Set == "" then
			Element.DescLabel.Visible = false
		else
			Element.DescLabel.Visible = true
		end
		Element.DescLabel.Text = Set
        Element.Frame:SetAttribute("SearchDescription", Set)
	end

	function Element:AddText(Add)
		if not string.find(Element.TitleLabel.Text, Add, 1, true) then
			Element.TitleLabel.Text = Element.TitleLabel.Text .. "" .. Add
		end
	end

	function Element:GetOriginalText()
		return Element.Original.Text
	end

	function Element:GetTitle()
		return Element.TitleLabel.Text
	end

	function Element:GetDesc()
		return Element.DescLabel.Text
	end

	function Element:Destroy()
		ForgetHome(Element.Frame)
		Element.Frame:Destroy()
	end

	Element:SetTitle(Title)
	Element:SetDesc(Desc)

	Element.Original.Text = Title

	if Hover then
		local HoverTweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		Creator.AddSignal(Element.Frame.MouseEnter, function()
			TweenService:Create(Element.Border, HoverTweenInfo, {
				Transparency = 0.12,
			}):Play()
			TweenService:Create(Element.HoverOverlay, HoverTweenInfo, {
				BackgroundTransparency = 0.55,
			}):Play()
		end)
		Creator.AddSignal(Element.Frame.MouseLeave, function()
			TweenService:Create(Element.Border, HoverTweenInfo, {
				Transparency = 0.35,
			}):Play()
			TweenService:Create(Element.HoverOverlay, HoverTweenInfo, {
				BackgroundTransparency = 1,
			}):Play()
		end)
		Creator.AddSignal(Element.Frame.MouseButton1Down, function()
			TweenService:Create(Element.Border, TweenInfo.new(0.1, Enum.EasingStyle.Quint), {
				Transparency = 0.04,
			}):Play()
			TweenService:Create(Element.HoverOverlay, TweenInfo.new(0.1, Enum.EasingStyle.Quint), {
				BackgroundTransparency = 0.35,
			}):Play()
		end)
		Creator.AddSignal(Element.Frame.MouseButton1Up, function()
			TweenService:Create(Element.Border, HoverTweenInfo, {
				Transparency = 0.12,
			}):Play()
			TweenService:Create(Element.HoverOverlay, HoverTweenInfo, {
				BackgroundTransparency = 0.55,
			}):Play()
		end)
	end

	return Element
end

Components.Section = function(Title, Parent)
    local Spec = type(Title) == "table" and Title or { Title = Title }
    local Deck = Skin.Id == "Deck"
    local HeaderHeight = Deck and 36 or 23
    local Inset = Deck and 13 or 0
    local Section = { Collapsed = false }
    Section.Root = New("Frame", { Parent = Parent, Name = "Section", Size = UDim2.new(1,0,0,HeaderHeight),
        LayoutOrder = NextLayoutOrder(), BackgroundTransparency = Deck and 0 or 1, ThemeTag = { BackgroundColor3 = "Panel" } })
    Section.Root:SetAttribute("DwacSection", true)
    if Deck then Skin.Round(Section.Root,12) Skin.Stroke(Section.Root,"Border",0.25) end
    local Header = New("TextButton", { Parent = Section.Root, Text = "", Name = "SectionHeader",
        BackgroundTransparency = 1, Position = UDim2.fromOffset(Inset,0), Size = UDim2.new(1,-2*Inset,0,HeaderHeight) })
    Section.TitleLabel = Skin.Text(Header, "", Deck and 13 or 10, Deck and "Text" or "SubText", Enum.FontWeight.SemiBold)
    Section.TitleLabel.Position, Section.TitleLabel.Size = UDim2.fromOffset(Deck and 0 or 7,0), UDim2.new(1,-10,1,0)
    if Deck then
        New("Frame", { Parent = Header, Position = UDim2.new(0,0,1,-5), Size = UDim2.new(1,0,0,1),
            BackgroundTransparency = 0.4, ThemeTag = { BackgroundColor3 = "Border" } })
    end
    Section.Layout = New("UIListLayout", { Padding = UDim.new(0,Deck and 6 or 4), SortOrder = Enum.SortOrder.LayoutOrder })
    Section.Container = New("Frame", { Parent = Section.Root, Name = "SectionBody", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(Inset,HeaderHeight), Size = UDim2.new(1,-2*Inset,0,0) }, { Section.Layout })
    -- A pair of short actions shares a line when each title and icon can fit.
    -- Regular fields and actions with a description keep the full row.
    if Deck then
        local Body = Section.Container
        local Flow = Section.Layout
        Flow.FillDirection = Enum.FillDirection.Horizontal
        Flow.Wraps = true
        local Queued = false
        local Observed = setmetatable({}, { __mode = "k" })
        local function Arrange()
            Queued = false
            if not Body.Parent then return end
            local Rows = {}
            for _, Row in ipairs(Body:GetChildren()) do
                if Row:IsA("GuiObject") and Row.Visible then table.insert(Rows, Row) end
            end
            table.sort(Rows, function(A,B) return A.LayoutOrder < B.LayoutOrder end)
            local Half = math.floor((Body.AbsoluteSize.X - Flow.Padding.Offset) / 2)
            local function Fits(Row)
                if not Row or not Row:GetAttribute("PairAction") then return false end
                if (Row:GetAttribute("SearchDescription") or "") ~= "" then return false end
                local Title = Row:GetAttribute("SearchTitle") or ""
                local Width = TextService:GetTextSize(Title, 13, Enum.Font.GothamMedium, Vector2.new(2000,40)).X
                return Width + 50 <= Half
            end
            local function Width(Row, Paired)
                local Size = Row.Size
                Row.Size = UDim2.new(Paired and 0 or 1, Paired and Half or 0, Size.Y.Scale, Size.Y.Offset)
            end
            local I = 1
            while I <= #Rows do
                local Paired = Fits(Rows[I]) and Fits(Rows[I+1])
                Width(Rows[I], Paired)
                if Paired then Width(Rows[I+1], true) I += 1 end
                I += 1
            end
        end
        local function QueueLayout()
            if Queued then return end
            Queued = true
            task.defer(Arrange)
        end
        AddSignal(Body.ChildAdded, function(Row)
            if Row:IsA("GuiObject") and not Observed[Row] then
                Observed[Row] = true
                AddSignal(Row:GetPropertyChangedSignal("Visible"), QueueLayout)
                AddSignal(Row:GetAttributeChangedSignal("SearchTitle"), QueueLayout)
                AddSignal(Row:GetAttributeChangedSignal("SearchDescription"), QueueLayout)
                AddSignal(Row:GetAttributeChangedSignal("PairAction"), QueueLayout)
            end
            QueueLayout()
        end)
        AddSignal(Body.ChildRemoved, QueueLayout)
        AddSignal(Body:GetPropertyChangedSignal("AbsoluteSize"), QueueLayout)
    end

    function Section:Refresh()
        local Height = self.Layout.AbsoluteContentSize.Y
        self.Container.Size = UDim2.new(1,-2*Inset,0,Height)
        self.Root.Size = UDim2.new(self.Root.Size.X.Scale,self.Root.Size.X.Offset,0,HeaderHeight + (self.Collapsed and 0 or Height + (Deck and 12 or 2)))
    end
    function Section:SetTitle(Value)
        local Name = tostring(Value or "")
        self.TitleLabel.Text = Deck and Name or Name:upper()
        self.Root:SetAttribute("SearchTitle", Name)
    end
    function Section:SetCollapsed(Value)
        self.Collapsed = Value == true
        self.Container.Visible = not self.Collapsed
        self:Refresh()
    end
    AddSignal(Header.Activated, function() Section:SetCollapsed(not Section.Collapsed) end)
    AddSignal(Section.Layout:GetPropertyChangedSignal("AbsoluteContentSize"), function() Section:Refresh() end)
    Section:SetTitle(Spec.Title)
    Section:Refresh()
    return Section
end

Components.Tab = (function()
    local Tabs = { Tabs = {}, Containers = {}, SelectedTab = 0, TabCount = 0, Callback = function() end }
    function Tabs:Init(Window) self.Window = Window return self end
    function Tabs:GetCurrentTab() return self.Tabs[self.SelectedTab] end
    function Tabs:GetCurrentTabPos()
        local Tab = self:GetCurrentTab()
        return Tab and (Tab.Frame.AbsolutePosition.Y - self.Window.TabHolder.AbsolutePosition.Y) or 0
    end
    function Tabs:New(Title, Icon, Parent)
        self.TabCount += 1
        local Index, Window = self.TabCount, self.Window
        local IsDeck = Skin.Id == "Deck"
        local Tab = { Name = Title, Type = "Tab", Selected = false, Sections = {}, Index = Index }
        Tab.Frame = New("TextButton", {
            Parent = Parent, Name = "Tab", Text = "", BackgroundTransparency = 1,
            LayoutOrder = Index, Size = IsDeck and UDim2.fromOffset(130, 36) or UDim2.new(1, -8, 0, 62),
            ThemeTag = { BackgroundColor3 = "Selected" },
        })
        Skin.Round(Tab.Frame, IsDeck and 9 or 6)
        Tab.Outline = Skin.Stroke(Tab.Frame, "Accent", 1)
        local Asset = Library:GetIcon(Icon) or (type(Icon) == "string" and Icon:find("rbxasset") and Icon)
        Tab.Icon = New("ImageLabel", {
            Parent = Tab.Frame, Image = Asset or Library:GetIcon("layers") or "",
            BackgroundTransparency = 1, Size = UDim2.fromOffset(18, 18),
            ThemeTag = { ImageColor3 = "SubText" },
        })
        Tab.TitleLabel = Skin.Text(Tab.Frame, Title, IsDeck and 13 or 10, "SubText")
        Tab.Pip = New("Frame", {
            Parent = Tab.Frame, Size = UDim2.fromOffset(3, 16), Position = UDim2.new(0, 0, 0.5, -8),
            BackgroundTransparency = 1, ThemeTag = { BackgroundColor3 = "Accent" },
        })
        Skin.Round(Tab.Pip, 2)
        function Tab:LayoutNavigation()
            self.Icon.AnchorPoint = Vector2.new(0, 0.5)
            self.Icon.Position = UDim2.new(0, 10, 0.5, 0)
            self.Icon.Size = UDim2.fromOffset(16, 16)
            self.TitleLabel.Position = UDim2.fromOffset(33, 0)
            self.TitleLabel.Size = UDim2.new(1, -40, 1, 0)
            self.TitleLabel.TextSize = 12
            if IsDeck then
                local Width = TextService:GetTextSize(Title, 12, Enum.Font.GothamMedium, Vector2.new(2000, 30)).X
                self.Frame.Size = UDim2.fromOffset(math.ceil(Width) + 46, 36)
            else
                self.Frame.Size = UDim2.new(1, -2, 0, 36)
            end
        end
        function Tab:UpdateTheme()
            local Tag = self.Selected and "Text" or "SubText"
            Creator.AddThemeObject(self.TitleLabel, { TextColor3 = Tag })
            Creator.AddThemeObject(self.Icon, { ImageColor3 = Tag })
            self.Frame.BackgroundTransparency = self.Selected and (IsDeck and 0.1 or 0.40) or 1
            self.Outline.Transparency = self.Selected and IsDeck and 0.65 or 1
            self.Pip.BackgroundTransparency = self.Selected and not IsDeck and 0 or 1
        end
        Tab.ContainerFrame = New("ScrollingFrame", {
            Parent = Window.ContainerHolder, Name = "Page", BackgroundTransparency = 1,
            BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false,
            ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.fromOffset(0, 0), ThemeTag = { ScrollBarImageColor3 = "Border" },
        })
        Tab.Container, Tab.ScrollFrame = Tab.ContainerFrame, Tab.ContainerFrame
        local Pending = false
        function Tab:Relayout()
            if Pending or Library.Unloaded then return end
            Pending = true
            task.defer(function()
                Pending = false
                if not self.Container.Parent then return end
                local Width = math.max(1, self.Container.AbsoluteSize.X - 8)
                local Columns = IsDeck and Width >= 468 and 2 or 1
                local Gap, Y, RowHeight, Column = IsDeck and 9 or 6, 2, 0, 0
                local Blocks = {}
                for _, Child in ipairs(self.Container:GetChildren()) do
                    if Child:IsA("GuiObject") and Child.Visible then Blocks[#Blocks + 1] = Child end
                end
                table.sort(Blocks, function(A, B) return A.LayoutOrder < B.LayoutOrder end)
                for _, Block in ipairs(Blocks) do
                    local IsSection = Block:GetAttribute("DwacSection") == true
                    local Span = (Columns == 1 or not IsSection) and Columns or 1
                    if Column > 0 and Span == Columns then Y += RowHeight + Gap Column, RowHeight = 0, 0 end
                    local BlockWidth = Span == Columns and Width or (Width - Gap) / 2
                    Block.Size = UDim2.new(0, BlockWidth, Block.Size.Y.Scale, Block.Size.Y.Offset)
                    Block.Position = UDim2.fromOffset(Column * ((Width + Gap) / 2), Y)
                    RowHeight = math.max(RowHeight, Block.AbsoluteSize.Y)
                    Column += Span
                    if Column >= Columns then Y += RowHeight + Gap Column, RowHeight = 0, 0 end
                end
                if Column > 0 then Y += RowHeight + Gap end
                self.Container.CanvasSize = UDim2.fromOffset(0, Y + 6)
            end)
        end
        local Observed = setmetatable({}, { __mode = "k" })
        local function Observe(Child)
            if not Child:IsA("GuiObject") then return end
            if Observed[Child] then Tab:Relayout() return end
            Observed[Child] = true
            AddSignal(Child:GetPropertyChangedSignal("AbsoluteSize"), function() Tab:Relayout() end)
            AddSignal(Child:GetPropertyChangedSignal("Visible"), function() Tab:Relayout() end)
            Tab:Relayout()
        end
        AddSignal(Tab.Container.ChildAdded, Observe)
        AddSignal(Tab.Container.ChildRemoved, function() Tab:Relayout() end)
        AddSignal(Tab.Container:GetPropertyChangedSignal("AbsoluteSize"), function() Tab:Relayout() end)
        function Tab:AddSection(SectionTitle)
            local View = Components.Section(SectionTitle, self.Container)
            local Section = {
                Type = "Section", Container = View.Container, ScrollFrame = self.Container,
                Root = View.Root, View = View,
            }
            function Section:SetTitle(Value) View:SetTitle(Value) end
            function Section:SetCollapsed(Value) View:SetCollapsed(Value) end
            self.Sections[#self.Sections + 1] = Section
            setmetatable(Section, Library.Elements)
            self:Relayout()
            return Section
        end
        AddSignal(Tab.Frame.Activated, function() self:SelectTab(Index) end)
        AddSignal(Tab.Frame.MouseEnter, function()
            if not Tab.Selected then Skin.Animate(Tab.Frame, { BackgroundTransparency = 0.5 }) end
        end)
        AddSignal(Tab.Frame.MouseLeave, function()
            if not Tab.Selected then Skin.Animate(Tab.Frame, { BackgroundTransparency = 1 }) end
        end)
        self.Tabs[Index], self.Containers[Index] = Tab, Tab.ContainerFrame
        setmetatable(Tab, Library.Elements)
        Tab:LayoutNavigation()
        Tab:UpdateTheme()
        if self.SelectedTab == 0 then self:SelectTab(Index) end
        return Tab
    end
    function Tabs:SelectTab(Value)
        local Index = type(Value) == "table" and Value.Index or tonumber(Value)
        local Selected = Index and self.Tabs[Index]
        if not Selected then return false end
        Skin.ClosePopovers()
        if self.Window.SearchQuery ~= "" then self.Window.ClearSearch() end
        self.SelectedTab = Index
        for I, Tab in ipairs(self.Tabs) do
            Tab.Selected = I == Index
            if Skin.Tweens[Tab.Frame] then Skin.Tweens[Tab.Frame]:Cancel() end
            Tab.Container.Visible = Tab.Selected
            Tab:UpdateTheme()
        end
        self.Window.TabDisplay.Text = Selected.Name
        
        Selected:Relayout()
        local Page = Selected.Container
        Page.Position = UDim2.fromOffset(0, Library.ReducedMotion and 0 or 6)
        Skin.Animate(Page, { Position = UDim2.fromOffset(0, 0) })
        Library:SafeCallback(self.Callback, Index)
        return true
    end
    return Tabs
end)()

Components.Button = function(Theme, Parent, DialogCheck)
	DialogCheck = DialogCheck or false
	local Button = {}

	Button.Title = New("TextLabel", {
		FontFace = Font.new(Skin.Font),
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AutoLocalize = false,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	Button.HoverFrame = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ThemeTag = {
			BackgroundColor3 = "Hover",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, Glass.Radius.Control),
		}),
	})

	Button.Frame = New("TextButton", {
		Size = UDim2.new(0, 0, 0, 32),
		Parent = Parent,
		BackgroundTransparency = 0,
		ThemeTag = {
			BackgroundColor3 = "DialogButton",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, Glass.Radius.Control),
		}),
		Glass.Rim({ Transparency = 0.28, Tag = "DialogButtonBorder" }),
		Button.HoverFrame,
		Button.Title,
	})

	local Motor, SetTransparency = Creator.SpringMotor(1, Button.HoverFrame, "BackgroundTransparency", DialogCheck)
	Creator.AddSignal(Button.Frame.MouseEnter, function()
		SetTransparency(0.45)
	end)
	Creator.AddSignal(Button.Frame.MouseLeave, function()
		SetTransparency(1)
	end)
	Creator.AddSignal(Button.Frame.MouseButton1Down, function()
		SetTransparency(0.25)
	end)
	Creator.AddSignal(Button.Frame.MouseButton1Up, function()
		SetTransparency(0.45)
	end)

	return Button
end
Components.Dialog = (function()
	local Spring = Flipper.Spring.new
	local Instant = Flipper.Instant.new
	local New = Creator.New

	local Dialog = {
		Window = nil,
	}

	function Dialog:Init(Window)
		Dialog.Window = Window
		return Dialog
	end

	function Dialog:Create()
		local NewDialog = {
			Buttons = 0,
		}

		NewDialog.TintFrame = New("TextButton", {
			Text = "",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			Parent = Dialog.Window.Root,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Glass.Radius.Window),
			}),
		})

		local TintMotor, TintTransparency = Creator.SpringMotor(1, NewDialog.TintFrame, "BackgroundTransparency", true)

		NewDialog.ButtonHolder = New("Frame", {
			Size = UDim2.new(1, -40, 1, -40),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 10),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		NewDialog.ButtonHolderFrame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 70),
			Position = UDim2.new(0, 0, 1, -70),
			BackgroundTransparency = 0.15,
			ThemeTag = {
				BackgroundColor3 = "DialogHolder",
			},
		}, {
			New("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundTransparency = 0.35,
				ThemeTag = {
					BackgroundColor3 = "DialogHolderLine",
				},
			}),
			NewDialog.ButtonHolder,
		})

		NewDialog.Title = New("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.SemiBold,
				Enum.FontStyle.Normal
			),
			Text = "Dialog",
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 22,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, 22),
			Position = UDim2.fromOffset(20, 25),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			AutoLocalize = false,
			ThemeTag = {
				TextColor3 = "Text",
			},
		})

		NewDialog.Scale = New("UIScale", {
			Scale = 1,
		})

		local ScaleMotor, Scale = Creator.SpringMotor(1.1, NewDialog.Scale, "Scale")


		NewDialog.Root = New("CanvasGroup", {
			Size = UDim2.fromOffset(300, 165),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			GroupTransparency = 1,
			BackgroundTransparency = 0,
			ZIndex = 2,
			Parent = NewDialog.TintFrame,
			ThemeTag = {
				BackgroundColor3 = "Dialog",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Glass.Radius.Card),
			}),
			Glass.Rim({ Transparency = 0.28, Tag = "DialogBorder", Mode = Enum.ApplyStrokeMode.Contextual }),
			NewDialog.Scale,
			NewDialog.Title,
			NewDialog.ButtonHolderFrame,
		})


		local RootMotor, RootTransparency = Creator.SpringMotor(1, NewDialog.Root, "GroupTransparency")

		function NewDialog:Open()
			Library.DialogOpen = true
			NewDialog.Scale.Scale = 1.1
			TintTransparency(0.42)
			RootTransparency(0)
			Scale(1)
		end

		function NewDialog:Close()
            if self.Closed or Library.Unloaded then return end
            self.Closed = true
			Library.DialogOpen = false
			TintTransparency(1)
			RootTransparency(1)
			Scale(1.1)
			-- Bo vien sang truoc khi mo dan: UIStroke KHONG mo theo
			-- GroupTransparency cua CanvasGroup (no ve o ngoai bien texture),
			-- nen neu de lai se thay mot khung sang lo lung trong 0.15s.
			-- Dung FindFirstChildOfClass thay vi `.UIStroke`: ban cu nem loi
			-- "index nil with Destroy" neu Close bi goi HAI LAN (vd nguoi dung
			-- bam nut trong luc dialog dang dong).
			local Stroke = NewDialog.Root:FindFirstChildOfClass("UIStroke")
			if Stroke then
				Stroke:Destroy()
			end
			task.wait(0.15)
			NewDialog.TintFrame:Destroy()
		end

		function NewDialog:Button(Title, Callback)
			NewDialog.Buttons = NewDialog.Buttons + 1
			Title = Title or "Button"
			Callback = Callback or function() end

			local Button = Components.Button("", NewDialog.ButtonHolder, true)
			Button.Title.Text = Title

			for _, Btn in next, NewDialog.ButtonHolder:GetChildren() do
				if Btn:IsA("TextButton") then
					Btn.Size =
						UDim2.new(1 / NewDialog.Buttons, -(((NewDialog.Buttons - 1) * 10) / NewDialog.Buttons), 0, 32)
				end
			end

			Creator.AddSignal(Button.Frame.MouseButton1Click, function()
				Library:SafeCallback(Callback)
				pcall(function()
					NewDialog:Close()
				end)
			end)

			return Button
		end

		return NewDialog
	end

	return Dialog
end)()
Components.Notification = (function()
	local Spring = Flipper.Spring.new
	local Instant = Flipper.Instant.new
	local New = Creator.New

	local Notification = {}

	function Notification:Init(GUI)
		Notification.Holder = New("Frame", {
			Position = UDim2.new(1, -30, 1, -30),
			Size = UDim2.new(0, 310, 1, -30),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			Parent = GUI,
		}, {
			New("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				Padding = UDim.new(0, 20),
			}),
		})
	end

	function Notification:New(Config)
		Config.Title = Config.Title or "Title"
		Config.Content = Config.Content or "Content"
		Config.SubContent = Config.SubContent or ""
		Config.Duration = Config.Duration or nil
		Config.Buttons = Config.Buttons or {}
		local NewNotification = {
			Closed = false,
		}


		NewNotification.Title = New("TextLabel", {
			Position = UDim2.new(0, 14, 0, 17),
			Text = Config.Title,
			RichText = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0,
			FontFace = Font.new(Skin.Font),
			TextSize = 13,
			TextXAlignment = "Left",
			TextYAlignment = "Center",
			Size = UDim2.new(1, -12, 0, 12),
			TextWrapped = true,
			BackgroundTransparency = 1,
			AutoLocalize = false,
			ThemeTag = {
				TextColor3 = "Text",
			},
		})

		NewNotification.ContentLabel = New("TextLabel", {
			FontFace = Font.new(Skin.Font),
			Text = Config.Content,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			TextWrapped = true,
			AutoLocalize = false,
			ThemeTag = {
				TextColor3 = "Text",
			},
		})

		NewNotification.SubContentLabel = New("TextLabel", {
			FontFace = Font.new(Skin.Font),
			Text = Config.SubContent,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			TextWrapped = true,
			AutoLocalize = false,
			ThemeTag = {
				TextColor3 = "SubText",
			},
		})

		NewNotification.LabelHolder = New("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(14, 40),
			Size = UDim2.new(1, -28, 0, 0),
		}, {
			New("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 3),
			}),
			NewNotification.ContentLabel,
			NewNotification.SubContentLabel,
		})

		NewNotification.CloseButton = New("TextButton", {
			Text = "",
			Position = UDim2.new(1, -14, 0, 13),
			Size = UDim2.fromOffset(20, 20),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
		}, {
			New("ImageLabel", {
				-- `Components.Close` KHONG ton tai (asset nam trong
				-- Components.Assets) -> Image la nil, va vi Creator.New duyet
				-- bang `next` nen key nil bi bo qua im lang: nut dong cua
				-- notification khong co dau X, chi con vung bam trong suot.
				Image = Components.Assets.Close,
				Size = UDim2.fromOffset(16, 16),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ThemeTag = {
					ImageColor3 = "Text",
				},
			}),
		})


		NewNotification.AccentBar = New("Frame", {
		    Size = UDim2.new(0, 3, 1, -24),
		    Position = UDim2.fromOffset(0, 12),
		    BackgroundTransparency = 0,
		    BorderSizePixel = 0,
		    ZIndex = 3,
		    ThemeTag = { BackgroundColor3 = "Accent" },
		}, {
		    New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})

		NewNotification.Root = New("Frame", {
		    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		    BackgroundTransparency = 0.04,
		    Size = UDim2.new(1, 0, 1, 0),
		    Position = UDim2.fromScale(1, 0),
		    ZIndex = 2,
		    ThemeTag = { BackgroundColor3 = "DarkGlassMain" },
		}, {
		    New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Card) }),
		    New("UIGradient", {
		        Rotation = 115,
		        ThemeTag = { Color = "DarkGlassGradient" },
		    }),
		    Glass.Rim({ Transparency = 0.22, Mode = Enum.ApplyStrokeMode.Contextual }),
		    NewNotification.AccentBar,
		    NewNotification.Title,
		    NewNotification.CloseButton,
		    NewNotification.LabelHolder,
		})

		if Config.Content == "" then
			NewNotification.ContentLabel.Visible = false
		end

		if Config.SubContent == "" then
			NewNotification.SubContentLabel.Visible = false
		end

		NewNotification.Holder = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 200),
			Parent = Notification.Holder,
		}, {
			NewNotification.Root,
		})

		local RootMotor = Flipper.GroupMotor.new({
			Scale = 1,
			Offset = 60,
		})

		Creator.Motors[RootMotor] = true
        RootMotor:onStep(function(Values)
			NewNotification.Root.Position = UDim2.new(Values.Scale, Values.Offset, 0, 0)
		end)

		Creator.AddSignal(NewNotification.CloseButton.MouseButton1Click, function()
			NewNotification:Close()
		end)

		function NewNotification:Open()
			local ContentSize = NewNotification.LabelHolder.AbsoluteSize.Y
			NewNotification.Holder.Size = UDim2.new(1, 0, 0, 58 + ContentSize)

			RootMotor:setGoal({
				Scale = Spring(0, { frequency = 5 }),
				Offset = Spring(0, { frequency = 5 }),
			})
		end

		function NewNotification:Close()
            if Library.Unloaded then self.Closed = true return end
			if not NewNotification.Closed then
				NewNotification.Closed = true
				task.spawn(function()
					RootMotor:setGoal({
						Scale = Spring(1, { frequency = 5 }),
						Offset = Spring(60, { frequency = 5 }),
					})
					task.wait(0.4)
					NewNotification.Holder:Destroy()
				end)
			end
		end

		NewNotification:Open()
		if Config.Duration then
			task.delay(Config.Duration, function()
				NewNotification:Close()
			end)
		end
		return NewNotification
	end

	return Notification
end)()
Components.Textbox = function(Parent, AlternateInputStyle)
	AlternateInputStyle = AlternateInputStyle or false
	local Textbox = {}

	Textbox.Input = New("TextBox", {
		FontFace = Font.new(Skin.Font),
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(10, 0),
		ThemeTag = {
			TextColor3 = "Text",
			PlaceholderColor3 = "SubText",
		},
	})

	Textbox.Container = New("Frame", {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.new(0, 6, 0, 0),
		Size = UDim2.new(1, -12, 1, 0),
	}, {
		Textbox.Input,
	})

	Textbox.Indicator = New("Frame", {
		Size = UDim2.new(1, -4, 0, 1),
		Position = UDim2.new(0, 2, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = AlternateInputStyle and 0.5 or 0,
		ThemeTag = {
			BackgroundColor3 = AlternateInputStyle and "InputIndicator" or "DialogInputLine",
		},
	})

	Textbox.Frame = New("Frame", {
		Size = UDim2.new(0, 0, 0, 30),
		BackgroundTransparency = AlternateInputStyle and 0.10 or 0.10,
		Parent = Parent,
		ThemeTag = {
			BackgroundColor3 = AlternateInputStyle and "Input" or "DialogInput",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, Glass.Radius.Control),
		}),
		Glass.Rim({
			Transparency = AlternateInputStyle and 0.32 or 0.35,
			Tag = AlternateInputStyle and "InElementBorder" or "DialogButtonBorder",
		}),
		Textbox.Indicator,
		Textbox.Container,
	})

	local function Update()
		local PADDING = 2
		local Reveal = Textbox.Container.AbsoluteSize.X

		if not Textbox.Input:IsFocused() or Textbox.Input.TextBounds.X <= Reveal - 2 * PADDING then
			Textbox.Input.Position = UDim2.new(0, PADDING, 0, 0)
		else
			local Cursor = Textbox.Input.CursorPosition
			if Cursor ~= -1 then
				local subtext = string.sub(Textbox.Input.Text, 1, Cursor - 1)
				local width = TextService:GetTextSize(
					subtext,
					Textbox.Input.TextSize,
					Textbox.Input.Font,
					Vector2.new(math.huge, math.huge)
				).X

				local CurrentCursorPos = Textbox.Input.Position.X.Offset + width
				if CurrentCursorPos < PADDING then
					Textbox.Input.Position = UDim2.fromOffset(PADDING - width, 0)
				elseif CurrentCursorPos > Reveal - PADDING - 1 then
					Textbox.Input.Position = UDim2.fromOffset(Reveal - width - PADDING - 1, 0)
				end
			end
		end
	end

	task.spawn(Update)

	Creator.AddSignal(Textbox.Input:GetPropertyChangedSignal("Text"), Update)
	Creator.AddSignal(Textbox.Input:GetPropertyChangedSignal("CursorPosition"), Update)

	Creator.AddSignal(Textbox.Input.Focused, function()
		Update()
		Textbox.Indicator.Size = UDim2.new(1, -2, 0, 2)
		Textbox.Indicator.Position = UDim2.new(0, 1, 1, 0)
		Textbox.Indicator.BackgroundTransparency = 0
		Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = AlternateInputStyle and "InputFocused" or "DialogHolder" })
		Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = "InputIndicatorFocus" })
	end)

	Creator.AddSignal(Textbox.Input.FocusLost, function()
		Update()
		Textbox.Indicator.Size = UDim2.new(1, -4, 0, 1)
		Textbox.Indicator.Position = UDim2.new(0, 2, 1, 0)
		Textbox.Indicator.BackgroundTransparency = 0.5
		Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = AlternateInputStyle and "Input" or "DialogInput" })
		Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = AlternateInputStyle and "InputIndicator" or "DialogInputLine" })
	end)

	return Textbox
end
Components.Window = function(Config)
    local IsDeck = Skin.Id == "Deck"
    local Window = { Minimized = false, Maximized = false, NavigationExpanded = false, SearchQuery = "" }
    local Viewport = game:GetService("Workspace").CurrentCamera.ViewportSize
    local Size = Config.Size or UDim2.fromOffset(Skin.Width, Skin.Height)
    local Requested = Vector2.new(Size.X.Offset + Size.X.Scale * Viewport.X, Size.Y.Offset + Size.Y.Scale * Viewport.Y)
    local function Fit(Value)
        local View = game:GetService("Workspace").CurrentCamera.ViewportSize
        return Vector2.new(math.clamp(Value.X, math.min(380, View.X - 20), View.X - 20),
            math.clamp(Value.Y, math.min(340, View.Y - 20), View.Y - 20))
    end
    local Initial = Fit(Requested)
    Window.Size = UDim2.fromOffset(Initial.X, Initial.Y)
    Window.Root = New("Frame", {
        Parent = Config.Parent, Name = "Dwac" .. Skin.Id, Size = Window.Size,
        Position = UDim2.fromOffset(Viewport.X / 2, Viewport.Y / 2), AnchorPoint = Vector2.new(0.5, 0.5),
        ClipsDescendants = true, BackgroundTransparency = 0,
        ThemeTag = { BackgroundColor3 = "Main" },
    })
    Skin.Round(Window.Root, IsDeck and 16 or 11)
    Skin.Stroke(Window.Root, "Border", IsDeck and 0.05 or 0.55)
    Window.Scale = New("UIScale", { Parent = Window.Root })
    Window.TabWidth = tonumber(Config.TabWidth) or 148
    local Surface = New("Frame", {
        Name = "NavigationSurface", Parent = Window.Root, ThemeTag = { BackgroundColor3 = "Panel" },
    })
    Skin.Round(Surface, IsDeck and 11 or 9)
    if IsDeck then Skin.Stroke(Surface, "Border", 0.25) end
    local Head = New("Frame", { Parent = Window.Root, Name = "Header", BackgroundTransparency = 1 })
    local DragHandle = New("Frame", { Parent = Head, Name = "DragHandle", Active = true,
        BackgroundTransparency = 1, Size = UDim2.new(1, -94, 1, 0) })
    Window.Logo = New("ImageLabel", {
        Parent = Head, Name = "DwacLogo", Image = "rbxassetid://115743955187199",
        Position = UDim2.fromOffset(IsDeck and 18 or 16, IsDeck and 15 or 13),
        Size = UDim2.fromOffset(IsDeck and 22 or 30, IsDeck and 22 or 30),
        BackgroundTransparency = 1, ImageColor3 = Color3.new(1,1,1), ImageTransparency = 0, ScaleType = Enum.ScaleType.Fit,
    })
    local Brand = Skin.Text(Head, Config.Title, 14, "Text", Enum.FontWeight.Bold)
    local Subtitle = Skin.Text(Head, Config.SubTitle or "", 11, "SubText")
    local function Line(Parent)
        return New("Frame", { Parent = Parent, BackgroundTransparency = IsDeck and 0.28 or 0.55,
            ThemeTag = { BackgroundColor3 = "Border" } })
    end
    local HeadLine = Line(Head)
    HeadLine.Visible = not IsDeck
    local SearchEnabled = Config.SearchBar == true
    local SearchOpen = false
    Window.ContainerHolder = New("Frame", { Name = "Content", Parent = Window.Root, BackgroundTransparency = 1, ClipsDescendants = true })
    Window.ContainerCanvas = Window.ContainerHolder
    Window.TabDisplay = Skin.Text(Window.Root, "", 15, "Text", Enum.FontWeight.SemiBold)
    Window.TabDisplay.Visible = not IsDeck
    local Empty = Skin.Text(Window.ContainerHolder, "No matching controls", 13, "SubText")
    Empty.Size = UDim2.fromScale(1, 1)
    Empty.TextXAlignment = Enum.TextXAlignment.Center
    Empty.ZIndex, Empty.Visible = 8, false
local SearchIcon = New("ImageLabel", {
			Image       = "rbxassetid://10734943674",
			Size        = UDim2.fromOffset(14, 14),
			AnchorPoint = Vector2.new(0, 0.5),
			Position    = UDim2.new(0, 9, 0.5, 0),
			BackgroundTransparency = 1,
			ThemeTag    = { ImageColor3 = "SubText" },
		})

		local SearchInput = New("TextBox", {
			FontFace         = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text             = "",
			PlaceholderText  = "Search...",
			PlaceholderColor3 = Color3.fromRGB(211, 224, 215),
			TextColor3       = Color3.fromRGB(255, 255, 255),
			TextSize         = 12,
			TextXAlignment   = Enum.TextXAlignment.Left,
			TextYAlignment   = Enum.TextYAlignment.Center,
			BackgroundTransparency = 1,
			Size             = UDim2.new(1, -36, 1, 0),
			Position         = UDim2.new(0, 30, 0, 0),
			ClearTextOnFocus = false,
			TextTruncate     = Enum.TextTruncate.AtEnd,
			AutoLocalize     = false,
			ThemeTag         = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
		})

		local SearchStroke = New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Transparency    = 0.45,
			Color           = Color3.fromRGB(255, 255, 255),
			ThemeTag        = { Color = "InElementBorder" },
		})

		local SearchBox = New("Frame", {
			Size     = UDim2.fromOffset(184, 30),
			Position = UDim2.new(0, 14, 0, 56),
			BackgroundTransparency = 0.10,
			Visible  = SearchEnabled,
			ZIndex   = 2,
			ThemeTag = { BackgroundColor3 = "Input" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Control) }),
			SearchStroke,
			SearchIcon,
			SearchInput,
		})

		-- focus effect: sang stroke khi dang go
		Creator.AddSignal(SearchInput.Focused, function()
			TweenService:Create(SearchStroke,
				TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Transparency = 0.05 }
			):Play()
		end)
		Creator.AddSignal(SearchInput.FocusLost, function()
			TweenService:Create(SearchStroke,
				TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Transparency = 0.35 }
			):Play()
		end)

		-- ── Search: gom ket qua tu TAT CA cac tab vao 1 khung ──
		local SearchLayout = New("UIListLayout", {
			Padding   = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		local SearchResults = New("ScrollingFrame", {
            Name = "SearchResults",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 5,
			BottomImage = "rbxassetid://6889812791",
			MidImage = "rbxassetid://6889812721",
			TopImage = "rbxassetid://6276641225",
			ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
			ScrollBarImageTransparency = 0.75,
			ScrollBarThickness = 3,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromScale(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ThemeTag = { ScrollBarImageColor3 = "SubText" },
		}, {
			SearchLayout,
			New("UIPadding", {
				PaddingRight  = UDim.new(0, 10),
				PaddingLeft   = UDim.new(0, 1),
				PaddingTop    = UDim.new(0, 1),
				PaddingBottom = UDim.new(0, 1),
			}),
		})

		Creator.AddSignal(SearchLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
			SearchResults.CanvasSize = UDim2.new(0, 0, 0, SearchLayout.AbsoluteContentSize.Y + 2)
		end)

		-- Danh sach element dang bi "muon" sang khung ket qua
		local MovedElements = {}

		local function ElementMatches(frame, q)
			for _, d in ipairs(frame:GetDescendants()) do
				if d:IsA("TextLabel") and d.Text ~= "" and d.Text:lower():find(q, 1, true) then
					return true
				end
			end
			return false
		end

		-- Tra cac element ve dung tab/section cu.
		-- Dung ElementHomes (ghi luc tao) thay vi parent tam thoi -> khong bao gio
		-- bi xao tron du search nhieu lan hay doi tab giua chung.
		local function RestoreElements()
			local Moved = MovedElements
			MovedElements = {}

			for _, Element in ipairs(Moved) do
				if Element and Element.Parent then
					RestoreHome(Element)
				end
			end

			-- quet them: bat ky element nao con sot lai trong khung ket qua
			for _, Child in ipairs(SearchResults:GetChildren()) do
				if Child:IsA("TextButton") then
					RestoreHome(Child)
				end
			end
		end

		-- tim element khop trong container (ke ca trong Section) va don vao SearchResults
		local function CollectMatches(container, q, order)
			local children = container:GetChildren()
            local ordered = {}
            for _, object in ipairs(children) do
                if object:IsA("GuiObject") then table.insert(ordered, object) end
            end
            table.sort(ordered, function(a,b) return a.LayoutOrder < b.LayoutOrder end)
            for _, child in ipairs(ordered) do
				if child:IsA("TextButton") and child:GetAttribute("DwacControl") then
					if child.Visible and ElementMatches(child, q) then
						-- dam bao co "nha" de tra ve (element tao truoc ban va nay)
						if not ElementHomes[child] then
							RememberHome(child, child.Parent, child.LayoutOrder)
						end

						table.insert(MovedElements, child)
						child.LayoutOrder = order.n
						order.n = order.n + 1
						child.Size = UDim2.new(1, 0, child.Size.Y.Scale, child.Size.Y.Offset)
                        child.Parent = SearchResults
					end
				elseif child:IsA("Frame") then
					CollectMatches(child, q, order)
				end
			end
		end

		-- dung de xoa search khi nguoi dung bam sang tab khac
		Window.ClearSearch = function()
			if SearchInput.Text ~= "" then
				SearchInput.Text = "" -- kich hoat handler ben duoi -> tu restore
			else
				RestoreElements()
				SearchResults.Visible = false
                Empty.Visible = false
			end
		end

		Creator.AddSignal(SearchInput:GetPropertyChangedSignal("Text"), function()
			local q = SearchInput.Text:lower()
            Window.SearchQuery = q
            Skin.ClosePopovers()
            SearchResults.CanvasPosition = Vector2.new(0, 0)

			-- luon tra element ve cho cu truoc khi loc lai
			RestoreElements()

			if q == "" then
				SearchResults.Visible = false
                Empty.Visible = false
				-- hien lai tat ca nut tab + container cua tab dang chon
				for _, Tab in next, Components.Tab.Tabs do
					if Tab.Frame then Tab.Frame.Visible = true end
				end
				for _, Container in next, Components.Tab.Containers do
					Container.Visible = false
				end
				local Sel = Components.Tab.Containers[Components.Tab.SelectedTab]
				if Sel then Sel.Visible = true end
				return
			end

			-- parent lazy vi ContainerCanvas duoc tao sau doan code nay
			if not SearchResults.Parent and Window.ContainerCanvas then
				SearchResults.Parent = Window.ContainerCanvas
			end

			-- an het container cac tab, chi hien khung ket qua
			for _, Container in next, Components.Tab.Containers do
				Container.Visible = false
			end

			-- gom element khop tu TAT CA cac tab
			local order = { n = 1 }
			for _, Tab in next, Components.Tab.Tabs do
				local before = #MovedElements
				if Tab.ContainerFrame then
					CollectMatches(Tab.ContainerFrame, q, order)
				end
				local hasMatch = #MovedElements > before
				local nameMatch = Tab.Name
					and tostring(Tab.Name):lower():find(q, 1, true) ~= nil
				if Tab.Frame then
					Tab.Frame.Visible = hasMatch or nameMatch or false
				end
			end

			SearchResults.Visible = true
            Empty.Visible = #MovedElements == 0
		end)

    SearchBox.Parent = Head
    Window.SearchBox, Window.SearchResults = SearchInput, SearchResults
    local SearchAction = Skin.Button(Head, "search", "Search controls", function()
        SearchOpen = not SearchOpen
        if not SearchOpen then Window.ClearSearch() end
        Window:Relayout()
        if SearchOpen then SearchInput:CaptureFocus() end
    end)
    local SettingsAction = Skin.Button(Head, "settings", "Choose theme", function()
        local Buttons = {}
        for _, Name in ipairs(Library.Themes) do
            table.insert(Buttons, { Title = Name, Callback = function() Library:SetTheme(Name, true) end })
        end
        Window:Dialog({ Title = "Color theme", Content = "Choose a palette.", Buttons = Buttons })
    end)
    local Divider = Line(Head)
    local Min = Skin.Button(Head, "minus", "Minimize", function() Window:Minimize() end)
    local Max = Skin.Button(Head, "maximize", "Maximize", function() Window:Maximize() end)
    local Close = Skin.Button(Head, "x", "Close", function()
        Window:Dialog({ Title = "Close interface?", Content = Config.Title, Buttons = {
            { Title = "Cancel" }, { Title = "Close", Callback = function() Library:Destroy() end },
        } })
    end)
    Window.TabHolder = New("ScrollingFrame", {
        Parent = Surface, Name = "Tabs", BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollingDirection = IsDeck and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y,
        AutomaticCanvasSize = IsDeck and Enum.AutomaticSize.X or Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0,0), ScrollBarThickness = IsDeck and 2 or 0,
        ThemeTag = { ScrollBarImageColor3 = "Border" },
    }, { New("UIListLayout", {
        FillDirection = IsDeck and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
        Padding = UDim.new(0, IsDeck and 4 or 5), SortOrder = Enum.SortOrder.LayoutOrder,
    }) })
    local MenuLabel = Skin.Text(Surface, "MENU", 10, "SubText", Enum.FontWeight.SemiBold)
    MenuLabel.Visible = not IsDeck
    local Footer = New("Frame", { Parent = Window.Root, Name = "Account",
        BackgroundTransparency = IsDeck and 1 or 0.55, ThemeTag = { BackgroundColor3 = "Card" } })
    Skin.Round(Footer, 8)
    local FootLine = Line(Window.Root)
    FootLine.Visible = IsDeck
    local Pfp = New("ImageLabel", { Parent = Footer, Name = "Avatar", BackgroundTransparency = 1,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150" })
    Skin.Round(Pfp, 20)
    local Account = Skin.Text(Footer, LocalPlayer.DisplayName or LocalPlayer.Name or "", 11, "Text", Enum.FontWeight.SemiBold)
    local Username = Skin.Text(Footer, "@" .. (LocalPlayer.Name or ""), 10, "SubText")
    Username.Visible = not IsDeck
    local BindBadge = New("Frame", { Parent = Footer, Name = "Shortcut", Visible = IsDeck, ThemeTag = { BackgroundColor3 = "Panel" } })
    Skin.Round(BindBadge, 6)
    Skin.Stroke(BindBadge, "Border", 0.25)
    local Bind = Skin.Text(BindBadge, "", 10, "SubText")
    Bind.Size, Bind.TextXAlignment = UDim2.fromScale(1,1), Enum.TextXAlignment.Center
    function Window:UpdateBind()
        local Value = Library.MinimizeKeybind and Library.MinimizeKeybind.Value or Library.MinimizeKey.Name
        Bind.Text = Value:gsub("Control"," Ctrl"):gsub("Shift"," Shift")
    end
    local TabModule = Components.Tab:Init(Window)
    function Window:SetControlVisible(Object, Value)
        Object.Visible = Value
        if self.SearchQuery ~= "" then
            local Query = SearchInput.Text
            Window.ClearSearch()
            SearchInput.Text = Query
        end
    end
    function Window:SetSearchBar(Value)
        SearchEnabled = Value == true
        if not SearchEnabled then Window.ClearSearch() SearchOpen = false end
        Window:Relayout()
    end

    function Window:Relayout()
        local W = self.Root.Size.X.Offset
        Head.Size = UDim2.new(1, 0, 0, IsDeck and 50 or 56)
        HeadLine.Size, HeadLine.Position = UDim2.new(1, -24, 0, 1), UDim2.new(0, 12, 1, -1)
        Min.Size, Max.Size, Close.Size = UDim2.fromOffset(28,28), UDim2.fromOffset(28,28), UDim2.fromOffset(28,28)
        local Y = IsDeck and 11 or 14
        Close.Position = UDim2.new(1,-36,0,Y)
        Min.Position = UDim2.new(1,IsDeck and -98 or -74,0,Y)
        Max.Position, Max.Visible = UDim2.new(1,-67,0,Y), IsDeck
        Divider.Visible, SettingsAction.Visible = IsDeck, IsDeck
        SearchAction.Visible = IsDeck and SearchEnabled
        SearchBox.Visible = SearchEnabled and (not IsDeck or SearchOpen)
        if IsDeck then
            local TextWidth = TextService:GetTextSize(Brand.Text, 14, Enum.Font.GothamBold, Vector2.new(1600,32)).X + 4
            local BrandWidth = math.min(TextWidth, math.max(70, W - (SearchOpen and 345 or 235)))
            Brand.Position, Brand.Size = UDim2.fromOffset(51,0), UDim2.fromOffset(BrandWidth,50)
            Subtitle.Position, Subtitle.Size = UDim2.fromOffset(54 + BrandWidth,0), UDim2.fromOffset(math.max(0,W - BrandWidth - 250),50)
            Subtitle.Visible = not SearchOpen
            SearchAction.Position, SettingsAction.Position = UDim2.new(1,-168,0,Y), UDim2.new(1,-135,0,Y)
            Divider.Size, Divider.Position = UDim2.fromOffset(1,18), UDim2.new(1,-104,0,17)
            local SW = math.clamp(W - BrandWidth - 229, 55, 195)
            SearchBox.Size, SearchBox.Position = UDim2.fromOffset(SW,30), UDim2.new(1,-SW-171,0,10)
            Surface.Position, Surface.Size = UDim2.fromOffset(15,52), UDim2.new(1,-30,0,49)
            self.TabHolder.Position, self.TabHolder.Size = UDim2.fromOffset(5,6), UDim2.new(1,-10,0,42)
            self.ContainerHolder.Position, self.ContainerHolder.Size = UDim2.fromOffset(15,106), UDim2.new(1,-23,1,-143)
            Footer.Position, Footer.Size = UDim2.new(0,15,1,-32), UDim2.new(1,-30,0,30)
            FootLine.Position, FootLine.Size = UDim2.new(0,1,1,-34), UDim2.new(1,-2,0,1)
            Pfp.Position, Pfp.Size = UDim2.fromOffset(1,5), UDim2.fromOffset(20,20)
            Account.Position, Account.Size = UDim2.fromOffset(28,0), UDim2.new(1,-126,1,0)
            BindBadge.Position, BindBadge.Size = UDim2.new(1,-79,0,4), UDim2.fromOffset(79,22)
        else
            local Rail = math.clamp(Window.TabWidth, 120, math.min(184, math.floor(W*0.34)))
            Surface.Position, Surface.Size = UDim2.fromOffset(1,1), UDim2.new(0,Rail,1,-2)
            Brand.Position, Brand.Size = UDim2.fromOffset(59,11), UDim2.new(0,math.max(66,Rail-62),0,19)
            Subtitle.Position, Subtitle.Size = UDim2.fromOffset(60,30), UDim2.fromOffset(math.max(65,Rail-60),16)
            local SW = math.clamp(W-Rail-107,68,185)
            SearchBox.Size, SearchBox.Position = UDim2.fromOffset(SW,30), UDim2.new(1,-SW-100,0,13)
            MenuLabel.Position, MenuLabel.Size = UDim2.fromOffset(22,64), UDim2.new(1,-30,0,19)
            self.TabHolder.Position, self.TabHolder.Size = UDim2.fromOffset(9,91), UDim2.new(1,-16,1,-154)
            self.TabDisplay.Position, self.TabDisplay.Size = UDim2.fromOffset(Rail+12,65), UDim2.new(1,-Rail-25,0,25)
            self.ContainerHolder.Position, self.ContainerHolder.Size = UDim2.fromOffset(Rail+10,94), UDim2.new(1,-Rail-20,1,-105)
            Footer.Position, Footer.Size = UDim2.new(0,10,1,-56), UDim2.fromOffset(Rail-20,45)
            Pfp.Position, Pfp.Size = UDim2.fromOffset(8,8), UDim2.fromOffset(28,28)
            Account.Position, Account.Size = UDim2.fromOffset(43,6), UDim2.new(1,-48,0,17)
            Username.Position, Username.Size = UDim2.fromOffset(43,23), UDim2.new(1,-48,0,15)
        end
        self:UpdateBind()
        for _, Tab in ipairs(TabModule.Tabs) do Tab:LayoutNavigation() Tab:Relayout() end
    end
    function Window:SetNavigationExpanded(Value)
        Window.TabWidth = Value and 174 or 130
        self:Relayout()
    end

    function Window:SetSize(Value)
        local View = game:GetService("Workspace").CurrentCamera.ViewportSize
        local Fitted = Fit(Vector2.new(Value.X.Offset + Value.X.Scale * View.X, Value.Y.Offset + Value.Y.Scale * View.Y))
        self.Size = UDim2.fromOffset(Fitted.X, Fitted.Y)
        self.Root.Size = self.Size
        self:Relayout()
    end
    function Window:Maximize()
        self.Maximized = not self.Maximized
        if self.Maximized then
            self.RestoreSize = self.Size
            local View = game:GetService("Workspace").CurrentCamera.ViewportSize
            self:SetSize(UDim2.fromOffset(View.X - 40, View.Y - 40))
            self.Root.Position = UDim2.fromOffset(View.X / 2, View.Y / 2)
        else self:SetSize(self.RestoreSize or UDim2.fromOffset(Skin.Width, Skin.Height)) end
    end
    function Window:Minimize(Value)
        Skin.ClosePopovers()
        if type(Value) == "boolean" then self.Minimized = Value else self.Minimized = not self.Minimized end
        self.Root.Visible = not self.Minimized
        if Library.MinimizerGUI and Library.MinimizerGUI.Parent then Library.MinimizerGUI.Enabled = self.Minimized end
        if not self.Minimized then
            Skin.Animate(self.Scale, { Scale = 1 })
        end
    end
    Window.ToggleInterface = Window.Minimize
    function Window:Destroy() Library:Destroy() end
    function Window:AddTab(Value)
        local Tab = TabModule:New(Value.Title or "Untitled", Value.Icon, self.TabHolder)
        
        return Tab
    end
    function Window:GetCurrentTab() return TabModule:GetCurrentTab() end
    function Window:SelectTab(Index) return TabModule:SelectTab(Index) end
    function Window:TabChanged(Callback) TabModule.Callback = Callback end
    local DialogModule = Components.Dialog:Init(Window)
    function Window:Dialog(Value)
        Skin.ClosePopovers()
        local Dialog = DialogModule:Create()
        Dialog.TintFrame.ZIndex = 50
        Dialog.Root.ZIndex = 51
        Dialog.Title.Text = Value.Title or "Dwac Hub"
        Dialog.Root.Size = UDim2.fromOffset(math.min(380, self.Root.Size.X.Offset - 24), 210)
        local Content = Skin.Text(Dialog.Root, Value.Content or "", 14, "SubText")
        Content.Position, Content.Size = UDim2.fromOffset(20, 60), UDim2.new(1, -40, 1, -122)
        Content.TextWrapped, Content.TextTruncate, Content.TextYAlignment = true, Enum.TextTruncate.None, Enum.TextYAlignment.Top
        for _, Button in ipairs(Value.Buttons or { { Title = "OK" } }) do Dialog:Button(Button.Title, Button.Callback) end
        Dialog:Open()
        return Dialog
    end
    function Window:UpdateTheme()

        for _, Tab in ipairs(TabModule.Tabs) do Tab:UpdateTheme() end
    end
    Window.DarkGlassSurface = { Frame = Window.Root, Sidebar = Surface }

    Skin.Drag(DragHandle, Window)
    local Resize = New("TextButton", {
        Parent = Window.Root, Name = "ResizeHandle", Text = "", BackgroundTransparency = 1,
        Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -22, 1, -22), ZIndex = 20,
    })
    local Grip = Skin.Text(Resize, "◢", 14, "SubText")
    Grip.Size, Grip.TextXAlignment, Grip.TextTransparency = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, 0.35
    local ResizeInput, ResizeStart, ResizeSize
    AddSignal(Resize.InputBegan, function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            ResizeInput, ResizeStart, ResizeSize = Input, Input.Position, Window.Root.Size
            Skin.ClosePopovers()
        end
    end)
    AddSignal(UserInputService.InputChanged, function(Input)
        if not ResizeInput then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input ~= ResizeInput then return end
        local Delta = Input.Position - ResizeStart
        Window:SetSize(UDim2.fromOffset(ResizeSize.X.Offset + Delta.X * 2, ResizeSize.Y.Offset + Delta.Y * 2))
    end)
    AddSignal(UserInputService.InputEnded, function(Input) if Input == ResizeInput then ResizeInput = nil end end)
    AddSignal(UserInputService.InputBegan, function(Input, Processed)
        if Processed or UserInputService:GetFocusedTextBox() then return end
        local Binding = Library.MinimizeKeybind
        if Binding and Binding.Type == "Keybind" then
            if Input.KeyCode.Name == Binding.Value then Window:Minimize() end
        elseif Input.KeyCode == Library.MinimizeKey then Window:Minimize() end
    end)
    AddSignal(Window.Root:GetPropertyChangedSignal("Visible"), function()
        Window.Minimized = not Window.Root.Visible
        if Library.MinimizerGUI and Library.MinimizerGUI.Parent then Library.MinimizerGUI.Enabled = Window.Minimized end
    end)
    AddSignal(game:GetService("Workspace").CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
        Window:SetSize(Window.Size)
        local View = game:GetService("Workspace").CurrentCamera.ViewportSize
        Window.Root.Position = UDim2.fromOffset(View.X / 2, View.Y / 2)
    end)
    Window:Relayout()
    return Window
end

local ElementsTable = {}

ElementsTable.Button = (function()
	local Element = {}
	Element.__index = Element
	Element.__type = "Button"

	function Element:New(Idx, Config)
		if type(Idx) == "table" and Config == nil then
			Config = Idx
			Idx = nil
		end
		assert(Config.Title, "Button - Missing Title")
		Config.Callback = Config.Callback or function() end

		local ButtonFrame = Components.Element(Config.Title, Config.Description, self.Container, true, Config)
        Skin.StyleControl(ButtonFrame, "Button", Config)

		local ButtonIco = New("ImageLabel", {
			Image = (type(Config.Icon) == "string" and Library:GetIcon(Config.Icon)) or "rbxassetid://10734898476",
			Size = UDim2.fromOffset(16, 16),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = ButtonFrame.Frame,
			ThemeTag = {
				ImageColor3 = Skin.Id == "Deck" and Config.Primary and "PrimaryText" or "SubText",
			},
		})

		Creator.AddSignal(ButtonFrame.Frame.MouseButton1Click, function()
			Library:SafeCallback(Config.Callback)
		end)

		if Idx and type(Idx) == "string" then
			Library.Options[Idx] = ButtonFrame
			local origDestroy = ButtonFrame.Destroy
			function ButtonFrame:Destroy()
				Library.Options[Idx] = nil
				if origDestroy then origDestroy(ButtonFrame) end
			end
		end

		return ButtonFrame
	end

	return Element
end)()
ElementsTable.Toggle = (function()
	local Element = {}
	Element.__index = Element
	Element.__type = "Toggle"

	function Element:New(Idx, Config)
		assert(Config.Title, "Toggle - Missing Title")

		local Toggle = {
			OriginalTitle  = Config.Title,
			OriginalDesc   = Config.Description,
			Value          = Config.Default or false,
			Callback       = Config.Callback or function(Value) end,
			Type           = "Toggle",
		}

		local ToggleFrame = Components.Element(Config.Title, Config.Description, self.Container, true, Config)
        Skin.StyleControl(ToggleFrame, "Toggle", Config)
		Skin.Reserve(ToggleFrame, 60)

		Toggle.SetTitle        = ToggleFrame.SetTitle
		Toggle.AddText         = ToggleFrame.AddText
		Toggle.SetDesc         = ToggleFrame.SetDesc
		Toggle.Visible         = ToggleFrame.Visible
		Toggle.GetOriginalText = ToggleFrame.GetOriginalText
		Toggle.Elements        = ToggleFrame

		-- ── Track (pill) ──────────────────────────────────────
		local Track = New("Frame", {
			Size             = UDim2.fromOffset(36, 20),
			AnchorPoint      = Vector2.new(1, 0.5),
			Position         = UDim2.new(1, -12, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(20, 21, 26),
			BackgroundTransparency = 0.10,
			ZIndex           = 2,
			Parent           = ToggleFrame.Frame,
			ThemeTag         = { BackgroundColor3 = "ToggleTrack" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", {
				Transparency    = 0.35,
				Thickness       = 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color           = Color3.fromRGB(255, 255, 255),
				ThemeTag        = { Color = "InElementBorder" },
			}),
		})

		-- ── Accent fill (clipped inside track) ───────────────
		local Fill = New("Frame", {
			Size             = UDim2.new(0, 0, 1, 0),   -- starts empty
			BackgroundColor3 = Color3.fromRGB(0, 122, 255),
			BackgroundTransparency = 0.04,
			ZIndex           = 2,
			ThemeTag         = { BackgroundColor3 = "Accent" },
			Parent           = Track,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})


		-- ── Thumb ─────────────────────────────────────────────
		local Thumb = New("Frame", {
			Size             = UDim2.fromOffset(14, 14),
			AnchorPoint      = Vector2.new(0, 0.5),
			Position         = UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex           = 3,
			ThemeTag         = { BackgroundColor3 = "ToggleThumb" },
			Parent           = Track,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", {
				Thickness       = 1,
				Transparency    = 0.50,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color           = Color3.fromRGB(10, 10, 12),
				ThemeTag        = { Color = "ToggleToggled" },
			}),
		})

		-- ── Easing helpers ────────────────────────────────────
		local TI_FAST  = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local TI_BACK  = TweenInfo.new(0.22, Enum.EasingStyle.Back,  Enum.EasingDirection.Out)
		local TI_QUICK = TweenInfo.new(0.10, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

		-- OFF state
		local function applyOff()
			TweenService:Create(Fill,  TI_FAST, { Size     = UDim2.new(0, 0, 1, 0)   }):Play()
			TweenService:Create(Thumb, TI_BACK, { Position = UDim2.new(0, 3, 0.5, 0) }):Play()
		end

		-- ON state
		local function applyOn()
			TweenService:Create(Fill,  TI_FAST, { Size     = UDim2.fromScale(1, 1)    }):Play()
			TweenService:Create(Thumb, TI_BACK, { Position = UDim2.new(0, 19, 0.5, 0)}):Play()
		end

		-- Press squish
		Creator.AddSignal(ToggleFrame.Frame.MouseButton1Down, function()
			TweenService:Create(Thumb, TI_QUICK, {
				Size = UDim2.fromOffset(Toggle.Value and 13 or 16, 14),
			}):Play()
		end)
		Creator.AddSignal(ToggleFrame.Frame.MouseButton1Up, function()
			TweenService:Create(Thumb, TI_BACK, {
				Size = UDim2.fromOffset(14, 14),
			}):Play()
		end)

		-- ── Public API ────────────────────────────────────────
		function Toggle:OnChanged(Func)
			Toggle.Changed = Func
			Func(Toggle.Value)
		end

		function Toggle:SetValue(Value)
			Value = not not Value
			Toggle.Value = Value

			if Value then applyOn() else applyOff() end

			Library:SafeCallbackToggles(Config.Title, Toggle.Callback, Toggle.Value)
			Library:SafeCallbackToggles(Config.Title, Toggle.Changed,  Toggle.Value)
		end

		function Toggle:GetValue()
			return self.Value
		end

		function Toggle:Destroy()
			ToggleFrame:Destroy()
			Library.Options[Idx] = nil
		end

		Creator.AddSignal(ToggleFrame.Frame.MouseButton1Click, function()
			Toggle:SetValue(not Toggle.Value)
		end)

		Toggle:SetValue(Toggle.Value)

		Library.Options[Idx] = Toggle
		return Toggle
	end

	return Element
end)()
ElementsTable.Dropdown = (function()
	local Element = {}
	Element.__index = Element
	Element.__type = "Dropdown"

	function Element:New(Idx, Config)

		local Dropdown = {
			Values = Config.Values,
			Value = Config.Default,
			Multi = Config.Multi,
			Buttons = {},
			Opened = false,
			Type = "Dropdown",
			Callback = Config.Callback or function() end,
			Searchable = Config.Searchable or false,
			-- Lazy loading properties
			LoadedItems = 0,
			-- Set cac index da duoc tao button. Truoc day chi dem so luong
			-- (LoadedItems) roi gia dinh da load lien tuc tu index 1, nen khi
			-- LoadRequiredItems load 1 khoang o giua (vd 11..21) thi batch sau
			-- lai load lai tu 12 -> item bi lap 2 lan.
			LoadedIndices = {},
			-- Con tro index tiep theo can quet khi load batch
			NextLoadIndex = 1,
			BatchSize = 20, -- จำนวน items ที่โหลดต่อครั้ง
			IsLoadingBatch = false
		}

		if Dropdown.Multi then
			-- Multi BUOC phai co bang, va bang do phai la SET (khoa = ten muc).
			-- Truoc day: `if Multi and Config.AllowNull then Value = {} end`, gay
			-- 2 loi:
			--   * Khong co AllowNull va khong co Default -> Value = nil ->
			--     Dropdown:Display() index nil ngay khi tao element.
			--   * Co Default dang MANG (vd {"Melee","Sword"}) -> Value chinh la
			--     mang do, roi ben duoi con gan Value["Melee"] = true. Ket qua
			--     bang vua co khoa so 1,2 vua co khoa ten -> GetActiveValues()
			--     tra ve ca 1, 2 va SaveManager luu ra config rac.
			-- Gia tri mac dinh duoc ap o khoi `Defaults` cuoi ham (doc tu
			-- Config.Default), nen reset ve rong o day la an toan.
			Dropdown.Value = {}
		end

		local DropdownFrame = Components.Element(Config.Title, Config.Description, self.Container, false, Config)
        Skin.StyleControl(DropdownFrame, "Dropdown", Config)
		Skin.Reserve(DropdownFrame, 184)

		Dropdown.SetTitle = DropdownFrame.SetTitle
		Dropdown.SetDesc = DropdownFrame.SetDesc
		Dropdown.Visible = DropdownFrame.Visible
		Dropdown.Elements = DropdownFrame

				local DropdownDisplay = New("TextBox", {
			FontFace        = Font.new(Skin.Font,
			                           Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			Text            = "",
			PlaceholderText = "...",
			PlaceholderColor3 = Color3.fromRGB(255, 255, 255),
			TextColor3      = Color3.fromRGB(255, 255, 255),
			TextSize        = 13,
			AutomaticSize   = Enum.AutomaticSize.Y,
			TextYAlignment  = Enum.TextYAlignment.Center,
			TextXAlignment  = Enum.TextXAlignment.Left,
			Size            = UDim2.new(1, Dropdown.Multi and -26 or -20, 0.5, 0),
			Position        = UDim2.new(0, 6, 0.5, 0),
			AnchorPoint     = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			TextTruncate    = Enum.TextTruncate.AtEnd,
			Interactable    = false,
			AutoLocalize    = false,
			ThemeTag        = { TextColor3 = "Text", PlaceholderColor3 = "Text" },
		})

		-- chevron icon (right side)
		local DropdownIco = New("ImageLabel", {
			Image           = "rbxassetid://10709790948",
			Size            = UDim2.fromOffset(14, 14),
			AnchorPoint     = Vector2.new(1, 0.5),
			Position        = UDim2.new(1, -4, 0.5, 0),
			BackgroundTransparency = 1,
			Rotation        = 90,
			ThemeTag        = { ImageColor3 = "SubText" },
		})

		-- underline (bottom border only — no box)
		-- Truoc day frame nay KHONG BAO GIO duoc parent: no chi ton tai trong
		-- bien local, hai tween ben duoi ghi vao mot instance vo hinh -> hieu
		-- ung hover "underline brightens" hoan toan khong thay. Parent vao
		-- DropdownInner va thut 2 dau bang ban kinh bo goc de vach khong loe ra
		-- ngoai goc tron (UICorner khong cat descendant).
		local DropdownUnderline = New("Frame", {
			Name            = "DropdownUnderline",
			Size            = UDim2.new(1, -Glass.Radius.Control * 2, 0, 1),
			AnchorPoint     = Vector2.new(0, 1),
			Position        = UDim2.new(0, Glass.Radius.Control, 1, -1),
			BackgroundTransparency = 0.5,
			Interactable    = false,
			ThemeTag        = { BackgroundColor3 = "InElementBorder" },
		})

		local DropdownInner = New("TextButton", {
			Size            = UDim2.fromOffset(160, 28),
			Position        = UDim2.new(1, -12, 0.5, 0),
			AnchorPoint     = Vector2.new(1, 0.5),
			BackgroundTransparency = 0.08,
			ZIndex          = 2,
			Parent          = DropdownFrame.Frame,
			AutoLocalize    = false,
			ThemeTag        = { BackgroundColor3 = "DropdownFrame" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Control) }),
			Glass.Rim({ Transparency = 0.35, Tag = "InElementBorder" }),
			DropdownUnderline,
			DropdownIco,
			DropdownDisplay,
		})

		Skin.Accessory(DropdownFrame, DropdownInner, 168, true)

		-- focus/open: underline brightens
		local TI_UL = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		Creator.AddSignal(DropdownInner.MouseEnter, function()
			TweenService:Create(DropdownUnderline, TI_UL, { BackgroundTransparency = 0.2 }):Play()
		end)
		Creator.AddSignal(DropdownInner.MouseLeave, function()
			TweenService:Create(DropdownUnderline, TI_UL, {
				BackgroundTransparency = Dropdown.Opened and 0 or 0.5
			}):Play()
		end)

		-- เพิ่ม hover effect สำหรับ dropdown
		local DropdownHoverMotor, SetDropdownHover = Creator.SpringMotor(0.08, DropdownInner, "BackgroundTransparency")
		Creator.AddSignal(DropdownInner.MouseEnter, function()
			SetDropdownHover(0.02)
		end)
		Creator.AddSignal(DropdownInner.MouseLeave, function()
			SetDropdownHover(0.08)
		end)

		-- Nut "xoa het" cho dropdown Multi. Toan bo phan noi day (hover, hit-test
		-- khi bam ra ngoai, MoveList dinh vi, an/hien theo so muc dang chon) DA
		-- CO SAN ben duoi va deu boc trong `if ClearButton then`, nhung frame
		-- nay truoc day KHONG BAO GIO duoc tao -> `ClearButton` la bien toan cuc
		-- nil, ca tinh nang la code chet. Tao o day (truoc khoi hover dau tien
		-- de bien local nam trong tam nhin cua no).
		--
		-- Vi tri do RecalculateListPosition dat (baseX + 175, ngay canh o
		-- search rong 170px). Parent vao Library.GUI giong DropdownHolderCanvas
		-- vi no phai noi len tren moi element.
		local ClearButton
		if Dropdown.Multi then
			ClearButton = New("TextButton", {
				Name             = "DropdownClear",
				Text             = "",
				Size             = UDim2.fromOffset(30, 30),
				BackgroundTransparency = 0.65,
				Visible          = false,
				AutoLocalize     = false,
				ThemeTag         = { BackgroundColor3 = "DropdownHolder" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Control) }),
				New("ImageLabel", {
					Image       = "rbxassetid://10747384394", -- lucide-x
					Size        = UDim2.fromOffset(14, 14),
					Position    = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					ThemeTag    = { ImageColor3 = "SubText" },
				}),
			})
		end

		-- เพิ่ม hover effect สำหรับ clear button
		if ClearButton then
			local ClearHoverMotor, SetClearHover = Creator.SpringMotor(0.15, ClearButton, "BackgroundTransparency")
			Creator.AddSignal(ClearButton.MouseEnter, function()
				SetClearHover(0.05)
				-- เพิ่ม scale effect
				TweenService:Create(ClearButton, TweenInfo.new(0.2, Enum.EasingStyle.Quart), {
					Size = UDim2.fromOffset(32, 32)
				}):Play()
			end)
			Creator.AddSignal(ClearButton.MouseLeave, function()
				SetClearHover(0.15)
				-- คืนขนาดเดิม
				TweenService:Create(ClearButton, TweenInfo.new(0.2, Enum.EasingStyle.Quart), {
					Size = UDim2.fromOffset(30, 30)
				}):Play()
			end)
			Creator.AddSignal(ClearButton.MouseButton1Down, function()
				SetClearHover(0.0)
				-- เพิ่ม press effect
				TweenService:Create(ClearButton, TweenInfo.new(0.1, Enum.EasingStyle.Quart), {
					Size = UDim2.fromOffset(28, 28)
				}):Play()
			end)
			Creator.AddSignal(ClearButton.MouseButton1Up, function()
				SetClearHover(0.05)
				TweenService:Create(ClearButton, TweenInfo.new(0.1, Enum.EasingStyle.Quart), {
					Size = UDim2.fromOffset(32, 32)
				}):Play()
			end)

			-- ฟังก์ชันล้างค่าทั้งหมด
			Creator.AddSignal(ClearButton.MouseButton1Click, function()
				if Dropdown.Multi then
					Dropdown.Value = {}
					for _, Button in next, Dropdown.Buttons do
						Button:UpdateButton()
					end
					Dropdown:Display()
					-- ปิด dropdown หลังล้างค่า
					Dropdown:Close()
					Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
					Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
				end
			end)
		end

		local DropdownListLayout = New("UIListLayout", {
			Padding = UDim.new(0, 10), -- เพิ่ม padding
		})

		-- SEARCHABLE BOX & CLEAR BUTTON (tich hop ben trong DropdownHolderFrame)
		local Border = New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			Transparency = 0.40,
			Thickness = 1,
			ThemeTag = {
				Color = "ElementBorder",
			},
		})

		local searchIcon = New("ImageLabel", {
			Image = "rbxassetid://10734943674",
			Size = UDim2.fromOffset(15, 15),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			BackgroundTransparency = 1,
			Rotation = 0,
			ThemeTag = {
				ImageColor3 = "SubText",
			},
		})

        local DropdownSearch = New("TextBox", {
			FontFace = Font.new(Skin.Font, Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			Text = "",
			PlaceholderText = "Search...",
			PlaceholderColor3 = Color3.fromRGB(180, 180, 190),
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 13,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -30, 1, 0),
			Position = UDim2.new(0, 28, 0, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			Interactable = true,
			AutoLocalize = false,
			ThemeTag = {
				TextColor3 = "Text",
				PlaceholderColor3 = "SubText",
			},
		})

		local SearchBase = New("Frame", {
			Visible = Dropdown.Searchable,
			Size = UDim2.new(1, (Dropdown.Multi and -46 or -16), 0, 30),
			Position = UDim2.fromOffset(8, 7),
			BackgroundTransparency = 0.16,
			ZIndex = 4,
			ThemeTag = {
				BackgroundColor3 = "Input",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Glass.Radius.Control),
			}),
			searchIcon,
			Border,
			DropdownSearch,
		})

		local SearchFocusMotor, SetSearchFocus = Creator.SpringMotor(0.4, Border, "Transparency")
		Creator.AddSignal(DropdownSearch.Focused, function()
			SetSearchFocus(0.15)
		end)
		Creator.AddSignal(DropdownSearch.FocusLost, function()
			SetSearchFocus(0.4)
		end)

		local hasTopControls = Dropdown.Searchable or Dropdown.Multi
		local DropdownScrollFrame = New("ScrollingFrame", {
			Size = UDim2.new(1, -8, 1, hasTopControls and -46 or -12),
			Position = UDim2.fromOffset(4, hasTopControls and 42 or 6),
			BackgroundTransparency = 1,
			BottomImage = "rbxassetid://6889812791",
			MidImage = "rbxassetid://6889812721",
			TopImage = "rbxassetid://6276641225",
			ScrollBarImageColor3 = Color3.fromRGB(120, 120, 120),
			ScrollBarImageTransparency = 0.5,
			ScrollBarThickness = 5,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromScale(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ThemeTag = { ScrollBarImageColor3 = "SubText" },
		}, {
			DropdownListLayout,
		})

		local DropdownHolderFrame = New("Frame", {
		    Size             = UDim2.fromScale(1, 0.6),
		    BackgroundTransparency = 0.03,
		    ClipsDescendants = true,
		    ZIndex           = 2,
		    ThemeTag         = { BackgroundColor3 = "DropdownHolder" },
		}, {
		    New("UICorner", {
		        CornerRadius = UDim.new(0, Glass.Radius.Card),
		    }),
		    Glass.Rim({ Transparency = 0.24, Tag = "DropdownBorder" }),
		    SearchBase,
		    DropdownScrollFrame,
		})

		if ClearButton then
			ClearButton.Parent = DropdownHolderFrame
			ClearButton.Position = UDim2.new(1, -36, 0, 7)
			ClearButton.ZIndex = 5
		end


		local DropdownHolderCanvas = New("Frame", {
		    BackgroundTransparency = 1,
		    Size             = UDim2.fromOffset(170, 300),
		    Parent           = Library.GUI,
		    Visible          = false,
		}, {
			DropdownHolderFrame,
			New("UISizeConstraint", {
				MinSize = Vector2.new(170, 0),
			}),
		})

		-- Loading indicator frame with better styling
		local LoadingIndicator = New("Frame", {
			Size = UDim2.new(1, -5, 0, 35),
			BackgroundColor3 = Color3.fromRGB(50, 50, 60),
			BackgroundTransparency = 0.7,
			Parent = DropdownScrollFrame,
			Name = "LoadingIndicator",
			Visible = false,
			ThemeTag = { BackgroundColor3 = "Element" },
		}, {
			New("TextLabel", {
				FontFace = Font.new(Skin.Font),
				Text = "📦 Loading more items...",
				TextColor3 = Color3.fromRGB(150, 150, 150),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				AutoLocalize = false,
				ThemeTag = { TextColor3 = "SubText" },
			}),
			New("UICorner", {
				CornerRadius = UDim.new(0, Glass.Radius.Control),
			}),
		})

		table.insert(Library.OpenFrames, DropdownHolderCanvas)

        local PopupMargin = 5
        
        
        local MAX_DROPDOWN_ITEMS = 5

        local function RecalculateListPosition()
            local Origin = Library.GUI.AbsolutePosition
            local Anchor = DropdownInner.AbsolutePosition - Origin
            local View = Library.GUI.AbsoluteSize
            local Popup = DropdownHolderCanvas.AbsoluteSize
            local X = math.clamp(Anchor.X, PopupMargin, math.max(PopupMargin, View.X - Popup.X - PopupMargin))
            local Below = Anchor.Y + DropdownInner.AbsoluteSize.Y + PopupMargin
            local Y = Below + Popup.Y <= View.Y and Below or Anchor.Y - Popup.Y - PopupMargin
            DropdownHolderCanvas.Position = UDim2.fromOffset(X, math.clamp(Y, PopupMargin, math.max(PopupMargin, View.Y - Popup.Y - PopupMargin)))
        end

		local ListSizeX = 0
		local function RecalculateListSize()
			local searchOffset = (Dropdown.Searchable or Dropdown.Multi) and 42 or 0
			if #Dropdown.Values > MAX_DROPDOWN_ITEMS then
				DropdownHolderCanvas.Size = UDim2.fromOffset(ListSizeX, (42 * MAX_DROPDOWN_ITEMS) - 10 + searchOffset)
			else
				DropdownHolderCanvas.Size = UDim2.fromOffset(ListSizeX, DropdownListLayout.AbsoluteContentSize.Y + 24 + searchOffset)
			end
		end

		local function RecalculateCanvasSize()
			-- Dung kich thuoc THAT tu UIListLayout (item 34px + padding 10px)
			-- thay vi uoc luong 36/4 -> truoc day canvas nho hon noi dung that,
			-- lam khong the cuon xuong xem item thu 6+ duoc
			local contentHeight = DropdownListLayout.AbsoluteContentSize.Y

			-- Them cho cho loading indicator neu con item chua load
			if Dropdown.LoadedItems < #Dropdown.Values then
				contentHeight = contentHeight + 45
			end

			DropdownScrollFrame.CanvasSize = UDim2.fromOffset(0, contentHeight + 10)
		end

		-- Cap nhat canvas moi khi noi dung list thay doi (load them batch, filter...)
		Creator.AddSignal(DropdownListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), RecalculateCanvasSize)

		RecalculateListPosition()
		RecalculateListSize()

		Creator.AddSignal(DropdownInner:GetPropertyChangedSignal("AbsolutePosition"), RecalculateListPosition)

		-- Scroll detection for lazy loading
		Creator.AddSignal(DropdownScrollFrame:GetPropertyChangedSignal("CanvasPosition"), function()
			if not Dropdown.Opened or Dropdown.IsLoadingBatch then return end
			
			local scrollFrame = DropdownScrollFrame
			local scrollPosition = scrollFrame.CanvasPosition.Y
			local scrollFrameHeight = scrollFrame.AbsoluteSize.Y
			local canvasHeight = scrollFrame.CanvasSize.Y.Offset
			
			-- เช็คว่า scroll ถึงใกล้ท้ายแล้วมั้ย (เหลือ 50 pixels จาก content จริง)
			if scrollPosition + scrollFrameHeight >= canvasHeight - 50 and Dropdown.LoadedItems < #Dropdown.Values then
				Dropdown:LoadNextBatch()
			end
		end)

		Creator.AddSignal(DropdownSearch:GetPropertyChangedSignal("Text"), function()
			-- Loc theo chuoi THUAN (find voi plain = true), khong dung `match`.
			-- `match` coi chuoi nguoi dung go la MAU Lua pattern, nen go "-" hay
			-- "(" se khong tim ra gi, con "%" se nem loi "malformed pattern".
			-- Cung bo vong lap thu 2 bi trung: ban cu quet 2 lan (lan dau set
			-- Visible = true cho tat ca), lan sau moi loc.
			local Text = DropdownSearch.Text:lower()

			for _, Element in ipairs(DropdownScrollFrame:GetChildren()) do
				local Label = Element:FindFirstChild("ButtonLabel")
				if Label and Element.Name ~= "LoadingIndicator" then
					Element.Visible = Text == ""
						or Label.Text:lower():find(Text, 1, true) ~= nil
				end
			end

			RecalculateListPosition()
			RecalculateListSize()
		end)

		Creator.AddSignal(DropdownSearch.Focused, function()
			DropdownSearch.Text = ""
		end)

		Creator.AddSignal(DropdownSearch.FocusLost, function(Enter, Input)
			if #DropdownSearch.Text > 0 then
				local Tick = tick()
				repeat task.wait() until tick() - Tick > 5 or DropdownSearch:IsFocused()
				if not DropdownSearch:IsFocused() then
					DropdownSearch.Text = ""
				end
			end
		end)

		Creator.AddSignal(UserInputService.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then

                if not Dropdown.Opened then return end

                local pos = input.Position
                local inDropdownInner = DropdownInner.AbsolutePosition.X <= pos.X
                    and pos.X <= DropdownInner.AbsolutePosition.X + DropdownInner.AbsoluteSize.X
                    and DropdownInner.AbsolutePosition.Y <= pos.Y
                    and pos.Y <= DropdownInner.AbsolutePosition.Y + DropdownInner.AbsoluteSize.Y

                local inDropdownHolder = DropdownHolderFrame.AbsolutePosition.X <= pos.X
                    and pos.X <= DropdownHolderFrame.AbsolutePosition.X + DropdownHolderFrame.AbsoluteSize.X
                    and (DropdownHolderFrame.AbsolutePosition.Y - 21) <= pos.Y
                    and pos.Y <= DropdownHolderFrame.AbsolutePosition.Y + DropdownHolderFrame.AbsoluteSize.Y

                local inSearchBox = false
                if SearchBase.Visible then
                    inSearchBox = SearchBase.AbsolutePosition.X <= pos.X
                        and pos.X <= SearchBase.AbsolutePosition.X + SearchBase.AbsoluteSize.X
                        and SearchBase.AbsolutePosition.Y <= pos.Y
                        and pos.Y <= SearchBase.AbsolutePosition.Y + SearchBase.AbsoluteSize.Y
                end

                local inClearButton = false
                if ClearButton and ClearButton.Visible then
                    inClearButton = ClearButton.AbsolutePosition.X <= pos.X
                        and pos.X <= ClearButton.AbsolutePosition.X + ClearButton.AbsoluteSize.X
                        and ClearButton.AbsolutePosition.Y <= pos.Y
                        and pos.Y <= ClearButton.AbsolutePosition.Y + ClearButton.AbsoluteSize.Y
                end

                if not inDropdownInner and not inDropdownHolder and not inSearchBox and not inClearButton then
                    Dropdown:Close() -- เรียกใช้ Close() ที่จะซ่อนปุ่มกากบาท
                end
            end
        end)

        Creator.AddSignal(DropdownInner.MouseButton1Click, function()
			if Dropdown.Opened then
				Dropdown:Close()
				return
			end
			Dropdown:Open()
		end)

		local HomeScroll = self.ScrollFrame
        local ScrollFrame = HomeScroll
		function Dropdown:Open()    
			Skin.ClosePopovers()
            local Results = Library.Window.SearchResults
            ScrollFrame = DropdownFrame.Frame:IsDescendantOf(Results) and Results or HomeScroll
            Dropdown.Opened = true
			local hasTop = Dropdown.Searchable or Dropdown.Multi
			if Dropdown.Searchable then
				SearchBase.Visible = true
			end
			if ClearButton and Dropdown.Multi then
				local has = false
				for _ in pairs(Dropdown.Value) do has = true break end
				ClearButton.Visible = has
			end
			DropdownScrollFrame.Position = UDim2.fromOffset(4, hasTop and 42 or 6)
			DropdownScrollFrame.Size = UDim2.new(1, -8, 1, hasTop and -46 or -12)

			ScrollFrame.ScrollingEnabled = false
			DropdownHolderCanvas.Visible = true

			if Dropdown.LoadedItems == 0 and #Dropdown.Values > 0 then
				Dropdown:LoadNextBatch()
			end

			RecalculateListSize()
			RecalculateListPosition()

			-- minimal: fade in + slight scale from 0.97 → 1
			DropdownHolderFrame.Size = UDim2.fromScale(1, 0)
			TweenService:Create(DropdownHolderFrame,
				TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Size = UDim2.fromScale(1, 1) }
			):Play()
			TweenService:Create(DropdownIco,
				TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Rotation = -90 }
			):Play()
			-- vach duoi sang han khi dang mo (handler MouseLeave da doc trang
			-- thai `Dropdown.Opened` nen 2 cho nay khop nhau)
			TweenService:Create(DropdownUnderline, TI_UL,
				{ BackgroundTransparency = 0 }):Play()
		end

		function Dropdown:Close()
			Dropdown.Opened = false
			if ClearButton then
				ClearButton.Visible = false -- บังคับซ่อนเมื่อปิด dropdown
			end
			ScrollFrame.ScrollingEnabled = true
			DropdownDisplay.Interactable = false
			DropdownHolderFrame.Size = UDim2.fromScale(1, 0.6)
			DropdownHolderCanvas.Visible = false
			TweenService:Create(
				DropdownIco,
				TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ Rotation = 90 }
			):Play()
			DropdownSearch:ReleaseFocus(false)
			TweenService:Create(DropdownUnderline, TI_UL,
				{ BackgroundTransparency = 0.5 }):Play()
			Dropdown:Display()
		end

		function Dropdown:Display()
			local Values = Dropdown.Values
			local Str = ""

			if Config.Multi then
				local count = 0
				for Idx, Value in next,Values do
					if Dropdown.Value[Value] then
						count = count + 1
						if count <= 3 then
							Str = Str .. Value .. ", "
						elseif count == 4 then
							Str = Str .. "and " .. (count - 3) .. " more..."
							break
						end
					end
				end
				if count <= 3 then
					Str = Str:sub(1, #Str - 2)
				end
				
				-- แสดง/ซ่อนปุ่มกากบาท
				if ClearButton then
					-- แสดงเฉพาะเมื่อ dropdown เปิดอยู่ และมีรายการที่เลือก
					ClearButton.Visible = Dropdown.Opened and count > 0
				end
			else
				Str = Dropdown.Value or ""
			end

			DropdownDisplay.PlaceholderText = (Str == "" and "..." or Str)
		end

		function Dropdown:GetActiveValues()
			if Config.Multi then
				local T = {}

				for Value, Bool in next, Dropdown.Value do
					table.insert(T, Value)
				end

				return T
			else
				return Dropdown.Value and 1 or 0
			end
		end

		function Dropdown:SetActiveValues(Value)
			Dropdown.Value = Value

			Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
			Library:SafeCallback(Dropdown.Changed, Dropdown.Value)

			Dropdown:BuildDropdownList()
		end

		-- ฟังก์ชันสำหรับโหลด item แต่ละตัว with enhanced styling
		local function LoadItem(Idx, Value)
			-- Chan tao trung: neu index nay da co button roi thi tra ve luon.
			-- Day la nguyen nhan chinh khien danh sach (vd Fluent.Themes) hien
			-- ra 2 lan khi mo dropdown.
			if Dropdown.LoadedIndices[Idx] then
				return Dropdown.LoadedIndices[Idx]
			end

			local Table = {}

			-- accent bar ซ้าย
			local ButtonAccent = New("Frame", {
				Size             = UDim2.new(0, 3, 0, 0),
				AnchorPoint      = Vector2.new(0, 0.5),
				Position         = UDim2.new(0, 0, 0.5, 0),
				BackgroundTransparency = 1,
				ThemeTag         = { BackgroundColor3 = "Accent" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 2) }),
			})

			-- Gloss = false: ca 2 thanh nay an/hien bang tween
			-- BackgroundTransparency, nen chi duoc dung UIGradient (thuoc tinh
			-- cua chinh frame) - frame bong rieng se khong mo theo.

			local ButtonLabel = New("TextLabel", {
				FontFace         = Font.new(Skin.Font),
				Text             = tostring(Value),
				TextColor3       = Color3.fromRGB(200, 200, 200),
				TextSize         = 13,
				TextXAlignment   = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				AutomaticSize    = Enum.AutomaticSize.Y,
				Size             = UDim2.new(1, -28, 1, 0),
				Position         = UDim2.fromOffset(14, 0),
				Name             = "ButtonLabel",
				AutoLocalize     = false,
				ThemeTag         = { TextColor3 = "Text" },
			})

			local SelectDot = New("Frame", {
				Size             = UDim2.fromOffset(6, 6),
				AnchorPoint      = Vector2.new(1, 0.5),
				Position         = UDim2.new(1, -10, 0.5, 0),
				BackgroundTransparency = 1,
				ThemeTag         = { BackgroundColor3 = "Accent" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})



			local ButtonStroke = New("UIStroke", {
				Thickness       = 1,
				Transparency    = 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color           = Color3.fromRGB(255, 255, 255),
				ThemeTag        = { Color = "DropdownBorder" },
			})

			local Button = New("TextButton", {
				Size             = UDim2.new(1, -10, 0, 34),   -- padding กว้างขึ้น
				BackgroundTransparency = 1,
				ZIndex           = 23,
				Text             = "",
				Parent           = DropdownScrollFrame,
				LayoutOrder      = Idx,
				ThemeTag         = { BackgroundColor3 = "DropdownOption" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Element) }),
				ButtonStroke,
				ButtonAccent,
				ButtonLabel,
				SelectDot,
			})

			local Selected
			if Config.Multi then
				Selected = Dropdown.Value[Value] == true
			else
				Selected = Dropdown.Value == Value
			end

			local TI = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

			local function applyState(sel)
				TweenService:Create(Button, TI, {
					BackgroundTransparency = sel and 0.22 or 1,
				}):Play()
				TweenService:Create(ButtonStroke, TI, {
					Transparency = sel and 0.30 or 1,
				}):Play()
				TweenService:Create(ButtonAccent, TI, {
					BackgroundTransparency = sel and 0 or 1,
					Size = sel and UDim2.new(0, 3, 0.5, 0) or UDim2.new(0, 3, 0, 0),
				}):Play()
				TweenService:Create(SelectDot, TI, {
					BackgroundTransparency = sel and 0 or 1,
				}):Play()
				TweenService:Create(ButtonLabel, TI, {
					TextTransparency = 0,
				}):Play()
			end

			Creator.AddSignal(Button.MouseEnter, function()
				if not Selected then
					TweenService:Create(Button, TI, { BackgroundTransparency = 0.55 }):Play()
					TweenService:Create(ButtonStroke, TI, { Transparency = 0.55 }):Play()
					TweenService:Create(ButtonLabel, TI, { TextTransparency = 0 }):Play()
				end
			end)
			Creator.AddSignal(Button.MouseLeave, function()
				TweenService:Create(Button, TI, {
					BackgroundTransparency = Selected and 0.22 or 1,
				}):Play()
				TweenService:Create(ButtonStroke, TI, {
					Transparency = Selected and 0.30 or 1,
				}):Play()
				TweenService:Create(ButtonLabel, TI, {
					TextTransparency = 0,
				}):Play()
			end)
			Creator.AddSignal(Button.MouseButton1Down, function()
				TweenService:Create(Button, TI, { BackgroundTransparency = 0.15 }):Play()
			end)
			Creator.AddSignal(Button.MouseButton1Up, function()
				TweenService:Create(Button, TI, {
					BackgroundTransparency = Selected and 0.22 or 0.55,
				}):Play()
			end)

			function Table:UpdateButton()
				if Config.Multi then
					Selected = Dropdown.Value[Value] == true
				else
					Selected = Dropdown.Value == Value
				end
				applyState(Selected)
			end

			AddSignal(Button.Activated, function()
				local Try = not Selected
				-- GetActiveValues() tra ve BANG khi Multi = true, nen so sanh
				-- `== 1` luon sai o che do Multi -> truoc day van bo chon duoc
				-- muc cuoi cung du AllowNull = false. Dem so muc dang chon.
				local ActiveCount
				if Config.Multi then
					ActiveCount = 0
					for _ in next, Dropdown.Value do
						ActiveCount = ActiveCount + 1
					end
				else
					ActiveCount = Dropdown.Value and 1 or 0
				end

				if ActiveCount == 1 and not Try and not Config.AllowNull then
					-- block deselect last
				else
					if Config.Multi then
						Selected = Try
						Dropdown.Value[Value] = Selected and true or nil
					else
						Selected = Try
						Dropdown.Value = Selected and Value or nil
						for _, OtherButton in next, Dropdown.Buttons do
							OtherButton:UpdateButton()
						end
					end
					Table:UpdateButton()
					if not (Dropdown.Searchable and #DropdownDisplay.Text > 0) then
						Dropdown:Display()
					end
					Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
					Library:SafeCallback(Dropdown.Changed,  Dropdown.Value)
				end
			end)

			Table:UpdateButton()
			Dropdown.Buttons[Button] = Table
			Dropdown.LoadedIndices[Idx] = Button
			Dropdown.LoadedItems = Dropdown.LoadedItems + 1
			return Button
		end

		-- ฟังก์ชันโหลดเฉพาะ items ที่จำเป็น (สำหรับ SetValue)
		function Dropdown:LoadRequiredItems(targetValues)
			task.spawn(function()
				-- เคลียร์ items เก่า
				for _, Element in next, DropdownScrollFrame:GetChildren() do
					if not Element:IsA("UIListLayout") and Element.Name ~= "LoadingIndicator" then
						Element:Destroy()
					end
				end

				Dropdown.Buttons = {}
				Dropdown.LoadedItems = 0
				Dropdown.LoadedIndices = {}
				Dropdown.NextLoadIndex = 1
				ListSizeX = 0

				-- โหลดเฉพาะ items ที่มีใน targetValues และ items รอบๆ
				local indicesToLoad = {}
				local loadRadius = 10 -- โหลด 10 items รอบๆ ค่าที่ต้องการ
				
				for _, targetValue in ipairs(targetValues) do
					local targetIndex = table.find(Dropdown.Values, targetValue)
					if targetIndex then
						-- เพิ่ม index หลักและ index รอบๆ
						for i = math.max(1, targetIndex - loadRadius), math.min(#Dropdown.Values, targetIndex + loadRadius) do
							indicesToLoad[i] = true
						end
					end
				end

				-- โหลด items ที่จำเป็น
				for i = 1, #Dropdown.Values do
					if indicesToLoad[i] then
						LoadItem(i, Dropdown.Values[i])

						-- อัพเดท text bounds สำหรับขนาด
						if ListSizeX == 0 then
							for Button, Table in next, Dropdown.Buttons do
								if Button and Button.ButtonLabel and Button.ButtonLabel.TextBounds then
									if Button.ButtonLabel.TextBounds.X > ListSizeX then
										ListSizeX = Button.ButtonLabel.TextBounds.X
									end
								end
							end
							ListSizeX = ListSizeX + 40
						end
					end
				end

				-- อัพเดท canvas size
				RecalculateCanvasSize()
				RecalculateListSize()
				Dropdown:Display()
			end)
		end

		-- ฟังก์ชันโหลด batch ถัดไป
		function Dropdown:LoadNextBatch()
			if Dropdown.IsLoadingBatch or Dropdown.LoadedItems >= #Dropdown.Values then
				return
			end

			Dropdown.IsLoadingBatch = true
			LoadingIndicator.Visible = true
			LoadingIndicator.LayoutOrder = 9999 -- ให้อยู่ล่างสุด

			task.spawn(function()
				-- Quet tu con tro, BO QUA index da co button (do LoadRequiredItems
				-- da load truoc do) -> khong tao lai item trung
				local i = Dropdown.NextLoadIndex or 1
				local loaded = 0

				while i <= #Dropdown.Values and loaded < Dropdown.BatchSize do
					if Dropdown.Values[i] and not Dropdown.LoadedIndices[i] then
						LoadItem(i, Dropdown.Values[i])
						loaded = loaded + 1

						-- อัพเดท text bounds สำหรับขนาด
						if ListSizeX == 0 then
							for Button, Table in next, Dropdown.Buttons do
								if Button and Button.ButtonLabel and Button.ButtonLabel.TextBounds then
									if Button.ButtonLabel.TextBounds.X > ListSizeX then
										ListSizeX = Button.ButtonLabel.TextBounds.X
									end
								end
							end
							ListSizeX = ListSizeX + 40 -- เพิ่มขนาดสำหรับ padding
						end

						-- หยุดเล็กน้อยเพื่อไม่ให้แลค (ถ้าจำเป็น)
						if loaded % 10 == 0 then
							task.wait()
						end
					end
					i = i + 1
				end

				Dropdown.NextLoadIndex = i
				Dropdown.IsLoadingBatch = false
				
				-- อัพเดท canvas size ตามจำนวน items ที่โหลดแล้ว
				RecalculateCanvasSize()
				
				-- ซ่อน loading indicator ถ้าโหลดครบแล้ว
				if Dropdown.LoadedItems >= #Dropdown.Values then
					LoadingIndicator.Visible = false
				else
					LoadingIndicator.Visible = false -- ซ่อนชั่วคราว จะแสดงอีกครั้งเมื่อ scroll
				end

				RecalculateListSize()
				Dropdown:Display()
			end)
		end

		function Dropdown:BuildDropdownList()
			task.spawn(function()
				-- เคลียร์ items เก่า
				for _, Element in next, DropdownScrollFrame:GetChildren() do
					if not Element:IsA("UIListLayout") and Element.Name ~= "LoadingIndicator" then
						Element:Destroy()
					end
				end

				Dropdown.Buttons = {}
				Dropdown.LoadedItems = 0
				Dropdown.LoadedIndices = {}
				Dropdown.NextLoadIndex = 1
				ListSizeX = 0

				-- รีเซ็ต canvas size ให้เล็กก่อน
				DropdownScrollFrame.CanvasSize = UDim2.fromOffset(0, 0)
				
				-- ไม่โหลดทันที รอให้เปิด dropdown ก่อน
				-- Dropdown:LoadNextBatch() -- ลบบรรทัดนี้
			end)
		end

		function Dropdown:SetValues(NewValues)
			if NewValues then
				Dropdown.Values = NewValues
			end

			Dropdown:BuildDropdownList()
		end

		function Dropdown:OnChanged(Func)
			Dropdown.Changed = Func
			Func(Dropdown.Value)
		end

		function Dropdown:SetValue(Val)
			local needsLoading = false
			local targetValues = {}
			
			if Dropdown.Multi then
				local nTable = {}

				-- Val co the la nil (vd config cu thieu truong `value`) hoac la
				-- MANG {"A","B"} thay vi set {A=true}. Chap nhan ca 2 dang de
				-- SaveManager:Load va nguoi dung goi truc tiep deu chay duoc.
				if type(Val) == "table" then
					for Key, Flag in next, Val do
						local Name = Key
						if type(Key) == "number" then
							Name = Flag -- dang mang: gia tri chinh la ten muc
						elseif not Flag then
							Name = nil  -- dang set nhung bi tat
						end
						if Name ~= nil and table.find(Dropdown.Values, Name) then
							nTable[Name] = true
							table.insert(targetValues, Name)
						end
					end
				end

				Dropdown.Value = nTable
				needsLoading = next(nTable) ~= nil
			else
				if not Val then
					Dropdown.Value = nil
				elseif table.find(Dropdown.Values, Val) then
					Dropdown.Value = Val
					table.insert(targetValues, Val)
					needsLoading = true
				end
			end

			-- ถ้ามีการ set ค่าใหม่ ให้โหลดเฉพาะ items ที่จำเป็น
			if needsLoading and #targetValues > 0 then
				Dropdown:LoadRequiredItems(targetValues)
			else
				Dropdown:BuildDropdownList()
			end

			Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
			Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
			-- (da bo `wait(.2)`: SetValue la API cong khai, mot lenh cho 0.2s o
			-- day lam moi vong lap `for _, o in Options do o:SetValue(...) end`
			-- cham dan theo so element. Viec load item la bat dong bo san
			-- (task.spawn trong LoadRequiredItems) nen khong can cho.)
		end

		function Dropdown:GetValue()
			return self.Value
		end

		function Dropdown:Destroy()
			-- DropdownHolderCanvas / SearchBase / ClearButton duoc parent vao
			-- Library.GUI (khong phai vao element) de noi len tren moi thu, nen
			-- xoa element KHONG xoa chung. Truoc day chung o lai trong GUI mai
			-- mai: goi Destroy nhieu lan (vd rebuild tab) la ro ri that su, va
			-- panel cu van hien ra khi bam dung cho.
			DropdownHolderCanvas:Destroy()
			SearchBase:Destroy()
			if ClearButton then
				ClearButton:Destroy()
			end

			-- Bo khoi danh sach frame dang mo (giu tham chieu = giu ca cay con)
			local Idx2 = table.find(Library.OpenFrames, DropdownHolderCanvas)
			if Idx2 then
				table.remove(Library.OpenFrames, Idx2)
			end

			DropdownFrame:Destroy()
			Library.Options[Idx] = nil
		end

		-- ฟังก์ชันเช็คว่า value ถูกโหลดแล้วหรือยัง
		function Dropdown:IsValueLoaded(value)
			for Button, Table in next, Dropdown.Buttons do
				if Button and Button.ButtonLabel and Button.ButtonLabel.Text == tostring(value) then
					return true
				end
			end
			return false
		end

		-- ฟังก์ชันโหลด value เฉพาะตัว (ถ้ายังไม่ถูกโหลด)
		function Dropdown:EnsureValueLoaded(value)
			if not Dropdown:IsValueLoaded(value) then
				local index = table.find(Dropdown.Values, value)
				if index then
					LoadItem(index, value) -- LoadItem tu tang LoadedItems
					RecalculateCanvasSize()
					RecalculateListSize()
				end
			end
		end

		-- ฟังก์ชันปรับแต่ง batch size
		function Dropdown:SetBatchSize(size)
			Dropdown.BatchSize = math.max(1, size or 20)
		end

		-- ฟังก์ชันโหลดทั้งหมดทันที (สำหรับกรณีพิเศษ)
		function Dropdown:LoadAllItems()
			while Dropdown.LoadedItems < #Dropdown.Values do
				local before = Dropdown.LoadedItems
				Dropdown:LoadNextBatch()
				task.wait()
				-- tranh vong lap vo han neu batch khong load duoc them gi
				if Dropdown.LoadedItems == before and not Dropdown.IsLoadingBatch then
					break
				end
			end
		end

		-- ฟังก์ชันล้างค่าทั้งหมด (สำหรับ Multi dropdown)
		function Dropdown:ClearAll()
			if Dropdown.Multi then
				Dropdown.Value = {}
				for _, Button in next, Dropdown.Buttons do
					Button:UpdateButton()
				end
				Dropdown:Display()
				Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
				Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
			end
		end

		Dropdown:BuildDropdownList()
		Dropdown:Display()

		-- ไม่เรียก BuildDropdownList ซ้ำ เพราะมันจะไม่โหลด items แล้ว

		local Defaults = {}

		if type(Config.Default) == "string" then
			local Idx = table.find(Dropdown.Values, Config.Default)
			if Idx then
				table.insert(Defaults, Idx)
			end
		elseif type(Config.Default) == "table" then
			for _, Value in next, Config.Default do
				local Idx = table.find(Dropdown.Values, Value)
				if Idx then
					table.insert(Defaults, Idx)
				end
			end
		elseif type(Config.Default) == "number" and Dropdown.Values[Config.Default] ~= nil then
			table.insert(Defaults, Config.Default)
		end

		if next(Defaults) then
			for i = 1, #Defaults do
				local Index = Defaults[i]
				if Config.Multi then
					Dropdown.Value[Dropdown.Values[Index]] = true
				else
					Dropdown.Value = Dropdown.Values[Index]
				end

				if not Config.Multi then
					break
				end
			end

			-- โหลดเฉพาะ items ที่จำเป็นสำหรับ default values
			local targetValues = {}
			if Config.Multi then
				for value, _ in pairs(Dropdown.Value) do
					table.insert(targetValues, value)
				end
			else
				if Dropdown.Value then
					table.insert(targetValues, Dropdown.Value)
				end
			end
			
			if #targetValues > 0 then
				Dropdown:LoadRequiredItems(targetValues)
			else
				Dropdown:BuildDropdownList()
			end
			
			Dropdown:Display()
		else
			-- ถ้าไม่มี default values ก็แค่ build list ธรรมดา (ไม่โหลด items)
			Dropdown:BuildDropdownList()
			Dropdown:Display()
		end

		Library.Options[Idx] = Dropdown

		return Dropdown
	
	
	end

	return Element
end)()
ElementsTable.Paragraph = (function()
	local Paragraph = {}
	Paragraph.__index = Paragraph
	Paragraph.__type = "Paragraph"

	function Paragraph:New(Idx, Config)
		if type(Idx) == "table" and Config == nil then
			Config = Idx
			Idx = nil
		end
		assert(Config.Title, "Paragraph - Missing Title")
		Config.Content = Config.Content or ""

		local Frame = Components.Element(Config.Title, Config.Content, self.Container or Paragraph.Container, false, Config)
        Skin.StyleControl(Frame, "Paragraph", Config)

		-- Paragraph khong tuong tac duoc nen nen phai NHAT hon element thuong.
		-- Phai bo tag "ElementTransparency" chu khong chi gan gia tri: neu giu
		-- tag, lan doi theme dau tien Creator.UpdateTheme se ghi de lai bang
		-- ElementTransparency cua theme -> paragraph trong y nhu mot cai nut.
		Creator.OverrideTag(Frame.Frame, { BackgroundColor3 = "Element" })
		Frame.Frame.BackgroundTransparency = 0.35
		Frame.Border.Transparency = 0.50

		-- Cho phep goi ca SetContent (chuan Fluent) va SetDesc
		Frame.SetContent = Frame.SetDesc
		function Frame:SetContent(Text)
			Frame:SetDesc(Text)
		end

		Frame.Elements = Frame

		if Idx and type(Idx) == "string" then
			Library.Options[Idx] = Frame
			local origDestroy = Frame.Destroy
			function Frame:Destroy()
				Library.Options[Idx] = nil
				if origDestroy then origDestroy(Frame) end
			end
		end

		return Frame
	end

	return Paragraph
end)()
ElementsTable.Slider = (function()
	local Element = {}
	Element.__index = Element
	Element.__type = "Slider"

	function Element:New(Idx, Config)
		assert(Config.Title,    "Slider - Missing Title.")
		assert(Config.Default,  "Slider - Missing default value.")
		assert(Config.Min,      "Slider - Missing minimum value.")
		assert(Config.Max,      "Slider - Missing maximum value.")
		assert(Config.Rounding, "Slider - Missing rounding value.")

		local Slider = {
			Value    = nil,
			Min      = Config.Min,
			Max      = Config.Max,
			Rounding = Config.Rounding,
			Callback = Config.Callback or function(Value) end,
			Type     = "Slider",
		}

		local Dragging = false
		local Typing   = false

		local SliderFrame = Components.Element(Config.Title, Config.Description, self.Container, false, Config)
        Skin.StyleControl(SliderFrame, "Slider", Config)

		Skin.Reserve(SliderFrame, 72)

		Slider.Elements  = SliderFrame
		Slider.SetTitle  = SliderFrame.SetTitle
		Slider.SetDesc   = SliderFrame.SetDesc
		Slider.Visible   = SliderFrame.Visible

		-- ── Value display box (ขวาบน) ────────────────────────
		local SliderDisplay = New("TextBox", {
			FontFace         = Font.new(Skin.Font, Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text             = tostring(Config.Default),
			PlaceholderText  = "",
			TextSize         = 12,
			TextWrapped      = false,
			TextXAlignment   = Enum.TextXAlignment.Center,
			BackgroundTransparency = 0.10,
			Size             = UDim2.new(0, 52, 0, 22),
			Position         = UDim2.new(1, -12, 0, 8),
			AnchorPoint      = Vector2.new(1, 0),
			ZIndex           = 4,
			ClearTextOnFocus = false,
			Parent           = SliderFrame.Frame,
			ThemeTag         = { TextColor3 = "Text", BackgroundColor3 = "Input" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Chip) }),
			New("UIStroke", {
				Thickness       = 1,
				Transparency    = 0.35,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color           = Color3.fromRGB(255, 255, 255),
				ThemeTag        = { Color = "InElementBorder" },
			}),
		})

		-- ── Rail container ────────────────────────────────────
		local SliderRail = New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(7, 0),
			Size     = UDim2.new(1, -14, 1, 0),
		})

		-- ── Thin visual rail ──────────────────────────────────
		local RailBg = New("Frame", {
			Size             = UDim2.new(1, 0, 0, 5),
			AnchorPoint      = Vector2.new(0, 0.5),
			Position         = UDim2.fromScale(0, 0.5),
			BackgroundTransparency = 0.20,
			Parent           = SliderRail,
			ThemeTag         = { BackgroundColor3 = "SliderRail" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})

		-- ── Accent fill ───────────────────────────────────────
		local SliderFill = New("Frame", {
			Size     = UDim2.fromScale(0, 1),
			Parent   = RailBg,
			ThemeTag = { BackgroundColor3 = "Accent" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})


		-- ── Thumb ─────────────────────────────────────────────
		local SliderDot = New("Frame", {
			Size             = UDim2.fromOffset(14, 14),
			AnchorPoint      = Vector2.new(0, 0.5),
			Position         = UDim2.new(0, -7, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex           = 5,
			Parent           = SliderRail,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", {
				Thickness       = 2,
				Transparency    = 0.05,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				ThemeTag        = { Color = "Accent" },
			}),
		})

		-- ── Rail hit area (transparent so RailBg renders cleanly) ──
		local SliderTrack = New("Frame", {
			Size        = UDim2.new(1, -24, 0, 18),
			AnchorPoint = Vector2.new(0, 1),
			Position    = UDim2.new(0, 12, 1, -5),
			BackgroundTransparency = 1,
			ZIndex      = 3,
			Parent      = SliderFrame.Frame,
		}, {
			SliderRail,
		})

		-- padding ล่างให้ frame ขยายพอรับ rail (cap nhat tren UIPadding co san de tranh duplicate)
		local SliderLabelPadding = SliderFrame.LabelHolder:FindFirstChildWhichIsA("UIPadding")
		if SliderLabelPadding then
			SliderLabelPadding.PaddingBottom = UDim.new(0, 28)
		else
			New("UIPadding", {
				PaddingTop    = UDim.new(0, 11),
				PaddingBottom = UDim.new(0, 28),
				Parent        = SliderFrame.LabelHolder,
			})
		end

		-- ── Easing ────────────────────────────────────────────
		local TI_MOVE  = TweenInfo.new(0.08, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local TI_THUMB = TweenInfo.new(0.12, Enum.EasingStyle.Back,  Enum.EasingDirection.Out)

		-- ── Input bindings ────────────────────────────────────
		-- Chi ap dung khi go xong (Enter / bo focus) de khong clamp tung ky tu
		AddSignal(SliderDisplay.Focused, function()
			Typing = true
		end)

		AddSignal(SliderDisplay.FocusLost, function()
			Typing = false
			local num = tonumber(SliderDisplay.Text)
			if num then
				Slider:SetValue(num)
			else
				SliderDisplay.Text = tostring(Slider.Value)
			end
		end)

		local function BeginSliderDrag(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				Dragging = true
				TweenService:Create(SliderDot, TI_THUMB, { Size = UDim2.fromOffset(17, 17) }):Play()
				if Input.Position and SliderRail.AbsoluteSize.X > 0 then
					local SizeScale = math.clamp(
						(Input.Position.X - SliderRail.AbsolutePosition.X) / SliderRail.AbsoluteSize.X,
						0, 1
					)
					Slider:SetValue(Slider.Min + (Slider.Max - Slider.Min) * SizeScale)
				end
			end
		end

		Creator.AddSignal(SliderDot.InputBegan, BeginSliderDrag)
		Creator.AddSignal(SliderTrack.InputBegan, BeginSliderDrag)

		Creator.AddSignal(UserInputService.InputEnded, function(Input)
			if Dragging and (
				Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			) then
				Dragging = false
				TweenService:Create(SliderDot, TI_THUMB, { Size = UDim2.fromOffset(14, 14) }):Play()
			end
		end)

		Creator.AddSignal(UserInputService.InputChanged, function(Input)
			if Dragging and (
				Input.UserInputType == Enum.UserInputType.MouseMovement
				or Input.UserInputType == Enum.UserInputType.Touch
			) and SliderRail.AbsoluteSize.X > 0 then
				local SizeScale = math.clamp(
					(Input.Position.X - SliderRail.AbsolutePosition.X) / SliderRail.AbsoluteSize.X,
					0, 1
				)
				Slider:SetValue(Slider.Min + (Slider.Max - Slider.Min) * SizeScale)
			end
		end)

		-- ── Public API ────────────────────────────────────────
		function Slider:OnChanged(Func)
			Slider.Changed = Func
			Func(Slider.Value)
		end

		function Slider:SetValue(Value)
			Value = Value or self.Value

			if (not tonumber(Value)) and tostring(Value):len() > 0 then
				Value = self.Value
			end

			self.Value = Library:Round(
				math.clamp(tonumber(Value), Slider.Min, Slider.Max),
				Slider.Rounding
			) or 0

			local pct = (self.Value - Slider.Min) / (Slider.Max - Slider.Min)

			TweenService:Create(SliderDot,  TI_MOVE, { Position = UDim2.new(pct, -7, 0.5, 0) }):Play()
			TweenService:Create(SliderFill, TI_MOVE, { Size     = UDim2.fromScale(pct, 1)      }):Play()

			if not Typing then
				SliderDisplay.Text = tostring(self.Value)
			end

			Library:SafeCallback(Slider.Callback, self.Value)
			Library:SafeCallback(Slider.Changed,  self.Value)
		end

		function Slider:GetValue()
			return self.Value
		end

		function Slider:Destroy()
			SliderFrame:Destroy()
			Library.Options[Idx] = nil
		end

		Slider:SetValue(Config.Default)

		Library.Options[Idx] = Slider
		return Slider
	end

	return Element
end)()
ElementsTable.Keybind = (function()
	local Element = {}
	Element.__index = Element
	Element.__type = "Keybind"

	function Element:New(Idx, Config)
		assert(Config.Title, "KeyBind - Missing Title")
		assert(Config.Default, "KeyBind - Missing default value.")

		local Keybind = {
			Value = Config.Default,
			Toggled = false,
			Mode = Config.Mode or "Toggle",
			Type = "Keybind",
			Callback = Config.Callback or function(Value) end,
			ChangedCallback = Config.ChangedCallback or function(New) end,
		}

		local Picking = false

		local KeybindFrame = Components.Element(Config.Title, Config.Description, self.Container, true, Config)
        Skin.StyleControl(KeybindFrame, "Keybind", Config)

		Keybind.SetTitle = KeybindFrame.SetTitle
		Keybind.SetDesc = KeybindFrame.SetDesc
		Keybind.Visible = KeybindFrame.Visible
		Keybind.Elements = KeybindFrame

		local KeybindDisplayLabel = New("TextLabel", {
			FontFace = Font.new(Skin.Font, Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			Text = Config.Default,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.new(0, 0, 0, 14),
			Position = UDim2.new(0, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			AutoLocalize = false,
			ThemeTag = {
				TextColor3 = "Text",
			},
		})

		local KeybindDisplayFrame = New("TextButton", {
			Size = UDim2.fromOffset(0, 26),
			Position = UDim2.new(1, -12, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 0.12,
			ZIndex = 2,
			Parent = KeybindFrame.Frame,
			AutomaticSize = Enum.AutomaticSize.X,
			ThemeTag = {
				BackgroundColor3 = "Keybind",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Glass.Radius.Control),
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.35,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255),
				ThemeTag = {
					Color = "InElementBorder",
				},
			}),
			KeybindDisplayLabel,
		})

		local function ReserveKey()
            Skin.Reserve(KeybindFrame, math.max(54, KeybindDisplayFrame.AbsoluteSize.X + 12))
        end
        AddSignal(KeybindDisplayFrame:GetPropertyChangedSignal("AbsoluteSize"), ReserveKey)
        ReserveKey()
        function Keybind:GetState()
			if UserInputService:GetFocusedTextBox() and Keybind.Mode ~= "Always" then
				return false
			end

			if Keybind.Mode == "Always" then
				return true
			elseif Keybind.Mode == "Hold" then
				if Keybind.Value == "None" then
					return false
				end

				local Key = Keybind.Value

				if Key == "MouseLeft" or Key == "MouseRight" then
					return Key == "MouseLeft" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
						or Key == "MouseRight"
						and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
				else
					return UserInputService:IsKeyDown(Enum.KeyCode[Keybind.Value])
				end
			else
				return Keybind.Toggled
			end
		end

		function Keybind:SetValue(Key, Mode)
			-- `Keybind.Key` khong ton tai (truong dung la `Value`), nen truoc day
			-- SetValue(nil) lam KeybindDisplayLabel.Text = nil -> loi ngay khi
			-- SaveManager load mot config thieu truong `key`.
			Key = Key or Keybind.Value
			Mode = Mode or Keybind.Mode

			KeybindDisplayLabel.Text = tostring(Key)
			Keybind.Value = Key
			Keybind.Mode = Mode
		end

		function Keybind:GetValue()
			return self.Value
		end

		function Keybind:OnClick(Callback)
			Keybind.Clicked = Callback
		end

		function Keybind:OnChanged(Callback)
			Keybind.Changed = Callback
			Callback(Keybind.Value)
		end

		function Keybind:DoClick()
			Library:SafeCallback(Keybind.Callback, Keybind.Toggled)
			Library:SafeCallback(Keybind.Clicked, Keybind.Toggled)
		end

		function Keybind:Destroy()
			KeybindFrame:Destroy()
			Library.Options[Idx] = nil
		end

		Creator.AddSignal(KeybindDisplayFrame.InputBegan, function(Input)
			if
				Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				Picking = true
				KeybindDisplayLabel.Text = "..."

				task.wait()

				local Event
				Event = UserInputService.InputBegan:Connect(function(Input)
					local Key

					if Input.UserInputType == Enum.UserInputType.Keyboard then
						Key = Input.KeyCode.Name
					elseif Input.UserInputType == Enum.UserInputType.MouseButton1 then
						Key = "MouseLeft"
					elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
						Key = "MouseRight"
					end

					local EndedEvent
					EndedEvent = UserInputService.InputEnded:Connect(function(Input)
						if
							Input.KeyCode.Name == Key
							or Key == "MouseLeft" and Input.UserInputType == Enum.UserInputType.MouseButton1
							or Key == "MouseRight" and Input.UserInputType == Enum.UserInputType.MouseButton2
						then
							Picking = false

							KeybindDisplayLabel.Text = Key
							Keybind.Value = Key

							Library:SafeCallback(Keybind.ChangedCallback, Input.KeyCode or Input.UserInputType)
							Library:SafeCallback(Keybind.Changed, Input.KeyCode or Input.UserInputType)

							Event:Disconnect()
							EndedEvent:Disconnect()
						end
					end)
				end)
			end
		end)

		Creator.AddSignal(UserInputService.InputBegan, function(Input)
			if not Picking and not UserInputService:GetFocusedTextBox() then
				if Keybind.Mode == "Toggle" then
					local Key = Keybind.Value

					if Key == "MouseLeft" or Key == "MouseRight" then
						if
							Key == "MouseLeft" and Input.UserInputType == Enum.UserInputType.MouseButton1
							or Key == "MouseRight" and Input.UserInputType == Enum.UserInputType.MouseButton2
						then
							Keybind.Toggled = not Keybind.Toggled
							Keybind:DoClick()
						end
					elseif Input.UserInputType == Enum.UserInputType.Keyboard then
						if Input.KeyCode.Name == Key then
							Keybind.Toggled = not Keybind.Toggled
							Keybind:DoClick()
						end
					end
				end
			end
		end)

		Library.Options[Idx] = Keybind
		return Keybind
	end

	return Element
end)()
ElementsTable.Colorpicker = (function()
	local Element = {}
	Element.__index = Element
	Element.__type = "Colorpicker"

	function Element:New(Idx, Config)
		assert(Config.Title, "Colorpicker - Missing Title")
		assert(Config.Default, "AddColorPicker: Missing default value.")

		local Colorpicker = {
			Value = Config.Default,
			Transparency = Config.Transparency or 0,
			Type = "Colorpicker",
			Title = type(Config.Title) == "string" and Config.Title or "Colorpicker",
			Callback = Config.Callback or function(Color) end,
		}

		function Colorpicker:SetHSVFromRGB(Color)
			local H, S, V = Color3.toHSV(Color)
			Colorpicker.Hue = H
			Colorpicker.Sat = S
			Colorpicker.Vib = V
		end

		Colorpicker:SetHSVFromRGB(Colorpicker.Value)

		local ColorpickerFrame = Components.Element(Config.Title, Config.Description, self.Container, true, Config)
        Skin.StyleControl(ColorpickerFrame, "Colorpicker", Config)
        Skin.Reserve(ColorpickerFrame, 42)

		Colorpicker.SetTitle = ColorpickerFrame.SetTitle
		Colorpicker.SetDesc = ColorpickerFrame.SetDesc
		Colorpicker.Visible = ColorpickerFrame.Visible
		Colorpicker.Elements = ColorpickerFrame

		local DisplayFrameColor = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Colorpicker.Value,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 10),
			}),
		})

		local DisplayFrame = New("ImageLabel", {
			Size = UDim2.fromOffset(26, 26),
			Position = UDim2.new(1, -12, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			ZIndex = 2,
			Parent = ColorpickerFrame.Frame,
			Image = "http://www.roblox.com/asset/?id=14204231522",
			ImageTransparency = 0.55,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(40, 40),
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Glass.Radius.Control),
			}),
			DisplayFrameColor,
			-- vien kinh quang hoc quanh o mau
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.25,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255),
			}),
		})

		local function CreateColorDialog()
			local Dialog = Components.Dialog:Create()
			Dialog.Title.Text = Colorpicker.Title
			Dialog.Root.Size = UDim2.fromOffset(430, 330)

			local Hue, Sat, Vib = Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib
			local Transparency = Colorpicker.Transparency

			local function CreateInput()
				local Box = Components.Textbox()
				Box.Frame.Parent = Dialog.Root
				Box.Frame.Size = UDim2.new(0, 90, 0, 32)

				return Box
			end

			local function CreateInputLabel(Text, Pos)
				return New("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Medium,
						Enum.FontStyle.Normal
					),
					Text = Text,
					TextColor3 = Color3.fromRGB(240, 240, 240),
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					Size = UDim2.new(1, 0, 0, 32),
					Position = Pos,
					BackgroundTransparency = 1,
					Parent = Dialog.Root,
					AutoLocalize = false,
					ThemeTag = {
						TextColor3 = "Text",
					},
				})
			end

			local function GetRGB()
				local Value = Color3.fromHSV(Hue, Sat, Vib)
				return { R = math.floor(Value.r * 255), G = math.floor(Value.g * 255), B = math.floor(Value.b * 255) }
			end

			local SatCursor = New("ImageLabel", {
				Size = UDim2.new(0, 18, 0, 18),
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "http://www.roblox.com/asset/?id=4805639000",
			})

			local SatVibMap = New("ImageLabel", {
				Size = UDim2.fromOffset(180, 160),
				Position = UDim2.fromOffset(20, 55),
				Image = "rbxassetid://4155801252",
				BackgroundColor3 = Colorpicker.Value,
				BackgroundTransparency = 0,
				Parent = Dialog.Root,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 12),
				}),
				New("UIStroke", {
					Thickness = 1,
					Transparency = 0.4,
					Color = Color3.fromRGB(255, 255, 255),
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				SatCursor,
			})

			local OldColorFrame = New("Frame", {
				BackgroundColor3 = Colorpicker.Value,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = Colorpicker.Transparency,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 10),
				}),
			})

			local OldColorFrameChecker = New("ImageLabel", {
				Image = "http://www.roblox.com/asset/?id=14204231522",
				ImageTransparency = 0.55,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(40, 40),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(112, 220),
				Size = UDim2.fromOffset(88, 24),
				Parent = Dialog.Root,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 10),
				}),
				New("UIStroke", {
					Thickness = 1,
					Transparency = 0.35,
					Color = Color3.fromRGB(255, 255, 255),
				}, {
					New("UIGradient", {
						Rotation = 90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0.00, 0.08),
							NumberSequenceKeypoint.new(0.60, 0.70),
							NumberSequenceKeypoint.new(1.00, 0.30),
						}),
					}),
				}),
				OldColorFrame,
			})

			local DialogDisplayFrame = New("Frame", {
				BackgroundColor3 = Colorpicker.Value,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 0,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 10),
				}),
			})

			local DialogDisplayFrameChecker = New("ImageLabel", {
				Image = "http://www.roblox.com/asset/?id=14204231522",
				ImageTransparency = 0.55,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(40, 40),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(20, 220),
				Size = UDim2.fromOffset(88, 24),
				Parent = Dialog.Root,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 10),
				}),
				New("UIStroke", {
					Thickness = 1,
					Transparency = 0.35,
					Color = Color3.fromRGB(255, 255, 255),
				}, {
					New("UIGradient", {
						Rotation = 90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0.00, 0.08),
							NumberSequenceKeypoint.new(0.60, 0.70),
							NumberSequenceKeypoint.new(1.00, 0.30),
						}),
					}),
				}),
				DialogDisplayFrame,
			})

			local SequenceTable = {}

			for i = 0, 10 do
				local t = i / 10
				table.insert(SequenceTable, ColorSequenceKeypoint.new(t, Color3.fromHSV(t == 1 and 0 or t, 1, 1)))
			end

			local HueSliderGradient = New("UIGradient", {
				Color = ColorSequence.new(SequenceTable),
				Rotation = 90,
			})

			local HueDragHolder = New("Frame", {
				Size = UDim2.new(1, 0, 1, -10),
				Position = UDim2.fromOffset(0, 5),
				BackgroundTransparency = 1,
			})

			local HueDrag = New("ImageLabel", {
				Size = UDim2.fromOffset(14, 14),
				Image = "http://www.roblox.com/asset/?id=12266946128",
				Parent = HueDragHolder,
				ThemeTag = {
					ImageColor3 = "DialogInput",
				},
			})

			local HueSlider = New("Frame", {
				Size = UDim2.fromOffset(12, 190),
				Position = UDim2.fromOffset(210, 55),
				Parent = Dialog.Root,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
				HueSliderGradient,
				HueDragHolder,
			})

			local HexInput = CreateInput()
			HexInput.Frame.Position = UDim2.fromOffset(Config.Transparency and 260 or 240, 55)
			CreateInputLabel("Hex", UDim2.fromOffset(Config.Transparency and 360 or 340, 55))

			local RedInput = CreateInput()
			RedInput.Frame.Position = UDim2.fromOffset(Config.Transparency and 260 or 240, 95)
			CreateInputLabel("Red", UDim2.fromOffset(Config.Transparency and 360 or 340, 95))

			local GreenInput = CreateInput()
			GreenInput.Frame.Position = UDim2.fromOffset(Config.Transparency and 260 or 240, 135)
			CreateInputLabel("Green", UDim2.fromOffset(Config.Transparency and 360 or 340, 135))

			local BlueInput = CreateInput()
			BlueInput.Frame.Position = UDim2.fromOffset(Config.Transparency and 260 or 240, 175)
			CreateInputLabel("Blue", UDim2.fromOffset(Config.Transparency and 360 or 340, 175))

			local AlphaInput
			if Config.Transparency then
				AlphaInput = CreateInput()
				AlphaInput.Frame.Position = UDim2.fromOffset(260, 215)
				CreateInputLabel("Alpha", UDim2.fromOffset(360, 215))
			end

			local TransparencySlider, TransparencyDrag, TransparencyColor
			if Config.Transparency then
				local TransparencyDragHolder = New("Frame", {
					Size = UDim2.new(1, 0, 1, -10),
					Position = UDim2.fromOffset(0, 5),
					BackgroundTransparency = 1,
				})

				TransparencyDrag = New("ImageLabel", {
					Size = UDim2.fromOffset(14, 14),
					Image = "http://www.roblox.com/asset/?id=12266946128",
					Parent = TransparencyDragHolder,
					ThemeTag = {
						ImageColor3 = "DialogInput",
					},
				})

				TransparencyColor = New("Frame", {
					Size = UDim2.fromScale(1, 1),
				}, {
					New("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(1, 1),
						}),
						Rotation = 270,
					}),
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
				})

				TransparencySlider = New("Frame", {
					Size = UDim2.fromOffset(12, 190),
					Position = UDim2.fromOffset(230, 55),
					Parent = Dialog.Root,
					BackgroundTransparency = 1,
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
					New("ImageLabel", {
						Image = "http://www.roblox.com/asset/?id=14204231522",
						ImageTransparency = 0.45,
						ScaleType = Enum.ScaleType.Tile,
						TileSize = UDim2.fromOffset(40, 40),
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
					}, {
						New("UICorner", {
							CornerRadius = UDim.new(1, 0),
						}),
					}),
					TransparencyColor,
					TransparencyDragHolder,
				})
			end

			local function Display()
				SatVibMap.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
				HueDrag.Position = UDim2.new(0, -1, Hue, -6)
				SatCursor.Position = UDim2.new(Sat, 0, 1 - Vib, 0)
				DialogDisplayFrame.BackgroundColor3 = Color3.fromHSV(Hue, Sat, Vib)

				HexInput.Input.Text = "#" .. Color3.fromHSV(Hue, Sat, Vib):ToHex()
				RedInput.Input.Text = GetRGB()["R"]
				GreenInput.Input.Text = GetRGB()["G"]
				BlueInput.Input.Text = GetRGB()["B"]

				if Config.Transparency then
					TransparencyColor.BackgroundColor3 = Color3.fromHSV(Hue, Sat, Vib)
					DialogDisplayFrame.BackgroundTransparency = Transparency
					TransparencyDrag.Position = UDim2.new(0, -1, 1 - Transparency, -6)
					AlphaInput.Input.Text = Library:Round((1 - Transparency) * 100, 0) .. "%"
				end
			end

			Creator.AddSignal(HexInput.Input.FocusLost, function(Enter)
				if Enter then
					local Success, Result = pcall(Color3.fromHex, HexInput.Input.Text)
					if Success and typeof(Result) == "Color3" then
						Hue, Sat, Vib = Color3.toHSV(Result)
					end
				end
				Display()
			end)

			Creator.AddSignal(RedInput.Input.FocusLost, function(Enter)
				if Enter then
					local CurrentColor = GetRGB()
					local Success, Result = pcall(Color3.fromRGB, RedInput.Input.Text, CurrentColor["G"], CurrentColor["B"])
					if Success and typeof(Result) == "Color3" then
						if tonumber(RedInput.Input.Text) <= 255 then
							Hue, Sat, Vib = Color3.toHSV(Result)
						end
					end
				end
				Display()
			end)

			Creator.AddSignal(GreenInput.Input.FocusLost, function(Enter)
				if Enter then
					local CurrentColor = GetRGB()
					local Success, Result =
						pcall(Color3.fromRGB, CurrentColor["R"], GreenInput.Input.Text, CurrentColor["B"])
					if Success and typeof(Result) == "Color3" then
						if tonumber(GreenInput.Input.Text) <= 255 then
							Hue, Sat, Vib = Color3.toHSV(Result)
						end
					end
				end
				Display()
			end)

			Creator.AddSignal(BlueInput.Input.FocusLost, function(Enter)
				if Enter then
					local CurrentColor = GetRGB()
					local Success, Result =
						pcall(Color3.fromRGB, CurrentColor["R"], CurrentColor["G"], BlueInput.Input.Text)
					if Success and typeof(Result) == "Color3" then
						if tonumber(BlueInput.Input.Text) <= 255 then
							Hue, Sat, Vib = Color3.toHSV(Result)
						end
					end
				end
				Display()
			end)

			if Config.Transparency then
				Creator.AddSignal(AlphaInput.Input.FocusLost, function(Enter)
					if Enter then
						pcall(function()
							local Value = tonumber(AlphaInput.Input.Text)
							if Value >= 0 and Value <= 100 then
								Transparency = 1 - Value * 0.01
							end
						end)
					end
					Display()
				end)
			end

			local function HandleDrag(TriggerInput, UpdateFunc)
				local isTouch = TriggerInput.UserInputType == Enum.UserInputType.Touch
				local isMouse = TriggerInput.UserInputType == Enum.UserInputType.MouseButton1
				if not (isTouch or isMouse) then return end

				local dragging = true
				local connEnded, connChanged

				local function GetPos(input)
					if input and input.Position then
						return Vector2.new(input.Position.X, input.Position.Y)
					end
					return Vector2.new(Mouse.X, Mouse.Y)
				end

				connEnded = Creator.AddSignal(UserInputService.InputEnded, function(input)
					if (isTouch and input.UserInputType == Enum.UserInputType.Touch)
						or (isMouse and input.UserInputType == Enum.UserInputType.MouseButton1)
					then
						dragging = false
						if connEnded then connEnded:Disconnect() connEnded = nil end
						if connChanged then connChanged:Disconnect() connChanged = nil end
					end
				end)

				connChanged = Creator.AddSignal(UserInputService.InputChanged, function(input)
					if dragging and (
						(isTouch and input.UserInputType == Enum.UserInputType.Touch)
						or (isMouse and input.UserInputType == Enum.UserInputType.MouseMovement)
					) then
						UpdateFunc(GetPos(input))
					end
				end)

				UpdateFunc(GetPos(TriggerInput))
			end

			Creator.AddSignal(SatVibMap.InputBegan, function(Input)
				HandleDrag(Input, function(pos)
					local MinX = SatVibMap.AbsolutePosition.X
					local MaxX = MinX + SatVibMap.AbsoluteSize.X
					local PosX = math.clamp(pos.X, MinX, MaxX)

					local MinY = SatVibMap.AbsolutePosition.Y
					local MaxY = MinY + SatVibMap.AbsoluteSize.Y
					local PosY = math.clamp(pos.Y, MinY, MaxY)

					Sat = (PosX - MinX) / (MaxX - MinX)
					Vib = 1 - ((PosY - MinY) / (MaxY - MinY))
					Display()
				end)
			end)

			Creator.AddSignal(HueSlider.InputBegan, function(Input)
				HandleDrag(Input, function(pos)
					local MinY = HueSlider.AbsolutePosition.Y
					local MaxY = MinY + HueSlider.AbsoluteSize.Y
					local PosY = math.clamp(pos.Y, MinY, MaxY)

					Hue = ((PosY - MinY) / (MaxY - MinY))
					Display()
				end)
			end)

			if Config.Transparency then
				Creator.AddSignal(TransparencySlider.InputBegan, function(Input)
					HandleDrag(Input, function(pos)
						local MinY = TransparencySlider.AbsolutePosition.Y
						local MaxY = MinY + TransparencySlider.AbsoluteSize.Y
						local PosY = math.clamp(pos.Y, MinY, MaxY)

						Transparency = 1 - ((PosY - MinY) / (MaxY - MinY))
						Display()
					end)
				end)
			end

			Display()

			Dialog:Button("Done", function()
				Colorpicker:SetValue({ Hue, Sat, Vib }, Transparency)
			end)
			Dialog:Button("Cancel")
			Dialog:Open()
		end

		function Colorpicker:Display()
			Colorpicker.Value = Color3.fromHSV(Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib)

			DisplayFrameColor.BackgroundColor3 = Colorpicker.Value
			DisplayFrameColor.BackgroundTransparency = Colorpicker.Transparency

			Library:SafeCallback(Colorpicker.Callback, Colorpicker.Value)
			Library:SafeCallback(Colorpicker.Changed, Colorpicker.Value)
		end

		function Colorpicker:SetValue(HSV, Transparency)
			local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])

			Colorpicker.Transparency = Transparency or 0
			Colorpicker:SetHSVFromRGB(Color)
			Colorpicker:Display()
		end

		function Colorpicker:SetValueRGB(Color, Transparency)
			Colorpicker.Transparency = Transparency or 0
			Colorpicker:SetHSVFromRGB(Color)
			Colorpicker:Display()
		end

		function Colorpicker:OnChanged(Func)
			Colorpicker.Changed = Func
			Func(Colorpicker.Value)
		end

		function Colorpicker:Destroy()
			ColorpickerFrame:Destroy()
			Library.Options[Idx] = nil
		end

		Creator.AddSignal(ColorpickerFrame.Frame.MouseButton1Click, function()
			CreateColorDialog()
		end)

		Colorpicker:Display()

		Library.Options[Idx] = Colorpicker
		return Colorpicker
	end

	return Element
end)()
ElementsTable.Input = (function()
	local Element = {}
	Element.__index = Element
	Element.__type = "Input"

	function Element:New(Idx, Config)
		assert(Config.Title, "Input - Missing Title")
		Config.Callback = Config.Callback or function() end

		local Input = {
			Value = Config.Default or "",
			Numeric = Config.Numeric or false,
			Finished = Config.Finished or false,
			Callback = Config.Callback or function(Value) end,
			Type = "Input",
		}

		local InputFrame = Components.Element(Config.Title, Config.Description, self.Container, false, Config)
        Skin.StyleControl(InputFrame, "Input", Config)
		Skin.Reserve(InputFrame, 184)

		Input.SetTitle = InputFrame.SetTitle
		Input.SetDesc = InputFrame.SetDesc
		Input.Visible = InputFrame.Visible
		Input.Elements = InputFrame

		local Textbox = Components.Textbox(InputFrame.Frame, true)
		Textbox.Frame.Position = UDim2.new(1, -12, 0.5, 0)
		Textbox.Frame.AnchorPoint = Vector2.new(1, 0.5)
		Textbox.Frame.Size = UDim2.fromOffset(160, 28)
		Textbox.Frame.ZIndex = 2
		Textbox.Input.Text = Config.Default or ""
		Textbox.Input.PlaceholderText = Config.Placeholder or ""
		Textbox.MultiLine = Config.MultiLine or false

		Skin.Accessory(InputFrame, Textbox.Frame, 168, true)
        local Box = Textbox.Input

		function Input:SetValue(Text)
			if Config.MaxLength and #Text > Config.MaxLength then
				Text = Text:sub(1, Config.MaxLength)
			end

			if Input.Numeric then
				local number = tonumber(Text)
				if not number and Text:len() > 0 then
					Text = Input.Value
				end
			end

			Input.Value = Text
			Box.Text = Text

			Library:SafeCallback(Input.Callback, Input.Value)
			Library:SafeCallback(Input.Changed, Input.Value)
			-- (da bo `wait(.2)`: o che do khong-Finished, SetValue chay theo TUNG
			-- ky tu go, nen moi ky tu lai giu mot coroutine ngu 0.2s vo ich)
		end

		function Input:GetValue()
			return self.Value
		end

		if Input.Finished then
			AddSignal(Box.FocusLost, function(enter)
				if not enter then
					return
				end
				Input:SetValue(Box.Text)
			end)
		else
			AddSignal(Box:GetPropertyChangedSignal("Text"), function()
				Input:SetValue(Box.Text)
			end)
		end

		function Input:OnChanged(Func)
			Input.Changed = Func
			Func(Input.Value)
		end

		function Input:Destroy()
			InputFrame:Destroy()
			Library.Options[Idx] = nil
		end

		Library.Options[Idx] = Input

		return Input
	end

	return Element
end)()

local NotificationModule = Components.Notification
NotificationModule:Init(GUI)

local New = Creator.New

local Icons = {
	["lucide-accessibility"] = "rbxassetid://10709751939",
	["lucide-activity"] = "rbxassetid://10709752035",
	["lucide-air-vent"] = "rbxassetid://10709752131",
	["lucide-airplay"] = "rbxassetid://10709752254",
	["lucide-alarm-check"] = "rbxassetid://10709752405",
	["lucide-alarm-clock"] = "rbxassetid://10709752630",
	["lucide-alarm-clock-off"] = "rbxassetid://10709752508",
	["lucide-alarm-minus"] = "rbxassetid://10709752732",
	["lucide-alarm-plus"] = "rbxassetid://10709752825",
	["lucide-album"] = "rbxassetid://10709752906",
	["lucide-alert-circle"] = "rbxassetid://10709752996",
	["lucide-alert-octagon"] = "rbxassetid://10709753064",
	["lucide-alert-triangle"] = "rbxassetid://10709753149",
	["lucide-align-center"] = "rbxassetid://10709753570",
	["lucide-align-center-horizontal"] = "rbxassetid://10709753272",
	["lucide-align-center-vertical"] = "rbxassetid://10709753421",
	["lucide-align-end-horizontal"] = "rbxassetid://10709753692",
	["lucide-align-end-vertical"] = "rbxassetid://10709753808",
	["lucide-align-horizontal-distribute-center"] = "rbxassetid://10747779791",
	["lucide-align-horizontal-distribute-end"] = "rbxassetid://10747784534",
	["lucide-align-horizontal-distribute-start"] = "rbxassetid://10709754118",
	["lucide-align-horizontal-justify-center"] = "rbxassetid://10709754204",
	["lucide-align-horizontal-justify-end"] = "rbxassetid://10709754317",
	["lucide-align-horizontal-justify-start"] = "rbxassetid://10709754436",
	["lucide-align-horizontal-space-around"] = "rbxassetid://10709754590",
	["lucide-align-horizontal-space-between"] = "rbxassetid://10709754749",
	["lucide-align-justify"] = "rbxassetid://10709759610",
	["lucide-align-left"] = "rbxassetid://10709759764",
	["lucide-align-right"] = "rbxassetid://10709759895",
	["lucide-align-start-horizontal"] = "rbxassetid://10709760051",
	["lucide-align-start-vertical"] = "rbxassetid://10709760244",
	["lucide-align-vertical-distribute-center"] = "rbxassetid://10709760351",
	["lucide-align-vertical-distribute-end"] = "rbxassetid://10709760434",
	["lucide-align-vertical-distribute-start"] = "rbxassetid://10709760612",
	["lucide-align-vertical-justify-center"] = "rbxassetid://10709760814",
	["lucide-align-vertical-justify-end"] = "rbxassetid://10709761003",
	["lucide-align-vertical-justify-start"] = "rbxassetid://10709761176",
	["lucide-align-vertical-space-around"] = "rbxassetid://10709761324",
	["lucide-align-vertical-space-between"] = "rbxassetid://10709761434",
	["lucide-anchor"] = "rbxassetid://10709761530",
	["lucide-angry"] = "rbxassetid://10709761629",
	["lucide-annoyed"] = "rbxassetid://10709761722",
	["lucide-aperture"] = "rbxassetid://10709761813",
	["lucide-apple"] = "rbxassetid://10709761889",
	["lucide-archive"] = "rbxassetid://10709762233",
	["lucide-archive-restore"] = "rbxassetid://10709762058",
	["lucide-armchair"] = "rbxassetid://10709762327",
	["lucide-anvil"] = "rbxassetid://77943964625400",
	["lucide-arrow-big-down"] = "rbxassetid://10747796644",
	["lucide-arrow-big-left"] = "rbxassetid://10709762574",
	["lucide-arrow-big-right"] = "rbxassetid://10709762727",
	["lucide-arrow-big-up"] = "rbxassetid://10709762879",
	["lucide-arrow-down"] = "rbxassetid://10709767827",
	["lucide-arrow-down-circle"] = "rbxassetid://10709763034",
	["lucide-arrow-down-left"] = "rbxassetid://10709767656",
	["lucide-arrow-down-right"] = "rbxassetid://10709767750",
	["lucide-arrow-left"] = "rbxassetid://10709768114",
	["lucide-arrow-left-circle"] = "rbxassetid://10709767936",
	["lucide-arrow-left-right"] = "rbxassetid://10709768019",
	["lucide-arrow-right"] = "rbxassetid://10709768347",
	["lucide-arrow-right-circle"] = "rbxassetid://10709768226",
	["lucide-arrow-up"] = "rbxassetid://10709768939",
	["lucide-arrow-up-circle"] = "rbxassetid://10709768432",
	["lucide-arrow-up-down"] = "rbxassetid://10709768538",
	["lucide-arrow-up-left"] = "rbxassetid://10709768661",
	["lucide-arrow-up-right"] = "rbxassetid://10709768787",
	["lucide-asterisk"] = "rbxassetid://10709769095",
	["lucide-at-sign"] = "rbxassetid://10709769286",
	["lucide-award"] = "rbxassetid://10709769406",
	["lucide-axe"] = "rbxassetid://10709769508",
	["lucide-axis-3d"] = "rbxassetid://10709769598",
	["lucide-baby"] = "rbxassetid://10709769732",
	["lucide-backpack"] = "rbxassetid://10709769841",
	["lucide-baggage-claim"] = "rbxassetid://10709769935",
	["lucide-banana"] = "rbxassetid://10709770005",
	["lucide-banknote"] = "rbxassetid://10709770178",
	["lucide-bar-chart"] = "rbxassetid://10709773755",
	["lucide-bar-chart-2"] = "rbxassetid://10709770317",
	["lucide-bar-chart-3"] = "rbxassetid://10709770431",
	["lucide-bar-chart-4"] = "rbxassetid://10709770560",
	["lucide-bar-chart-horizontal"] = "rbxassetid://10709773669",
	["lucide-barcode"] = "rbxassetid://10747360675",
	["lucide-baseline"] = "rbxassetid://10709773863",
	["lucide-bath"] = "rbxassetid://10709773963",
	["lucide-battery"] = "rbxassetid://10709774640",
	["lucide-battery-charging"] = "rbxassetid://10709774068",
	["lucide-battery-full"] = "rbxassetid://10709774206",
	["lucide-battery-low"] = "rbxassetid://10709774370",
	["lucide-battery-medium"] = "rbxassetid://10709774513",
	["lucide-beaker"] = "rbxassetid://10709774756",
	["lucide-bed"] = "rbxassetid://10709775036",
	["lucide-bed-double"] = "rbxassetid://10709774864",
	["lucide-bed-single"] = "rbxassetid://10709774968",
	["lucide-beer"] = "rbxassetid://10709775167",
	["lucide-bell"] = "rbxassetid://10709775704",
	["lucide-bell-minus"] = "rbxassetid://10709775241",
	["lucide-bell-off"] = "rbxassetid://10709775320",
	["lucide-bell-plus"] = "rbxassetid://10709775448",
	["lucide-bell-ring"] = "rbxassetid://10709775560",
	["lucide-bike"] = "rbxassetid://10709775894",
	["lucide-binary"] = "rbxassetid://10709776050",
	["lucide-bitcoin"] = "rbxassetid://10709776126",
	["lucide-bluetooth"] = "rbxassetid://10709776655",
	["lucide-bluetooth-connected"] = "rbxassetid://10709776240",
	["lucide-bluetooth-off"] = "rbxassetid://10709776344",
	["lucide-bluetooth-searching"] = "rbxassetid://10709776501",
	["lucide-bold"] = "rbxassetid://10747813908",
	["lucide-bomb"] = "rbxassetid://10709781460",
	["lucide-bone"] = "rbxassetid://10709781605",
	["lucide-book"] = "rbxassetid://10709781824",
	["lucide-book-open"] = "rbxassetid://10709781717",
	["lucide-bookmark"] = "rbxassetid://10709782154",
	["lucide-bookmark-minus"] = "rbxassetid://10709781919",
	["lucide-bookmark-plus"] = "rbxassetid://10709782044",
	["lucide-bot"] = "rbxassetid://10709782230",
	["lucide-box"] = "rbxassetid://10709782497",
	["lucide-box-select"] = "rbxassetid://10709782342",
	["lucide-boxes"] = "rbxassetid://10709782582",
	["lucide-briefcase"] = "rbxassetid://10709782662",
	["lucide-brush"] = "rbxassetid://10709782758",
	["lucide-bug"] = "rbxassetid://10709782845",
	["lucide-building"] = "rbxassetid://10709783051",
	["lucide-building-2"] = "rbxassetid://10709782939",
	["lucide-bus"] = "rbxassetid://10709783137",
	["lucide-cake"] = "rbxassetid://10709783217",
	["lucide-calculator"] = "rbxassetid://10709783311",
	["lucide-calendar"] = "rbxassetid://10709789505",
	["lucide-calendar-check"] = "rbxassetid://10709783474",
	["lucide-calendar-check-2"] = "rbxassetid://10709783392",
	["lucide-calendar-clock"] = "rbxassetid://10709783577",
	["lucide-calendar-days"] = "rbxassetid://10709783673",
	["lucide-calendar-heart"] = "rbxassetid://10709783835",
	["lucide-calendar-minus"] = "rbxassetid://10709783959",
	["lucide-calendar-off"] = "rbxassetid://10709788784",
	["lucide-calendar-plus"] = "rbxassetid://10709788937",
	["lucide-calendar-range"] = "rbxassetid://10709789053",
	["lucide-calendar-search"] = "rbxassetid://10709789200",
	["lucide-calendar-x"] = "rbxassetid://10709789407",
	["lucide-calendar-x-2"] = "rbxassetid://10709789329",
	["lucide-camera"] = "rbxassetid://10709789686",
	["lucide-camera-off"] = "rbxassetid://10747822677",
	["lucide-car"] = "rbxassetid://10709789810",
	["lucide-carrot"] = "rbxassetid://10709789960",
	["lucide-cast"] = "rbxassetid://10709790097",
	["lucide-charge"] = "rbxassetid://10709790202",
	["lucide-check"] = "rbxassetid://10709790644",
	["lucide-check-circle"] = "rbxassetid://10709790387",
	["lucide-check-circle-2"] = "rbxassetid://10709790298",
	["lucide-check-square"] = "rbxassetid://10709790537",
	["lucide-chef-hat"] = "rbxassetid://10709790757",
	["lucide-cherry"] = "rbxassetid://10709790875",
	["lucide-chevron-down"] = "rbxassetid://10709790948",
	["lucide-chevron-first"] = "rbxassetid://10709791015",
	["lucide-chevron-last"] = "rbxassetid://10709791130",
	["lucide-chevron-left"] = "rbxassetid://10709791281",
	["lucide-chevron-right"] = "rbxassetid://10709791437",
	["lucide-chevron-up"] = "rbxassetid://10709791523",
	["lucide-chevrons-down"] = "rbxassetid://10709796864",
	["lucide-chevrons-down-up"] = "rbxassetid://10709791632",
	["lucide-chevrons-left"] = "rbxassetid://10709797151",
	["lucide-chevrons-left-right"] = "rbxassetid://10709797006",
	["lucide-chevrons-right"] = "rbxassetid://10709797382",
	["lucide-chevrons-right-left"] = "rbxassetid://10709797274",
	["lucide-chevrons-up"] = "rbxassetid://10709797622",
	["lucide-chevrons-up-down"] = "rbxassetid://10709797508",
	["lucide-chrome"] = "rbxassetid://10709797725",
	["lucide-circle"] = "rbxassetid://10709798174",
	["lucide-circle-dot"] = "rbxassetid://10709797837",
	["lucide-circle-ellipsis"] = "rbxassetid://10709797985",
	["lucide-circle-slashed"] = "rbxassetid://10709798100",
	["lucide-citrus"] = "rbxassetid://10709798276",
	["lucide-clapperboard"] = "rbxassetid://10709798350",
	["lucide-clipboard"] = "rbxassetid://10709799288",
	["lucide-clipboard-check"] = "rbxassetid://10709798443",
	["lucide-clipboard-copy"] = "rbxassetid://10709798574",
	["lucide-clipboard-edit"] = "rbxassetid://10709798682",
	["lucide-clipboard-list"] = "rbxassetid://10709798792",
	["lucide-clipboard-signature"] = "rbxassetid://10709798890",
	["lucide-clipboard-type"] = "rbxassetid://10709798999",
	["lucide-clipboard-x"] = "rbxassetid://10709799124",
	["lucide-clock"] = "rbxassetid://10709805144",
	["lucide-clock-1"] = "rbxassetid://10709799535",
	["lucide-clock-10"] = "rbxassetid://10709799718",
	["lucide-clock-11"] = "rbxassetid://10709799818",
	["lucide-clock-12"] = "rbxassetid://10709799962",
	["lucide-clock-2"] = "rbxassetid://10709803876",
	["lucide-clock-3"] = "rbxassetid://10709803989",
	["lucide-clock-4"] = "rbxassetid://10709804164",
	["lucide-clock-5"] = "rbxassetid://10709804291",
	["lucide-clock-6"] = "rbxassetid://10709804435",
	["lucide-clock-7"] = "rbxassetid://10709804599",
	["lucide-clock-8"] = "rbxassetid://10709804784",
	["lucide-clock-9"] = "rbxassetid://10709804996",
	["lucide-cloud"] = "rbxassetid://10709806740",
	["lucide-cloud-cog"] = "rbxassetid://10709805262",
	["lucide-cloud-drizzle"] = "rbxassetid://10709805371",
	["lucide-cloud-fog"] = "rbxassetid://10709805477",
	["lucide-cloud-hail"] = "rbxassetid://10709805596",
	["lucide-cloud-lightning"] = "rbxassetid://10709805727",
	["lucide-cloud-moon"] = "rbxassetid://10709805942",
	["lucide-cloud-moon-rain"] = "rbxassetid://10709805838",
	["lucide-cloud-off"] = "rbxassetid://10709806060",
	["lucide-cloud-rain"] = "rbxassetid://10709806277",
	["lucide-cloud-rain-wind"] = "rbxassetid://10709806166",
	["lucide-cloud-snow"] = "rbxassetid://10709806374",
	["lucide-cloud-sun"] = "rbxassetid://10709806631",
	["lucide-cloud-sun-rain"] = "rbxassetid://10709806475",
	["lucide-cloudy"] = "rbxassetid://10709806859",
	["lucide-clover"] = "rbxassetid://10709806995",
	["lucide-code"] = "rbxassetid://10709810463",
	["lucide-code-2"] = "rbxassetid://10709807111",
	["lucide-codepen"] = "rbxassetid://10709810534",
	["lucide-codesandbox"] = "rbxassetid://10709810676",
	["lucide-coffee"] = "rbxassetid://10709810814",
	["lucide-cog"] = "rbxassetid://10709810948",
	["lucide-coins"] = "rbxassetid://10709811110",
	["lucide-columns"] = "rbxassetid://10709811261",
	["lucide-command"] = "rbxassetid://10709811365",
	["lucide-compass"] = "rbxassetid://10709811445",
	["lucide-component"] = "rbxassetid://10709811595",
	["lucide-concierge-bell"] = "rbxassetid://10709811706",
	["lucide-connection"] = "rbxassetid://10747361219",
	["lucide-contact"] = "rbxassetid://10709811834",
	["lucide-contrast"] = "rbxassetid://10709811939",
	["lucide-cookie"] = "rbxassetid://10709812067",
	["lucide-copy"] = "rbxassetid://10709812159",
	["lucide-copyleft"] = "rbxassetid://10709812251",
	["lucide-copyright"] = "rbxassetid://10709812311",
	["lucide-corner-down-left"] = "rbxassetid://10709812396",
	["lucide-corner-down-right"] = "rbxassetid://10709812485",
	["lucide-corner-left-down"] = "rbxassetid://10709812632",
	["lucide-corner-left-up"] = "rbxassetid://10709812784",
	["lucide-corner-right-down"] = "rbxassetid://10709812939",
	["lucide-corner-right-up"] = "rbxassetid://10709813094",
	["lucide-corner-up-left"] = "rbxassetid://10709813185",
	["lucide-corner-up-right"] = "rbxassetid://10709813281",
	["lucide-cpu"] = "rbxassetid://10709813383",
	["lucide-croissant"] = "rbxassetid://10709818125",
	["lucide-crop"] = "rbxassetid://10709818245",
	["lucide-cross"] = "rbxassetid://10709818399",
	["lucide-crosshair"] = "rbxassetid://10709818534",
	["lucide-crown"] = "rbxassetid://10709818626",
	["lucide-cup-soda"] = "rbxassetid://10709818763",
	["lucide-curly-braces"] = "rbxassetid://10709818847",
	["lucide-currency"] = "rbxassetid://10709818931",
	["lucide-container"] = "rbxassetid://17466205552",
	["lucide-database"] = "rbxassetid://10709818996",
	["lucide-delete"] = "rbxassetid://10709819059",
	["lucide-diamond"] = "rbxassetid://10709819149",
	["lucide-dice-1"] = "rbxassetid://10709819266",
	["lucide-dice-2"] = "rbxassetid://10709819361",
	["lucide-dice-3"] = "rbxassetid://10709819508",
	["lucide-dice-4"] = "rbxassetid://10709819670",
	["lucide-dice-5"] = "rbxassetid://10709819801",
	["lucide-dice-6"] = "rbxassetid://10709819896",
	["lucide-dices"] = "rbxassetid://10723343321",
	["lucide-diff"] = "rbxassetid://10723343416",
	["lucide-disc"] = "rbxassetid://10723343537",
	["lucide-divide"] = "rbxassetid://10723343805",
	["lucide-divide-circle"] = "rbxassetid://10723343636",
	["lucide-divide-square"] = "rbxassetid://10723343737",
	["lucide-dollar-sign"] = "rbxassetid://10723343958",
	["lucide-download"] = "rbxassetid://10723344270",
	["lucide-download-cloud"] = "rbxassetid://10723344088",
	["lucide-door-open"] = "rbxassetid://124179241653522",
	["lucide-droplet"] = "rbxassetid://10723344432",
	["lucide-droplets"] = "rbxassetid://10734883356",
	["lucide-drumstick"] = "rbxassetid://10723344737",
	["lucide-edit"] = "rbxassetid://10734883598",
	["lucide-edit-2"] = "rbxassetid://10723344885",
	["lucide-edit-3"] = "rbxassetid://10723345088",
	["lucide-egg"] = "rbxassetid://10723345518",
	["lucide-egg-fried"] = "rbxassetid://10723345347",
	["lucide-electricity"] = "rbxassetid://10723345749",
	["lucide-electricity-off"] = "rbxassetid://10723345643",
	["lucide-equal"] = "rbxassetid://10723345990",
	["lucide-equal-not"] = "rbxassetid://10723345866",
	["lucide-eraser"] = "rbxassetid://10723346158",
	["lucide-euro"] = "rbxassetid://10723346372",
	["lucide-expand"] = "rbxassetid://10723346553",
	["lucide-external-link"] = "rbxassetid://10723346684",
	["lucide-eye"] = "rbxassetid://10723346959",
	["lucide-eye-off"] = "rbxassetid://10723346871",
	["lucide-factory"] = "rbxassetid://10723347051",
	["lucide-fan"] = "rbxassetid://10723354359",
	["lucide-fast-forward"] = "rbxassetid://10723354521",
	["lucide-feather"] = "rbxassetid://10723354671",
	["lucide-figma"] = "rbxassetid://10723354801",
	["lucide-file"] = "rbxassetid://10723374641",
	["lucide-file-archive"] = "rbxassetid://10723354921",
	["lucide-file-audio"] = "rbxassetid://10723355148",
	["lucide-file-audio-2"] = "rbxassetid://10723355026",
	["lucide-file-axis-3d"] = "rbxassetid://10723355272",
	["lucide-file-badge"] = "rbxassetid://10723355622",
	["lucide-file-badge-2"] = "rbxassetid://10723355451",
	["lucide-file-bar-chart"] = "rbxassetid://10723355887",
	["lucide-file-bar-chart-2"] = "rbxassetid://10723355746",
	["lucide-file-box"] = "rbxassetid://10723355989",
	["lucide-file-check"] = "rbxassetid://10723356210",
	["lucide-file-check-2"] = "rbxassetid://10723356100",
	["lucide-file-clock"] = "rbxassetid://10723356329",
	["lucide-file-code"] = "rbxassetid://10723356507",
	["lucide-file-cog"] = "rbxassetid://10723356830",
	["lucide-file-cog-2"] = "rbxassetid://10723356676",
	["lucide-file-diff"] = "rbxassetid://10723357039",
	["lucide-file-digit"] = "rbxassetid://10723357151",
	["lucide-file-down"] = "rbxassetid://10723357322",
	["lucide-file-edit"] = "rbxassetid://10723357495",
	["lucide-file-heart"] = "rbxassetid://10723357637",
	["lucide-file-image"] = "rbxassetid://10723357790",
	["lucide-file-input"] = "rbxassetid://10723357933",
	["lucide-file-json"] = "rbxassetid://10723364435",
	["lucide-file-json-2"] = "rbxassetid://10723364361",
	["lucide-file-key"] = "rbxassetid://10723364605",
	["lucide-file-key-2"] = "rbxassetid://10723364515",
	["lucide-file-line-chart"] = "rbxassetid://10723364725",
	["lucide-file-lock"] = "rbxassetid://10723364957",
	["lucide-file-lock-2"] = "rbxassetid://10723364861",
	["lucide-file-minus"] = "rbxassetid://10723365254",
	["lucide-file-minus-2"] = "rbxassetid://10723365086",
	["lucide-file-output"] = "rbxassetid://10723365457",
	["lucide-file-pie-chart"] = "rbxassetid://10723365598",
	["lucide-file-plus"] = "rbxassetid://10723365877",
	["lucide-file-plus-2"] = "rbxassetid://10723365766",
	["lucide-file-question"] = "rbxassetid://10723365987",
	["lucide-file-scan"] = "rbxassetid://10723366167",
	["lucide-file-search"] = "rbxassetid://10723366550",
	["lucide-file-search-2"] = "rbxassetid://10723366340",
	["lucide-file-signature"] = "rbxassetid://10723366741",
	["lucide-file-spreadsheet"] = "rbxassetid://10723366962",
	["lucide-file-symlink"] = "rbxassetid://10723367098",
	["lucide-file-terminal"] = "rbxassetid://10723367244",
	["lucide-file-text"] = "rbxassetid://10723367380",
	["lucide-file-type"] = "rbxassetid://10723367606",
	["lucide-file-type-2"] = "rbxassetid://10723367509",
	["lucide-file-up"] = "rbxassetid://10723367734",
	["lucide-file-video"] = "rbxassetid://10723373884",
	["lucide-file-video-2"] = "rbxassetid://10723367834",
	["lucide-file-volume"] = "rbxassetid://10723374172",
	["lucide-file-volume-2"] = "rbxassetid://10723374030",
	["lucide-file-warning"] = "rbxassetid://10723374276",
	["lucide-file-x"] = "rbxassetid://10723374544",
	["lucide-file-x-2"] = "rbxassetid://10723374378",
	["lucide-files"] = "rbxassetid://10723374759",
	["lucide-film"] = "rbxassetid://10723374981",
	["lucide-filter"] = "rbxassetid://10723375128",
	["lucide-fingerprint"] = "rbxassetid://10723375250",
	["lucide-flag"] = "rbxassetid://10723375890",
	["lucide-flag-off"] = "rbxassetid://10723375443",
	["lucide-flag-triangle-left"] = "rbxassetid://10723375608",
	["lucide-flag-triangle-right"] = "rbxassetid://10723375727",
	["lucide-flame"] = "rbxassetid://10723376114",
	["lucide-flashlight"] = "rbxassetid://10723376471",
	["lucide-flashlight-off"] = "rbxassetid://10723376365",
	["lucide-flask-conical"] = "rbxassetid://10734883986",
	["lucide-flask-round"] = "rbxassetid://10723376614",
	["lucide-flip-horizontal"] = "rbxassetid://10723376884",
	["lucide-flip-horizontal-2"] = "rbxassetid://10723376745",
	["lucide-flip-vertical"] = "rbxassetid://10723377138",
	["lucide-flip-vertical-2"] = "rbxassetid://10723377026",
	["lucide-flower"] = "rbxassetid://10747830374",
	["lucide-flower-2"] = "rbxassetid://10723377305",
	["lucide-focus"] = "rbxassetid://10723377537",
	["lucide-folder"] = "rbxassetid://10723387563",
	["lucide-folder-archive"] = "rbxassetid://10723384478",
	["lucide-folder-check"] = "rbxassetid://10723384605",
	["lucide-folder-clock"] = "rbxassetid://10723384731",
	["lucide-folder-closed"] = "rbxassetid://10723384893",
	["lucide-folder-cog"] = "rbxassetid://10723385213",
	["lucide-folder-cog-2"] = "rbxassetid://10723385036",
	["lucide-folder-down"] = "rbxassetid://10723385338",
	["lucide-folder-edit"] = "rbxassetid://10723385445",
	["lucide-folder-heart"] = "rbxassetid://10723385545",
	["lucide-folder-input"] = "rbxassetid://10723385721",
	["lucide-folder-key"] = "rbxassetid://10723385848",
	["lucide-folder-lock"] = "rbxassetid://10723386005",
	["lucide-folder-minus"] = "rbxassetid://10723386127",
	["lucide-folder-open"] = "rbxassetid://10723386277",
	["lucide-folder-output"] = "rbxassetid://10723386386",
	["lucide-folder-plus"] = "rbxassetid://10723386531",
	["lucide-folder-search"] = "rbxassetid://10723386787",
	["lucide-folder-search-2"] = "rbxassetid://10723386674",
	["lucide-folder-symlink"] = "rbxassetid://10723386930",
	["lucide-folder-tree"] = "rbxassetid://10723387085",
	["lucide-folder-up"] = "rbxassetid://10723387265",
	["lucide-folder-x"] = "rbxassetid://10723387448",
	["lucide-folders"] = "rbxassetid://10723387721",
	["lucide-form-input"] = "rbxassetid://10723387841",
	["lucide-forward"] = "rbxassetid://10723388016",
	["lucide-frame"] = "rbxassetid://10723394389",
	["lucide-framer"] = "rbxassetid://10723394565",
	["lucide-frown"] = "rbxassetid://10723394681",
	["lucide-fuel"] = "rbxassetid://10723394846",
	["lucide-function-square"] = "rbxassetid://10723395041",
	["lucide-gamepad"] = "rbxassetid://10723395457",
	["lucide-gamepad-2"] = "rbxassetid://10723395215",
	["lucide-gauge"] = "rbxassetid://10723395708",
	["lucide-gavel"] = "rbxassetid://10723395896",
	["lucide-gem"] = "rbxassetid://10723396000",
	["lucide-ghost"] = "rbxassetid://10723396107",
	["lucide-gift"] = "rbxassetid://10723396402",
	["lucide-gift-card"] = "rbxassetid://10723396225",
	["lucide-git-branch"] = "rbxassetid://10723396676",
	["lucide-git-branch-plus"] = "rbxassetid://10723396542",
	["lucide-git-commit"] = "rbxassetid://10723396812",
	["lucide-git-compare"] = "rbxassetid://10723396954",
	["lucide-git-fork"] = "rbxassetid://10723397049",
	["lucide-git-merge"] = "rbxassetid://10723397165",
	["lucide-git-pull-request"] = "rbxassetid://10723397431",
	["lucide-git-pull-request-closed"] = "rbxassetid://10723397268",
	["lucide-git-pull-request-draft"] = "rbxassetid://10734884302",
	["lucide-glass"] = "rbxassetid://10723397788",
	["lucide-glass-2"] = "rbxassetid://10723397529",
	["lucide-glass-water"] = "rbxassetid://10723397678",
	["lucide-glasses"] = "rbxassetid://10723397895",
	["lucide-globe"] = "rbxassetid://10723404337",
	["lucide-globe-2"] = "rbxassetid://10723398002",
	["lucide-grab"] = "rbxassetid://10723404472",
	["lucide-graduation-cap"] = "rbxassetid://10723404691",
	["lucide-grape"] = "rbxassetid://10723404822",
	["lucide-grid"] = "rbxassetid://10723404936",
	["lucide-grip-horizontal"] = "rbxassetid://10723405089",
	["lucide-grip-vertical"] = "rbxassetid://10723405236",
	["lucide-hammer"] = "rbxassetid://10723405360",
	["lucide-hand"] = "rbxassetid://10723405649",
	["lucide-hand-metal"] = "rbxassetid://10723405508",
	["lucide-hard-drive"] = "rbxassetid://10723405749",
	["lucide-hard-hat"] = "rbxassetid://10723405859",
	["lucide-hash"] = "rbxassetid://10723405975",
	["lucide-haze"] = "rbxassetid://10723406078",
	["lucide-headphones"] = "rbxassetid://10723406165",
	["lucide-heart"] = "rbxassetid://10723406885",
	["lucide-heart-crack"] = "rbxassetid://10723406299",
	["lucide-heart-handshake"] = "rbxassetid://10723406480",
	["lucide-heart-off"] = "rbxassetid://10723406662",
	["lucide-heart-pulse"] = "rbxassetid://10723406795",
	["lucide-help-circle"] = "rbxassetid://10723406988",
	["lucide-hexagon"] = "rbxassetid://10723407092",
	["lucide-highlighter"] = "rbxassetid://10723407192",
	["lucide-history"] = "rbxassetid://10723407335",
	["lucide-home"] = "rbxassetid://10723407389",
	["lucide-hourglass"] = "rbxassetid://10723407498",
	["lucide-ice-cream"] = "rbxassetid://10723414308",
	["lucide-image"] = "rbxassetid://10723415040",
	["lucide-image-minus"] = "rbxassetid://10723414487",
	["lucide-image-off"] = "rbxassetid://10723414677",
	["lucide-image-plus"] = "rbxassetid://10723414827",
	["lucide-import"] = "rbxassetid://10723415205",
	["lucide-inbox"] = "rbxassetid://10723415335",
	["lucide-indent"] = "rbxassetid://10723415494",
	["lucide-indian-rupee"] = "rbxassetid://10723415642",
	["lucide-infinity"] = "rbxassetid://10723415766",
	["lucide-info"] = "rbxassetid://10723415903",
	["lucide-inspect"] = "rbxassetid://10723416057",
	["lucide-italic"] = "rbxassetid://10723416195",
	["lucide-japanese-yen"] = "rbxassetid://10723416363",
	["lucide-joystick"] = "rbxassetid://10723416527",
	["lucide-key"] = "rbxassetid://10723416652",
	["lucide-keyboard"] = "rbxassetid://10723416765",
	["lucide-lamp"] = "rbxassetid://10723417513",
	["lucide-lamp-ceiling"] = "rbxassetid://10723416922",
	["lucide-lamp-desk"] = "rbxassetid://10723417016",
	["lucide-lamp-floor"] = "rbxassetid://10723417131",
	["lucide-lamp-wall-down"] = "rbxassetid://10723417240",
	["lucide-lamp-wall-up"] = "rbxassetid://10723417356",
	["lucide-landmark"] = "rbxassetid://10723417608",
	["lucide-languages"] = "rbxassetid://10723417703",
	["lucide-laptop"] = "rbxassetid://10723423881",
	["lucide-laptop-2"] = "rbxassetid://10723417797",
	["lucide-lasso"] = "rbxassetid://10723424235",
	["lucide-lasso-select"] = "rbxassetid://10723424058",
	["lucide-laugh"] = "rbxassetid://10723424372",
	["lucide-layers"] = "rbxassetid://10723424505",
	["lucide-layout"] = "rbxassetid://10723425376",
	["lucide-layout-dashboard"] = "rbxassetid://10723424646",
	["lucide-layout-grid"] = "rbxassetid://10723424838",
	["lucide-layout-list"] = "rbxassetid://10723424963",
	["lucide-layout-template"] = "rbxassetid://10723425187",
	["lucide-leaf"] = "rbxassetid://10723425539",
	["lucide-library"] = "rbxassetid://10723425615",
	["lucide-life-buoy"] = "rbxassetid://10723425685",
	["lucide-lightbulb"] = "rbxassetid://10723425852",
	["lucide-lightbulb-off"] = "rbxassetid://10723425762",
	["lucide-line-chart"] = "rbxassetid://10723426393",
	["lucide-link"] = "rbxassetid://10723426722",
	["lucide-link-2"] = "rbxassetid://10723426595",
	["lucide-link-2-off"] = "rbxassetid://10723426513",
	["lucide-list"] = "rbxassetid://10723433811",
	["lucide-list-checks"] = "rbxassetid://10734884548",
	["lucide-list-end"] = "rbxassetid://10723426886",
	["lucide-list-minus"] = "rbxassetid://10723426986",
	["lucide-list-music"] = "rbxassetid://10723427081",
	["lucide-list-ordered"] = "rbxassetid://10723427199",
	["lucide-list-plus"] = "rbxassetid://10723427334",
	["lucide-list-start"] = "rbxassetid://10723427494",
	["lucide-list-video"] = "rbxassetid://10723427619",
	["lucide-list-todo"] = "rbxassetid://17376008003",
	["lucide-list-x"] = "rbxassetid://10723433655",
	["lucide-loader"] = "rbxassetid://10723434070",
	["lucide-loader-2"] = "rbxassetid://10723433935",
	["lucide-locate"] = "rbxassetid://10723434557",
	["lucide-locate-fixed"] = "rbxassetid://10723434236",
	["lucide-locate-off"] = "rbxassetid://10723434379",
	["lucide-lock"] = "rbxassetid://10723434711",
	["lucide-log-in"] = "rbxassetid://10723434830",
	["lucide-log-out"] = "rbxassetid://10723434906",
	["lucide-luggage"] = "rbxassetid://10723434993",
	["lucide-magnet"] = "rbxassetid://10723435069",
	["lucide-mail"] = "rbxassetid://10734885430",
	["lucide-mail-check"] = "rbxassetid://10723435182",
	["lucide-mail-minus"] = "rbxassetid://10723435261",
	["lucide-mail-open"] = "rbxassetid://10723435342",
	["lucide-mail-plus"] = "rbxassetid://10723435443",
	["lucide-mail-question"] = "rbxassetid://10723435515",
	["lucide-mail-search"] = "rbxassetid://10734884739",
	["lucide-mail-warning"] = "rbxassetid://10734885015",
	["lucide-mail-x"] = "rbxassetid://10734885247",
	["lucide-mails"] = "rbxassetid://10734885614",
	["lucide-map"] = "rbxassetid://10734886202",
	["lucide-map-pin"] = "rbxassetid://10734886004",
	["lucide-map-pin-off"] = "rbxassetid://10734885803",
	["lucide-maximize"] = "rbxassetid://10734886735",
	["lucide-maximize-2"] = "rbxassetid://10734886496",
	["lucide-medal"] = "rbxassetid://10734887072",
	["lucide-megaphone"] = "rbxassetid://10734887454",
	["lucide-megaphone-off"] = "rbxassetid://10734887311",
	["lucide-meh"] = "rbxassetid://10734887603",
	["lucide-menu"] = "rbxassetid://10734887784",
	["lucide-message-circle"] = "rbxassetid://10734888000",
	["lucide-message-square"] = "rbxassetid://10734888228",
	["lucide-mic"] = "rbxassetid://10734888864",
	["lucide-mic-2"] = "rbxassetid://10734888430",
	["lucide-mic-off"] = "rbxassetid://10734888646",
	["lucide-microscope"] = "rbxassetid://10734889106",
	["lucide-microwave"] = "rbxassetid://10734895076",
	["lucide-milestone"] = "rbxassetid://10734895310",
	["lucide-minimize"] = "rbxassetid://10734895698",
	["lucide-minimize-2"] = "rbxassetid://10734895530",
	["lucide-minus"] = "rbxassetid://10734896206",
	["lucide-minus-circle"] = "rbxassetid://10734895856",
	["lucide-minus-square"] = "rbxassetid://10734896029",
	["lucide-monitor"] = "rbxassetid://10734896881",
	["lucide-monitor-off"] = "rbxassetid://10734896360",
	["lucide-monitor-speaker"] = "rbxassetid://10734896512",
	["lucide-moon"] = "rbxassetid://10734897102",
	["lucide-more-horizontal"] = "rbxassetid://10734897250",
	["lucide-more-vertical"] = "rbxassetid://10734897387",
	["lucide-mountain"] = "rbxassetid://10734897956",
	["lucide-mountain-snow"] = "rbxassetid://10734897665",
	["lucide-mouse"] = "rbxassetid://10734898592",
	["lucide-mouse-pointer"] = "rbxassetid://10734898476",
	["lucide-mouse-pointer-2"] = "rbxassetid://10734898194",
	["lucide-mouse-pointer-click"] = "rbxassetid://10734898355",
	["lucide-move"] = "rbxassetid://10734900011",
	["lucide-move-3d"] = "rbxassetid://10734898756",
	["lucide-move-diagonal"] = "rbxassetid://10734899164",
	["lucide-move-diagonal-2"] = "rbxassetid://10734898934",
	["lucide-move-horizontal"] = "rbxassetid://10734899414",
	["lucide-move-vertical"] = "rbxassetid://10734899821",
	["lucide-music"] = "rbxassetid://10734905958",
	["lucide-music-2"] = "rbxassetid://10734900215",
	["lucide-music-3"] = "rbxassetid://10734905665",
	["lucide-music-4"] = "rbxassetid://10734905823",
	["lucide-navigation"] = "rbxassetid://10734906744",
	["lucide-navigation-2"] = "rbxassetid://10734906332",
	["lucide-navigation-2-off"] = "rbxassetid://10734906144",
	["lucide-navigation-off"] = "rbxassetid://10734906580",
	["lucide-network"] = "rbxassetid://10734906975",
	["lucide-newspaper"] = "rbxassetid://10734907168",
	["lucide-octagon"] = "rbxassetid://10734907361",
	["lucide-option"] = "rbxassetid://10734907649",
	["lucide-outdent"] = "rbxassetid://10734907933",
	["lucide-package"] = "rbxassetid://10734909540",
	["lucide-package-2"] = "rbxassetid://10734908151",
	["lucide-package-check"] = "rbxassetid://10734908384",
	["lucide-package-minus"] = "rbxassetid://10734908626",
	["lucide-package-open"] = "rbxassetid://10734908793",
	["lucide-package-plus"] = "rbxassetid://10734909016",
	["lucide-package-search"] = "rbxassetid://10734909196",
	["lucide-package-x"] = "rbxassetid://10734909375",
	["lucide-paint-bucket"] = "rbxassetid://10734909847",
	["lucide-paintbrush"] = "rbxassetid://10734910187",
	["lucide-paintbrush-2"] = "rbxassetid://10734910030",
	["lucide-palette"] = "rbxassetid://10734910430",
	["lucide-palmtree"] = "rbxassetid://10734910680",
	["lucide-paperclip"] = "rbxassetid://10734910927",
	["lucide-party-popper"] = "rbxassetid://10734918735",
	["lucide-pause"] = "rbxassetid://10734919336",
	["lucide-pause-circle"] = "rbxassetid://10735024209",
	["lucide-pause-octagon"] = "rbxassetid://10734919143",
	["lucide-pen-tool"] = "rbxassetid://10734919503",
	["lucide-pencil"] = "rbxassetid://10734919691",
	["lucide-percent"] = "rbxassetid://10734919919",
	["lucide-person-standing"] = "rbxassetid://10734920149",
	["lucide-phone"] = "rbxassetid://10734921524",
	["lucide-phone-call"] = "rbxassetid://10734920305",
	["lucide-phone-forwarded"] = "rbxassetid://10734920508",
	["lucide-phone-incoming"] = "rbxassetid://10734920694",
	["lucide-phone-missed"] = "rbxassetid://10734920845",
	["lucide-phone-off"] = "rbxassetid://10734921077",
	["lucide-phone-outgoing"] = "rbxassetid://10734921288",
	["lucide-pie-chart"] = "rbxassetid://10734921727",
	["lucide-piggy-bank"] = "rbxassetid://10734921935",
	["lucide-pin"] = "rbxassetid://10734922324",
	["lucide-pin-off"] = "rbxassetid://10734922180",
	["lucide-pipette"] = "rbxassetid://10734922497",
	["lucide-pizza"] = "rbxassetid://10734922774",
	["lucide-plane"] = "rbxassetid://10734922971",
	["lucide-plane-landing"] = "rbxassetid://17376029914",
	["lucide-play"] = "rbxassetid://10734923549",
	["lucide-play-circle"] = "rbxassetid://10734923214",
	["lucide-plus"] = "rbxassetid://10734924532",
	["lucide-plus-circle"] = "rbxassetid://10734923868",
	["lucide-plus-square"] = "rbxassetid://10734924219",
	["lucide-podcast"] = "rbxassetid://10734929553",
	["lucide-pointer"] = "rbxassetid://10734929723",
	["lucide-pound-sterling"] = "rbxassetid://10734929981",
	["lucide-power"] = "rbxassetid://10734930466",
	["lucide-power-off"] = "rbxassetid://10734930257",
	["lucide-printer"] = "rbxassetid://10734930632",
	["lucide-puzzle"] = "rbxassetid://10734930886",
	["lucide-quote"] = "rbxassetid://10734931234",
	["lucide-radio"] = "rbxassetid://10734931596",
	["lucide-radio-receiver"] = "rbxassetid://10734931402",
	["lucide-rectangle-horizontal"] = "rbxassetid://10734931777",
	["lucide-rectangle-vertical"] = "rbxassetid://10734932081",
	["lucide-recycle"] = "rbxassetid://10734932295",
	["lucide-redo"] = "rbxassetid://10734932822",
	["lucide-redo-2"] = "rbxassetid://10734932586",
	["lucide-refresh-ccw"] = "rbxassetid://10734933056",
	["lucide-refresh-cw"] = "rbxassetid://10734933222",
	["lucide-refrigerator"] = "rbxassetid://10734933465",
	["lucide-regex"] = "rbxassetid://10734933655",
	["lucide-repeat"] = "rbxassetid://10734933966",
	["lucide-repeat-1"] = "rbxassetid://10734933826",
	["lucide-reply"] = "rbxassetid://10734934252",
	["lucide-reply-all"] = "rbxassetid://10734934132",
	["lucide-rewind"] = "rbxassetid://10734934347",
	["lucide-rocket"] = "rbxassetid://10734934585",
	["lucide-rocking-chair"] = "rbxassetid://10734939942",
	["lucide-rotate-3d"] = "rbxassetid://10734940107",
	["lucide-rotate-ccw"] = "rbxassetid://10734940376",
	["lucide-rotate-cw"] = "rbxassetid://10734940654",
	["lucide-rss"] = "rbxassetid://10734940825",
	["lucide-ruler"] = "rbxassetid://10734941018",
	["lucide-russian-ruble"] = "rbxassetid://10734941199",
	["lucide-sailboat"] = "rbxassetid://10734941354",
	["lucide-save"] = "rbxassetid://10734941499",
	["lucide-scale"] = "rbxassetid://10734941912",
	["lucide-scale-3d"] = "rbxassetid://10734941739",
	["lucide-scaling"] = "rbxassetid://10734942072",
	["lucide-scan"] = "rbxassetid://10734942565",
	["lucide-scan-face"] = "rbxassetid://10734942198",
	["lucide-scan-line"] = "rbxassetid://10734942351",
	["lucide-scissors"] = "rbxassetid://10734942778",
	["lucide-screen-share"] = "rbxassetid://10734943193",
	["lucide-screen-share-off"] = "rbxassetid://10734942967",
	["lucide-shell"] = "rbxassetid://83825045910816",
	["lucide-scroll"] = "rbxassetid://10734943448",
	["lucide-search"] = "rbxassetid://10734943674",
	["lucide-send"] = "rbxassetid://10734943902",
	["lucide-separator-horizontal"] = "rbxassetid://10734944115",
	["lucide-separator-vertical"] = "rbxassetid://10734944326",
	["lucide-server"] = "rbxassetid://10734949856",
	["lucide-server-cog"] = "rbxassetid://10734944444",
	["lucide-server-crash"] = "rbxassetid://10734944554",
	["lucide-server-off"] = "rbxassetid://10734944668",
	["lucide-settings"] = "rbxassetid://10734950309",
	["lucide-settings-2"] = "rbxassetid://10734950020",
	["lucide-share"] = "rbxassetid://10734950813",
	["lucide-share-2"] = "rbxassetid://10734950553",
	["lucide-sheet"] = "rbxassetid://10734951038",
	["lucide-shield"] = "rbxassetid://10734951847",
	["lucide-shield-alert"] = "rbxassetid://10734951173",
	["lucide-shield-check"] = "rbxassetid://10734951367",
	["lucide-shield-close"] = "rbxassetid://10734951535",
	["lucide-shield-off"] = "rbxassetid://10734951684",
	["lucide-shirt"] = "rbxassetid://10734952036",
	["lucide-shopping-bag"] = "rbxassetid://10734952273",
	["lucide-shopping-cart"] = "rbxassetid://10734952479",
	["lucide-shovel"] = "rbxassetid://10734952773",
	["lucide-shower-head"] = "rbxassetid://10734952942",
	["lucide-shrink"] = "rbxassetid://10734953073",
	["lucide-shrub"] = "rbxassetid://10734953241",
	["lucide-shuffle"] = "rbxassetid://10734953451",
	["lucide-sidebar"] = "rbxassetid://10734954301",
	["lucide-sidebar-close"] = "rbxassetid://10734953715",
	["lucide-sidebar-open"] = "rbxassetid://10734954000",
	["lucide-sigma"] = "rbxassetid://10734954538",
	["lucide-signal"] = "rbxassetid://10734961133",
	["lucide-signal-high"] = "rbxassetid://10734954807",
	["lucide-signal-low"] = "rbxassetid://10734955080",
	["lucide-signal-medium"] = "rbxassetid://10734955336",
	["lucide-signal-zero"] = "rbxassetid://10734960878",
	["lucide-siren"] = "rbxassetid://10734961284",
	["lucide-skip-back"] = "rbxassetid://10734961526",
	["lucide-skip-forward"] = "rbxassetid://10734961809",
	["lucide-skull"] = "rbxassetid://10734962068",
	["lucide-slack"] = "rbxassetid://10734962339",
	["lucide-slash"] = "rbxassetid://10734962600",
	["lucide-slice"] = "rbxassetid://10734963024",
	["lucide-sliders"] = "rbxassetid://10734963400",
	["lucide-sliders-horizontal"] = "rbxassetid://10734963191",
	["lucide-smartphone"] = "rbxassetid://10734963940",
	["lucide-smartphone-charging"] = "rbxassetid://10734963671",
	["lucide-smile"] = "rbxassetid://10734964441",
	["lucide-smile-plus"] = "rbxassetid://10734964188",
	["lucide-snowflake"] = "rbxassetid://10734964600",
	["lucide-sofa"] = "rbxassetid://10734964852",
	["lucide-sort-asc"] = "rbxassetid://10734965115",
	["lucide-sort-desc"] = "rbxassetid://10734965287",
	["lucide-speaker"] = "rbxassetid://10734965419",
	["lucide-sprout"] = "rbxassetid://10734965572",
	["lucide-square"] = "rbxassetid://10734965702",
	["lucide-star"] = "rbxassetid://10734966248",
	["lucide-star-half"] = "rbxassetid://10734965897",
	["lucide-star-off"] = "rbxassetid://10734966097",
	["lucide-stethoscope"] = "rbxassetid://10734966384",
	["lucide-sticker"] = "rbxassetid://10734972234",
	["lucide-sticky-note"] = "rbxassetid://10734972463",
	["lucide-stop-circle"] = "rbxassetid://10734972621",
	["lucide-stretch-horizontal"] = "rbxassetid://10734972862",
	["lucide-stretch-vertical"] = "rbxassetid://10734973130",
	["lucide-strikethrough"] = "rbxassetid://10734973290",
	["lucide-subscript"] = "rbxassetid://10734973457",
	["lucide-sun"] = "rbxassetid://10734974297",
	["lucide-sun-dim"] = "rbxassetid://10734973645",
	["lucide-sun-medium"] = "rbxassetid://10734973778",
	["lucide-sun-moon"] = "rbxassetid://10734973999",
	["lucide-sun-snow"] = "rbxassetid://10734974130",
	["lucide-sunrise"] = "rbxassetid://10734974522",
	["lucide-sunset"] = "rbxassetid://10734974689",
	["lucide-superscript"] = "rbxassetid://10734974850",
	["lucide-swiss-franc"] = "rbxassetid://10734975024",
	["lucide-switch-camera"] = "rbxassetid://10734975214",
	["lucide-sword"] = "rbxassetid://10734975486",
	["lucide-swords"] = "rbxassetid://10734975692",
	["lucide-syringe"] = "rbxassetid://10734975932",
	["lucide-table"] = "rbxassetid://10734976230",
	["lucide-table-2"] = "rbxassetid://10734976097",
	["lucide-tablet"] = "rbxassetid://10734976394",
	["lucide-tag"] = "rbxassetid://10734976528",
	["lucide-tags"] = "rbxassetid://10734976739",
	["lucide-target"] = "rbxassetid://10734977012",
	["lucide-tent"] = "rbxassetid://10734981750",
	["lucide-terminal"] = "rbxassetid://10734982144",
	["lucide-terminal-square"] = "rbxassetid://10734981995",
	["lucide-text-cursor"] = "rbxassetid://10734982395",
	["lucide-text-cursor-input"] = "rbxassetid://10734982297",
	["lucide-thermometer"] = "rbxassetid://10734983134",
	["lucide-thermometer-snowflake"] = "rbxassetid://10734982571",
	["lucide-thermometer-sun"] = "rbxassetid://10734982771",
	["lucide-thumbs-down"] = "rbxassetid://10734983359",
	["lucide-thumbs-up"] = "rbxassetid://10734983629",
	["lucide-ticket"] = "rbxassetid://10734983868",
	["lucide-timer"] = "rbxassetid://10734984606",
	["lucide-timer-off"] = "rbxassetid://10734984138",
	["lucide-timer-reset"] = "rbxassetid://10734984355",
	["lucide-toggle-left"] = "rbxassetid://10734984834",
	["lucide-toggle-right"] = "rbxassetid://10734985040",
	["lucide-tornado"] = "rbxassetid://10734985247",
	["lucide-toy-brick"] = "rbxassetid://10747361919",
	["lucide-train"] = "rbxassetid://10747362105",
	["lucide-trash"] = "rbxassetid://10747362393",
	["lucide-trash-2"] = "rbxassetid://10747362241",
	["lucide-tree-deciduous"] = "rbxassetid://10747362534",
	["lucide-tree-pine"] = "rbxassetid://10747362748",
	["lucide-trees"] = "rbxassetid://10747363016",
	["lucide-trending-down"] = "rbxassetid://10747363205",
	["lucide-trending-up"] = "rbxassetid://10747363465",
	["lucide-triangle"] = "rbxassetid://10747363621",
	["lucide-trophy"] = "rbxassetid://10747363809",
	["lucide-truck"] = "rbxassetid://10747364031",
	["lucide-tv"] = "rbxassetid://10747364593",
	["lucide-tv-2"] = "rbxassetid://10747364302",
	["lucide-type"] = "rbxassetid://10747364761",
	["lucide-umbrella"] = "rbxassetid://10747364971",
	["lucide-underline"] = "rbxassetid://10747365191",
	["lucide-undo"] = "rbxassetid://10747365484",
	["lucide-undo-2"] = "rbxassetid://10747365359",
	["lucide-unlink"] = "rbxassetid://10747365771",
	["lucide-unlink-2"] = "rbxassetid://10747397871",
	["lucide-unlock"] = "rbxassetid://10747366027",
	["lucide-upload"] = "rbxassetid://10747366434",
	["lucide-upload-cloud"] = "rbxassetid://10747366266",
	["lucide-usb"] = "rbxassetid://10747366606",
	["lucide-user"] = "rbxassetid://10747373176",
	["lucide-user-check"] = "rbxassetid://10747371901",
	["lucide-user-cog"] = "rbxassetid://10747372167",
	["lucide-user-minus"] = "rbxassetid://10747372346",
	["lucide-user-plus"] = "rbxassetid://10747372702",
	["lucide-user-x"] = "rbxassetid://10747372992",
	["lucide-users"] = "rbxassetid://10747373426",
	["lucide-utensils"] = "rbxassetid://10747373821",
	["lucide-utensils-crossed"] = "rbxassetid://10747373629",
	["lucide-venetian-mask"] = "rbxassetid://10747374003",
	["lucide-verified"] = "rbxassetid://10747374131",
	["lucide-vibrate"] = "rbxassetid://10747374489",
	["lucide-vibrate-off"] = "rbxassetid://10747374269",
	["lucide-video"] = "rbxassetid://10747374938",
	["lucide-video-off"] = "rbxassetid://10747374721",
	["lucide-view"] = "rbxassetid://10747375132",
	["lucide-voicemail"] = "rbxassetid://10747375281",
	["lucide-volume"] = "rbxassetid://10747376008",
	["lucide-volume-1"] = "rbxassetid://10747375450",
	["lucide-volume-2"] = "rbxassetid://10747375679",
	["lucide-volume-x"] = "rbxassetid://10747375880",
	["lucide-wheat"] = "rbxassetid://80877624162595",
	["lucide-wallet"] = "rbxassetid://10747376205",
	["lucide-wand"] = "rbxassetid://10747376565",
	["lucide-wand-2"] = "rbxassetid://10747376349",
	["lucide-watch"] = "rbxassetid://10747376722",
	["lucide-waves"] = "rbxassetid://10747376931",
	["lucide-webcam"] = "rbxassetid://10747381992",
	["lucide-wifi"] = "rbxassetid://10747382504",
	["lucide-wifi-off"] = "rbxassetid://10747382268",
	["lucide-wind"] = "rbxassetid://10747382750",
	["lucide-wrap-text"] = "rbxassetid://10747383065",
	["lucide-wrench"] = "rbxassetid://10747383470",
	["lucide-x"] = "rbxassetid://10747384394",
	["lucide-x-circle"] = "rbxassetid://10747383819",
	["lucide-x-octagon"] = "rbxassetid://10747384037",
	["lucide-x-square"] = "rbxassetid://10747384217",
	["lucide-zoom-in"] = "rbxassetid://10747384552",
	["lucide-zoom-out"] = "rbxassetid://10747384679",
	["lucide-cat"] = "rbxassetid://16935650691",
	["lucide-message-circle-question"] = "rbxassetid://16970049192",
	["lucide-webhook"] = "rbxassetid://17320556264",
	["lucide-dumbbell"] = "rbxassetid://18273453053"
}

function Library:GetIcon(Name)
	if Name ~= nil and Icons["lucide-" .. Name] then
		return Icons["lucide-" .. Name]
	end
	return nil
end

local Elements = {}
Elements.__index = Elements
Elements.__namecall = function(Table, Key, ...)
	return Elements[Key](...)
end

for _, ElementComponent in pairs(ElementsTable) do
	Elements["Add" .. ElementComponent.__type] = function(self, Idx, Config)
		ElementComponent.Container = self.Container
		ElementComponent.Type = self.Type
		ElementComponent.ScrollFrame = self.ScrollFrame
		ElementComponent.Library = Library

		return ElementComponent:New(Idx, Config)
	end
end

Library.Elements = Elements


local SaveManager = {} do
	SaveManager.Folder = "DwacUI/" .. Skin.Id
	SaveManager.Ignore = {}
	SaveManager.Parser = {
		Toggle = {
			Save = function(idx, object) 
				return { type = "Toggle", idx = idx, value = object.Value } 
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] then 
					SaveManager.Options[idx]:SetValue(data.value)
				end
			end,
		},
		Slider = {
			Save = function(idx, object)
				return { type = "Slider", idx = idx, value = tostring(object.Value) }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] then 
					SaveManager.Options[idx]:SetValue(data.value)
				end
			end,
		},
		Dropdown = {
			Save = function(idx, object)
				return { type = "Dropdown", idx = idx, value = object.Value, mutli = object.Multi }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] then 
					SaveManager.Options[idx]:SetValue(data.value)
				end
			end,
		},
		Colorpicker = {
			Save = function(idx, object)
				return { type = "Colorpicker", idx = idx, value = object.Value:ToHex(), transparency = object.Transparency }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] then 
					SaveManager.Options[idx]:SetValueRGB(Color3.fromHex(data.value), data.transparency)
				end
			end,
		},
		Keybind = {
			Save = function(idx, object)
				return { type = "Keybind", idx = idx, mode = object.Mode, key = object.Value }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] then 
					SaveManager.Options[idx]:SetValue(data.key, data.mode)
				end
			end,
		},

		Input = {
			Save = function(idx, object)
				return { type = "Input", idx = idx, text = object.Value }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] and type(data.text) == "string" then
					SaveManager.Options[idx]:SetValue(data.text)
				end
			end,
		},
	}

	function SaveManager:SetIgnoreIndexes(list)
		for _, key in next, list do
			self.Ignore[key] = true
		end
	end

	function SaveManager:SetFolder(folder)
		self.Folder = folder;
		self:BuildFolderTree()
	end

	function SaveManager:Save(name)
		if (not name) then
			return false, "no config file is selected"
		end

		local fullPath = self.Folder .. "/" .. name .. ".json"

		local data = {
			objects = {}
		}

		for idx, option in next, SaveManager.Options do
			if not self.Parser[option.Type] then continue end
			if self.Ignore[idx] then continue end

			table.insert(data.objects, self.Parser[option.Type].Save(idx, option))
		end	

		local success, encoded = pcall(httpService.JSONEncode, httpService, data)
		if not success then
			return false, "failed to encode data"
		end

		writefile(fullPath, encoded)
		return true
	end

	function SaveManager:Load(name)
		if (not name) then
			return false, "no config file is selected"
		end

		local file = self.Folder .. "/" .. name .. ".json"
		if not isfile(file) then return false, "Create Config Save File" end

		local success, decoded = pcall(httpService.JSONDecode, httpService, readfile(file))
		if not success then return false, "decode error" end

		for _, option in next, decoded.objects do
			if self.Parser[option.type] and not self.Ignore[option.idx] then
				task.spawn(function() self.Parser[option.type].Load(option.idx, option) end) -- task.spawn() so the config loading wont get stuck.
			end
		end

		-- Dung `Library` (local, luon co) thay vi global `Fluent`.
		-- `Fluent` chi duoc gan o CUOI file, va neu executor co getgenv thi no
		-- di vao getgenv().Fluent chu khong phai global thuong -> tuy executor,
		-- `Fluent` co the la nil => "attempt to index nil with 'SettingLoaded'"
		-- ngay khi nguoi dung bam "Load config".
		Library.SettingLoaded = true

		return true, decoded
	end

	function SaveManager:IgnoreThemeSettings()
		self:SetIgnoreIndexes({ 
			"InterfaceTheme", "TransparentToggle", "MenuKeybind"
		})
	end

	function SaveManager:BuildFolderTree()
		-- Phai tao TUNG cap thu muc. Truoc day chi tao dung `self.Folder`, nen
		-- voi duong dan long nhau (vi du "ExampleHub/configs" - dung y nhu trong
		-- ui-example.lua) thi makefolder that bai o nhieu executor vi thu muc
		-- cha chua ton tai => Save/Load config bao loi "file not found".
		-- (InterfaceManager:BuildFolderTree da lam dung; day la cho bi sot.)
		local paths = {}

		-- Dung gmatch chu khong dung `Folder:split("/")`: gmatch bo qua doan
		-- rong (vd "a//b" hay duong dan co "/" o cuoi) nen khong goi
		-- makefolder("") - o mot so executor lenh do nem loi.
		local acc = nil
		for part in string.gmatch(self.Folder, "[^/]+") do
			acc = acc and (acc .. "/" .. part) or part
			paths[#paths + 1] = acc
		end

		table.insert(paths, self.Folder)
		table.insert(paths, self.Folder .. "/")

		for i = 1, #paths do
			local str = paths[i]
			if not isfolder(str) then
				makefolder(str)
			end
		end
	end

	function SaveManager:RefreshConfigList()
		local list = listfiles(self.Folder .. "/")

		local out = {}
		for i = 1, #list do
			local file = list[i]
			if file:sub(-5) == ".json" then
				local pos = file:find(".json", 1, true)
				local start = pos

				local char = file:sub(pos, pos)
				while char ~= "/" and char ~= "\\" and char ~= "" do
					pos = pos - 1
					char = file:sub(pos, pos)
				end

				if char == "/" or char == "\\" then
					local name = file:sub(pos + 1, start - 1)
					if name ~= "options" then
						table.insert(out, name)
					end
				end
			end
		end

		return out
	end

	function SaveManager:SetLibrary(library)
		self.Library = library
		self.Options = library.Options
	end

	function SaveManager:LoadAutoloadConfig()
		if isfile(self.Folder .. "/autoload.txt") then
			local name = readfile(self.Folder .. "/autoload.txt")

			local success, err = self:Load(name)
			if not success then
				return self.Library:Notify({
					Title = "Interface",
					Content = "Config loader",
					SubContent = "Failed to load autoload config: " .. err,
					Duration = 7
				})
			end

			self.Library:Notify({
				Title = "Interface",
				Content = "Config loader",
				SubContent = string.format("Auto loaded config %q", name),
				Duration = 7
			})
		end
	end

	function SaveManager:BuildConfigSection(tab)
		assert(self.Library, "Must set SaveManager.Library")

		local section = tab:AddSection("Configuration")

		section:AddInput("SaveManager_ConfigName",    { Title = "Config name" })
		-- Idx PHAI la "SaveManager_ConfigList": cac nut ben duoi doc
		-- SaveManager.Options.SaveManager_ConfigList. Truoc day Idx la " " nen
		-- Options.SaveManager_ConfigList = nil -> bam "Create config" /
		-- "Refresh list" / "Load config" la loi index nil.
		section:AddDropdown("SaveManager_ConfigList", {
			Title = "Config list",
			Values = self:RefreshConfigList(),
			AllowNull = true,
		})

		section:AddButton({
			Title = "Create config",
			Callback = function()
				local name = SaveManager.Options.SaveManager_ConfigName.Value

				if name:gsub(" ", "") == "" then 
					return self.Library:Notify({
						Title = "Interface",
						Content = "Config loader",
						SubContent = "Invalid config name (empty)",
						Duration = 7
					})
				end

				local success, err = self:Save(name)
				if not success then
					return self.Library:Notify({
						Title = "Interface",
						Content = "Config loader",
						SubContent = "Failed to save config: " .. err,
						Duration = 7
					})
				end

				self.Library:Notify({
					Title = "Interface",
					Content = "Config loader",
					SubContent = string.format("Created config %q", name),
					Duration = 7
				})

				SaveManager.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
				SaveManager.Options.SaveManager_ConfigList:SetValue(nil)
			end
		})

		section:AddButton({Title = "Load config", Callback = function()
			local name = SaveManager.Options.SaveManager_ConfigList.Value

			local success, err = self:Load(name)
			if not success then
				return self.Library:Notify({
					Title = "Interface",
					Content = "Config loader",
					SubContent = "Failed to load config: " .. err,
					Duration = 7
				})
			end

			self.Library:Notify({
				Title = "Interface",
				Content = "Config loader",
				SubContent = string.format("Loaded config %q", name),
				Duration = 7
			})
		end})

		section:AddButton({Title = "Save config", Callback = function()
			local name = SaveManager.Options.SaveManager_ConfigList.Value

			local success, err = self:Save(name)
			if not success then
				return self.Library:Notify({
					Title = "Interface",
					Content = "Config loader",
					SubContent = "Failed to overwrite config: " .. err,
					Duration = 7
				})
			end

			self.Library:Notify({
				Title = "Interface",
				Content = "Config loader",
				SubContent = string.format("Overwrote config %q", name),
				Duration = 7
			})
		end})

		section:AddButton({Title = "Refresh list", Callback = function()
			SaveManager.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
			SaveManager.Options.SaveManager_ConfigList:SetValue(nil)
		end})

		local AutoloadButton
		AutoloadButton = section:AddButton({Title = "Set as autoload", Description = "Current autoload config: none", Callback = function()
			local name = SaveManager.Options.SaveManager_ConfigList.Value
			writefile(self.Folder .. "/autoload.txt", name)
			AutoloadButton:SetDesc("Current autoload config: " .. name)
			self.Library:Notify({
				Title = "Interface",
				Content = "Config loader",
				SubContent = string.format("Set %q to auto load", name),
				Duration = 7
			})
		end})

		if isfile(self.Folder .. "/autoload.txt") then
			local name = readfile(self.Folder .. "/autoload.txt")
			AutoloadButton:SetDesc("Current autoload config: " .. name)
		end

		SaveManager:SetIgnoreIndexes({ "SaveManager_ConfigList", "SaveManager_ConfigName" })
	end

	-- SaveManager:BuildFolderTree()
end

local InterfaceManager = { Settings = { Theme = Skin.DefaultTheme, Transparency = Skin.Id == "Glass", MenuKeybind = "LeftControl" },
    Folder = "DwacUI/" .. Skin.Id }
function InterfaceManager:SetTheme(Value) self.Settings.Theme = Skin.ResolveTheme(Value) end
function InterfaceManager:SetLibrary(Value) self.Library = Value end
function InterfaceManager:SetFolder(Value) self.Folder = Value self:BuildFolderTree() end
function InterfaceManager:BuildFolderTree()
    if type(makefolder) ~= "function" or type(isfolder) ~= "function" then return false end
    local Current = ""
    for Part in self.Folder:gmatch("[^/]+") do
        Current = Current == "" and Part or Current .. "/" .. Part
        if not isfolder(Current) then makefolder(Current) end
    end
    return true
end
function InterfaceManager:SaveSettings()
    if type(writefile) ~= "function" then return false end
    local OK = pcall(function()
        self:BuildFolderTree()
        writefile(self.Folder .. "/options.json", httpService:JSONEncode(self.Settings))
    end)
    return OK
end
function InterfaceManager:LoadSettings()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return false end
    local OK, Settings = pcall(function()
        local Path = self.Folder .. "/options.json"
        if not isfile(Path) then return nil end
        return httpService:JSONDecode(readfile(Path))
    end)
    if not OK or type(Settings) ~= "table" then return false end
    self.Settings.Theme = Skin.ResolveTheme(Settings.Theme)
    self.Settings.Transparency = Settings.Transparency == true
    self.Settings.MenuKeybind = type(Settings.MenuKeybind) == "string" and Settings.MenuKeybind or "LeftControl"
    return true
end
function InterfaceManager:BuildInterfaceSection(Tab)
    local ActiveLibrary = self.Library or Library
    self:LoadSettings()
    ActiveLibrary:SetTheme(self.Settings.Theme)
    ActiveLibrary:ToggleTransparency(self.Settings.Transparency)
    local Section = Tab:AddSection("Appearance & shortcuts")
    local Theme = Section:AddDropdown("InterfaceTheme", {
        Title = "Color palette", Values = ActiveLibrary.Themes, Default = self.Settings.Theme,
        Callback = function(Value)
            ActiveLibrary:SetTheme(Value) self:SetTheme(Value) self:SaveSettings()
        end,
    })
    Section:AddToggle("TransparentToggle", {
        Title = "Soft transparency", Default = self.Settings.Transparency,
        Callback = function(Value)
            ActiveLibrary:ToggleTransparency(Value) self.Settings.Transparency = Value self:SaveSettings()
        end,
    })
    local Key = Section:AddKeybind("MenuKeybind", { Title = "Show / hide interface", Default = self.Settings.MenuKeybind })
    Key:OnChanged(function()
        self.Settings.MenuKeybind = Key.Value
        if ActiveLibrary.Window then ActiveLibrary.Window:UpdateBind() end
        self:SaveSettings()
    end)
    ActiveLibrary.MinimizeKeybind = Key
    return Section, Theme
end

function Library:CreateWindow(Config)
    Config = Config or {}
    if self.Window then return self.Window end
    assert(not self.Unloaded, "This interface was destroyed. Load the library again to create a new window.")
    self.Unloaded = false
    self.MinimizeKey = Config.MinimizeKey or Enum.KeyCode.LeftControl
    self.PerformanceMode = Config.PerformanceMode ~= false
    self.ReducedMotion = Config.ReducedMotion == true
    self.Theme = Skin.ResolveTheme(Config.Theme)
    self.Transparency = Config.Transparency == true or (Config.Transparency == nil and Skin.Id == "Glass")
    self.GlassTransparencyValue = math.clamp(tonumber(Config.GlassTransparency) or (Skin.Id == "Glass" and 0.22 or 0), 0, 0.65)
    self.SidebarTransparencyValue = math.clamp(tonumber(Config.SidebarTransparency) or (Skin.Id == "Glass" and 0.50 or 0), 0, 0.80)
    local Window = Components.Window({
        Parent = GUI, Size = Config.Size, Title = Config.Title or "Dwac Hub",
        SubTitle = Config.SubTitle, SearchBar = Config.SearchBar, TabWidth = Config.TabWidth,
    })
    self.Window, self.WindowFrame = Window, Window.Root
    InterfaceManager:SetTheme(self.Theme)
    self:SetTheme(self.Theme)
    self:ToggleTransparency(self.Transparency)
    if not Config.NoMinimize then
        local RestoreGUI = New("ScreenGui", { Parent = GUI.Parent, Name = "Dwac" .. Skin.Id .. "Restore", Enabled = false })
        ProtectGui(RestoreGUI)
        self.MinimizerGUI = RestoreGUI
        local Restore = New("TextButton", {
            Parent = RestoreGUI, Name = "Restore", Text = "", Size = UDim2.fromOffset(Skin.Id == "Glass" and 48 or 142, 46),
            Position = UDim2.fromOffset(18, 100), ThemeTag = { BackgroundColor3 = "Panel" },
        })
        Skin.Round(Restore, Skin.Id == "Glass" and 16 or 23)
        Skin.Stroke(Restore, "Accent", 0.3)
        local Plate = New("Frame", { Parent = Restore, Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(6, 6),
            ThemeTag = { BackgroundColor3 = "LogoPlate" } })
        Skin.Round(Plate, Skin.Id == "Glass" and 11 or 17)
        New("ImageLabel", {
            Parent = Plate, Image = "rbxassetid://115743955187199", BackgroundTransparency = 1,
            ImageColor3 = Color3.new(1, 1, 1), ImageTransparency = 0,
            Size = UDim2.fromOffset(25, 25), Position = UDim2.fromOffset(4, 4), ScaleType = Enum.ScaleType.Fit,
        })
        if Skin.Id == "Deck" then
            local Label = Skin.Text(Restore, "Dwac Hub", 13, "Text", Enum.FontWeight.SemiBold)
            Label.Position, Label.Size = UDim2.fromOffset(48, 0), UDim2.new(1, -54, 1, 0)
        end
        AddSignal(Restore.Activated, function() Window:Minimize(false) end)
    end
    return Window
end

function Library:SetTheme(Value, Persist)
    self.Theme = Skin.ResolveTheme(Value)
    Creator.UpdateTheme()
    if self.Window then self.Window:UpdateTheme() end
    InterfaceManager:SetTheme(self.Theme)
    local Picker = self.Options.InterfaceTheme
    if Picker and Picker.Value ~= self.Theme then Picker:SetValue(self.Theme) end
    if Persist then InterfaceManager:SaveSettings() end
    return self.Theme
end

function Library:Destroy()
    if self.Unloaded then return end
    self.Unloaded = true
    self.DialogOpen = false
    Creator.Disconnect()
    for Motor in pairs(Creator.Motors) do pcall(function() Motor:stop() end) end
    table.clear(Creator.Motors)
    for Object, Tween in pairs(Skin.Tweens) do pcall(function() Tween:Cancel() end) end
    table.clear(Skin.Tweens)
    if self.MinimizerGUI then self.MinimizerGUI:Destroy() self.MinimizerGUI = nil end
    self.GUI:Destroy()
    table.clear(Creator.Registry)
    table.clear(ElementHomes)
    table.clear(Creator.TransparencyMotors)
    if Shared.DwacUILibraries[Skin.Id] == self then Shared.DwacUILibraries[Skin.Id] = nil end
    self.Window, self.WindowFrame = nil, nil
    self.Options, self.OpenFrames = {}, {}
end

function Library:ToggleAcrylic(_Value)
	-- Legacy compatibility only. The Acrylic renderer was removed entirely.
	return false
end

-- Set the main glass surface transparency directly.
-- 0 = fully opaque; 1 = invisible. We clamp to a practical range for readability.
function Library:SetGlassTransparency(Value)
    Value = tonumber(Value)
    if not Value then return false end
    self.GlassTransparencyValue = math.clamp(Value, 0, 0.65)
    self:ToggleTransparency(self.Transparency)
    return true
end
function Library:GetGlassTransparency() return self.GlassTransparencyValue end
function Library:SetSidebarTransparency(Value)
    Value = tonumber(Value)
    if not Value then return false end
    self.SidebarTransparencyValue = math.clamp(Value, 0, 0.80)
    self:ToggleTransparency(self.Transparency)
    return true
end
function Library:GetSidebarTransparency() return self.SidebarTransparencyValue end
function Library:ToggleTransparency(Value)
    self.Transparency = Value == true
    local Paint = self.Window and self.Window.DarkGlassSurface
    if Paint then
        Paint.Frame.BackgroundTransparency = self.Transparency and self.GlassTransparencyValue or 0
        Paint.Sidebar.BackgroundTransparency = self.Transparency and self.SidebarTransparencyValue or 0
    end
end

function Library:Notify(Config)
	return NotificationModule:New(Config)
end

if getgenv then
	getgenv().DwacUI = Library
    getgenv().Fluent = Library
	getgenv().SaveManager = SaveManager
	getgenv().InterfaceManager = InterfaceManager
else
	DwacUI = Library
    Fluent = Library
	SaveManager = SaveManager
	InterfaceManager = InterfaceManager
end

return Library, SaveManager, InterfaceManager
