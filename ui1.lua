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

local function BlendColor(Base, Accent, Amount)
	return Base:Lerp(Accent, Amount)
end

local function CreateObsidianTheme(Spec)
	local Accent = Spec.Accent
	local Tint = Spec.Tint or Accent
	local s = Spec.TintScale or 1.0
	local b = Spec.BorderBoost or 1.0
	local Glow = Spec.Glow or BlendColor(Tint, Accent, 0.55)

	local Lum = 0.299 * Accent.R + 0.587 * Accent.G + 0.114 * Accent.B
	local ToggleThumb = Lum > 0.72 and Color3.fromRGB(13, 14, 18) or Color3.fromRGB(255, 255, 255)

	local BaseBlack = Color3.fromRGB(6, 6, 9)
	local DeepObsidian = Color3.fromRGB(8, 8, 12)
	local CardBase = Color3.fromRGB(18, 19, 25)
	local HoverBase = Color3.fromRGB(30, 32, 41)
	local BorderBase = Color3.fromRGB(38, 41, 51)
	local SoftBorderBase = Color3.fromRGB(54, 58, 71)
	local TextWhite = Color3.fromRGB(244, 246, 250)
	local SubTextGrey = Color3.fromRGB(158, 165, 180)

	return {
		Name = Spec.Name,
		Accent = Accent,
		Tint = Tint,

		-- Obsidian-black main surface balanced to subtly shift hue with every theme
		DarkGlassMain = BlendColor(DeepObsidian, Tint, math.min(0.08 * s, 0.15)),
		DarkGlassBorder = BlendColor(SoftBorderBase, Accent, math.min(0.36 * b, 0.68)),
		DarkGlassGradient = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, BlendColor(Color3.fromRGB(20, 21, 28), Tint, math.min(0.18 * s, 0.28))),
			ColorSequenceKeypoint.new(0.35, BlendColor(Color3.fromRGB(12, 13, 18), Tint, math.min(0.11 * s, 0.19))),
			ColorSequenceKeypoint.new(0.75, BlendColor(Color3.fromRGB(8, 8, 12), Tint, math.min(0.06 * s, 0.12))),
			ColorSequenceKeypoint.new(1.00, BlendColor(BaseBlack, Tint, math.min(0.035 * s, 0.08))),
		}),
		DarkGlassGlow = Glow,
		SidebarGlassGradient = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, BlendColor(Color3.fromRGB(22, 23, 30), Tint, math.min(0.15 * s, 0.24))),
			ColorSequenceKeypoint.new(0.50, BlendColor(Color3.fromRGB(14, 15, 20), Tint, math.min(0.085 * s, 0.15))),
			ColorSequenceKeypoint.new(1.00, BlendColor(Color3.fromRGB(10, 10, 14), Tint, math.min(0.045 * s, 0.10))),
		}),
		DarkGlassNoise = 1,

		TitleBarLine = BlendColor(BorderBase, Tint, math.min(0.24 * s, 0.42)),
		Tab = TextWhite,

		Element = BlendColor(CardBase, Tint, math.min(0.075 * s, 0.15)),
		ElementBorder = BlendColor(BorderBase, Accent, math.min(0.20 * b, 0.48)),
		InElementBorder = BlendColor(SoftBorderBase, Accent, math.min(0.30 * b, 0.58)),
		ElementTransparency = Spec.ElementTransparency ~= nil and Spec.ElementTransparency or 0.08,

		ToggleTrack = BlendColor(Color3.fromRGB(22, 24, 31), Tint, math.min(0.08 * s, 0.16)),
		ToggleSlider = Accent,
		ToggleToggled = BlendColor(DeepObsidian, Tint, math.min(0.04 * s, 0.08)),
		ToggleThumb = ToggleThumb,
		TransparenToggle = 0.14,

		SliderRail = BlendColor(Color3.fromRGB(36, 39, 49), Tint, math.min(0.14 * s, 0.26)),

		DropdownFrame = BlendColor(Color3.fromRGB(13, 14, 19), Tint, math.min(0.065 * s, 0.13)),
		DropdownHolder = BlendColor(Color3.fromRGB(10, 11, 15), Tint, math.min(0.065 * s, 0.13)),
		DropdownBorder = BlendColor(SoftBorderBase, Accent, math.min(0.28 * b, 0.56)),
		DropdownOption = BlendColor(Color3.fromRGB(24, 26, 34), Accent, 0.14),

		Keybind = BlendColor(Color3.fromRGB(13, 14, 19), Tint, math.min(0.065 * s, 0.13)),

		Input = BlendColor(Color3.fromRGB(11, 12, 17), Tint, math.min(0.06 * s, 0.12)),
		InputFocused = BlendColor(Color3.fromRGB(19, 21, 29), Accent, 0.15),
		InputIndicator = BlendColor(Color3.fromRGB(68, 73, 88), Accent, 0.28),
		InputIndicatorFocus = Accent,

		Dialog = BlendColor(Color3.fromRGB(14, 15, 20), Tint, math.min(0.075 * s, 0.15)),
		DialogHolder = BlendColor(Color3.fromRGB(10, 11, 15), Tint, math.min(0.055 * s, 0.11)),
		DialogHolderLine = BlendColor(BorderBase, Tint, math.min(0.20 * s, 0.36)),
		DialogButton = BlendColor(Color3.fromRGB(24, 26, 34), Accent, 0.11),
		DialogButtonBorder = BlendColor(SoftBorderBase, Accent, math.min(0.24 * b, 0.48)),
		DialogBorder = BlendColor(SoftBorderBase, Accent, math.min(0.30 * b, 0.58)),
		DialogInput = BlendColor(Color3.fromRGB(11, 12, 17), Tint, math.min(0.06 * s, 0.12)),
		DialogInputLine = Accent,

		Text = TextWhite,
		SubText = BlendColor(SubTextGrey, Tint, math.min(0.11 * s, 0.20)),
		Hover = BlendColor(HoverBase, Accent, 0.16),
		HoverChange = 0.06,
	}
end

local Themes = {
	Names = {
		"Night Hub",
		"Dwac Dark Glass",
		"Midnight Blue",
		"Obsidian White",
		"Crimson Dark",
		"Ember",
		"Neon Crimson",
		"Neon Orange",
		"Dark Typewriter",
		"VSC Dark High Contrast",
		"Dark",
		"Darker",
		"Light",
		"Aqua",
		"Amethyst",
		"Amethyst Dark",
		"BloodRed",
		"AmberGlow",
		"NeonCyber",
		"DeepOcean",
		"Orange",
		"CottonCandy",
		"BlackGlass",
		"RoyalGold",
		"Emerald"
	},
	["Night Hub"] = CreateObsidianTheme({
		Name = "Night Hub",
		Accent = Color3.fromRGB(88, 156, 255),
		Tint = Color3.fromRGB(40, 96, 224),
		TintScale = 1.05,
	}),
	["Dwac Dark Glass"] = CreateObsidianTheme({
		Name = "Dwac Dark Glass",
		Accent = Color3.fromRGB(82, 232, 160),
		Tint = Color3.fromRGB(28, 178, 110),
		TintScale = 1.05,
	}),
	["Midnight Blue"] = CreateObsidianTheme({
		Name = "Midnight Blue",
		Accent = Color3.fromRGB(64, 206, 255),
		Tint = Color3.fromRGB(24, 122, 232),
		TintScale = 1.15,
	}),
	["Obsidian White"] = CreateObsidianTheme({
		Name = "Obsidian White",
		Accent = Color3.fromRGB(242, 244, 248),
		Tint = Color3.fromRGB(138, 145, 162),
		TintScale = 0.55,
		BorderBoost = 1.20,
	}),
	["Crimson Dark"] = CreateObsidianTheme({
		Name = "Crimson Dark",
		Accent = Color3.fromRGB(255, 76, 94),
		Tint = Color3.fromRGB(204, 28, 52),
		TintScale = 1.15,
	}),
	Ember = CreateObsidianTheme({
		Name = "Ember",
		Accent = Color3.fromRGB(255, 132, 68),
		Tint = Color3.fromRGB(208, 78, 24),
		TintScale = 1.05,
	}),
	["Neon Crimson"] = CreateObsidianTheme({
		Name = "Neon Crimson",
		Accent = Color3.fromRGB(255, 58, 136),
		Tint = Color3.fromRGB(212, 22, 98),
		TintScale = 1.10,
	}),
	["Neon Orange"] = CreateObsidianTheme({
		Name = "Neon Orange",
		Accent = Color3.fromRGB(255, 148, 42),
		Tint = Color3.fromRGB(220, 102, 14),
		TintScale = 1.10,
	}),
	["Dark Typewriter"] = CreateObsidianTheme({
		Name = "Dark Typewriter",
		Accent = Color3.fromRGB(134, 238, 166),
		Tint = Color3.fromRGB(54, 174, 94),
		TintScale = 0.90,
	}),
	["VSC Dark High Contrast"] = CreateObsidianTheme({
		Name = "VSC Dark High Contrast",
		Accent = Color3.fromHex("#70b8ff"),
		Tint = Color3.fromRGB(52, 118, 202),
		TintScale = 0.75,
		BorderBoost = 1.48,
	}),
	Dark = CreateObsidianTheme({
		Name = "Dark",
		Accent = Color3.fromRGB(138, 188, 245),
		Tint = Color3.fromRGB(82, 110, 144),
		TintScale = 0.68,
	}),
	Darker = CreateObsidianTheme({
		Name = "Darker",
		Accent = Color3.fromRGB(112, 148, 255),
		Tint = Color3.fromRGB(48, 74, 158),
		TintScale = 0.55,
	}),
	Light = CreateObsidianTheme({
		Name = "Light",
		Accent = Color3.fromRGB(208, 224, 255),
		Tint = Color3.fromRGB(126, 154, 204),
		TintScale = 0.85,
		BorderBoost = 1.10,
	}),
	Aqua = CreateObsidianTheme({
		Name = "Aqua",
		Accent = Color3.fromRGB(64, 238, 228),
		Tint = Color3.fromRGB(18, 170, 164),
		TintScale = 1.05,
	}),
	Amethyst = CreateObsidianTheme({
		Name = "Amethyst",
		Accent = Color3.fromRGB(184, 144, 255),
		Tint = Color3.fromRGB(130, 80, 222),
		TintScale = 1.05,
	}),
	["Amethyst Dark"] = CreateObsidianTheme({
		Name = "Amethyst Dark",
		Accent = Color3.fromRGB(214, 106, 255),
		Tint = Color3.fromRGB(154, 34, 216),
		TintScale = 1.15,
	}),
	BloodRed = CreateObsidianTheme({
		Name = "BloodRed",
		Accent = Color3.fromRGB(255, 68, 72),
		Tint = Color3.fromRGB(178, 18, 24),
		TintScale = 1.18,
	}),
	AmberGlow = CreateObsidianTheme({
		Name = "AmberGlow",
		Accent = Color3.fromRGB(255, 192, 78),
		Tint = Color3.fromRGB(206, 130, 24),
		TintScale = 1.05,
	}),
	NeonCyber = CreateObsidianTheme({
		Name = "NeonCyber",
		Accent = Color3.fromRGB(48, 248, 208),
		Tint = Color3.fromRGB(14, 184, 150),
		TintScale = 1.10,
	}),
	DeepOcean = CreateObsidianTheme({
		Name = "DeepOcean",
		Accent = Color3.fromRGB(46, 182, 255),
		Tint = Color3.fromRGB(16, 102, 178),
		TintScale = 1.15,
	}),
	Orange = CreateObsidianTheme({
		Name = "Orange",
		Accent = Color3.fromRGB(255, 166, 86),
		Tint = Color3.fromRGB(212, 108, 36),
		TintScale = 1.00,
	}),
	CottonCandy = CreateObsidianTheme({
		Name = "CottonCandy",
		Accent = Color3.fromRGB(255, 146, 212),
		Tint = Color3.fromRGB(208, 82, 162),
		TintScale = 0.98,
	}),
	BlackGlass = CreateObsidianTheme({
		Name = "BlackGlass",
		Accent = Color3.fromRGB(164, 212, 255),
		Tint = Color3.fromRGB(82, 128, 176),
		TintScale = 0.45,
		BorderBoost = 1.15,
	}),
	RoyalGold = CreateObsidianTheme({
		Name = "RoyalGold",
		Accent = Color3.fromRGB(255, 212, 98),
		Tint = Color3.fromRGB(194, 142, 28),
		TintScale = 1.05,
	}),
	Emerald = CreateObsidianTheme({
		Name = "Emerald",
		Accent = Color3.fromRGB(68, 245, 154),
		Tint = Color3.fromRGB(20, 174, 98),
		TintScale = 1.10,
	}),
}

local Library = {
	Version = "1.1.0",

	OpenFrames = {},
	Options = {},
	Themes = Themes.Names,

	Window = nil,
	WindowFrame = nil,
	Unloaded = false,

	Creator = nil,

	-- Theme mac dinh cho Dwac Hub.
	Theme = "Night Hub",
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
	IsPickingKeybind = false,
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

local function ApplyThemeToObject(Object, Properties)
	for Property, ColorIdx in next, Properties do
		local Theme_Property = Creator.GetThemeProperty(ColorIdx)
		if Theme_Property ~= nil then
			if Object:IsA("UIGradient") and Property == "Color" and typeof(Theme_Property) == "Color3" then
				Theme_Property = ColorSequence.new(Theme_Property)
			end
			Object[Property] = Theme_Property
		end
	end
end

function Creator.UpdateTheme()
	for Object, Data in next, Creator.Registry do
		if Data.Seen and Object.Parent == nil then
			Creator.Registry[Object] = nil
		else
			if Object.Parent ~= nil then
				Data.Seen = true
			end
			ApplyThemeToObject(Object, Data.Properties)
		end
	end

	for _, Motor in next, Creator.TransparencyMotors do
		Motor:setGoal(Flipper.Instant.new(Creator.GetThemeProperty("ElementTransparency")))
	end
end

function Creator.AddThemeObject(Object, Properties)
	Creator.Registry[Object] = {
		Properties = Properties,
		Seen = Object.Parent ~= nil,
	}
	ApplyThemeToObject(Object, Properties)
	return Object
end

function Creator.OverrideTag(Object, Properties)
	-- Tao entry neu chua co, thay vi index nil (Object khong nhat thiet phai
	-- tung duoc AddThemeObject - vd frame tao thu cong khong co ThemeTag).
	local Data = Creator.Registry[Object]
	if Data then
		Data.Properties = Properties
		ApplyThemeToObject(Object, Properties)
	else
		Creator.AddThemeObject(Object, Properties)
	end
end

function Creator.GetThemeProperty(Property)
	local Theme = Themes[Library.Theme] or Themes["Dwac Dark Glass"] or Themes["Dark"]
	if Theme and Theme[Property] ~= nil then
		return Theme[Property]
	end
	return Themes["Dark"][Property]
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


local LibraryID = "Roblox/Ui"

local PanelParent = game:GetService("CoreGui")
local Panel = PanelParent:FindFirstChild(LibraryID)
if Panel then
	Panel:Destroy()
end

local GUI = New("ScreenGui", {
	Parent = PanelParent,
	Name = LibraryID,
})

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
local Glass = {
    Radius = {
        Window = 18,
        Card = 13,
        Element = 12,
        Control = 9,
        Chip = 7,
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
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
		Text = Title,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 14,
		TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		AutoLocalize = false,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	Element.DescLabel = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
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

	local InitialRightMargin = Options.RightMargin or 14
	Element.LabelHolder = New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -(14 + InitialRightMargin), 0, 0),
		ZIndex = 2,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 13),
			PaddingTop = UDim.new(0, 13),
		}),
		Element.TitleLabel,
		Element.DescLabel,
	})

	Element.Border = New("UIStroke", {
		Thickness = 1,
		Transparency = 0.32,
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
		BackgroundTransparency = 0.08,
		BackgroundColor3 = Color3.fromRGB(18, 19, 25),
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

	function Element:SetRightMargin(RightMargin)
		Element.LabelHolder.Size = UDim2.new(1, -(14 + math.max(14, RightMargin or 14)), 0, 0)
	end

	function Element:SetTitle(Set)
		Element.TitleLabel.Text = Set
	end

	function Element:Visible(Bool)
		Element.Frame.Visible = Bool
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
				Transparency = 0.10,
			}):Play()
			TweenService:Create(Element.HoverOverlay, HoverTweenInfo, {
				BackgroundTransparency = 0.48,
			}):Play()
		end)
		Creator.AddSignal(Element.Frame.MouseLeave, function()
			TweenService:Create(Element.Border, HoverTweenInfo, {
				Transparency = 0.32,
			}):Play()
			TweenService:Create(Element.HoverOverlay, HoverTweenInfo, {
				BackgroundTransparency = 1,
			}):Play()
		end)
		Creator.AddSignal(Element.Frame.MouseButton1Down, function()
			TweenService:Create(Element.Border, TweenInfo.new(0.1, Enum.EasingStyle.Quint), {
				Transparency = 0.02,
			}):Play()
			TweenService:Create(Element.HoverOverlay, TweenInfo.new(0.1, Enum.EasingStyle.Quint), {
				BackgroundTransparency = 0.28,
			}):Play()
		end)
		Creator.AddSignal(Element.Frame.MouseButton1Up, function()
			TweenService:Create(Element.Border, HoverTweenInfo, {
				Transparency = 0.10,
			}):Play()
			TweenService:Create(Element.HoverOverlay, HoverTweenInfo, {
				BackgroundTransparency = 0.48,
			}):Play()
		end)
	end

	return Element
end

Components.Section = function(Title, Parent)
	local Section = {}

	-- SortOrder phai la LayoutOrder: neu khong, cac TextButton trung ten se
	-- xep theo thu tu child -> re-parent khi clear search lam xao tron
	Section.Layout = New("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	Section.Container = New("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		Position = UDim2.fromOffset(0, 34),
		BackgroundTransparency = 1,
	}, {
		Section.Layout,
	})

	local SectionOrder = NextLayoutOrder()

	local AccentBar = New("Frame", {
		Size = UDim2.fromOffset(3, 14),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(2, 14),
		BackgroundTransparency = 0,
		ThemeTag = {
			BackgroundColor3 = "Accent",
		},
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local SectionLine = New("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.fromOffset(0, 28),
		BackgroundTransparency = 0.50,
		BorderSizePixel = 0,
		ThemeTag = {
			BackgroundColor3 = "TitleBarLine",
		},
	})

	Section.TitleLabel = New("TextLabel", {
		RichText = true,
		Text = Title,
		TextTransparency = 0,
		FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		TextSize = 15,
		TextXAlignment = "Left",
		TextYAlignment = "Center",
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.new(1, -16, 0, 20),
		Position = UDim2.fromOffset(12, 14),
		AutoLocalize = false,
		ThemeTag = {
			TextColor3 = "Accent",
		},
	})

	Section.Root = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40),
		LayoutOrder = SectionOrder,
		Parent = Parent,
	}, {
		AccentBar,
		Section.TitleLabel,
		SectionLine,
		Section.Container,
	})

	RememberHome(Section.Root, Parent, SectionOrder)

	function Section:SetTitle(Text)
		Section.TitleLabel.Text = Text
	end

	Creator.AddSignal(Section.Layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		Section.Container.Size = UDim2.new(1, 0, 0, Section.Layout.AbsoluteContentSize.Y)
		Section.Root.Size = UDim2.new(1, 0, 0, Section.Layout.AbsoluteContentSize.Y + 42)
	end)
	
	return Section
end
Components.Tab = (function()
	local Components = Components

	local TabModule = {
		Window      = nil,
		Tabs        = {},
		Containers  = {},
		SelectedTab = 0,
		TabCount    = 0,
		Callback    = function() end,
	}

	function TabModule:Init(Window)
		TabModule.Window = Window
		return TabModule
	end

	function TabModule:GetCurrentTabPos()
		-- Tra ve 0 khi chua co tab nao duoc chon (SelectedTab = 0). Ban cu index
		-- thang `Tabs[0].Frame` -> loi "index nil with Frame" neu nguoi dung cuon
		-- danh sach tab TRUOC khi bam chon tab dau tien (signal CanvasPosition
		-- goi vao day).
		local Tab = TabModule.Tabs[TabModule.SelectedTab]
		if not Tab or not Tab.Frame then
			return 0
		end
		local TabHolderPos = TabModule.Window.TabHolder.AbsolutePosition.Y
		return Tab.Frame.AbsolutePosition.Y - TabHolderPos
	end

	function TabModule:New(Title, Icon, Parent)
		local Window   = TabModule.Window
		local Elements = Library.Elements

		TabModule.TabCount = TabModule.TabCount + 1
		local TabIndex = TabModule.TabCount

		local Tab = {
			Selected = false,
			Name     = Title,
			Type     = "Tab",
		}

		if Library:GetIcon(Icon) then
			Icon = Library:GetIcon(Icon)
		end
		if Icon == "" or Icon == nil then
			Icon = nil
		end

		-- ── Pill background (hidden when unselected) ──────────
		local PillStroke = New("UIStroke", {
			Thickness = 1,
			Transparency = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			ThemeTag = { Color = "Accent" },
		})


		local PillBg = New("Frame", {
			Size             = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			ThemeTag         = { BackgroundColor3 = "Accent" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Control) }),
			PillStroke,
		})

		-- Do sang kinh cho mang mau accent cua tab dang chon.

		-- ── Left accent bar ───────────────────────────────────
		local AccentBar = New("Frame", {
			Size             = UDim2.new(0, 3, 0, 0),   -- height animated
			AnchorPoint      = Vector2.new(0, 0.5),
			Position         = UDim2.new(0, 0, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(96, 205, 255),
			BackgroundTransparency = 1,
			ThemeTag         = { BackgroundColor3 = "Accent" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})


		-- ── Icon ──────────────────────────────────────────────
		local IconLabel = New("ImageLabel", {
			AnchorPoint      = Vector2.new(0, 0.5),
			Size             = UDim2.fromOffset(16, 16),
			Position         = UDim2.new(0, 11, 0.5, 0),
			BackgroundTransparency = 1,
			Visible          = Icon ~= nil,
			Image            = Icon or "",
			ImageTransparency = 0.08,
			ThemeTag         = { ImageColor3 = "SubText" },
		})

		-- ── Title label ───────────────────────────────────────
		local TitleLabel = New("TextLabel", {
			AnchorPoint      = Vector2.new(0, 0.5),
			Position         = Icon and UDim2.new(0, 34, 0.5, 0) or UDim2.new(0, 12, 0.5, 0),
			Text             = Title,
			RichText         = true,
			TextTransparency = 0,
			FontFace         = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			TextSize         = 13,
			TextXAlignment   = Enum.TextXAlignment.Left,
			TextYAlignment   = Enum.TextYAlignment.Center,
			Size             = UDim2.new(1, Icon and -42 or -20, 1, 0),
			TextTruncate     = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			AutoLocalize     = false,
			ThemeTag         = { TextColor3 = "SubText" },
		})

		-- ── Tab frame ─────────────────────────────────────────
		Tab.Frame = New("TextButton", {
			Size             = UDim2.new(1, 0, 0, 35),
			LayoutOrder      = TabIndex,
			BackgroundTransparency = 1,
			Parent           = Parent,
			ThemeTag         = { BackgroundColor3 = "Tab" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Control) }),
			PillBg,
			AccentBar,
			IconLabel,
			TitleLabel,
		})

		-- ── Container scroll frame (unchanged) ───────────────
		local ContainerLayout = New("UIListLayout", {
			Padding      = UDim.new(0, 8),
			SortOrder    = Enum.SortOrder.LayoutOrder,
		})

		Tab.ContainerFrame = New("ScrollingFrame", {
			Size                   = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent                 = Window.ContainerHolder,
			Visible                = false,
			BottomImage            = "rbxassetid://6889812791",
			MidImage               = "rbxassetid://6889812721",
			TopImage               = "rbxassetid://6276641225",
			ScrollBarImageColor3   = Color3.fromRGB(255, 255, 255),
			ScrollBarImageTransparency = 0.68,
			ScrollBarThickness     = 3,
			BorderSizePixel        = 0,
			CanvasSize             = UDim2.fromScale(0, 0),
			ScrollingDirection     = Enum.ScrollingDirection.Y,
			ThemeTag               = { ScrollBarImageColor3 = "SubText" },
		}, {
			ContainerLayout,
			New("UIPadding", {
				PaddingRight  = UDim.new(0, 10),
				PaddingLeft   = UDim.new(0, 2),
				PaddingTop    = UDim.new(0, 2),
				PaddingBottom = UDim.new(0, 8),
			}),
		})

		Creator.AddSignal(ContainerLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
			Tab.ContainerFrame.CanvasSize =
				UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y + 8)
		end)

		-- ── Easing presets ────────────────────────────────────
		local TI_NORM = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local TI_BACK = TweenInfo.new(0.24, Enum.EasingStyle.Back,  Enum.EasingDirection.Out)

		-- ── State appliers ────────────────────────────────────
		local function applySelected()
			TweenService:Create(PillBg, TI_NORM, {
				BackgroundTransparency = 0.85,
			}):Play()
			TweenService:Create(PillStroke, TI_NORM, { Transparency = 0.38 }):Play()
			TweenService:Create(AccentBar, TI_BACK, {
				Size                   = UDim2.new(0, 3, 0.56, 0),
				BackgroundTransparency = 0,
			}):Play()
			if Creator.Registry[TitleLabel] then
				Creator.Registry[TitleLabel].Properties = { TextColor3 = "Accent" }
			end
			if Creator.Registry[IconLabel] then
				Creator.Registry[IconLabel].Properties = { ImageColor3 = "Accent" }
			end
			TweenService:Create(TitleLabel, TI_NORM, {
				TextColor3       = Creator.GetThemeProperty("Accent"),
				TextTransparency = 0,
			}):Play()
			TweenService:Create(IconLabel,  TI_NORM, {
				ImageColor3       = Creator.GetThemeProperty("Accent"),
				ImageTransparency = 0,
			}):Play()
		end

		local function applyUnselected()
			TweenService:Create(PillBg, TI_NORM, {
				BackgroundTransparency = 1,
			}):Play()
			TweenService:Create(PillStroke, TI_NORM, { Transparency = 1 }):Play()
			TweenService:Create(AccentBar, TI_NORM, {
				Size                   = UDim2.new(0, 3, 0, 0),
				BackgroundTransparency = 1,
			}):Play()
			if Creator.Registry[TitleLabel] then
				Creator.Registry[TitleLabel].Properties = { TextColor3 = "SubText" }
			end
			if Creator.Registry[IconLabel] then
				Creator.Registry[IconLabel].Properties = { ImageColor3 = "SubText" }
			end
			TweenService:Create(TitleLabel, TI_NORM, {
				TextColor3       = Creator.GetThemeProperty("SubText"),
				TextTransparency = 0,
			}):Play()
			TweenService:Create(IconLabel,  TI_NORM, {
				ImageColor3       = Creator.GetThemeProperty("SubText"),
				ImageTransparency = 0.08,
			}):Play()
		end

		-- ── Hover (only when not selected) ───────────────────
		Creator.AddSignal(Tab.Frame.MouseEnter, function()
			if not Tab.Selected then
				TweenService:Create(PillBg, TI_NORM, { BackgroundTransparency = 0.91 }):Play()
				TweenService:Create(PillStroke, TI_NORM, { Transparency = 0.62 }):Play()
				TweenService:Create(TitleLabel, TI_NORM, { TextColor3 = Creator.GetThemeProperty("Text"), TextTransparency = 0 }):Play()
				TweenService:Create(IconLabel,  TI_NORM, { ImageColor3 = Creator.GetThemeProperty("Text"), ImageTransparency = 0 }):Play()
			end
		end)
		Creator.AddSignal(Tab.Frame.MouseLeave, function()
			if not Tab.Selected then
				TweenService:Create(PillBg, TI_NORM, { BackgroundTransparency = 1 }):Play()
				TweenService:Create(PillStroke, TI_NORM, { Transparency = 1 }):Play()
				TweenService:Create(TitleLabel, TI_NORM, { TextColor3 = Creator.GetThemeProperty("SubText"), TextTransparency = 0 }):Play()
				TweenService:Create(IconLabel,  TI_NORM, { ImageColor3 = Creator.GetThemeProperty("SubText"), ImageTransparency = 0.08 }):Play()
			end
		end)
		Creator.AddSignal(Tab.Frame.MouseButton1Down, function()
			TweenService:Create(PillBg, TI_NORM, { BackgroundTransparency = 0.78 }):Play()
		end)
		Creator.AddSignal(Tab.Frame.MouseButton1Up, function()
			local t = Tab.Selected and 0.85 or 0.91
			TweenService:Create(PillBg, TI_NORM, { BackgroundTransparency = t }):Play()
		end)

		-- ── SetTransparency shim (SelectTab still calls this) ─
		Tab.Motor, Tab.SetTransparency = Creator.SpringMotor(1, Tab.Frame, "BackgroundTransparency")

		-- ── Click ─────────────────────────────────────────────
		Creator.AddSignal(Tab.Frame.MouseButton1Click, function()
			TabModule:SelectTab(TabIndex)
			TabModule.Callback(TabIndex)
		end)

		TabModule.Containers[TabIndex] = Tab.ContainerFrame
		TabModule.Tabs[TabIndex]       = Tab

		-- store appliers so SelectTab can call them
		Tab._applySelected   = applySelected
		Tab._applyUnselected = applyUnselected

		Tab.Container   = Tab.ContainerFrame
		Tab.ScrollFrame = Tab.Container

		function Tab:AddSection(SectionTitle)
			local Section = { Type = "Section" }
			local SectionFrame  = Components.Section(SectionTitle, Tab.Container)
			Section.Container   = SectionFrame.Container
			Section.ScrollFrame = Tab.Container
			setmetatable(Section, Elements)
			return Section
		end

		function Tab:UpdateTheme()
			local isSelected = Tab.Selected
			local colorKey = isSelected and "Accent" or "SubText"
			local colorVal = Creator.GetThemeProperty(colorKey)
			if Creator.Registry[TitleLabel] then
				Creator.Registry[TitleLabel].Properties = { TextColor3 = colorKey }
			end
			if Creator.Registry[IconLabel] then
				Creator.Registry[IconLabel].Properties = { ImageColor3 = colorKey }
			end
			TitleLabel.TextColor3 = colorVal
			IconLabel.ImageColor3 = colorVal
		end

		setmetatable(Tab, Elements)
		return Tab
	end

	function TabModule:GetCurrentTab()
		return self.SelectedTab
	end

	function TabModule:SelectTab(Tab)
		local Window = TabModule.Window

		-- Chan index nil: Window:SelectTab(5) khi chi co 3 tab truoc day nem
		-- loi "index nil with Selected" o `target.Selected = true` ben duoi,
		-- va tram trong hon la SelectedTab da bi ghi thanh 5 -> moi lan cuon
		-- danh sach tab sau do lai loi tiep.
		local target = TabModule.Tabs[Tab]
		if not target then
			return
		end

		TabModule.SelectedTab = Tab

		-- neu dang search thi xoa search de tra element ve cho cu
		if Window.ClearSearch then
			Window.ClearSearch()
		end

		-- deselect all
		for _, TabObject in next, TabModule.Tabs do
			TabObject.Selected = false
			if TabObject._applyUnselected then
				TabObject._applyUnselected()
			else
				TabObject.SetTransparency(1)
			end
		end

		-- select target
		target.Selected = true
		if target._applySelected then
			target._applySelected()
		else
			target.SetTransparency(0.89)
		end

		-- update header text + selector bar (existing window logic)
		Window.TabDisplay.Text = target.Name
		Window.TabDisplay.TextColor3 = Creator.GetThemeProperty("Accent")
		Window.SelectorPosMotor:setGoal(
			Flipper.Spring.new(TabModule:GetCurrentTabPos(), { frequency = 6 })
		)

		-- container swap animation (guarded against rapid tab switching)
		TabModule._SelectNonce = (TabModule._SelectNonce or 0) + 1
		local MyNonce = TabModule._SelectNonce
		task.spawn(function()
			Window.ContainerHolder.Parent = Window.ContainerAnim
			Window.ContainerPosMotor:setGoal(Flipper.Spring.new(12, { frequency = 11 }))
			Window.ContainerBackMotor:setGoal(Flipper.Spring.new(1, { frequency = 11 }))
			task.wait(0.11)
			if TabModule._SelectNonce ~= MyNonce then
				return
			end
			for _, Container in next, TabModule.Containers do
				Container.Visible = false
			end
			TabModule.Containers[Tab].Visible = true
			Window.ContainerPosMotor:setGoal(Flipper.Spring.new(0, { frequency = 6 }))
			Window.ContainerBackMotor:setGoal(Flipper.Spring.new(0, { frequency = 9 }))
			task.wait(0.12)
			if TabModule._SelectNonce == MyNonce then
				Window.ContainerHolder.Parent = Window.ContainerCanvas
			end
		end)
	end

	return TabModule
end)()
Components.Button = function(Theme, Parent, DialogCheck)
	DialogCheck = DialogCheck or false
	local Button = {}

	Button.Title = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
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
		Size = UDim2.new(0, 0, 0, 34),
		Parent = Parent,
		BackgroundTransparency = 0,
		ThemeTag = {
			BackgroundColor3 = "DialogButton",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, Glass.Radius.Control),
		}),
		Glass.Rim({ Transparency = 0.25, Tag = "DialogButtonBorder" }),
		Button.HoverFrame,
		Button.Title,
	})

	local Motor, SetTransparency = Creator.SpringMotor(1, Button.HoverFrame, "BackgroundTransparency", DialogCheck)
	Creator.AddSignal(Button.Frame.MouseEnter, function()
		SetTransparency(0.42)
	end)
	Creator.AddSignal(Button.Frame.MouseLeave, function()
		SetTransparency(1)
	end)
	Creator.AddSignal(Button.Frame.MouseButton1Down, function()
		SetTransparency(0.22)
	end)
	Creator.AddSignal(Button.Frame.MouseButton1Up, function()
		SetTransparency(0.42)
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
			Size = UDim2.new(1, -32, 0, 34),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 10),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		NewDialog.ButtonHolderFrame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 64),
			Position = UDim2.new(0, 0, 1, -64),
			BackgroundTransparency = 0.12,
			ThemeTag = {
				BackgroundColor3 = "DialogHolder",
			},
		}, {
			New("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundTransparency = 0.32,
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
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -40, 0, 22),
			Position = UDim2.fromOffset(20, 22),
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

		local ScaleMotor, Scale = Creator.SpringMotor(1.08, NewDialog.Scale, "Scale")


		NewDialog.Root = New("CanvasGroup", {
			Size = UDim2.fromOffset(320, 170),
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
			Glass.Rim({ Transparency = 0.24, Tag = "DialogBorder", Mode = Enum.ApplyStrokeMode.Contextual }),
			NewDialog.Scale,
			NewDialog.Title,
			NewDialog.ButtonHolderFrame,
		})


		local RootMotor, RootTransparency = Creator.SpringMotor(1, NewDialog.Root, "GroupTransparency")

		function NewDialog:Open()
			Library.DialogOpen = true
			NewDialog.Scale.Scale = 1.08
			TintTransparency(0.42)
			RootTransparency(0)
			Scale(1)
		end

		function NewDialog:Close()
			Library.DialogOpen = false
			TintTransparency(1)
			RootTransparency(1)
			Scale(1.08)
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
						UDim2.new(1 / NewDialog.Buttons, -(((NewDialog.Buttons - 1) * 10) / NewDialog.Buttons), 0, 34)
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
			Position = UDim2.new(1, -24, 1, -24),
			Size = UDim2.new(0, 328, 1, -24),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			Parent = GUI,
		}, {
			New("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				Padding = UDim.new(0, 12),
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
			Position = UDim2.new(0, 16, 0, 14),
			Text = Config.Title,
			RichText = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
			TextSize = 14,
			TextXAlignment = "Left",
			TextYAlignment = "Center",
			Size = UDim2.new(1, -54, 0, 18),
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 1,
			AutoLocalize = false,
			ThemeTag = {
				TextColor3 = "Text",
			},
		})

		NewNotification.ContentLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text = Config.Content,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 15),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			TextWrapped = true,
			AutoLocalize = false,
			ThemeTag = {
				TextColor3 = "Text",
			},
		})

		NewNotification.SubContentLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text = Config.SubContent,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 12,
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
			Position = UDim2.fromOffset(16, 38),
			Size = UDim2.new(1, -32, 0, 0),
		}, {
			New("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 4),
			}),
			NewNotification.ContentLabel,
			NewNotification.SubContentLabel,
		})

		NewNotification.CloseButton = New("TextButton", {
			Text = "",
			Position = UDim2.new(1, -12, 0, 11),
			Size = UDim2.fromOffset(24, 24),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 0.45,
			ThemeTag = { BackgroundColor3 = "Element" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Chip) }),
			New("ImageLabel", {
				Image = Components.Assets.Close,
				Size = UDim2.fromOffset(12, 12),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ThemeTag = {
					ImageColor3 = "SubText",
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

		RootMotor:onStep(function(Values)
			NewNotification.Root.Position = UDim2.new(Values.Scale, Values.Offset, 0, 0)
		end)

		Creator.AddSignal(NewNotification.CloseButton.MouseButton1Click, function()
			NewNotification:Close()
		end)

		Creator.AddSignal(NewNotification.LabelHolder:GetPropertyChangedSignal("AbsoluteSize"), function()
			if not NewNotification.Closed then
				local ContentSize = math.max(NewNotification.LabelHolder.AbsoluteSize.Y, 14)
				NewNotification.Holder.Size = UDim2.new(1, 0, 0, 54 + ContentSize)
			end
		end)

		function NewNotification:Open()
			local ContentSize = math.max(NewNotification.LabelHolder.AbsoluteSize.Y, 14)
			NewNotification.Holder.Size = UDim2.new(1, 0, 0, 54 + ContentSize)

			RootMotor:setGoal({
				Scale = Spring(0, { frequency = 5 }),
				Offset = Spring(0, { frequency = 5 }),
			})
		end

		function NewNotification:Close()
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
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(2, 0),
		ThemeTag = {
			TextColor3 = "Text",
			PlaceholderColor3 = "SubText",
		},
	})

	Textbox.Container = New("Frame", {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.new(0, 8, 0, 0),
		Size = UDim2.new(1, -16, 1, 0),
	}, {
		Textbox.Input,
	})

	local InsetX = Glass.Radius.Control
	Textbox.Indicator = New("Frame", {
		Size = UDim2.new(1, -InsetX * 2, 0, 1),
		Position = UDim2.new(0, InsetX, 1, -1),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = AlternateInputStyle and 0.45 or 0.15,
		ThemeTag = {
			BackgroundColor3 = AlternateInputStyle and "InputIndicator" or "DialogInputLine",
		},
	})

	Textbox.Frame = New("Frame", {
		Size = UDim2.new(0, 0, 0, 32),
		BackgroundTransparency = 0.08,
		Parent = Parent,
		ThemeTag = {
			BackgroundColor3 = AlternateInputStyle and "Input" or "DialogInput",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, Glass.Radius.Control),
		}),
		Glass.Rim({
			Transparency = AlternateInputStyle and 0.30 or 0.32,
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
		Textbox.Indicator.Size = UDim2.new(1, -InsetX * 2, 0, 2)
		Textbox.Indicator.Position = UDim2.new(0, InsetX, 1, -1)
		Textbox.Indicator.BackgroundTransparency = 0
		Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = AlternateInputStyle and "InputFocused" or "DialogHolder" })
		Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = "InputIndicatorFocus" })
	end)

	Creator.AddSignal(Textbox.Input.FocusLost, function()
		Update()
		Textbox.Indicator.Size = UDim2.new(1, -InsetX * 2, 0, 1)
		Textbox.Indicator.Position = UDim2.new(0, InsetX, 1, -1)
		Textbox.Indicator.BackgroundTransparency = AlternateInputStyle and 0.45 or 0.15
		Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = AlternateInputStyle and "Input" or "DialogInput" })
		Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = AlternateInputStyle and "InputIndicator" or "DialogInputLine" })
	end)

	return Textbox
end
Components.TitleBar = function(Config)
	local TitleBar = {}

	local function BarButton(Icon, Pos, Parent, Callback, IsClose)
		local Button = { Callback = Callback or function() end }

		local ButtonStroke = New("UIStroke", {
			Thickness       = 1,
			Transparency    = 0.45,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color           = Color3.fromRGB(255, 255, 255),
			ThemeTag        = { Color = "InElementBorder" },
		})

		local IconImg = New("ImageLabel", {
			Image       = Icon,
			Size        = UDim2.fromOffset(13, 13),
			Position    = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Name        = "Icon",
			ThemeTag    = { ImageColor3 = "SubText" },
		})

		Button.Frame = New("TextButton", {
			Size             = UDim2.fromOffset(28, 28),
			AnchorPoint      = Vector2.new(1, 0.5),
			BackgroundTransparency = 0.30,
			Parent           = Parent,
			Position         = Pos,
			Text             = "",
			ThemeTag         = { BackgroundColor3 = "Element" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Control) }),
			ButtonStroke,
			IconImg,
		})

		local Motor, SetTransparency = Creator.SpringMotor(0.30, Button.Frame, "BackgroundTransparency")
		AddSignal(Button.Frame.MouseEnter, function()
			SetTransparency(0.06)
			TweenService:Create(ButtonStroke, TweenInfo.new(0.16), { Transparency = 0.12 }):Play()
			if IsClose then
				TweenService:Create(IconImg, TweenInfo.new(0.16), { ImageColor3 = Color3.fromRGB(255, 105, 115) }):Play()
			else
				TweenService:Create(IconImg, TweenInfo.new(0.16), { ImageColor3 = Creator.GetThemeProperty("Text") }):Play()
			end
		end)
		AddSignal(Button.Frame.MouseLeave, function()
			SetTransparency(0.30, true)
			TweenService:Create(ButtonStroke, TweenInfo.new(0.16), { Transparency = 0.45 }):Play()
			TweenService:Create(IconImg, TweenInfo.new(0.16), { ImageColor3 = Creator.GetThemeProperty("SubText") }):Play()
		end)
		AddSignal(Button.Frame.MouseButton1Down, function()
			SetTransparency(0.02)
		end)
		AddSignal(Button.Frame.MouseButton1Up, function()
			SetTransparency(0.06)
		end)
		AddSignal(Button.Frame.MouseButton1Click, Button.Callback)

		Button.SetCallback = function(Func) Button.Callback = Func end
		return Button
	end

	-- ── TitleBar frame (height 46) ────────────────────────────
	TitleBar.Frame = New("Frame", {
		Size             = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		Parent           = Config.Parent,
	})

	-- logo
	New("ImageLabel", {
		Image            = "rbxassetid://115743955187199",
		Size             = UDim2.fromOffset(23, 23),
		AnchorPoint      = Vector2.new(0, 0.5),
		Position         = UDim2.new(0, 14, 0.5, 0),
		BackgroundTransparency = 1,
		Parent           = TitleBar.Frame,
	}, {
		New("UIAspectRatioConstraint", {
			AspectRatio = 1,
			AspectType  = Enum.AspectType.FitWithinMaxSize,
		}),
	})

	-- text row (title + subtitle horizontal, vcenter)
	New("Frame", {
		AnchorPoint      = Vector2.new(0, 0.5),
		Position         = UDim2.new(0, 45, 0.5, 0),
		Size             = UDim2.new(1, -172, 0, 20),
		ClipsDescendants = true,
		BackgroundTransparency = 1,
		Parent           = TitleBar.Frame,
	}, {
		New("UIListLayout", {
			Padding           = UDim.new(0, 8),
			FillDirection     = Enum.FillDirection.Horizontal,
			SortOrder         = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		New("TextLabel", {
			RichText         = true,
			Text             = Config.Title,
			FontFace         = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.SemiBold,
				Enum.FontStyle.Normal
			),
			TextSize         = 14,
			TextXAlignment   = Enum.TextXAlignment.Left,
			TextYAlignment   = Enum.TextYAlignment.Center,
			Size             = UDim2.fromScale(0, 1),
			AutomaticSize    = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			AutoLocalize     = false,
			LayoutOrder      = 1,
			ThemeTag         = { TextColor3 = "Text" },
		}),
		New("TextLabel", {
			RichText         = true,
			Text             = Config.SubTitle or "",
			TextTransparency = 0.08,
			FontFace         = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			TextSize         = 12,
			TextXAlignment   = Enum.TextXAlignment.Left,
			TextYAlignment   = Enum.TextYAlignment.Center,
			Size             = UDim2.fromScale(0, 1),
			AutomaticSize    = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			AutoLocalize     = false,
			LayoutOrder      = 2,
			ThemeTag         = { TextColor3 = "SubText" },
		}),
	})

	-- divider
	New("Frame", {
		Name             = "TitleBarDivider",
		BackgroundTransparency = 0.35,
		Size             = UDim2.new(1, 0, 0, 1),
		Position         = UDim2.new(0, 0, 1, 0),
		Parent           = TitleBar.Frame,
		ThemeTag         = { BackgroundColor3 = "TitleBarLine" },
	})

	-- window buttons
	TitleBar.CloseButton = BarButton(
		Components.Assets.Close,
		UDim2.new(1, -12, 0.5, 0),
		TitleBar.Frame,
		function()
			Library.Window:Dialog({
				Title   = "Close",
				Content = "Are you sure you want to unload the interface?",
				Buttons = {
					{ Title = "Yes", Callback = function() Library:Destroy() end },
					{ Title = "No" },
				},
			})
		end,
		true
	)
	TitleBar.MaxButton = BarButton(
		Components.Assets.Max,
		UDim2.new(1, -46, 0.5, 0),
		TitleBar.Frame,
		function() Config.Window.Maximize(not Config.Window.Maximized) end
	)
	TitleBar.MinButton = BarButton(
		Components.Assets.Min,
		UDim2.new(1, -80, 0.5, 0),
		TitleBar.Frame,
		function() Library.Window:Minimize() end
	)

	return TitleBar
end

Components.Window = (function()
	local Spring = Flipper.Spring.new
	local Instant = Flipper.Instant.new
	local New = Creator.New

	return function(Config)
		local Window = {
			Minimized = false,
			Maximized = false,
			Size = Config.Size,
			CurrentPos = 0,
			TabWidth = 0,
			Position = UDim2.fromOffset(
				Camera.ViewportSize.X / 2 - Config.Size.X.Offset / 2,
				Camera.ViewportSize.Y / 2 - Config.Size.Y.Offset / 2
			),
		}

		local Dragging, DragInput, MousePos, StartPos = false
		local Resizing, ResizePos = false
		local MinimizeNotif = false

		Window.TabWidth = Config.TabWidth

		local Selector = New("Frame", {
			Size = UDim2.fromOffset(3, 0),
			Visible = false,
			BackgroundColor3 = Color3.fromRGB(76, 194, 255),
			Position = UDim2.fromOffset(0, 17),
			AnchorPoint = Vector2.new(0, 0.5),
			ThemeTag = {
				BackgroundColor3 = "Accent",
			},
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 2) }),
		})

		local ResizeStartFrame = New("Frame", {
			Size = UDim2.fromOffset(22, 22),
			BackgroundTransparency = 1,
			ZIndex = 6,
			Position = UDim2.new(1, -22, 1, -22),
		}, {
			New("Frame", {
				Size = UDim2.fromOffset(10, 2),
				Position = UDim2.new(1, -14, 1, -6),
				Rotation = -45,
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				Interactable = false,
				ThemeTag = { BackgroundColor3 = "SubText" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			}),
			New("Frame", {
				Size = UDim2.fromOffset(6, 2),
				Position = UDim2.new(1, -9, 1, -4),
				Rotation = -45,
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				Interactable = false,
				ThemeTag = { BackgroundColor3 = "SubText" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			}),
		})

		Window.TabHolder = New("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScrollBarImageTransparency = 1,
			ScrollBarThickness = 0,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromScale(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			New("UIPadding", {
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 4),
			}),
		})

		-- (Da bo mot bien `Icon` = TextButton kem UIPadding + ImageLabel +
		-- UIAspectRatioConstraint duoc tao o day: no khong bao gio duoc parent
		-- va khong cho nao dung den -> 4 Instance mo hoi moi lan mo cua so.
		-- Logo da nam trong Components.TitleBar.)

		-- (Da bo 2 bien `OFFSETY` khong dung: mot cai = 120, mot cai = 0, khai
		-- bao trung ten trong cung ham va khong duoc doc o dau ca.)

		-- ── Search bar toggle (Config.SearchBar) ──────────────
		local UseSearchBar = Config.SearchBar and true or false

		-- ── Search box (tren cung phan hien thi tab) ──────────
		local SearchIcon = New("ImageLabel", {
			Image       = "rbxassetid://10734943674",
			Size        = UDim2.fromOffset(15, 15),
			AnchorPoint = Vector2.new(0, 0.5),
			Position    = UDim2.new(0, 10, 0.5, 0),
			BackgroundTransparency = 1,
			ThemeTag    = { ImageColor3 = "SubText" },
		})

		local SearchInput = New("TextBox", {
			FontFace         = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text             = "",
			PlaceholderText  = "Search...",
			PlaceholderColor3 = Color3.fromRGB(211, 224, 215),
			TextColor3       = Color3.fromRGB(255, 255, 255),
			TextSize         = 13,
			TextXAlignment   = Enum.TextXAlignment.Left,
			TextYAlignment   = Enum.TextYAlignment.Center,
			BackgroundTransparency = 1,
			Size             = UDim2.new(1, -38, 1, 0),
			Position         = UDim2.new(0, 32, 0, 0),
			ClearTextOnFocus = false,
			TextTruncate     = Enum.TextTruncate.AtEnd,
			AutoLocalize     = false,
			ThemeTag         = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
		})

		local SearchStroke = New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Transparency    = 0.40,
			Color           = Color3.fromRGB(255, 255, 255),
			ThemeTag        = { Color = "InElementBorder" },
		})

		local SearchBox = New("Frame", {
			Size     = UDim2.new(0, Window.TabWidth, 0, 32),
			Position = UDim2.new(0, 14, 0, 58),
			BackgroundTransparency = 0.08,
			Visible  = UseSearchBar,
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
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("TextButton") then
					if ElementMatches(child, q) then
						-- dam bao co "nha" de tra ve (element tao truoc ban va nay)
						if not ElementHomes[child] then
							RememberHome(child, child.Parent, child.LayoutOrder)
						end

						table.insert(MovedElements, child)
						child.LayoutOrder = order.n
						order.n = order.n + 1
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
			end
		end

		Creator.AddSignal(SearchInput:GetPropertyChangedSignal("Text"), function()
			local q = SearchInput.Text:lower()

			-- luon tra element ve cho cu truoc khi loc lai
			RestoreElements()

			if q == "" then
				SearchResults.Visible = false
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
		end)

		local TabFrame = New("Frame", {
			Size             = UDim2.new(0, Window.TabWidth, 1, UseSearchBar and -110 or -72),
			Position         = UDim2.new(0, 14, 0, UseSearchBar and 96 or 58),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex           = 2,
		}, {
			Window.TabHolder,
			Selector,
		})

		-- ── API bật/tắt search bar ────────────────────────────
		function Window:SetSearchBar(Value)
			UseSearchBar = Value and true or false
			SearchBox.Visible = UseSearchBar
			if not UseSearchBar then
				-- reset filter khi tắt
				SearchInput.Text = ""
			end
			TabFrame.Size     = UDim2.new(0, Window.TabWidth, 1, UseSearchBar and -110 or -72)
			TabFrame.Position = UDim2.new(0, 14, 0, UseSearchBar and 96 or 58)
		end

		Window.TabDisplay = New("TextLabel", {
			RichText         = true,
			Text             = "Tab",
			TextTransparency = 0,
			FontFace         = Font.new("rbxassetid://12187365364",
			                   Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
			TextSize         = 21,
			TextXAlignment   = Enum.TextXAlignment.Left,
			TextYAlignment   = Enum.TextYAlignment.Center,
			TextTruncate     = Enum.TextTruncate.AtEnd,
			Size             = UDim2.new(1, -Window.TabWidth - 46, 0, 26),
			Position         = UDim2.fromOffset(Window.TabWidth + 32, 56),
			BackgroundTransparency = 1,
			AutoLocalize     = false,
			ThemeTag         = { TextColor3 = "Accent" },
		})

		Window.ContainerHolder = New("Frame", {
			Size             = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		})

		Window.ContainerAnim = New("CanvasGroup", {
			Size             = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		})

		Window.ContainerCanvas = New("Frame", {
			Size             = UDim2.new(1, -Window.TabWidth - 42, 1, -98),
			Position         = UDim2.fromOffset(Window.TabWidth + 32, 88),
			BackgroundTransparency = 1,
		}, {
			Window.ContainerAnim,
			Window.ContainerHolder,
		})

		-- Dwac Dark Glass: the Root itself IS the obsidian glass surface.
		Window.Root = New("Frame", {
			Name = "DwacDarkGlassSurface",
			Size = Window.Size,
			Position = Window.Position,
			Parent = Config.Parent,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = Library.Transparency
				and math.min(Library.GlassTransparencyValue, 0.06)
				or 0.02,
			BorderSizePixel = 0,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Glass.Radius.Window),
			}),
			New("UIGradient", {
				Name = "DarkGlassColorBlend",
				Rotation = 115, -- diagonal obsidian-to-theme tint sweep
				ThemeTag = { Color = "DarkGlassGradient" },
			}),
			-- Soft corner glow: diagonal sheen radiating from the top-left corner,
			-- fading smoothly into the obsidian black base.
			New("Frame", {
				Name = "DarkGlassCornerGlow",
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 0,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, Glass.Radius.Window),
				}),
				New("UIGradient", {
					Rotation = 45, -- top-left (0) to bottom-right (1)
					ThemeTag = { Color = "DarkGlassGlow" },
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.00, 0.80),
						NumberSequenceKeypoint.new(0.24, 0.93),
						NumberSequenceKeypoint.new(0.48, 1.00),
						NumberSequenceKeypoint.new(1.00, 1.00),
					}),
				}),
			}),
			-- Quiet, inset sidebar backing tinted harmoniously with the active theme.
			New("Frame", {
				Name = "DwacSidebarSurface",
				Position = UDim2.fromOffset(8, 52),
				Size = UDim2.new(0, Window.TabWidth + 12, 1, -60),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = Library.Transparency
					and math.min(Library.SidebarTransparencyValue, 0.10)
					or 0.02,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Card) }),
				New("UIGradient", {
					Name = "SidebarColorBlend",
					Rotation = 115,
					ThemeTag = { Color = "SidebarGlassGradient" },
				}),
				New("UIStroke", {
					Thickness = 1,
					Transparency = 0.45,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					ThemeTag = { Color = "TitleBarLine" },
				}),
			}),
			New("Frame", {
				Name = "DwacSidebarDivider",
				Visible = false,
				Position = UDim2.new(0, Window.TabWidth + 24, 0, 52),
				Size = UDim2.new(0, 1, 1, -60),
				BackgroundColor3 = Color3.fromRGB(45, 48, 58),
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				ZIndex = 1,
				ThemeTag = { BackgroundColor3 = "TitleBarLine" },
			}),
			New("UIStroke", {
				Thickness = 1,
				Transparency = 0.22,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(220, 232, 224),
				ThemeTag = { Color = "DarkGlassBorder" },
			}),
			-- Foreground siblings are created after the glass decorators so text,
			-- icons, tabs and controls always remain above the background surface.
			Window.TabDisplay,
			Window.ContainerCanvas,
			SearchBox,
			TabFrame,
			ResizeStartFrame,
		})

		Window.DarkGlassSurface = {
			Frame = Window.Root,
			Sidebar = Window.Root:FindFirstChild("DwacSidebarSurface"),
		}

		Window.TitleBar = Components.TitleBar({
			Title = Config.Title,
			SubTitle = Config.SubTitle,
			Parent = Window.Root,
			Window = Window,
		})


		local SizeMotor = Flipper.GroupMotor.new({
			X = Window.Size.X.Offset,
			Y = Window.Size.Y.Offset,
		})

		local PosMotor = Flipper.GroupMotor.new({
			X = Window.Position.X.Offset,
			Y = Window.Position.Y.Offset,
		})

		Window.SelectorPosMotor = Flipper.SingleMotor.new(17)
		Window.SelectorSizeMotor = Flipper.SingleMotor.new(0)
		Window.ContainerBackMotor = Flipper.SingleMotor.new(0)
		Window.ContainerPosMotor = Flipper.SingleMotor.new(94)

		SizeMotor:onStep(function(values)
			Window.Root.Size = UDim2.new(0, values.X, 0, values.Y)
		end)

		PosMotor:onStep(function(values)
			Window.Root.Position = UDim2.new(0, values.X, 0, values.Y)
		end)

		local LastValue = 0
		local LastTime = 0
		Window.SelectorPosMotor:onStep(function(Value)
			Selector.Position = UDim2.new(0, 0, 0, Value + 17)
			local Now = tick()
			local DeltaTime = Now - LastTime

			if LastValue ~= nil then
				Window.SelectorSizeMotor:setGoal(Spring((math.abs(Value - LastValue) / (DeltaTime * 60)) + 16))
				LastValue = Value
			end
			LastTime = Now
		end)

		Window.SelectorSizeMotor:onStep(function(Value)
			Selector.Size = UDim2.new(0, 4, 0, Value)
		end)

		Window.ContainerBackMotor:onStep(function(Value)
			Window.ContainerAnim.GroupTransparency = Value
		end)

		Window.ContainerPosMotor:onStep(function(Value)
			Window.ContainerAnim.Position = UDim2.fromOffset(0, Value)
		end)

		local OldSizeX = Window.Size.X.Offset
		local OldSizeY = Window.Size.Y.Offset
		Window.Maximize = function(Value, NoPos, Instant)
			if type(Value) == "table" and Value == Window then
				Value = not Window.Maximized
			elseif Value == nil then
				Value = not Window.Maximized
			end
			Window.Maximized = Value
			if Window.TitleBar and Window.TitleBar.MaxButton then
				Window.TitleBar.MaxButton.Frame.Icon.Image = Value and Components.Assets.Restore or Components.Assets.Max
			end

			if Value then
				OldSizeX = Window.Size.X.Offset
				OldSizeY = Window.Size.Y.Offset
			end
			local SizeX = Value and Camera.ViewportSize.X or (OldSizeX or Window.Size.X.Offset)
			local SizeY = Value and Camera.ViewportSize.Y or (OldSizeY or Window.Size.Y.Offset)
			SizeMotor:setGoal({
				X = Flipper[Instant and "Instant" or "Spring"].new(SizeX, { frequency = 6 }),
				Y = Flipper[Instant and "Instant" or "Spring"].new(SizeY, { frequency = 6 }),
			})
			Window.Size = UDim2.fromOffset(SizeX, SizeY)

			if not NoPos then
				PosMotor:setGoal({
					X = Spring(Value and 0 or Window.Position.X.Offset, { frequency = 6 }),
					Y = Spring(Value and 0 or Window.Position.Y.Offset, { frequency = 6 }),
				})
			end
		end

		Creator.AddSignal(Window.TitleBar.Frame.InputBegan, function(Input)
			if
				Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				Dragging = true
				MousePos = Input.Position
				StartPos = Window.Root.Position

				if Window.Maximized then
					StartPos = UDim2.fromOffset(
						Mouse.X - (Mouse.X * ((OldSizeX - 100) / Window.Root.AbsoluteSize.X)),
						Mouse.Y - (Mouse.Y * (OldSizeY / Window.Root.AbsoluteSize.Y))
					)
				end
			end
		end)

		Creator.AddSignal(Window.TitleBar.Frame.InputChanged, function(Input)
			if
				Input.UserInputType == Enum.UserInputType.MouseMovement
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				DragInput = Input
			end
		end)

		Creator.AddSignal(ResizeStartFrame.InputBegan, function(Input)
			if
				Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				Resizing = true
				ResizePos = Input.Position
			end
		end)

		Creator.AddSignal(UserInputService.InputChanged, function(Input)
			if Input == DragInput and Dragging then
				local Delta = Input.Position - MousePos
				Window.Position = UDim2.fromOffset(StartPos.X.Offset + Delta.X, StartPos.Y.Offset + Delta.Y)
				PosMotor:setGoal({
					X = Instant(Window.Position.X.Offset),
					Y = Instant(Window.Position.Y.Offset),
				})

				if Window.Maximized then
					Window.Maximize(false, true, true)
				end
			end

			if
				(Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
				and Resizing
			then
				local Delta = Input.Position - ResizePos
				local StartSize = Window.Size

				local TargetSize = Vector3.new(StartSize.X.Offset, StartSize.Y.Offset, 0) + Vector3.new(1, 1, 0) * Delta
				local TargetSizeClamped =
					Vector2.new(math.clamp(TargetSize.X, 490, 2048), math.clamp(TargetSize.Y, 390, 2048))

				SizeMotor:setGoal({
					X = Flipper.Instant.new(TargetSizeClamped.X),
					Y = Flipper.Instant.new(TargetSizeClamped.Y),
				})
			end
		end)

		Creator.AddSignal(UserInputService.InputEnded, function(Input)
			if
				Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				if Dragging then
					Dragging = false
				end
				if Resizing then
					Resizing = false
					Window.Size = UDim2.fromOffset(SizeMotor:getValue().X, SizeMotor:getValue().Y)
				end
			end
		end)

		Creator.AddSignal(Window.TabHolder.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
			Window.TabHolder.CanvasSize = UDim2.new(0, 0, 0, Window.TabHolder.UIListLayout.AbsoluteContentSize.Y + 8)
		end)

		local function IsMinimizeKeyPressed(Input)
			if Library.Unloaded or Library.IsPickingKeybind or UserInputService:GetFocusedTextBox() then
				return false
			end
			if type(Library.MinimizeKeybind) == "table" and Library.MinimizeKeybind.Type == "Keybind" then
				local BindVal = tostring(Library.MinimizeKeybind.Value or "")
				if BindVal == "" or BindVal == "None" or BindVal == "Unknown" then
					return false
				end
				if BindVal == "MouseLeft" then
					return Input.UserInputType == Enum.UserInputType.MouseButton1
				elseif BindVal == "MouseRight" then
					return Input.UserInputType == Enum.UserInputType.MouseButton2
				elseif Input.UserInputType == Enum.UserInputType.Keyboard then
					return Input.KeyCode.Name == BindVal
				end
				return false
			end
			if Input.UserInputType == Enum.UserInputType.Keyboard and Library.MinimizeKey then
				if typeof(Library.MinimizeKey) == "EnumItem" then
					return Input.KeyCode == Library.MinimizeKey
				elseif type(Library.MinimizeKey) == "string" then
					return Input.KeyCode.Name == Library.MinimizeKey
				end
			end
			return false
		end

		Creator.AddSignal(UserInputService.InputBegan, function(Input)
			if IsMinimizeKeyPressed(Input) then
				Window:Minimize()
			end
		end)

		local function ClosePopupsOnMinimize()
			for _, OpenFrame in next, Library.OpenFrames do
				if OpenFrame and OpenFrame.Visible then
					OpenFrame.Visible = false
				end
			end
		end

		function Window:ToggleInterface()
			Window.Minimized = not Window.Minimized
			Window.Root.Visible = not Window.Minimized
			if Window.Minimized then
				ClosePopupsOnMinimize()
			end
		end

		function Window:Minimize()
			Window.Minimized = not Window.Minimized
			Window.Root.Visible = not Window.Minimized
			if Window.Minimized then
				ClosePopupsOnMinimize()
			end
			if not MinimizeNotif then
				MinimizeNotif = true
				local Key = (
					type(Library.MinimizeKeybind) == "table"
					and Library.MinimizeKeybind.Value
				) or (
					typeof(Library.MinimizeKey) == "EnumItem" and Library.MinimizeKey.Name or Library.MinimizeKey
				) or "RightControl"
				Library:Notify({
					Title = "Interface",
					Content = "Press " .. tostring(Key) .. " to toggle the interface.",
					Duration = 6
				})
			end
			--pcall(SwapIco)
		end

		function Window:Destroy()
			Window.Root:Destroy()
		end

		local DialogModule = Components.Dialog:Init(Window)
		function Window:Dialog(Config)
			local Dialog = DialogModule:Create()
			Dialog.Title.Text = Config.Title

			local MaxWidth = math.max(300, Window.Size.X.Offset - 120)
			local Content = New("TextLabel", {
				FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
				Text = Config.Content,
				TextColor3 = Color3.fromRGB(240, 240, 240),
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, -40, 0, 18),
				Position = UDim2.fromOffset(20, 56),
				BackgroundTransparency = 1,
				Parent = Dialog.Root,
				ClipsDescendants = false,
				AutoLocalize = false,
				ThemeTag = {
					TextColor3 = "Text",
				},
			})

			New("UISizeConstraint", {
				MinSize = Vector2.new(320, 170),
				MaxSize = Vector2.new(640, math.huge),
				Parent = Dialog.Root,
			})

			local Measured = TextService:GetTextSize(
				tostring(Config.Content or ""),
				14,
				Enum.Font.GothamMedium,
				Vector2.new(MaxWidth - 40, math.huge)
			)
			local DialogWidth = math.clamp(math.max(Measured.X + 48, 320), 320, MaxWidth)
			local DialogHeight = math.max(170, Measured.Y + 136)
			Dialog.Root.Size = UDim2.fromOffset(DialogWidth, DialogHeight)

			for _, Button in next, Config.Buttons do
				Dialog:Button(Button.Title, Button.Callback)
			end

			Dialog:Open()
		end

		local TabModule = Components.Tab:Init(Window)
		function Window:AddTab(TabConfig)
			return TabModule:New(TabConfig.Title, TabConfig.Icon, Window.TabHolder)
		end

		function Window:GetCurrentTab()
			return TabModule:GetCurrentTab()
		end

		function Window:TabChanged(func)
			TabModule.Callback = func
		end

		function Window:SelectTab(Tab)
			TabModule:SelectTab(Tab)
		end

		Creator.AddSignal(Window.TabHolder:GetPropertyChangedSignal("CanvasPosition"), function()
			LastValue = TabModule:GetCurrentTabPos() + 16
			LastTime = 0
			Window.SelectorPosMotor:setGoal(Instant(TabModule:GetCurrentTabPos()))
		end)

		return Window
	end
end)()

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
		ButtonFrame:SetRightMargin(52)

		local ButtonBadgeStroke = New("UIStroke", {
			Thickness = 1,
			Transparency = 0.40,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			ThemeTag = { Color = "InElementBorder" },
		})

		local ButtonIco = New("ImageLabel", {
			Image = "rbxassetid://10734898476",
			Size = UDim2.fromOffset(14, 14),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			ZIndex = 3,
			ThemeTag = {
				ImageColor3 = "SubText",
			},
		})

		local ButtonBadge = New("Frame", {
			Size = UDim2.fromOffset(28, 28),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			BackgroundTransparency = 0.20,
			Interactable = false,
			ZIndex = 2,
			Parent = ButtonFrame.Frame,
			ThemeTag = { BackgroundColor3 = "Input" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Chip) }),
			ButtonBadgeStroke,
			ButtonIco,
		})

		Creator.AddSignal(ButtonFrame.Frame.MouseEnter, function()
			TweenService:Create(ButtonBadgeStroke, TweenInfo.new(0.16), { Transparency = 0.12 }):Play()
			TweenService:Create(ButtonIco, TweenInfo.new(0.16), { ImageColor3 = Creator.GetThemeProperty("Text") }):Play()
		end)
		Creator.AddSignal(ButtonFrame.Frame.MouseLeave, function()
			TweenService:Create(ButtonBadgeStroke, TweenInfo.new(0.16), { Transparency = 0.40 }):Play()
			TweenService:Create(ButtonIco, TweenInfo.new(0.16), { ImageColor3 = Creator.GetThemeProperty("SubText") }):Play()
		end)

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
		ToggleFrame:SetRightMargin(74)

		Toggle.SetTitle        = ToggleFrame.SetTitle
		Toggle.AddText         = ToggleFrame.AddText
		Toggle.SetDesc         = ToggleFrame.SetDesc
		Toggle.Visible         = ToggleFrame.Visible
		Toggle.GetOriginalText = ToggleFrame.GetOriginalText
		Toggle.Elements        = ToggleFrame

		-- ── Track (pill) ──────────────────────────────────────
		local Track = New("Frame", {
			Size             = UDim2.fromOffset(48, 26),
			AnchorPoint      = Vector2.new(1, 0.5),
			Position         = UDim2.new(1, -14, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(22, 24, 31),
			BackgroundTransparency = 0.08,
			ZIndex           = 2,
			Parent           = ToggleFrame.Frame,
			ThemeTag         = { BackgroundColor3 = "ToggleTrack" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", {
				Transparency    = 0.30,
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
			Size             = UDim2.fromOffset(20, 20),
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
				Transparency    = 0.45,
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
			TweenService:Create(Thumb, TI_BACK, { Position = UDim2.new(0, 25, 0.5, 0)}):Play()
		end

		-- Press squish
		Creator.AddSignal(ToggleFrame.Frame.MouseButton1Down, function()
			TweenService:Create(Thumb, TI_QUICK, {
				Size = UDim2.fromOffset(Toggle.Value and 18 or 23, 20),
			}):Play()
		end)
		Creator.AddSignal(ToggleFrame.Frame.MouseButton1Up, function()
			TweenService:Create(Thumb, TI_BACK, {
				Size = UDim2.fromOffset(20, 20),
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
		DropdownFrame:SetRightMargin(192)

		Dropdown.SetTitle = DropdownFrame.SetTitle
		Dropdown.SetDesc = DropdownFrame.SetDesc
		Dropdown.Visible = DropdownFrame.Visible
		Dropdown.Elements = DropdownFrame

		local DropdownDisplay = New("TextBox", {
			FontFace        = Font.new("rbxasset://fonts/families/GothamSSm.json",
			                           Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			Text            = "",
			PlaceholderText = "Select...",
			PlaceholderColor3 = Color3.fromRGB(160, 165, 178),
			TextColor3      = Color3.fromRGB(255, 255, 255),
			TextSize        = 13,
			TextYAlignment  = Enum.TextYAlignment.Center,
			TextXAlignment  = Enum.TextXAlignment.Left,
			Size            = UDim2.new(1, -34, 1, 0),
			Position        = UDim2.fromOffset(10, 0),
			BackgroundTransparency = 1,
			TextTruncate    = Enum.TextTruncate.AtEnd,
			Interactable    = false,
			AutoLocalize    = false,
			ThemeTag        = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
		})

		-- chevron icon (right side)
		local DropdownIco = New("ImageLabel", {
			Image           = "rbxassetid://10709790948",
			Size            = UDim2.fromOffset(15, 15),
			AnchorPoint     = Vector2.new(1, 0.5),
			Position        = UDim2.new(1, -8, 0.5, 0),
			BackgroundTransparency = 1,
			Rotation        = 90,
			ThemeTag        = { ImageColor3 = "SubText" },
		})

		local DropdownUnderline = New("Frame", {
			Name            = "DropdownUnderline",
			Size            = UDim2.new(1, -Glass.Radius.Control * 2, 0, 1),
			AnchorPoint     = Vector2.new(0, 1),
			Position        = UDim2.new(0, Glass.Radius.Control, 1, -1),
			BackgroundTransparency = 0.45,
			Interactable    = false,
			ThemeTag        = { BackgroundColor3 = "InElementBorder" },
		})

		local DropdownInner = New("TextButton", {
			Size            = UDim2.fromOffset(168, 32),
			Position        = UDim2.new(1, -14, 0.5, 0),
			AnchorPoint     = Vector2.new(1, 0.5),
			BackgroundTransparency = 0.06,
			ZIndex          = 2,
			Parent          = DropdownFrame.Frame,
			AutoLocalize    = false,
			ThemeTag        = { BackgroundColor3 = "DropdownFrame" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Control) }),
			Glass.Rim({ Transparency = 0.30, Tag = "InElementBorder" }),
			DropdownUnderline,
			DropdownIco,
			DropdownDisplay,
		})

		-- focus/open: underline brightens
		local TI_UL = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local DropdownHoverMotor, SetDropdownHover = Creator.SpringMotor(0.06, DropdownInner, "BackgroundTransparency")
		Creator.AddSignal(DropdownInner.MouseEnter, function()
			SetDropdownHover(0.01)
			TweenService:Create(DropdownUnderline, TI_UL, { BackgroundTransparency = 0.15 }):Play()
		end)
		Creator.AddSignal(DropdownInner.MouseLeave, function()
			SetDropdownHover(0.06)
			TweenService:Create(DropdownUnderline, TI_UL, {
				BackgroundTransparency = Dropdown.Opened and 0 or 0.45
			}):Play()
		end)

		local ClearButton
		if Dropdown.Multi then
			local ClearChildren = {
				New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Control) }),
				Glass.Rim({ Transparency = 0.35, Tag = "InElementBorder" }),
				New("ImageLabel", {
					Image       = "rbxassetid://10747384394", -- lucide-x
					Size        = UDim2.fromOffset(14, 14),
					Position    = Dropdown.Searchable and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 12, 0.5, 0),
					AnchorPoint = Dropdown.Searchable and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					ThemeTag    = { ImageColor3 = "SubText" },
				}),
			}
			if not Dropdown.Searchable then
				table.insert(ClearChildren, New("TextLabel", {
					FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
					Text = "Clear Selection",
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 32, 0, 0),
					Size = UDim2.new(1, -40, 1, 0),
					AutoLocalize = false,
					ThemeTag = { TextColor3 = "SubText" },
				}))
			end
			ClearButton = New("TextButton", {
				Name             = "DropdownClear",
				Text             = "",
				Size             = Dropdown.Searchable and UDim2.fromOffset(34, 34) or UDim2.new(1, -16, 0, 32),
				BackgroundTransparency = 0.16,
				Visible          = false,
				AutoLocalize     = false,
				ThemeTag         = { BackgroundColor3 = "Input" },
			}, ClearChildren)
		end

		-- เพิ่ม hover effect สำหรับ clear button
		if ClearButton then
			local ClearHoverMotor, SetClearHover = Creator.SpringMotor(0.16, ClearButton, "BackgroundTransparency")
			Creator.AddSignal(ClearButton.MouseEnter, function()
				SetClearHover(0.04)
			end)
			Creator.AddSignal(ClearButton.MouseLeave, function()
				SetClearHover(0.16)
			end)
			Creator.AddSignal(ClearButton.MouseButton1Down, function()
				SetClearHover(0.0)
			end)
			Creator.AddSignal(ClearButton.MouseButton1Up, function()
				SetClearHover(0.04)
			end)

			-- ฟังก์ชันล้างค่าทั้งหมด
			Creator.AddSignal(ClearButton.MouseButton1Click, function()
				if Dropdown.Multi then
					Dropdown.Value = {}
					for _, Button in next, Dropdown.Buttons do
						Button:UpdateButton()
					end
					Dropdown:Display()
					Dropdown:Close()
					Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
					Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
				end
			end)
		end

		local DropdownListLayout = New("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		-- SEARCHABLE BOX & CLEAR BUTTON (tich hop ben trong DropdownHolderFrame)
		local Border = New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			Transparency = 0.35,
			Thickness = 1,
			ThemeTag = {
				Color = "InElementBorder",
			},
		})

		local searchIcon = New("ImageLabel", {
			Image = "rbxassetid://10734943674",
			Size = UDim2.fromOffset(15, 15),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			BackgroundTransparency = 1,
			Rotation = 0,
			ThemeTag = {
				ImageColor3 = "SubText",
			},
		})

        local DropdownSearch = New("TextBox", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			Text = "",
			PlaceholderText = "Search...",
			PlaceholderColor3 = Color3.fromRGB(180, 180, 190),
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 13,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -36, 1, 0),
			Position = UDim2.new(0, 32, 0, 0),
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
			Size = UDim2.new(1, (Dropdown.Multi and -56 or -16), 0, 34),
			Position = UDim2.fromOffset(8, 8),
			BackgroundTransparency = 0.12,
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

		local SearchFocusMotor, SetSearchFocus = Creator.SpringMotor(0.35, Border, "Transparency")
		Creator.AddSignal(DropdownSearch.Focused, function()
			SetSearchFocus(0.08)
		end)
		Creator.AddSignal(DropdownSearch.FocusLost, function()
			SetSearchFocus(0.35)
		end)

		local hasTopControls = Dropdown.Searchable or Dropdown.Multi
		local DropdownScrollFrame = New("ScrollingFrame", {
			Size = UDim2.new(1, -12, 1, hasTopControls and -54 or -16),
			Position = UDim2.fromOffset(6, hasTopControls and 48 or 8),
			BackgroundTransparency = 1,
			BottomImage = "rbxassetid://6889812791",
			MidImage = "rbxassetid://6889812721",
			TopImage = "rbxassetid://6276641225",
			ScrollBarImageColor3 = Color3.fromRGB(120, 120, 120),
			ScrollBarImageTransparency = 0.55,
			ScrollBarThickness = 4,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromScale(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ThemeTag = { ScrollBarImageColor3 = "SubText" },
		}, {
			DropdownListLayout,
			New("UIPadding", {
				PaddingRight = UDim.new(0, 6),
				PaddingTop = UDim.new(0, 2),
				PaddingBottom = UDim.new(0, 2),
			}),
		})

		local DropdownHolderFrame = New("Frame", {
		    Size             = UDim2.fromScale(1, 0.6),
		    BackgroundTransparency = 0.02,
		    ClipsDescendants = true,
		    ZIndex           = 2,
		    ThemeTag         = { BackgroundColor3 = "DropdownHolder" },
		}, {
		    New("UICorner", {
		        CornerRadius = UDim.new(0, Glass.Radius.Card),
		    }),
		    Glass.Rim({ Transparency = 0.20, Tag = "DropdownBorder" }),
		    SearchBase,
		    DropdownScrollFrame,
		})

		if ClearButton then
			ClearButton.Parent = DropdownHolderFrame
			ClearButton.Position = Dropdown.Searchable and UDim2.new(1, -42, 0, 8) or UDim2.fromOffset(8, 8)
			ClearButton.ZIndex = 5
		end


		local DropdownHolderCanvas = New("Frame", {
		    BackgroundTransparency = 1,
		    Size             = UDim2.fromOffset(210, 300),
		    Parent           = Library.GUI,
		    Visible          = false,
		}, {
			DropdownHolderFrame,
			New("UISizeConstraint", {
				MinSize = Vector2.new(205, 0),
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
				FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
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

        local MAX_DROPDOWN_ITEMS = 6

        local function ComputePopupWidth()
            local maxText = 0
            for _, val in ipairs(Dropdown.Values or {}) do
                local bounds = TextService:GetTextSize(
                    tostring(val),
                    13,
                    Enum.Font.GothamMedium,
                    Vector2.new(math.huge, math.huge)
                )
                if bounds.X > maxText then
                    maxText = bounds.X
                end
            end
            return math.clamp(maxText + 56, 205, 290)
        end

        local ListSizeX = ComputePopupWidth()

        local function RecalculateListPosition()
            local vp = Camera.ViewportSize
            local popupW = math.max(DropdownHolderCanvas.AbsoluteSize.X, ListSizeX)
            local popupH = DropdownHolderCanvas.AbsoluteSize.Y

            local rightX = DropdownInner.AbsolutePosition.X + DropdownInner.AbsoluteSize.X + 12
            local baseX = rightX
            if rightX + popupW > vp.X - 8 then
                baseX = DropdownInner.AbsolutePosition.X - popupW - 10
            end
            baseX = math.clamp(baseX, 8, math.max(8, vp.X - popupW - 8))

            local baseY = DropdownInner.AbsolutePosition.Y - 4
            if baseY + popupH > vp.Y - 8 then
                baseY = vp.Y - popupH - 8
            end
            baseY = math.max(8, baseY)

            DropdownHolderCanvas.Position = UDim2.fromOffset(baseX, baseY)
        end

		local function RecalculateListSize()
			ListSizeX = ComputePopupWidth()
			local searchOffset = (Dropdown.Searchable or Dropdown.Multi) and 48 or 0
			local maxHeight = (42 * MAX_DROPDOWN_ITEMS) + searchOffset + 12
			if #Dropdown.Values > MAX_DROPDOWN_ITEMS then
				DropdownHolderCanvas.Size = UDim2.fromOffset(ListSizeX, maxHeight)
			else
				local contentH = math.max(DropdownListLayout.AbsoluteContentSize.Y, #Dropdown.Values * 42)
				DropdownHolderCanvas.Size = UDim2.fromOffset(ListSizeX, math.min(contentH + 22 + searchOffset, maxHeight))
			end
		end

		local function RecalculateCanvasSize()
			local contentHeight = DropdownListLayout.AbsoluteContentSize.Y
			if Dropdown.LoadedItems < #Dropdown.Values then
				contentHeight = contentHeight + 45
			end
			DropdownScrollFrame.CanvasSize = UDim2.fromOffset(0, contentHeight + 8)
		end

		Creator.AddSignal(DropdownListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), RecalculateCanvasSize)

		RecalculateListSize()
		RecalculateListPosition()

		Creator.AddSignal(DropdownInner:GetPropertyChangedSignal("AbsolutePosition"), function()
			if Dropdown.Opened then
				RecalculateListPosition()
			end
		end)

		Creator.AddSignal(DropdownHolderCanvas:GetPropertyChangedSignal("Visible"), function()
			if not DropdownHolderCanvas.Visible and Dropdown.Opened then
				Dropdown:Close()
			end
		end)

		-- Scroll detection for lazy loading
		Creator.AddSignal(DropdownScrollFrame:GetPropertyChangedSignal("CanvasPosition"), function()
			if not Dropdown.Opened or Dropdown.IsLoadingBatch then return end
			
			local scrollFrame = DropdownScrollFrame
			local scrollPosition = scrollFrame.CanvasPosition.Y
			local scrollFrameHeight = scrollFrame.AbsoluteSize.Y
			local canvasHeight = scrollFrame.CanvasSize.Y.Offset
			
			if scrollPosition + scrollFrameHeight >= canvasHeight - 50 and Dropdown.LoadedItems < #Dropdown.Values then
				Dropdown:LoadNextBatch()
			end
		end)

		Creator.AddSignal(DropdownSearch:GetPropertyChangedSignal("Text"), function()
			local Text = DropdownSearch.Text:lower()
			if Text ~= "" and Dropdown.LoadedItems < #Dropdown.Values and not Dropdown.IsLoadingBatch then
				Dropdown:LoadAllItems()
			end

			for _, Element in ipairs(DropdownScrollFrame:GetChildren()) do
				local Label = Element:FindFirstChild("ButtonLabel")
				if Label and Element.Name ~= "LoadingIndicator" then
					Element.Visible = Text == ""
						or Label.Text:lower():find(Text, 1, true) ~= nil
				end
			end

			RecalculateListSize()
			RecalculateListPosition()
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

		local ScrollFrame = self.ScrollFrame
		function Dropdown:Open()    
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
			DropdownScrollFrame.Position = UDim2.fromOffset(6, hasTop and 48 or 8)
			DropdownScrollFrame.Size = UDim2.new(1, -12, 1, hasTop and -54 or -16)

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
				TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Size = UDim2.fromScale(1, 1) }
			):Play()
			TweenService:Create(DropdownIco,
				TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{ Rotation = -90 }
			):Play()
			TweenService:Create(DropdownUnderline, TI_UL,
				{ BackgroundTransparency = 0 }):Play()
		end

		function Dropdown:Close()
			Dropdown.Opened = false
			if ClearButton then
				ClearButton.Visible = false
			end
			ScrollFrame.ScrollingEnabled = true
			DropdownDisplay.Interactable = false
			DropdownHolderFrame.Size = UDim2.fromScale(1, 0.6)
			DropdownHolderCanvas.Visible = false
			TweenService:Create(
				DropdownIco,
				TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ Rotation = 90 }
			):Play()
			DropdownSearch:ReleaseFocus(false)
			if DropdownSearch.Text ~= "" then
				DropdownSearch.Text = ""
			end
			TweenService:Create(DropdownUnderline, TI_UL,
				{ BackgroundTransparency = 0.45 }):Play()
			Dropdown:Display()
		end

		function Dropdown:Display()
			local Values = Dropdown.Values
			local Str = ""

			if Config.Multi then
				local SelectedList = {}
				for _, Value in next, Values do
					if Dropdown.Value[Value] then
						table.insert(SelectedList, tostring(Value))
					end
				end
				local total = #SelectedList
				if total > 0 then
					local ShownParts = {}
					local shownCount = math.min(total, 2)
					for i = 1, shownCount do
						table.insert(ShownParts, SelectedList[i])
					end
					Str = table.concat(ShownParts, ", ")
					if total > shownCount then
						Str = Str .. " +" .. tostring(total - shownCount)
					end
				end
				if ClearButton then
					ClearButton.Visible = Dropdown.Opened and total > 0
				end
			else
				Str = Dropdown.Value ~= nil and tostring(Dropdown.Value) or ""
			end

			DropdownDisplay.Text = Str
			DropdownDisplay.PlaceholderText = "Select..."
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
				FontFace         = Font.new("rbxasset://fonts/families/GothamSSm.json"),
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
				Size             = UDim2.new(1, -2, 0, 36),
				BackgroundTransparency = 1,
				ZIndex           = 23,
				Text             = "",
				Parent           = DropdownScrollFrame,
				LayoutOrder      = Idx,
				ThemeTag         = { BackgroundColor3 = "DropdownOption" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Control) }),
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
					Dropdown:Display()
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

		function Dropdown:LoadRequiredItems(targetValues)
			for _, Element in next, DropdownScrollFrame:GetChildren() do
				if not Element:IsA("UIListLayout") and not Element:IsA("UIPadding") and Element.Name ~= "LoadingIndicator" then
					Element:Destroy()
				end
			end

			Dropdown.Buttons = {}
			Dropdown.LoadedItems = 0
			Dropdown.LoadedIndices = {}
			Dropdown.NextLoadIndex = 1

			local indicesToLoad = {}
			local loadRadius = 10

			for _, targetValue in ipairs(targetValues) do
				local targetIndex = table.find(Dropdown.Values, targetValue)
				if targetIndex then
					for i = math.max(1, targetIndex - loadRadius), math.min(#Dropdown.Values, targetIndex + loadRadius) do
						indicesToLoad[i] = true
					end
				end
			end

			for i = 1, #Dropdown.Values do
				if indicesToLoad[i] then
					LoadItem(i, Dropdown.Values[i])
				end
			end

			RecalculateCanvasSize()
			RecalculateListSize()
			RecalculateListPosition()
			Dropdown:Display()
		end

		function Dropdown:LoadNextBatch(maxCount)
			if Dropdown.IsLoadingBatch or Dropdown.LoadedItems >= #Dropdown.Values then
				return
			end

			Dropdown.IsLoadingBatch = true
			LoadingIndicator.Visible = true
			LoadingIndicator.LayoutOrder = 9999

			local i = Dropdown.NextLoadIndex or 1
			local loaded = 0
			local limit = maxCount or Dropdown.BatchSize

			while i <= #Dropdown.Values and loaded < limit do
				if Dropdown.Values[i] and not Dropdown.LoadedIndices[i] then
					LoadItem(i, Dropdown.Values[i])
					loaded = loaded + 1
				end
				i = i + 1
			end

			Dropdown.NextLoadIndex = i
			Dropdown.IsLoadingBatch = false
			LoadingIndicator.Visible = false

			RecalculateCanvasSize()
			RecalculateListSize()
			RecalculateListPosition()
			Dropdown:Display()
		end

		function Dropdown:BuildDropdownList()
			for _, Element in next, DropdownScrollFrame:GetChildren() do
				if not Element:IsA("UIListLayout") and not Element:IsA("UIPadding") and Element.Name ~= "LoadingIndicator" then
					Element:Destroy()
				end
			end

			Dropdown.Buttons = {}
			Dropdown.LoadedItems = 0
			Dropdown.LoadedIndices = {}
			Dropdown.NextLoadIndex = 1
			DropdownScrollFrame.CanvasSize = UDim2.fromOffset(0, 0)
			RecalculateListSize()
		end

		function Dropdown:SetValues(NewValues)
			if NewValues then
				Dropdown.Values = NewValues
			end

			Dropdown:BuildDropdownList()
			Dropdown:Display()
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

				if type(Val) == "table" then
					for Key, Flag in next, Val do
						local Name = Key
						if type(Key) == "number" then
							Name = Flag
						elseif not Flag then
							Name = nil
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

			if needsLoading and #targetValues > 0 then
				Dropdown:LoadRequiredItems(targetValues)
			else
				Dropdown:BuildDropdownList()
				Dropdown:Display()
			end

			Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
			Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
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
					LoadItem(index, value)
					RecalculateCanvasSize()
					RecalculateListSize()
					RecalculateListPosition()
				end
			end
		end

		function Dropdown:SetBatchSize(size)
			Dropdown.BatchSize = math.max(1, size or 20)
		end

		function Dropdown:LoadAllItems()
			if Dropdown.LoadedItems < #Dropdown.Values then
				Dropdown:LoadNextBatch(#Dropdown.Values)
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
		Frame:SetRightMargin(16)
		Frame.LabelHolder.Position = UDim2.fromOffset(18, 0)
		Frame.LabelHolder.Size = UDim2.new(1, -34, 0, 0)

		New("Frame", {
			Size = UDim2.new(0, 3, 1, -20),
			Position = UDim2.fromOffset(8, 10),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Interactable = false,
			ZIndex = 2,
			Parent = Frame.Frame,
			ThemeTag = { BackgroundColor3 = "Accent" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})

		Creator.OverrideTag(Frame.Frame, { BackgroundColor3 = "Element" })
		Frame.Frame.BackgroundTransparency = 0.38
		Frame.Border.Transparency = 0.45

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
		SliderFrame:SetRightMargin(82)

		Slider.Elements  = SliderFrame
		Slider.SetTitle  = SliderFrame.SetTitle
		Slider.SetDesc   = SliderFrame.SetDesc
		Slider.Visible   = SliderFrame.Visible

		-- ── Value display box (ขวาบน) ────────────────────────
		local SliderDisplay = New("TextBox", {
			FontFace         = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text             = tostring(Config.Default),
			PlaceholderText  = "",
			TextSize         = 13,
			TextWrapped      = false,
			TextXAlignment   = Enum.TextXAlignment.Center,
			BackgroundTransparency = 0.08,
			Size             = UDim2.new(0, 58, 0, 26),
			Position         = UDim2.new(1, -14, 0, 10),
			AnchorPoint      = Vector2.new(1, 0),
			ZIndex           = 4,
			ClearTextOnFocus = false,
			Parent           = SliderFrame.Frame,
			ThemeTag         = { TextColor3 = "Text", BackgroundColor3 = "Input" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, Glass.Radius.Chip) }),
			New("UIStroke", {
				Thickness       = 1,
				Transparency    = 0.32,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color           = Color3.fromRGB(255, 255, 255),
				ThemeTag        = { Color = "InElementBorder" },
			}),
		})

		-- ── Rail container ────────────────────────────────────
		local SliderRail = New("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 0),
			Size     = UDim2.new(1, -16, 1, 0),
		})

		-- ── Thin visual rail ──────────────────────────────────
		local RailBg = New("Frame", {
			Size             = UDim2.new(1, 0, 0, 6),
			AnchorPoint      = Vector2.new(0, 0.5),
			Position         = UDim2.fromScale(0, 0.5),
			BackgroundTransparency = 0.16,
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
			Size             = UDim2.fromOffset(16, 16),
			AnchorPoint      = Vector2.new(0, 0.5),
			Position         = UDim2.new(0, -8, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex           = 5,
			Parent           = SliderRail,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", {
				Thickness       = 2,
				Transparency    = 0.04,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				ThemeTag        = { Color = "Accent" },
			}),
		})

		-- ── Rail hit area (transparent so RailBg renders cleanly) ──
		local SliderTrack = New("Frame", {
			Size        = UDim2.new(1, -28, 0, 22),
			AnchorPoint = Vector2.new(0, 1),
			Position    = UDim2.new(0, 14, 1, -7),
			BackgroundTransparency = 1,
			ZIndex      = 3,
			Parent      = SliderFrame.Frame,
		}, {
			SliderRail,
		})

		-- padding ล่างให้ frame ขยายพอรับ rail
		local SliderLabelPadding = SliderFrame.LabelHolder:FindFirstChildWhichIsA("UIPadding")
		if SliderLabelPadding then
			SliderLabelPadding.PaddingBottom = UDim.new(0, 36)
		else
			New("UIPadding", {
				PaddingTop    = UDim.new(0, 13),
				PaddingBottom = UDim.new(0, 36),
				Parent        = SliderFrame.LabelHolder,
			})
		end

		-- ── Easing ────────────────────────────────────────────
		local TI_MOVE  = TweenInfo.new(0.08, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local TI_THUMB = TweenInfo.new(0.12, Enum.EasingStyle.Back,  Enum.EasingDirection.Out)

		-- ── Input bindings ────────────────────────────────────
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
				TweenService:Create(SliderDot, TI_THUMB, { Size = UDim2.fromOffset(19, 19) }):Play()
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
				TweenService:Create(SliderDot, TI_THUMB, { Size = UDim2.fromOffset(16, 16) }):Play()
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
				math.clamp(tonumber(Value) or Slider.Min, Slider.Min, Slider.Max),
				Slider.Rounding
			) or 0

			local span = Slider.Max - Slider.Min
			local pct = span > 0 and ((self.Value - Slider.Min) / span) or 0

			TweenService:Create(SliderDot,  TI_MOVE, { Position = UDim2.new(pct, -8, 0.5, 0) }):Play()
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
		KeybindFrame:SetRightMargin(64)

		Keybind.SetTitle = KeybindFrame.SetTitle
		Keybind.SetDesc = KeybindFrame.SetDesc
		Keybind.Visible = KeybindFrame.Visible
		Keybind.Elements = KeybindFrame

		local KeybindDisplayLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text = Config.Default,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.new(0, 0, 0, 16),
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

		local KeybindStroke = New("UIStroke", {
			Thickness = 1,
			Transparency = 0.30,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			ThemeTag = {
				Color = "InElementBorder",
			},
		})

		local KeybindDisplayFrame = New("TextButton", {
			Size = UDim2.fromOffset(0, 28),
			Position = UDim2.new(1, -14, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 0.08,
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
			New("UISizeConstraint", {
				MinSize = Vector2.new(40, 28),
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
			KeybindStroke,
			KeybindDisplayLabel,
		})

		Creator.AddSignal(KeybindDisplayFrame:GetPropertyChangedSignal("AbsoluteSize"), function()
			KeybindFrame:SetRightMargin(KeybindDisplayFrame.AbsoluteSize.X + 26)
		end)

		function Keybind:GetState()
			if UserInputService:GetFocusedTextBox() and Keybind.Mode ~= "Always" then
				return false
			end

			if Keybind.Mode == "Always" then
				return true
			elseif Keybind.Mode == "Hold" then
				if Keybind.Value == "None" or Keybind.Value == "Unknown" or not Keybind.Value then
					return false
				end

				local Key = Keybind.Value

				if Key == "MouseLeft" or Key == "MouseRight" then
					return Key == "MouseLeft" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
						or Key == "MouseRight"
						and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
				else
					local ok, kc = pcall(function() return Enum.KeyCode[Keybind.Value] end)
					return ok and kc and UserInputService:IsKeyDown(kc) or false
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
				(Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch)
				and not Picking
			then
				Picking = true
				Library.IsPickingKeybind = true
				KeybindDisplayLabel.Text = "..."
				Creator.OverrideTag(KeybindDisplayLabel, { TextColor3 = "Accent" })
				Creator.OverrideTag(KeybindStroke, { Color = "Accent" })
				KeybindStroke.Transparency = 0.05

				task.wait()

				local Event
				Event = UserInputService.InputBegan:Connect(function(BindInput)
					local Key
					if BindInput.UserInputType == Enum.UserInputType.Keyboard then
						if BindInput.KeyCode ~= Enum.KeyCode.Unknown then
							Key = BindInput.KeyCode.Name
						end
					elseif BindInput.UserInputType == Enum.UserInputType.MouseButton1 then
						Key = "MouseLeft"
					elseif BindInput.UserInputType == Enum.UserInputType.MouseButton2 then
						Key = "MouseRight"
					end

					if not Key then
						return
					end

					if Event then
						Event:Disconnect()
						Event = nil
					end

					local EndedEvent
					EndedEvent = UserInputService.InputEnded:Connect(function(EndInput)
						if
							(EndInput.UserInputType == Enum.UserInputType.Keyboard and EndInput.KeyCode.Name == Key)
							or (Key == "MouseLeft" and EndInput.UserInputType == Enum.UserInputType.MouseButton1)
							or (Key == "MouseRight" and EndInput.UserInputType == Enum.UserInputType.MouseButton2)
						then
							if EndedEvent then
								EndedEvent:Disconnect()
								EndedEvent = nil
							end

							Picking = false
							Library.IsPickingKeybind = false

							KeybindDisplayLabel.Text = Key
							Keybind.Value = Key
							Creator.OverrideTag(KeybindDisplayLabel, { TextColor3 = "Text" })
							Creator.OverrideTag(KeybindStroke, { Color = "InElementBorder" })
							KeybindStroke.Transparency = 0.30

							Library:SafeCallback(Keybind.ChangedCallback, BindInput.KeyCode or BindInput.UserInputType)
							Library:SafeCallback(Keybind.Changed, BindInput.KeyCode or BindInput.UserInputType)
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
		ColorpickerFrame:SetRightMargin(62)

		Colorpicker.SetTitle = ColorpickerFrame.SetTitle
		Colorpicker.SetDesc = ColorpickerFrame.SetDesc
		Colorpicker.Visible = ColorpickerFrame.Visible
		Colorpicker.Elements = ColorpickerFrame

		local DisplayFrameColor = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Colorpicker.Value,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, Glass.Radius.Control),
			}),
		})

		local DisplayFrame = New("ImageLabel", {
			Size = UDim2.fromOffset(38, 26),
			Position = UDim2.new(1, -14, 0.5, 0),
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
				Transparency = 0.22,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255),
				ThemeTag = { Color = "InElementBorder" },
			}),
		})

		local function CreateColorDialog()
			local Dialog = Components.Dialog:Create()
			Dialog.Title.Text = Colorpicker.Title
			Dialog.Root.Size = UDim2.fromOffset(450, 345)

			local Hue, Sat, Vib = Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib
			local Transparency = Colorpicker.Transparency

			local function CreateInput()
				local Box = Components.Textbox()
				Box.Frame.Parent = Dialog.Root
				Box.Frame.Size = UDim2.new(0, 96, 0, 32)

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
					Size = UDim2.new(0, 64, 0, 32),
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
				Size = UDim2.fromOffset(194, 174),
				Position = UDim2.fromOffset(20, 54),
				Image = "rbxassetid://4155801252",
				BackgroundColor3 = Colorpicker.Value,
				BackgroundTransparency = 0,
				Parent = Dialog.Root,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, Glass.Radius.Element),
				}),
				New("UIStroke", {
					Thickness = 1,
					Transparency = 0.35,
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
					CornerRadius = UDim.new(0, Glass.Radius.Control),
				}),
			})

			local OldColorFrameChecker = New("ImageLabel", {
				Image = "http://www.roblox.com/asset/?id=14204231522",
				ImageTransparency = 0.55,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(40, 40),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(120, 236),
				Size = UDim2.fromOffset(94, 26),
				Parent = Dialog.Root,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, Glass.Radius.Control),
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
					CornerRadius = UDim.new(0, Glass.Radius.Control),
				}),
			})

			local DialogDisplayFrameChecker = New("ImageLabel", {
				Image = "http://www.roblox.com/asset/?id=14204231522",
				ImageTransparency = 0.55,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(40, 40),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(20, 236),
				Size = UDim2.fromOffset(94, 26),
				Parent = Dialog.Root,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, Glass.Radius.Control),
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
					ImageColor3 = "Text",
				},
			})

			local HueSlider = New("Frame", {
				Size = UDim2.fromOffset(14, 208),
				Position = UDim2.fromOffset(224, 54),
				Parent = Dialog.Root,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
				HueSliderGradient,
				HueDragHolder,
			})

			local inputX = Config.Transparency and 274 or 252
			local labelX = Config.Transparency and 380 or 358

			local HexInput = CreateInput()
			HexInput.Frame.Position = UDim2.fromOffset(inputX, 54)
			CreateInputLabel("Hex", UDim2.fromOffset(labelX, 54))

			local RedInput = CreateInput()
			RedInput.Frame.Position = UDim2.fromOffset(inputX, 94)
			CreateInputLabel("Red", UDim2.fromOffset(labelX, 94))

			local GreenInput = CreateInput()
			GreenInput.Frame.Position = UDim2.fromOffset(inputX, 134)
			CreateInputLabel("Green", UDim2.fromOffset(labelX, 134))

			local BlueInput = CreateInput()
			BlueInput.Frame.Position = UDim2.fromOffset(inputX, 174)
			CreateInputLabel("Blue", UDim2.fromOffset(labelX, 174))

			local AlphaInput
			if Config.Transparency then
				AlphaInput = CreateInput()
				AlphaInput.Frame.Position = UDim2.fromOffset(inputX, 214)
				CreateInputLabel("Alpha", UDim2.fromOffset(labelX, 214))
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
						ImageColor3 = "Text",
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
					Size = UDim2.fromOffset(14, 208),
					Position = UDim2.fromOffset(246, 54),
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
					local val = tonumber(RedInput.Input.Text)
					if val and val >= 0 and val <= 255 then
						Hue, Sat, Vib = Color3.toHSV(Color3.fromRGB(val, CurrentColor["G"], CurrentColor["B"]))
					end
				end
				Display()
			end)

			Creator.AddSignal(GreenInput.Input.FocusLost, function(Enter)
				if Enter then
					local CurrentColor = GetRGB()
					local val = tonumber(GreenInput.Input.Text)
					if val and val >= 0 and val <= 255 then
						Hue, Sat, Vib = Color3.toHSV(Color3.fromRGB(CurrentColor["R"], val, CurrentColor["B"]))
					end
				end
				Display()
			end)

			Creator.AddSignal(BlueInput.Input.FocusLost, function(Enter)
				if Enter then
					local CurrentColor = GetRGB()
					local val = tonumber(BlueInput.Input.Text)
					if val and val >= 0 and val <= 255 then
						Hue, Sat, Vib = Color3.toHSV(Color3.fromRGB(CurrentColor["R"], CurrentColor["G"], val))
					end
				end
				Display()
			end)

			if Config.Transparency then
				Creator.AddSignal(AlphaInput.Input.FocusLost, function(Enter)
					if Enter then
						local Cleaned = tostring(AlphaInput.Input.Text or ""):gsub("%%", "")
						local Value = tonumber(Cleaned)
						if Value and Value >= 0 and Value <= 100 then
							Transparency = 1 - Value * 0.01
						end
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
		InputFrame:SetRightMargin(192)

		Input.SetTitle = InputFrame.SetTitle
		Input.SetDesc = InputFrame.SetDesc
		Input.Visible = InputFrame.Visible
		Input.Elements = InputFrame

		local Textbox = Components.Textbox(InputFrame.Frame, true)
		Textbox.Frame.Position = UDim2.new(1, -14, 0.5, 0)
		Textbox.Frame.AnchorPoint = Vector2.new(1, 0.5)
		Textbox.Frame.Size = UDim2.fromOffset(168, 32)
		Textbox.Frame.ZIndex = 2
		Textbox.Input.Text = Config.Default or ""
		Textbox.Input.PlaceholderText = Config.Placeholder or ""
		Textbox.MultiLine = Config.MultiLine or false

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

if RunService:IsStudio() then
	makefolder = function(...) return ... end;
	makefile = function(...) return ... end;
	isfile = function(...) return ... end;
	isfolder = function(...) return ... end;
	readfile = function(...) return ... end;
	writefile = function(...) return ... end;
	listfiles = function (...) return {...} end;
end

local SaveManager = {} do
	SaveManager.Folder = "FluentSettings"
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

local InterfaceManager = {} do
	InterfaceManager.Folder = "FluentSettings"
	InterfaceManager.Settings = {
		Theme = "Dwac Dark Glass",
		Transparency = true,
		MenuKeybind = nil,
		StyleAMigrated = false,
	}

	function InterfaceManager:SetTheme(name)
		InterfaceManager.Settings.Theme = name
	end

	function InterfaceManager:SetFolder(folder)
		self.Folder = folder;
		self:BuildFolderTree()
	end

	function InterfaceManager:SetLibrary(library)
		self.Library = library
	end

	function InterfaceManager:BuildFolderTree()
		local paths = {}

		-- gmatch thay cho `self.Folder:split("/")`: split la mo rong rieng cua
		-- Roblox, va ban cu con sinh ra chuoi rong khi duong dan co "//" hoac
		-- ket thuc bang "/" -> makefolder("") o mot so executor nem loi.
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

	function InterfaceManager:SaveSettings()
		writefile(self.Folder .. "/options.json", httpService:JSONEncode(InterfaceManager.Settings))
	end

	function InterfaceManager:LoadSettings()
		local path = self.Folder .. "/options.json"
		if isfile(path) then
			local data = readfile(path)
			local success, decoded = pcall(httpService.JSONDecode, httpService, data)

			if success and type(decoded) == "table" then
				for i, v in next, decoded do
					-- Do not import the retired Acrylic toggle from old config files.
					if i ~= "Acrylic" then
						InterfaceManager.Settings[i] = v
					end
				end
			end
		end

		-- Migrate the previous Style A preview's saved Midnight Blue/default glass
		-- state once. After this migration, any theme deliberately chosen in the
		-- dropdown is retained on subsequent launches.
		if not InterfaceManager.Settings.StyleAMigrated then
			local PreviousTheme = InterfaceManager.Settings.Theme
			if PreviousTheme == nil
				or PreviousTheme == "Midnight Blue"
				or PreviousTheme == "Liquid Glass"
				or PreviousTheme == "Liquid Glass Dark"
				or PreviousTheme == "Dark Typewriter" then
				InterfaceManager.Settings.Theme = "Dwac Dark Glass"
			end
			InterfaceManager.Settings.StyleAMigrated = true
			pcall(function()
				self:SaveSettings()
			end)
		end
	end

	function InterfaceManager:BuildInterfaceSection(tab)
		assert(self.Library, "Must set InterfaceManager.Library")
		local Library = self.Library
		local Settings = InterfaceManager.Settings

		-- Doc options.json TRUOC khi dung UI. Ban cu goi LoadSettings() o CUOI
		-- ham, nen moi thu duoc doc ra khong bao gio duoc ap dung: dropdown theme
		-- va cac toggle da lay gia tri tu bang mac dinh trong bo nho truoc do
		-- => cai dat giao dien khong he duoc ghi nho giua cac lan chay.
		InterfaceManager:LoadSettings()

		-- Theme mac dinh: lay theo cua so dang chay neu file chua co
		Settings.Theme = Settings.Theme or Library.Theme
		if Settings.Transparency == nil then
			Settings.Transparency = Library.Transparency
		end

		-- Ap dung ngay nhung gi vua doc duoc
		Library:SetTheme(Settings.Theme)
		Library:ToggleTransparency(Settings.Transparency)

		local section = tab:AddSection("Interface")
		local InterfaceTheme = section:AddDropdown("InterfaceTheme", {
			Title = "Theme",
			Description = "Changes the interface theme.",
			Values = Library.Themes,
			Default = Settings.Theme,
			Callback = function(Value)
				Library:SetTheme(Value)
				Settings.Theme = Value
				InterfaceManager:SaveSettings()
			end
		})

		InterfaceTheme:SetValue(Settings.Theme)


		section:AddToggle("TransparentToggle", {
			Title = "Transparency",
			Description = "Makes the interface transparent.",
			Default = Settings.Transparency,
			Callback = function(Value)
				Library:ToggleTransparency(Value)
				Settings.Transparency = Value
				InterfaceManager:SaveSettings()
			end
		})

		local DefaultBind = Settings.MenuKeybind
			or (typeof(Library.MinimizeKey) == "EnumItem" and Library.MinimizeKey.Name)
			or (type(Library.MinimizeKey) == "string" and Library.MinimizeKey)
			or "RightControl"

		local MenuKeybind = section:AddKeybind("MenuKeybind", {
			Title = "Minimize Bind",
			Default = DefaultBind,
		})
		MenuKeybind:OnChanged(function()
			Settings.MenuKeybind = MenuKeybind.Value
			InterfaceManager:SaveSettings()
		end)
		Library.MinimizeKeybind = MenuKeybind
	end
end

function Library:SetMinimizeKey(Key)
	if typeof(Key) == "EnumItem" then
		Library.MinimizeKey = Key
	elseif type(Key) == "string" then
		local ok, kc = pcall(function() return Enum.KeyCode[Key] end)
		Library.MinimizeKey = (ok and kc) and kc or Key
	end
end

function Library:CreateWindow(Config)
	assert(Config.Title, "Window - Missing Title")

	if Library.Window then
		print("You cannot create more than one window.")
		return
	end

	Library:SetMinimizeKey(Config.MinimizeKey or Enum.KeyCode.RightControl)
	Library.PerformanceMode = Config.PerformanceMode ~= false
	-- Dark Glass is a flat 2D UI surface; no live blur or 3D glass path.
	Library.Theme = Config.Theme or "Night Hub"
	-- `Config.Transparency ~= false` chu khong phai `or false`: mac dinh cua
	-- thu vien la CO trong suot (Library.Transparency = true o dau file), nen
	-- neu nguoi dung khong truyen truong nay thi phai giu nguyen mac dinh.
	-- Ban cu bien "khong truyen" thanh false -> nen cua so thanh DAC.
	Library.Transparency = Config.Transparency ~= false
	if tonumber(Config.GlassTransparency) ~= nil then
		Library.GlassTransparencyValue = math.clamp(tonumber(Config.GlassTransparency), 0.02, 0.06)
	end
	if tonumber(Config.SidebarTransparency) ~= nil then
		Library.SidebarTransparencyValue = math.clamp(tonumber(Config.SidebarTransparency), 0.02, 0.10)
	end
	-- Size mac dinh: Components.Window doc Config.Size.X.Offset ngay khi tinh
	-- vi tri, nen thieu truong nay se loi "index nil with X".
	Config.Size = Config.Size or UDim2.fromOffset(620, 460)
	Config.TabWidth = Config.TabWidth or 160

	local Window = Components.Window({
		Parent = GUI,
		Size = Config.Size,
		Title = Config.Title,
		SubTitle = Config.SubTitle,
		TabWidth = Config.TabWidth,
		SearchBar = Config.SearchBar,
	})

	Library.Window = Window
	InterfaceManager:SetTheme(Library.Theme)
	Library:SetTheme(Library.Theme)

	--local Dragging, DragInput, MousePos, StartPos = false

	-- if not Config.NoMinimize then
	-- 	local MinimizeButton = New("TextButton", {
	-- 		BackgroundTransparency = 1,
	-- 		Size = UDim2.new(1, 0, 1, 0),
	-- 		BorderSizePixel = 0
	-- 	}, {
	-- 		New("UIPadding", {
	-- 			PaddingBottom = UDim.new(0, 2),
	-- 			PaddingLeft = UDim.new(0, 2),
	-- 			PaddingRight = UDim.new(0, 2),
	-- 			PaddingTop = UDim.new(0, 2),
	-- 		}),
	-- 		New("ImageLabel", {
	-- 			Image = Config.MinimizerIcon or "rbxassetid://115743955187199",
	-- 			Size = UDim2.new(1, 0, 1, 0),
	-- 			BackgroundTransparency = 1,
	-- 		}, {
	-- 			New("UIAspectRatioConstraint", {
	-- 				AspectRatio = 1,
	-- 				AspectType = Enum.AspectType.FitWithinMaxSize,
	-- 			})
	-- 		})
	-- 	})

	-- 	local Minimizer = New("Frame", {
	-- 		Parent = GUI,
	-- 		Size = UDim2.new(0, 60, 0, 60),
	-- 		Position = UDim2.new(0.45, 0, 0.025, 0),
	-- 		BackgroundTransparency = 1,
	-- 		ZIndex = 999999999,
	-- 	},
	-- 	{
	-- 		New("Frame", {
	-- 			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	-- 			Size = UDim2.new(1, 0, 1, 0),
	-- 			BackgroundTransparency = 0.5,
	-- 			BorderSizePixel = 0
	-- 		}, {
	-- 			New("UICorner", {
	-- 				CornerRadius = UDim.new(0.25, 0),
	-- 			}),
	-- 			MinimizeButton
	-- 		})
	-- 	})

	-- 	local Dragging = false
	-- 	local DragInput = nil
	-- 	local MousePos = nil
	-- 	local StartPos = nil

	-- 	local RunService = game:GetService("RunService")
	-- 	local updateConnection

	-- 	local TweenService = game:GetService("TweenService")
	-- 	local tweenInfo = TweenInfo.new(
	-- 		0.1,
	-- 		Enum.EasingStyle.Quad,
	-- 		Enum.EasingDirection.Out
	-- 	)

	-- 	local function ClampPosition(position)
	-- 		local screenSize = workspace.CurrentCamera.ViewportSize
	-- 		local frameSize = Minimizer.AbsoluteSize

	-- 		local minX = 0
	-- 		local maxX = screenSize.X - frameSize.X
	-- 		local minY = 0
	-- 		local maxY = screenSize.Y - frameSize.Y

	-- 		local newX = math.clamp(position.X.Offset, minX, maxX)
	-- 		local newY = math.clamp(position.Y.Offset, minY, maxY)

	-- 		return UDim2.new(position.X.Scale, newX, position.Y.Scale, newY)
	-- 	end

	-- 	local function UpdatePosition()
	-- 		if not Dragging or not DragInput or not MousePos then return end

	-- 		local Delta = DragInput.Position - MousePos
	-- 		local TargetPosition = UDim2.new(
	-- 			StartPos.X.Scale, 
	-- 			StartPos.X.Offset + Delta.X, 
	-- 			StartPos.Y.Scale, 
	-- 			StartPos.Y.Offset + Delta.Y
	-- 		)

	-- 		local tween = TweenService:Create(Minimizer, tweenInfo, {Position = TargetPosition})
	-- 		tween:Play()
	-- 	end

	-- 	Creator.AddSignal(Minimizer.InputBegan, function(Input)
	-- 		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
	-- 			Dragging = true
	-- 			MousePos = Input.Position
	-- 			StartPos = Minimizer.Position

	-- 			Input.Changed:Connect(function()
	-- 				if Input.UserInputState == Enum.UserInputState.End then
	-- 					Dragging = false
	-- 				end
	-- 			end)
	-- 		end
	-- 	end)

	-- 	Creator.AddSignal(MinimizeButton.InputBegan, function(Input)
	-- 		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
	-- 			Dragging = true
	-- 			MousePos = Input.Position
	-- 			StartPos = Minimizer.Position

	-- 			Input.Changed:Connect(function()
	-- 				if Input.UserInputState == Enum.UserInputState.End then
	-- 					Dragging = false
	-- 				end
	-- 			end)
	-- 		end
	-- 	end)

	-- 	Creator.AddSignal(MinimizeButton.InputChanged, function(Input)
	-- 		if (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
	-- 			DragInput = Input
	-- 			UpdatePosition()
	-- 		end
	-- 	end)

	-- 	Creator.AddSignal(Minimizer.InputChanged, function(Input)
	-- 		if (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
	-- 			DragInput = Input
	-- 			UpdatePosition()
	-- 		end
	-- 	end)

	-- 	Creator.AddSignal(RunService.Heartbeat, function()
	-- 		if Dragging and DragInput and MousePos then
	-- 			UpdatePosition()
	-- 		end
	-- 	end)

	-- 	AddSignal(MinimizeButton.MouseButton1Click, function()
	-- 		Window:Minimize()
	-- 	end)
	-- end

	-- Creator.AddSignal(UserInputService.InputChanged, function(Input)
	-- 	if Input == DragInput and Dragging then
	-- 		local GuiInset = game:GetService("GuiService"):GetGuiInset()
	-- 		local Delta = Input.Position - MousePos
	-- 		local ViewportSize = workspace.Camera.ViewportSize
	-- 		local CurrentX = StartPos.X.Scale + (Delta.X/ViewportSize.X)
	-- 		local CurrentY = StartPos.Y.Scale + (Delta.Y/ViewportSize.Y)

	-- 		if CurrentX<0 or CurrentX > (ViewportSize.X - Minimizer.AbsoluteSize.X)/ViewportSize.X then
	-- 			if CurrentX < 0 then
	-- 				CurrentX = 0
	-- 			else
	-- 				CurrentX = (ViewportSize.X - Minimizer.AbsoluteSize.X)/ViewportSize.X
	-- 			end
	-- 		end

	-- 		if CurrentY < 0 or CurrentY > ((ViewportSize.Y + GuiInset.Y) - Minimizer.AbsoluteSize.Y)/(ViewportSize.Y + GuiInset.Y) then
	-- 			if CurrentY < 0 then
	-- 				CurrentY = 0
	-- 			else
	-- 				CurrentY = ((ViewportSize.Y + GuiInset.Y) - Minimizer.AbsoluteSize.Y)/(ViewportSize.Y + GuiInset.Y)
	-- 			end
	-- 		end

	-- 		Minimizer.Position = UDim2.fromScale(CurrentX, CurrentY)
	-- 	end
	-- end)

	if PanelParent:FindFirstChild("CoreScripts") then
		pcall(function() PanelParent:FindFirstChild("CoreScripts"):Destroy() end)
	end
	
	local PidUi = Instance.new("ScreenGui")
	local Main = Instance.new("ImageButton")
	local UICorner = Instance.new("UICorner")
	PidUi.Name = "CoreScripts"
	PidUi.Parent = PanelParent
	PidUi.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	if Config.NoMinimize then
		PidUi.Enabled = false
	end
	ProtectGui(PidUi)

	Main.Name = "Main"
	Main.Parent = PidUi
	Main.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Main.BackgroundTransparency = 0.05
	Main.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Main.BorderSizePixel = 0
	Main.ClipsDescendants = false
	Main.Position = UDim2.new(0.081166774, 0, 0.0841463208, 0)
	Main.Size = UDim2.new(0, 52, 0, 52)
	Main.ZIndex = 2
	Main.Image = ""

	UICorner.CornerRadius = UDim.new(0, 15)
	UICorner.Parent = Main

	local MainGradient = Instance.new("UIGradient")
	MainGradient.Rotation = 115
	MainGradient.Color = Creator.GetThemeProperty("DarkGlassGradient")
	MainGradient.Parent = Main

	-- Obsidian-tinted outline matching the active theme
	local MainStroke = Instance.new("UIStroke")
	MainStroke.Thickness = 1.2
	MainStroke.Transparency = 0.20
	MainStroke.Color = Creator.GetThemeProperty("DarkGlassBorder")
	MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	MainStroke.Parent = Main

	-- Icon hien thi ro rang, sac net, can giua khung
	local MainIcon = Instance.new("ImageLabel")
	MainIcon.Name = "Icon"
	MainIcon.Size = UDim2.fromScale(0.82, 0.82)
	MainIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	MainIcon.Position = UDim2.fromScale(0.5, 0.5)
	MainIcon.BackgroundTransparency = 1
	MainIcon.Image = Config.MinimizerIcon or "rbxassetid://115743955187199"
	MainIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
	MainIcon.ImageTransparency = 0
	MainIcon.ZIndex = 3
	MainIcon.Interactable = false
	MainIcon.Parent = Main

	local MainIconCorner = Instance.new("UICorner")
	MainIconCorner.CornerRadius = UDim.new(0, 12)
	MainIconCorner.Parent = MainIcon

	-- Lightweight icon scale animation on hover
	AddSignal(Main.MouseEnter, function()
		TweenService:Create(MainStroke, TweenInfo.new(0.2), { Transparency = 0.04 }):Play()
		TweenService:Create(MainIcon, TweenInfo.new(0.2), { Size = UDim2.fromScale(0.88, 0.88) }):Play()
	end)
	AddSignal(Main.MouseLeave, function()
		TweenService:Create(MainStroke, TweenInfo.new(0.25), { Transparency = 0.20 }):Play()
		TweenService:Create(MainIcon, TweenInfo.new(0.25), { Size = UDim2.fromScale(0.82, 0.82) }):Play()
	end)
	AddSignal(Main.MouseButton1Down, function()
		TweenService:Create(MainIcon, TweenInfo.new(0.1), { Size = UDim2.fromScale(0.74, 0.74) }):Play()
	end)
	AddSignal(Main.MouseButton1Up, function()
		TweenService:Create(MainIcon, TweenInfo.new(0.15), { Size = UDim2.fromScale(0.82, 0.82) }):Play()
	end)

	-- dang ky vao Creator.Registry de tu doi mau khi Library:SetTheme()
	Creator.AddThemeObject(MainGradient, { Color = "DarkGlassGradient" })
	Creator.AddThemeObject(MainStroke, { Color = "DarkGlassBorder" })

	local MinimizerDragMoved = false
	local function MakeDraggable(topbarobject, object)
		local Dragging = false
		local DragInput = nil
		local DragStart = nil
		local StartPosition = nil

		local function Update(input)
			local Delta = input.Position - DragStart
			if Delta.Magnitude > 6 then
				MinimizerDragMoved = true
			end
			local pos = UDim2.new(
				StartPosition.X.Scale,
				StartPosition.X.Offset + Delta.X,
				StartPosition.Y.Scale,
				StartPosition.Y.Offset + Delta.Y
			)
			TweenService:Create(object, TweenInfo.new(0.16), { Position = pos }):Play()
		end

		AddSignal(topbarobject.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Dragging = true
				MinimizerDragMoved = false
				DragStart = input.Position
				StartPosition = object.Position
			end
		end)

		AddSignal(topbarobject.InputChanged, function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				DragInput = input
			end
		end)

		AddSignal(UserInputService.InputChanged, function(input)
			if input == DragInput and Dragging then
				Update(input)
			end
		end)

		AddSignal(UserInputService.InputEnded, function(input)
			if Dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				Dragging = false
			end
		end)
	end
	MakeDraggable(Main, Main)

	AddSignal(Main.MouseButton1Click, function()
		if MinimizerDragMoved then
			MinimizerDragMoved = false
			return
		end
		Window:Minimize()
	end)

	-- PidUi la ScreenGui RIENG (ten "CoreScripts", nam truc tiep trong CoreGui),
	-- KHONG nam trong Library.GUI -> GUI:Destroy() khong don duoc no. Luu lai de
	-- Library:Destroy xoa tay, neu khong: bam "Close" xong van con icon thu nho
	-- lo lung tren man hinh, va bam vao no se goi Window:Minimize() cua mot cua
	-- so da bi huy.
	Library.MinimizerGUI = PidUi

	return Window
end

function Library:SetTheme(Value)
	-- The former Liquid Glass presets are retired. Keep old callers/configs working
	-- by routing them to the Dark Glass base instead of restoring the old renderer.
	if Value == "Liquid Glass" or Value == "Liquid Glass Dark" then
		Value = "Dwac Dark Glass"
	end
	if not Value then return end
	if not Themes[Value] then
		-- ลอง fallback ถ้าชื่อ case ไม่ตรง
		for k in pairs(Themes) do
			if type(k) == "string" and k:lower() == Value:lower() then
				Value = k
				break
			end
		end
	end
	if not Themes[Value] then return end  -- still not found

	Library.Theme = Value
	Creator.UpdateTheme()

	-- Preserve the dark-glass base while applying the chosen accent tint.
	local Paint = Library.Window and Library.Window.DarkGlassSurface
	local Surface = Paint and Paint.Frame
	if Surface then
		-- Clamp: nen chinh luon giu o muc gan dac, khong cho tran ra trong suot
		Surface.BackgroundTransparency = Library.Transparency
			and math.min(Library.GlassTransparencyValue, 0.06)
			or 0.02
	end
	local Sidebar = Paint and Paint.Sidebar
	if Sidebar then
		Sidebar.BackgroundTransparency = Library.Transparency
			and math.min(Library.SidebarTransparencyValue, 0.10)
			or 0.02
	end

	if Components.Tab and Components.Tab.Tabs then
		for _, TabObject in next, Components.Tab.Tabs do
			if TabObject.UpdateTheme then
				TabObject:UpdateTheme()
			end
		end
	end
	if Library.Window and Library.Window.TabDisplay then
		Library.Window.TabDisplay.TextColor3 = Creator.GetThemeProperty("Accent")
	end
end

function Library:Destroy()
	if Library.Window then
		Library.Unloaded = true
		Creator.Disconnect()
		-- Icon thu nho o ScreenGui rieng (xem chu thich o Library.MinimizerGUI)
		if Library.MinimizerGUI then
			pcall(function() Library.MinimizerGUI:Destroy() end)
			Library.MinimizerGUI = nil
		end
		Library.GUI:Destroy()
		-- Cho phep chay lai script trong cung phien: neu khong xoa tham chieu
		-- nay thi Library:CreateWindow se in "You cannot create more than one
		-- window." va tra ve nil.
		Library.Window = nil
		Library.Options = {}
		Library.OpenFrames = {}
	end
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
	Library.GlassTransparencyValue = math.clamp(Value, 0.02, 0.06)

	local Paint = Library.Window and Library.Window.DarkGlassSurface
	local Frame = Paint and Paint.Frame
	if Frame and Library.Transparency then
		Frame.BackgroundTransparency = Library.GlassTransparencyValue
	end
	return true
end

function Library:GetGlassTransparency()
	return Library.GlassTransparencyValue
end

-- Optional second control for the sidebar's inset tint.
function Library:SetSidebarTransparency(Value)
	Value = tonumber(Value)
	if not Value then return false end
	Library.SidebarTransparencyValue = math.clamp(Value, 0.02, 0.10)

	local Paint = Library.Window and Library.Window.DarkGlassSurface
	local Sidebar = Paint and Paint.Sidebar
	if Sidebar and Library.Transparency then
		Sidebar.BackgroundTransparency = Library.SidebarTransparencyValue
	end
	return true
end

function Library:GetSidebarTransparency()
	return Library.SidebarTransparencyValue
end

function Library:ToggleTransparency(Value)
	Library.Transparency = Value and true or false

	local Paint = Library.Window and Library.Window.DarkGlassSurface
	local Frame = Paint and Paint.Frame
	local Sidebar = Paint and Paint.Sidebar
	if Frame then
		Frame.BackgroundTransparency = Library.Transparency
			and math.min(Library.GlassTransparencyValue, 0.06)
			or 0.02
	end
	if Sidebar then
		Sidebar.BackgroundTransparency = Library.Transparency
			and math.min(Library.SidebarTransparencyValue, 0.10)
			or 0.02
	end
end

function Library:Notify(Config)
	return NotificationModule:New(Config)
end

if getgenv then
	getgenv().Fluent = Library
	getgenv().SaveManager = SaveManager
	getgenv().InterfaceManager = InterfaceManager
else
	Fluent = Library
	SaveManager = SaveManager
	InterfaceManager = InterfaceManager
end

return Library, SaveManager, InterfaceManager
