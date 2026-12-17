-- =====================================================================
-- Pegasus Hub (Rivals Enhanced Edition) - Fixed Register/Local Scope
-- =====================================================================
local _FN = {}
local _V = {}

-- =====================================================================
-- Pegasus Hub (Rivals Enhanced Edition)
-- Integrated features from test.txt + NoSpread + High Customization
-- =====================================================================
_V.KEY_CONFIG = {
	Folder = "PegasusHubConfigs",
	SaveFile = "PegasusHubConfigs/key_auth.json",
	MasterLifetimeKey = "pegasus_11323",
	SecretSeed = "PEGASUS_PRIVATE_MASTER_SEED_11323_X9Z",
	RemoteKeyUrl = "https://raw.githubusercontent.com/RivalsPegasus123/pegasus_key/refs/heads/main/key.json",
	BgSheetUrl = "https://raw.githubusercontent.com/RivalsPegasus123/pegasus_key/refs/heads/main/%E6%98%9F%E7%A9%BA%E3%81%AE%E5%B4%96%E3%81%AB%E4%BD%8F%E3%82%80%E3%83%9A%E3%82%AC%E3%82%B5%E3%82%B9%E3%80%81%E3%80%90%20%282x%29.gif",
	IconUrl = "https://raw.githubusercontent.com/RivalsPegasus123/pegasus_key/refs/heads/main/%E7%99%BD%E9%BB%92%E3%81%AE%E3%83%9A%E3%82%AC%E3%82%B5%E3%82%B9%E3%82%A8%E3%83%B3%E3%83%96%E3%83%AC%E3%83%A0.png",
	BgSheetLocal = "PegasusHubConfigs/pegasus_bg_anim",
	IconLocal = "PegasusHubConfigs/pegasus_icon.png",
}

_FN.createSigner = function()
	local band, bxor, bnot, rshift = bit32.band, bit32.bxor, bit32.bnot, bit32.rshift
	local function rrotate(x, n) return bit32.rrotate(x, n) end
	local K = {
		0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
		0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
		0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
		0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
		0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
		0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
		0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
		0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2
	}
	local function sha256_raw(msg)
		local len = #msg
		local bitLen = len * 8
		msg = msg .. "\128" .. string.rep("\0", (55 - len) % 64)
		msg = msg .. string.pack(">I8", bitLen)
		local h0,h1,h2,h3,h4,h5,h6,h7 = 0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19
		local w = table.create(64, 0)
		for i = 1, #msg, 64 do
			for j = 1, 16 do
				w[j] = string.unpack(">I4", msg, i + (j - 1) * 4)
			end
			for j = 17, 64 do
				local s0 = bxor(rrotate(w[j-15], 7), rrotate(w[j-15], 18), rshift(w[j-15], 3))
				local s1 = bxor(rrotate(w[j-2], 17), rrotate(w[j-2], 19), rshift(w[j-2], 10))
				w[j] = (w[j-16] + s0 + w[j-7] + s1) % 4294967296
			end
			local a,b,c,d,e,f,g,h = h0,h1,h2,h3,h4,h5,h6,h7
			for j = 1, 64 do
				local S1 = bxor(rrotate(e, 6), rrotate(e, 11), rrotate(e, 25))
				local ch = bxor(band(e, f), band(bnot(e), g))
				local temp1 = (h + S1 + ch + K[j] + w[j]) % 4294967296
				local S0 = bxor(rrotate(a, 2), rrotate(a, 13), rrotate(a, 22))
				local maj = bxor(band(a, b), band(a, c), band(b, c))
				local temp2 = (S0 + maj) % 4294967296
				h,g,f,e,d,c,b,a = g,f,e,(d + temp1)%4294967296,c,b,a,(temp1 + temp2)%4294967296
			end
			h0,h1,h2,h3 = (h0+a)%4294967296,(h1+b)%4294967296,(h2+c)%4294967296,(h3+d)%4294967296
			h4,h5,h6,h7 = (h4+e)%4294967296,(h5+f)%4294967296,(h6+g)%4294967296,(h7+h)%4294967296
		end
		return string.pack(">I4I4I4I4I4I4I4I4", h0,h1,h2,h3,h4,h5,h6,h7)
	end
	return function(key, message)
		if #key > 64 then key = sha256_raw(key) end
		key = key .. string.rep("\0", 64 - #key)
		local o_pad, i_pad = {}, {}
		for i = 1, 64 do
			local b = string.byte(key, i)
			o_pad[i] = string.char(bxor(b, 0x5c))
			i_pad[i] = string.char(bxor(b, 0x36))
		end
		local raw = sha256_raw(table.concat(o_pad) .. sha256_raw(table.concat(i_pad) .. message))
		return (raw:gsub(".", function(c) return string.format("%02X", string.byte(c)) end))
	end
end

_V.hmacSha256Hex = _FN.createSigner()

_FN.loadPegasusVisualAssets = function()
	if type(isfolder) == "function" and type(makefolder) == "function" then
		pcall(function()
			if not isfolder(_V.KEY_CONFIG.Folder) then makefolder(_V.KEY_CONFIG.Folder) end
		end)
	end
	local getAsset = (type(getcustomasset) == "function" and getcustomasset)
		or (type(getsynasset) == "function" and getsynasset)
		or (type(getasset) == "function" and getasset)

	local function resolveLocalOrUrl(url, localPath)
		local candidatePaths = {}
		if type(localPath) == "string" and localPath ~= "" then
			table.insert(candidatePaths, localPath)
			if not localPath:match("%.[%w]+$") then
				table.insert(candidatePaths, localPath .. ".png")
				table.insert(candidatePaths, localPath .. ".gif")
			end
		end

		if type(url) == "string" and url ~= "" then
			if url:match("^rbxassetid://") or url:match("^rbxasset://") or url:match("^http[s]?://www%.roblox%.com/asset/%?id=") then
				return url
			end
			if url:match("^%d+$") then
				return "rbxassetid://" .. url
			end
			local okHttp, data = pcall(function()
				if type(game.HttpGetAsync) == "function" then
					return game:HttpGetAsync(url)
				end
				return game:HttpGet(url, true)
			end)
			if not okHttp or type(data) ~= "string" then
				okHttp, data = pcall(function() return game:HttpGet(url) end)
			end
			local hasValidRemote = okHttp and type(data) == "string" and #data > 100
				and not data:match("^%s*<!DOCTYPE") and not data:match("^%s*<html")
			if type(writefile) == "function" and hasValidRemote then
				for _, p in ipairs(candidatePaths) do
					pcall(function() writefile(p, data) end)
				end
			end
		end

		if type(getAsset) == "function" and type(isfile) == "function" then
			for _, p in ipairs(candidatePaths) do
				local okFile, exists = pcall(function() return isfile(p) end)
				if okFile and exists then
					local okAsset, assetId = pcall(function() return getAsset(p) end)
					if okAsset and type(assetId) == "string" and assetId ~= "" then
						return assetId
					end
				end
			end
		end

		return nil
	end

	return resolveLocalOrUrl(_V.KEY_CONFIG.BgSheetUrl, _V.KEY_CONFIG.BgSheetLocal), resolveLocalOrUrl(_V.KEY_CONFIG.IconUrl, _V.KEY_CONFIG.IconLocal)
end

_FN.attachBehindUiVisuals = function(containerFrame, bgSheetAsset, iconAsset, frameWidth, frameHeight, totalFrames)
	local bgHolder = Instance.new("Frame")
	bgHolder.Name = "BehindUiVisualLayer"
	bgHolder.Size = UDim2.fromScale(1, 1)
	bgHolder.BackgroundColor3 = Color3.fromRGB(10, 13, 24)
	bgHolder.BorderSizePixel = 0
	bgHolder.ClipsDescendants = true
	bgHolder.ZIndex = 0
	bgHolder.Parent = containerFrame

	if bgSheetAsset then
		local gifImg = Instance.new("ImageLabel")
		gifImg.Name = "PegasusGifBackground"
		gifImg.Size = UDim2.fromScale(1, 1)
		gifImg.BackgroundTransparency = 1
		gifImg.Image = bgSheetAsset
		gifImg.ImageTransparency = 0.28
		gifImg.ScaleType = Enum.ScaleType.Stretch
		gifImg.ZIndex = 0
		gifImg.Parent = bgHolder

		task.spawn(function()
			local t0 = os.clock()
			while gifImg and gifImg.Parent and gifImg.IsLoaded == false and (os.clock() - t0) < 2.5 do
				task.wait(0.05)
			end
			local texSize = gifImg and gifImg.ImageRectSize
			if gifImg and gifImg.Parent and typeof(texSize) == "Vector2"
				and texSize.X >= (frameWidth * math.max(1, totalFrames)) and texSize.Y >= frameHeight then
				gifImg.ImageRectSize = Vector2.new(frameWidth, frameHeight)
				local idx = 0
				while gifImg and gifImg.Parent do
					gifImg.ImageRectOffset = Vector2.new(idx * frameWidth, 0)
					idx = (idx + 1) % totalFrames
					task.wait(0.11)
				end
			elseif gifImg and gifImg.Parent then
				gifImg.ImageRectSize = Vector2.zero
				gifImg.ImageRectOffset = Vector2.zero
				local phase = 0
				while gifImg and gifImg.Parent do
					phase += 0.08
					local drift = math.sin(phase) * 0.03
					gifImg.Size = UDim2.new(1.06, 0, 1.06, 0)
					gifImg.Position = UDim2.fromScale(-0.03 + drift, -0.03)
					task.wait(0.05)
				end
			end
		end)
	end

	local veil = Instance.new("Frame")
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
	veil.BackgroundTransparency = 0.35
	veil.BorderSizePixel = 0
	veil.ZIndex = 1
	veil.Parent = bgHolder

	if iconAsset then
		local iconImg = Instance.new("ImageLabel")
		iconImg.Name = "PegasusEmblemBehind"
		iconImg.Size = UDim2.fromOffset(145, 145)
		iconImg.AnchorPoint = Vector2.new(0.5, 0.5)
		iconImg.Position = UDim2.fromScale(0.5, 0.52)
		iconImg.BackgroundTransparency = 1
		iconImg.Image = iconAsset
		iconImg.ImageTransparency = 0.78
		iconImg.ZIndex = 1
		iconImg.Parent = bgHolder
	end
end

_FN.runKeySystem = function()
	local HttpService = game:GetService("HttpService")
	local Players = game:GetService("Players")
	local CoreGui = game:GetService("CoreGui")
	local LocalPlayer = Players.LocalPlayer

	local bgSheetAsset, iconAsset = _FN.loadPegasusVisualAssets()
	getgenv()._PegasusBgSheetAsset = bgSheetAsset
	getgenv()._PegasusIconAsset = iconAsset

	local function getParentGui()
		local c = nil
		if type(gethui) == "function" then pcall(function() c = gethui() end) end
		if not c then pcall(function() c = CoreGui end) end
		return c or LocalPlayer:WaitForChild("PlayerGui")
	end

	local function parseExpiry(expVal)
		if expVal == nil or expVal == "lifetime" or expVal == true then return math.huge end
		if type(expVal) == "number" then return expVal end
		if type(expVal) == "string" then
			local y, m, d, hh, mm, ss = expVal:match("(%d+)%-(%d+)%-(%d+)%s*(%d*):?(%d*):?(%d*)")
			if y and m and d then
				return os.time({
					year = tonumber(y), month = tonumber(m), day = tonumber(d),
					hour = tonumber(hh) or 23, min = tonumber(mm) or 59, sec = tonumber(ss) or 59,
				})
			end
		end
		return 0
	end

	local function verifySignedToken(token)
		local expCode, sig = token:match("^PEG%-(%d%d%d%d%d%d%d%d%d%d%d%d)%-([A-F0-9]+)$")
		if not expCode or not sig then return nil end
		local expectedSig = _V.hmacSha256Hex(_V.KEY_CONFIG.SecretSeed, expCode):sub(1, 16)
		if sig ~= expectedSig then
			return false, "Invalid key signature", 0, false
		end
		local y, m, d, hh, mm = expCode:match("(%d%d%d%d)(%d%d)(%d%d)(%d%d)(%d%d)")
		local expTs = os.time({
			year = tonumber(y), month = tonumber(m), day = tonumber(d),
			hour = tonumber(hh), min = tonumber(mm), sec = 59,
		})
		if os.time() > expTs then
			return false, "This license key has expired", 0, false
		end
		return true, "Signed license verified", expTs, false
	end

	local function saveAuthData(keyStr, expiresAt, isLifetime)
		if type(writefile) ~= "function" then return end
		pcall(function()
			if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(_V.KEY_CONFIG.Folder) then
				makefolder(_V.KEY_CONFIG.Folder)
			end
			writefile(_V.KEY_CONFIG.SaveFile, HttpService:JSONEncode({
				key = keyStr,
				expires_at = isLifetime and "lifetime" or expiresAt,
				lifetime = isLifetime == true,
				saved_at = os.time(),
			}))
		end)
	end

	local function loadSavedAuth()
		if type(isfile) ~= "function" or type(readfile) ~= "function" then return nil end
		local ok, raw = pcall(function() return isfile(_V.KEY_CONFIG.SaveFile) and readfile(_V.KEY_CONFIG.SaveFile) or nil end)
		if not ok or type(raw) ~= "string" then return nil end
		local okJ, data = pcall(function() return HttpService:JSONDecode(raw) end)
		return (okJ and type(data) == "table") and data or nil
	end

	local function clearSavedAuth()
		if type(isfile) == "function" and type(delfile) == "function" then
			pcall(function() if isfile(_V.KEY_CONFIG.SaveFile) then delfile(_V.KEY_CONFIG.SaveFile) end end)
		end
	end

	local function fetchRemoteKeys()
		local keysMap = {}
		if _V.KEY_CONFIG.RemoteKeyUrl and _V.KEY_CONFIG.RemoteKeyUrl ~= "" then
			local sep = _V.KEY_CONFIG.RemoteKeyUrl:find("?", 1, true) and "&" or "?"
			local ok, res = pcall(function() return game:HttpGet(_V.KEY_CONFIG.RemoteKeyUrl .. sep .. "_t=" .. tostring(os.time())) end)
			if ok and type(res) == "string" then
				local okD, dec = pcall(function() return HttpService:JSONDecode(res) end)
				if okD and type(dec) == "table" then
					local src = type(dec.keys) == "table" and dec.keys or dec
					for k, v in pairs(src) do
						keysMap[tostring(k)] = type(v) == "table" and (v.expires or v.expires_at) or v
					end
				end
			end
		end
		return keysMap
	end

	local function verifyKey(inputKey)
		local trimmed = tostring(inputKey or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if trimmed == "" then
			return false, "Please enter your license key", 0, false
		end
		if trimmed == _V.KEY_CONFIG.MasterLifetimeKey then
			return true, "VIP Lifetime Key verified", math.huge, true
		end

		local sOk, sMsg, sExp, sLife = verifySignedToken(trimmed:upper())
		if sOk ~= nil then
			return sOk, sMsg, sExp, sLife
		end

		local map = fetchRemoteKeys()
		local entry = map[trimmed]
		if entry == nil then
			return false, "Invalid license key", 0, false
		end
		local expTs = parseExpiry(entry)
		if expTs ~= math.huge and os.time() > expTs then
			return false, "This license key has expired", 0, false
		end
		return true, "License verified", expTs, (expTs == math.huge)
	end

	local saved = loadSavedAuth()
	if saved and type(saved.key) == "string" then
		if saved.key == _V.KEY_CONFIG.MasterLifetimeKey or saved.lifetime == true then return true end
		local expTs = parseExpiry(saved.expires_at)
		if expTs == math.huge or os.time() <= expTs then
			local valid, _, newExp, isLife = verifyKey(saved.key)
			if valid then
				saveAuthData(saved.key, newExp, isLife)
				return true
			else
				clearSavedAuth()
			end
		else
			clearSavedAuth()
		end
	end

	local parentGui = getParentGui()
	local old = parentGui:FindFirstChild("PegasusKeySystemGui")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PegasusKeySystemGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parentGui

	local main = Instance.new("Frame")
	main.Size = UDim2.fromOffset(400, 210)
	main.Position = UDim2.new(0.5, -200, 0.5, -105)
	main.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
	main.BorderSizePixel = 0
	main.Active = true
	main.Draggable = true
	main.Parent = gui

	_FN.attachBehindUiVisuals(main, bgSheetAsset, iconAsset, 220, 195, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(70, 135, 235)
	stroke.Thickness = 1.5
	stroke.Parent = main

	local headerIcon = Instance.new("ImageLabel")
	headerIcon.Size = UDim2.fromOffset(20, 20)
	headerIcon.Position = UDim2.fromOffset(12, 8)
	headerIcon.BackgroundTransparency = 1
	headerIcon.Image = iconAsset or ""
	headerIcon.Visible = (iconAsset ~= nil)
	headerIcon.ZIndex = 3
	headerIcon.Parent = main

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -44, 0, 30)
	title.Position = UDim2.fromOffset(iconAsset and 38 or 14, 4)
	title.BackgroundTransparency = 1
	title.Text = "Pegasus Hub - Key Authentication"
	title.TextColor3 = Color3.fromRGB(240, 245, 255)
	title.Font = Enum.Font.RobotoMono
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 3
	title.Parent = main

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -28, 0, 20)
	sub.Position = UDim2.fromOffset(14, 38)
	sub.BackgroundTransparency = 1
	sub.Text = "Enter your issued license key to continue"
	sub.TextColor3 = Color3.fromRGB(185, 195, 215)
	sub.Font = Enum.Font.Code
	sub.TextSize = 12
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.ZIndex = 3
	sub.Parent = main

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -28, 0, 36)
	box.Position = UDim2.fromOffset(14, 66)
	box.BackgroundColor3 = Color3.fromRGB(22, 25, 38)
	box.BackgroundTransparency = 0.2
	box.BorderSizePixel = 0
	box.PlaceholderText = "PEG-YYYYMMDDHHMM-XXXXXXXXXXXXXXXX"
	box.PlaceholderColor3 = Color3.fromRGB(130, 140, 165)
	box.Text = ""
	box.TextColor3 = Color3.fromRGB(245, 248, 255)
	box.Font = Enum.Font.Code
	box.TextSize = 13
	box.ClearTextOnFocus = false
	box.ZIndex = 3
	box.Parent = main

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromRGB(65, 85, 130)
	boxStroke.Thickness = 1
	boxStroke.Parent = box

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, -28, 0, 22)
	status.Position = UDim2.fromOffset(14, 108)
	status.BackgroundTransparency = 1
	status.Text = "Status: Waiting for key..."
	status.TextColor3 = Color3.fromRGB(185, 195, 215)
	status.Font = Enum.Font.Code
	status.TextSize = 12
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.ZIndex = 3
	status.Parent = main

	local submitBtn = Instance.new("TextButton")
	submitBtn.Size = UDim2.new(1, -28, 0, 38)
	submitBtn.Position = UDim2.fromOffset(14, 140)
	submitBtn.BackgroundColor3 = Color3.fromRGB(52, 114, 204)
	submitBtn.BackgroundTransparency = 0.12
	submitBtn.BorderSizePixel = 0
	submitBtn.Text = "VERIFY KEY"
	submitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	submitBtn.Font = Enum.Font.RobotoMono
	submitBtn.TextSize = 13
	submitBtn.ZIndex = 3
	submitBtn.Parent = main

	local authenticated = false
	local checking = false

	submitBtn.MouseButton1Click:Connect(function()
		if checking or authenticated then return end
		checking = true
		status.TextColor3 = Color3.fromRGB(240, 205, 85)
		status.Text = "Status: Verifying license..."

		task.spawn(function()
			local ok, msg, expTs, isLife = verifyKey(box.Text)
			if ok then
				local cleanKey = tostring(box.Text):gsub("^%s+", ""):gsub("%s+$", "")
				saveAuthData(cleanKey, expTs, isLife)
				status.TextColor3 = Color3.fromRGB(95, 230, 135)
				status.Text = "Status: " .. msg
				task.wait(0.4)
				authenticated = true
				gui:Destroy()
			else
				status.TextColor3 = Color3.fromRGB(245, 90, 90)
				status.Text = "Status: " .. msg
				checking = false
			end
		end)
	end)

	repeat task.wait(0.1) until authenticated or not gui.Parent
	return authenticated
end

if not _FN.runKeySystem() then
	return
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
_V.TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
_V.Mouse = LocalPlayer:GetMouse()

_V.UI_FONT = Enum.Font.Code
_V.UI_FONT_BOLD = Enum.Font.RobotoMono

_V.THEME = {
	MainBg = Color3.fromRGB(20, 20, 20),
	SectionBg = Color3.fromRGB(26, 26, 26),
	ControlBg = Color3.fromRGB(32, 32, 32),
	TabIdle = Color3.fromRGB(24, 24, 24),
	TabActive = Color3.fromRGB(34, 34, 34),
	Border = Color3.fromRGB(52, 52, 52),
	OuterBorder = Color3.fromRGB(10, 10, 10),
	Accent = Color3.fromRGB(52, 114, 204),
	Text = Color3.fromRGB(235, 235, 235),
	MutedText = Color3.fromRGB(165, 165, 165),
}

_V.MATCH_CONFIG = {
	RequireInMatch = false,
	TeamCheckEnabled = true,
	LobbyTeamKeywords = { "lobby", "waiting", "spectator", "menu", "idle" },
	FriendlyTeamKeywords = {},
	MaxLobbyY = math.huge,
	AutoFarmMinRadius = 4.5,
	AutoFarmMaxRadius = 9,
	AutoFarmMinYOffset = 1.5,
	AutoFarmMaxYOffset = 6.5,
	UnderBackYOffset = 4.5,
	UnderBackBackOffset = 3.5,
	WallPadding = 2.5,
	EnemyShotDetectRadius = 18,
}

_FN.getGuiContainer = function()
	local container = nil
	if type(gethui) == "function" then
		pcall(function()
			container = gethui()
		end)
	end
	if not container then
		pcall(function()
			container = CoreGui
		end)
	end
	if not container then
		container = LocalPlayer:WaitForChild("PlayerGui")
	end
	return container
end

_FN.addSharpBorder = function(instance, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or _V.THEME.Border
	stroke.Thickness = thickness or 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = instance
	return stroke
end

-- Linoriaスタイル（ダーク＋ブルーアクセント・2カラム・グループボックス）UIライブラリ
_FN.createLinoriaStyleLibrary = function()
	local parentGui = _FN.getGuiContainer()

	for _, name in ipairs({ "LinoriaStyleHubGui", "PixelCyberHubGui", "FallbackHubGui" }) do
		local old = parentGui:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LinoriaStyleHubGui"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = parentGui

	local outerFrame = Instance.new("Frame")
	outerFrame.Name = "MainWindow"
	outerFrame.Size = UDim2.fromOffset(620, 640)
	outerFrame.Position = UDim2.fromOffset(60, 50)
	outerFrame.BackgroundColor3 = _V.THEME.MainBg
	outerFrame.BorderSizePixel = 0
	outerFrame.Active = true
	outerFrame.Draggable = true
	outerFrame.Parent = screenGui
	_FN.addSharpBorder(outerFrame, _V.THEME.OuterBorder, 2)

	local innerBorder = Instance.new("Frame")
	innerBorder.Size = UDim2.new(1, -2, 1, -2)
	innerBorder.Position = UDim2.fromOffset(1, 1)
	innerBorder.BackgroundColor3 = _V.THEME.MainBg
	innerBorder.BorderSizePixel = 0
	innerBorder.Parent = outerFrame
	_FN.addSharpBorder(innerBorder, _V.THEME.Border, 1)
	if type(_FN.attachBehindUiVisuals) == "function" then
		_FN.attachBehindUiVisuals(innerBorder, getgenv()._PegasusBgSheetAsset, getgenv()._PegasusIconAsset, 220, 195, 8)
	end

	-- Top Title Bar
	local titleBar = Instance.new("Frame")
	titleBar.Size = UDim2.new(1, 0, 0, 26)
	titleBar.BackgroundColor3 = _V.THEME.MainBg
	titleBar.BackgroundTransparency = 0.25
	titleBar.BorderSizePixel = 0
	titleBar.Parent = innerBorder

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -40, 1, 0)
	titleLabel.Position = UDim2.fromOffset(10, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.TextColor3 = _V.THEME.Text
	titleLabel.Font = _V.UI_FONT
	titleLabel.TextSize = 13
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Text = "Pegasus [RShift]"
	titleLabel.Parent = titleBar

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(22, 18)
	minBtn.Position = UDim2.new(1, -28, 0.5, -9)
	minBtn.BackgroundColor3 = _V.THEME.ControlBg
	minBtn.TextColor3 = _V.THEME.Text
	minBtn.Font = _V.UI_FONT_BOLD
	minBtn.TextSize = 12
	minBtn.Text = "-"
	minBtn.BorderSizePixel = 0
	minBtn.Parent = titleBar
	_FN.addSharpBorder(minBtn, _V.THEME.Border, 1)

	-- タブバー
	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, -12, 0, 26)
	tabBar.Position = UDim2.fromOffset(6, 28)
	tabBar.BackgroundColor3 = _V.THEME.TabIdle
	tabBar.BorderSizePixel = 0
	tabBar.Parent = innerBorder
	_FN.addSharpBorder(tabBar, _V.THEME.Border, 1)

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabBar

	-- Content Area
	local contentContainer = Instance.new("Frame")
	contentContainer.Size = UDim2.new(1, -12, 1, -64)
	contentContainer.Position = UDim2.fromOffset(6, 58)
	contentContainer.BackgroundColor3 = _V.THEME.MainBg
	contentContainer.BackgroundTransparency = 0.25
	contentContainer.BorderSizePixel = 0
	contentContainer.Parent = innerBorder
	_FN.addSharpBorder(contentContainer, _V.THEME.Border, 1)

	local minimized = false
	local fullSize = outerFrame.Size
	minBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		tabBar.Visible = not minimized
		contentContainer.Visible = not minimized
		minBtn.Text = minimized and "+" or "-"
		outerFrame.Size = minimized and UDim2.fromOffset(fullSize.X.Offset, 30) or fullSize
	end)

	local tabs = {}
	local activeTab = nil

	local function selectTab(tabEntry)
		for _, t in ipairs(tabs) do
			t.Page.Visible = (t == tabEntry)
			t.Button.BackgroundColor3 = (t == tabEntry) and _V.THEME.TabActive or _V.THEME.TabIdle
			t.Button.TextColor3 = (t == tabEntry) and _V.THEME.Text or _V.THEME.MutedText
			t.TopLine.Visible = (t == tabEntry)
		end
		activeTab = tabEntry
	end

	local lib = { Controls = {} }

	function lib:MakeWindow(opts)
		if opts and opts.Name then
			titleLabel.Text = tostring(opts.Name) .. " [RShift]"
		end

		local win = {}

		function win:MakeTab(tabOpts)
			local tabBtn = Instance.new("TextButton")
			tabBtn.Size = UDim2.fromOffset(96, 26)
			tabBtn.BackgroundColor3 = _V.THEME.TabIdle
			tabBtn.TextColor3 = _V.THEME.MutedText
			tabBtn.Font = _V.UI_FONT
			tabBtn.TextSize = 13
			tabBtn.Text = string.lower(tostring(tabOpts.Name or "tab"))
			tabBtn.BorderSizePixel = 0
			tabBtn.Parent = tabBar
			_FN.addSharpBorder(tabBtn, _V.THEME.Border, 1)

			local topLine = Instance.new("Frame")
			topLine.Size = UDim2.new(1, 0, 0, 2)
			topLine.Position = UDim2.fromOffset(0, 0)
			topLine.BackgroundColor3 = _V.THEME.Accent
			topLine.BorderSizePixel = 0
			topLine.Visible = false
			topLine.Parent = tabBtn

			local page = Instance.new("ScrollingFrame")
			page.Size = UDim2.fromScale(1, 1)
			page.CanvasSize = UDim2.fromOffset(0, 0)
			page.AutomaticCanvasSize = Enum.AutomaticSize.Y
			page.ScrollBarThickness = 3
			page.ScrollBarImageColor3 = _V.THEME.Accent
			page.BackgroundTransparency = 1
			page.BorderSizePixel = 0
			page.Visible = false
			page.Parent = contentContainer

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 8)
			pad.PaddingBottom = UDim.new(0, 8)
			pad.PaddingLeft = UDim.new(0, 8)
			pad.PaddingRight = UDim.new(0, 8)
			pad.Parent = page

			local leftCol = Instance.new("Frame")
			leftCol.Size = UDim2.new(0.5, -4, 0, 0)
			leftCol.Position = UDim2.fromOffset(0, 0)
			leftCol.AutomaticSize = Enum.AutomaticSize.Y
			leftCol.BackgroundTransparency = 1
			leftCol.Parent = page

			local leftLayout = Instance.new("UIListLayout")
			leftLayout.Padding = UDim.new(0, 8)
			leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
			leftLayout.Parent = leftCol

			local rightCol = Instance.new("Frame")
			rightCol.Size = UDim2.new(0.5, -4, 0, 0)
			rightCol.Position = UDim2.new(0.5, 4, 0, 0)
			rightCol.AutomaticSize = Enum.AutomaticSize.Y
			rightCol.BackgroundTransparency = 1
			rightCol.Parent = page

			local rightLayout = Instance.new("UIListLayout")
			rightLayout.Padding = UDim.new(0, 8)
			rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
			rightLayout.Parent = rightCol

			local entry = { Button = tabBtn, Page = page, TopLine = topLine }
			table.insert(tabs, entry)

			tabBtn.MouseButton1Click:Connect(function()
				selectTab(entry)
			end)
			if not activeTab then
				selectTab(entry)
			end

			local tabObj = {}

			function tabObj:AddSection(titleText, side)
				local parentCol = (side == "Right") and rightCol or leftCol

				local box = Instance.new("Frame")
				box.Size = UDim2.new(1, 0, 0, 0)
				box.AutomaticSize = Enum.AutomaticSize.Y
				box.BackgroundColor3 = _V.THEME.SectionBg
				box.BorderSizePixel = 0
				box.Parent = parentCol
				_FN.addSharpBorder(box, _V.THEME.Border, 1)

				local header = Instance.new("Frame")
				header.Size = UDim2.new(1, 0, 0, 22)
				header.BackgroundColor3 = Color3.fromRGB(23, 23, 23)
				header.BorderSizePixel = 0
				header.Parent = box

				local headerAccent = Instance.new("Frame")
				headerAccent.Size = UDim2.new(1, 0, 0, 2)
				headerAccent.BackgroundColor3 = _V.THEME.Accent
				headerAccent.BorderSizePixel = 0
				headerAccent.Parent = header

				local headerLbl = Instance.new("TextLabel")
				headerLbl.Size = UDim2.new(1, -12, 1, 0)
				headerLbl.Position = UDim2.fromOffset(6, 1)
				headerLbl.BackgroundTransparency = 1
				headerLbl.TextColor3 = _V.THEME.Text
				headerLbl.Font = _V.UI_FONT
				headerLbl.TextSize = 12
				headerLbl.Text = tostring(titleText or "Section")
				headerLbl.Parent = header

				local body = Instance.new("Frame")
				body.Size = UDim2.new(1, 0, 0, 0)
				body.Position = UDim2.fromOffset(0, 22)
				body.AutomaticSize = Enum.AutomaticSize.Y
				body.BackgroundTransparency = 1
				body.Parent = box

				local bodyPad = Instance.new("UIPadding")
				bodyPad.PaddingTop = UDim.new(0, 6)
				bodyPad.PaddingBottom = UDim.new(0, 8)
				bodyPad.PaddingLeft = UDim.new(0, 8)
				bodyPad.PaddingRight = UDim.new(0, 8)
				bodyPad.Parent = body

				local bodyList = Instance.new("UIListLayout")
				bodyList.Padding = UDim.new(0, 6)
				bodyList.SortOrder = Enum.SortOrder.LayoutOrder
				bodyList.Parent = body

				local sec = {}

				function sec:AddToggle(cfg)
					local state = cfg.Default == true
					local row = Instance.new("TextButton")
					row.Size = UDim2.new(1, 0, 0, 18)
					row.BackgroundTransparency = 1
					row.Text = ""
					row.AutoButtonColor = false
					row.Parent = body

					local checkBox = Instance.new("Frame")
					checkBox.Size = UDim2.fromOffset(13, 13)
					checkBox.Position = UDim2.fromOffset(0, 2)
					checkBox.BackgroundColor3 = state and _V.THEME.Accent or _V.THEME.ControlBg
					checkBox.BorderSizePixel = 0
					checkBox.Parent = row
					_FN.addSharpBorder(checkBox, _V.THEME.Border, 1)

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, -20, 1, 0)
					lbl.Position = UDim2.fromOffset(20, 0)
					lbl.BackgroundTransparency = 1
					lbl.TextColor3 = state and _V.THEME.Text or _V.THEME.MutedText
					lbl.Font = _V.UI_FONT
					lbl.TextSize = 12
					lbl.TextXAlignment = Enum.TextXAlignment.Left
					lbl.Text = tostring(cfg.Name or "Toggle")
					lbl.Parent = row

					local function applyVisual(newState, fireCb)
						state = (newState == true)
						checkBox.BackgroundColor3 = state and _V.THEME.Accent or _V.THEME.ControlBg
						lbl.TextColor3 = state and _V.THEME.Text or _V.THEME.MutedText
						if fireCb and type(cfg.Callback) == "function" then
							cfg.Callback(state)
						end
					end

					row.MouseButton1Click:Connect(function()
						applyVisual(not state, true)
					end)

					local ctrl = {
						Type = "Toggle",
						Set = function(v, fireCb)
							applyVisual(v, fireCb ~= false)
						end,
						Get = function()
							return state
						end,
					}
					if cfg.Flag then
						lib.Controls[cfg.Flag] = ctrl
					end
					return ctrl
				end

				function sec:AddSlider(cfg)
					local minV = tonumber(cfg.Min) or 0
					local maxV = tonumber(cfg.Max) or 1
					local step = tonumber(cfg.Increment) or 0.01
					local val = math.clamp(tonumber(cfg.Default) or minV, minV, maxV)

					local wrap = Instance.new("Frame")
					wrap.Size = UDim2.new(1, 0, 0, 30)
					wrap.BackgroundTransparency = 1
					wrap.Parent = body

					local topLbl = Instance.new("TextLabel")
					topLbl.Size = UDim2.new(1, 0, 0, 14)
					topLbl.BackgroundTransparency = 1
					topLbl.TextColor3 = _V.THEME.Text
					topLbl.Font = _V.UI_FONT
					topLbl.TextSize = 12
					topLbl.TextXAlignment = Enum.TextXAlignment.Left
					topLbl.Text = tostring(cfg.Name or "Slider")
					topLbl.Parent = wrap

					local barBg = Instance.new("TextButton")
					barBg.Size = UDim2.new(1, 0, 0, 14)
					barBg.Position = UDim2.fromOffset(0, 15)
					barBg.BackgroundColor3 = _V.THEME.ControlBg
					barBg.Text = ""
					barBg.AutoButtonColor = false
					barBg.BorderSizePixel = 0
					barBg.Parent = wrap
					_FN.addSharpBorder(barBg, _V.THEME.Border, 1)

					local fill = Instance.new("Frame")
					fill.Size = UDim2.new((val - minV) / math.max(0.0001, maxV - minV), 0, 1, 0)
					fill.BackgroundColor3 = _V.THEME.Accent
					fill.BorderSizePixel = 0
					fill.Parent = barBg

					local valLbl = Instance.new("TextLabel")
					valLbl.Size = UDim2.fromScale(1, 1)
					valLbl.BackgroundTransparency = 1
					valLbl.TextColor3 = _V.THEME.Text
					valLbl.Font = _V.UI_FONT
					valLbl.TextSize = 11
					valLbl.Text = string.format("%.2f / %.2f", val, maxV)
					valLbl.ZIndex = 2
					valLbl.Parent = barBg

					local function setValue(rawVal, fireCb)
						local num = tonumber(rawVal) or minV
						local snapped = math.floor((num / step) + 0.5) * step
						val = math.clamp(tonumber(string.format("%.4f", snapped)) or minV, minV, maxV)
						local pct = (val - minV) / math.max(0.0001, maxV - minV)
						fill.Size = UDim2.new(pct, 0, 1, 0)
						valLbl.Text = string.format("%.2f / %.2f", val, maxV)
						if fireCb and type(cfg.Callback) == "function" then
							cfg.Callback(val)
						end
					end

					local function setFromAlpha(alpha)
						alpha = math.clamp(alpha, 0, 1)
						setValue(minV + (maxV - minV) * alpha, true)
					end

					local dragging = false
					barBg.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 then
							dragging = true
							local relX = (input.Position.X - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X)
							setFromAlpha(relX)
						end
					end)
					UserInputService.InputChanged:Connect(function(input)
						if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
							local relX = (input.Position.X - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X)
							setFromAlpha(relX)
						end
					end)
					UserInputService.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 then
							dragging = false
						end
					end)

					local ctrl = {
						Type = "Slider",
						Set = function(v, fireCb)
							setValue(v, fireCb ~= false)
						end,
						Get = function()
							return val
						end,
					}
					if cfg.Flag then
						lib.Controls[cfg.Flag] = ctrl
					end
					return ctrl
				end

				function sec:AddButton(cfg)
					local btn = Instance.new("TextButton")
					btn.Size = UDim2.new(1, 0, 0, 22)
					btn.BackgroundColor3 = _V.THEME.ControlBg
					btn.TextColor3 = _V.THEME.Text
					btn.Font = _V.UI_FONT
					btn.TextSize = 12
					btn.Text = tostring(cfg.Name or "Button")
					btn.BorderSizePixel = 0
					btn.Parent = body
					_FN.addSharpBorder(btn, _V.THEME.Border, 1)

					btn.MouseButton1Click:Connect(function()
						if type(cfg.Callback) == "function" then
							cfg.Callback()
						end
					end)
					return btn
				end

				function sec:AddTextbox(cfg)
					local wrap = Instance.new("Frame")
					wrap.Size = UDim2.new(1, 0, 0, 34)
					wrap.BackgroundTransparency = 1
					wrap.Parent = body

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, 0, 0, 14)
					lbl.BackgroundTransparency = 1
					lbl.TextColor3 = _V.THEME.Text
					lbl.Font = _V.UI_FONT
					lbl.TextSize = 12
					lbl.TextXAlignment = Enum.TextXAlignment.Left
					lbl.Text = tostring(cfg.Name or "Input")
					lbl.Parent = wrap

					local box = Instance.new("TextBox")
					box.Size = UDim2.new(1, 0, 0, 18)
					box.Position = UDim2.fromOffset(0, 15)
					box.BackgroundColor3 = _V.THEME.ControlBg
					box.TextColor3 = _V.THEME.Text
					box.PlaceholderText = "..."
					box.PlaceholderColor3 = _V.THEME.MutedText
					box.Font = _V.UI_FONT
					box.TextSize = 11
					box.TextXAlignment = Enum.TextXAlignment.Left
					box.ClearTextOnFocus = cfg.TextDisappear == true
					box.Text = tostring(cfg.Default or "")
					box.BorderSizePixel = 0
					box.Parent = wrap
					_FN.addSharpBorder(box, _V.THEME.Border, 1)

					box.FocusLost:Connect(function()
						if type(cfg.Callback) == "function" then
							cfg.Callback(box.Text)
						end
					end)

					local ctrl = {
						Type = "Textbox",
						Set = function(v, fireCb)
							box.Text = tostring(v or "")
							if fireCb and type(cfg.Callback) == "function" then
								cfg.Callback(box.Text)
							end
						end,
						Get = function()
							return box.Text
						end,
					}
					if cfg.Flag then
						lib.Controls[cfg.Flag] = ctrl
					end
					return ctrl
				end

				function sec:AddDropdown(cfg)
					local items = type(cfg.Values) == "table" and table.clone(cfg.Values) or {}
					local currentVal = tostring(cfg.Default or (items[1] or ""))
					local idx = 1
					for i, v in ipairs(items) do
						if tostring(v) == currentVal then
							idx = i
							break
						end
					end

					local wrap = Instance.new("Frame")
					wrap.Size = UDim2.new(1, 0, 0, 34)
					wrap.BackgroundTransparency = 1
					wrap.Parent = body

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, 0, 0, 14)
					lbl.BackgroundTransparency = 1
					lbl.TextColor3 = _V.THEME.Text
					lbl.Font = _V.UI_FONT
					lbl.TextSize = 12
					lbl.TextXAlignment = Enum.TextXAlignment.Left
					lbl.Text = tostring(cfg.Name or "Dropdown")
					lbl.Parent = wrap

					local btn = Instance.new("TextButton")
					btn.Size = UDim2.new(1, 0, 0, 18)
					btn.Position = UDim2.fromOffset(0, 15)
					btn.BackgroundColor3 = _V.THEME.ControlBg
					btn.TextColor3 = _V.THEME.Text
					btn.Font = _V.UI_FONT
					btn.TextSize = 11
					btn.Text = (currentVal ~= "" and currentVal or "None") .. " [Cycle]"
					btn.BorderSizePixel = 0
					btn.Parent = wrap
					_FN.addSharpBorder(btn, _V.THEME.Border, 1)

					local function applyChoice(newVal, fireCb)
						currentVal = tostring(newVal or "")
						for i, v in ipairs(items) do
							if tostring(v) == currentVal then
								idx = i
								break
							end
						end
						btn.Text = (currentVal ~= "" and currentVal or "None") .. " [Cycle]"
						if fireCb and type(cfg.Callback) == "function" then
							cfg.Callback(currentVal)
						end
					end

					btn.MouseButton1Click:Connect(function()
						if #items > 0 then
							idx = (idx % #items) + 1
							applyChoice(items[idx], true)
						end
					end)

					local ctrl = {
						Type = "Dropdown",
						Set = function(v, fireCb)
							applyChoice(v, fireCb ~= false)
						end,
						Get = function()
							return currentVal
						end,
						SetValues = function(newItems)
							items = type(newItems) == "table" and table.clone(newItems) or {}
							idx = 1
							if #items > 0 then
								applyChoice(items[1], false)
							else
								applyChoice("", false)
							end
						end,
					}
					if cfg.Flag then
						lib.Controls[cfg.Flag] = ctrl
					end
					return ctrl
				end

				function sec:AddLabel(text)
					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, 0, 0, 16)
					lbl.BackgroundTransparency = 1
					lbl.TextColor3 = _V.THEME.MutedText
					lbl.Font = _V.UI_FONT
					lbl.TextSize = 11
					lbl.TextXAlignment = Enum.TextXAlignment.Left
					lbl.Text = tostring(text)
					lbl.Parent = body
					return lbl
				end

				return sec
			end

			return tabObj
		end

		return win
	end

	function lib:Init() end
	return lib
end

_V.preLoadGuis = {}
for _, child in ipairs(_FN.getGuiContainer():GetChildren()) do
	if child:IsA("ScreenGui") then
		_V.preLoadGuis[child] = true
	end
end

local Library = _FN.createLinoriaStyleLibrary()

-- =====================================================================
-- グローバル設定（高自由度カスタマイズ対応）
-- =====================================================================
getgenv().AimbotEnabled = false
getgenv().AimbotMode = "Camera" -- "Camera" or "MimicRotation"
getgenv().AimbotTargetPart = "Head" -- "Head", "UpperTorso", "HumanoidRootPart", "LowerTorso", "Random"
getgenv().AimbotWallCheck = true
getgenv().AimbotHitChance = 100
getgenv().FovCircleEnabled = false
getgenv().AimbotFovRadius = 140
getgenv().SilentAimEnabled = false
getgenv().SilentAimWallbang = false
getgenv().SilentAimTargetPart = "Head" -- "Head", "UpperTorso", "HumanoidRootPart", "LowerTorso", "Random"
getgenv().SilentAimHitChance = 100
getgenv().SilentAimDebug = false
getgenv().SilentHitAutoShoot = false
getgenv().SilentHitWallCheck = false
getgenv().SilentHitDelay = 0.08
getgenv().AutoShootEnabled = false
getgenv().AutoShootDelay = 0.08

-- Ragebot（test.txt由来の高速ターゲット/射撃オプション）
getgenv().RagebotEnabled = false
getgenv().RagebotTeleportOffset = true

-- ESP (Unnamed ESP + test.txt 拡張スタイル)
getgenv().ESPEnabled = false
getgenv().ESPInfoEnabled = true
getgenv().ESPShowName = true
getgenv().ESPShowHealth = true
getgenv().ESPShowDistance = true
getgenv().ESPShowWeapon = true
getgenv().ESPShowBox = false
getgenv().ESPBoxType = "2D" -- "2D", "Corner", "3D"
getgenv().ESPShowSkeleton = false
getgenv().ESPMaxDistance = 1500
getgenv().ESPTextSize = 12
getgenv().ESPColorMode = "Status" -- "Status", "Visibility"
getgenv().ESPThrowablesEnabled = false

-- 武器改造（Gun Mods + 強力 NoSpread / NoRecoil / RapidFire / Melee）
getgenv().GunModEnabled = false
getgenv().GunNoRecoil = true
getgenv().GunNoSpread = true
getgenv().GunSpreadMultiplier = 0.0 -- 0.0 = 完全無拡散、0〜1で自由調整可能
getgenv().GunRecoilMultiplier = 0.0 -- 0.0 = 完全無反動、0〜1で自由調整可能
getgenv().GunInstantCooldown = true
getgenv().GunFireRateMultiplier = 3.0 -- 連射倍率（デフォルト3倍）
getgenv().GunFastBullet = true
getgenv().GunBulletSpeed = 99999999
getgenv().GunInfiniteAmmo = false
getgenv().GunFullAuto = false
getgenv().MeleeFastEnabled = false
getgenv().MeleeSpeedMultiplier = 3.0

-- Anti-Visual-Debuff（test.txt由来の Anti-Flash / Anti-Smoke / NoCameraShake / Custom FOV / ThirdPerson）
getgenv().AntiFlashEnabled = false
getgenv().AntiSmokeEnabled = false
getgenv().RemoveCameraShakeEnabled = false
getgenv().CustomFovEnabled = false
getgenv().CustomFovValue = 80
getgenv().ThirdPersonEnabled = false
getgenv().ThirdPersonDistance = 8

-- キャラクター強化＆自由度調整
getgenv().InfiniteJumpEnabled = false
getgenv().NoClipEnabled = false
getgenv().CFrameWalkEnabled = false
getgenv().BhopEnabled = false
getgenv().BodyAngleEnabled = false
getgenv().BodyTiltDeg = 35
getgenv().CFrameWalkSpeed = 0.25
getgenv().WalkSpeedOverrideEnabled = false
getgenv().WalkSpeedValue = 16
getgenv().JumpPowerOverrideEnabled = false
getgenv().JumpPowerValue = 50
getgenv().SlideSpeedMultiplier = 1.0
getgenv().SlideDurationOverride = 0.0
getgenv().DirectionalSlideEnabled = false
getgenv().Smoothness = 0.6

-- 敵発砲検出＆一時復帰
getgenv().EnemyShotReturnEnabled = false
getgenv().EnemyShotReturnDuration = 0.45

-- 対オートファーム・ナイフ・刀カウンター対策
getgenv().AntiBackstabEnabled = false
getgenv().AntiBackstabRange = 12
getgenv().AntiBackstabCooldown = 0.22
getgenv().AntiDeflectEnabled = false
getgenv().AntiEnemyFarmEnabled = false
getgenv().AntiEnemyFarmSpeedThreshold = 135

-- オートファーム1（安定ループ＆落下・奈落・死体追従防止強化）
getgenv().AutoFarmEnabled = false
getgenv().AutoFarmReturnEnabled = true
getgenv().AutoFarmStayTime = 0.14
getgenv().AutoFarmLoopInterval = 0.03
getgenv().AutoFarmMaxRadius = _V.MATCH_CONFIG.AutoFarmMaxRadius
getgenv().AutoFarmHighLockOnClick = false
getgenv().AutoFarmHighYOffset = 8
getgenv().AutoFarmAutoFire = true
getgenv().AutoFarmFireDelay = 0.06
getgenv().AutoFarmLeadFactor = 0.14
getgenv().AutoFarmLowHpEvade = true
getgenv().AutoFarmRetreatHp = 30
getgenv().AutoFarmPrioritizeLowHp = true
getgenv().AutoFarmAntiFallGuard = true
getgenv().AutoFarmAntiVoidKill = true

-- Void Spam（床下／奈落ガード付きで敵から見えにくい位置へ移動し、弾が通るよう補助しながら攻撃）
getgenv().VoidSpamEnabled = false
getgenv().VoidSpamHideBelow = 14
getgenv().VoidSpamHideOffset = 6
getgenv().VoidSpamSafeFloorGuard = true
getgenv().VoidSpamBulletAssist = true
getgenv().VoidSpamMoveDelay = 0.04
getgenv().VoidSpamRandomDelay = true
getgenv().VoidSpamAutoFire = true
getgenv().VoidSpamFireDelay = 0.06

-- オートファーム2（右クリック押下中：真下＋少し後ろ＆常時相手向き＆同時発砲）
getgenv().UnderBackHoldEnabled = false
getgenv().UnderBackYOffset = _V.MATCH_CONFIG.UnderBackYOffset
getgenv().UnderBackBackOffset = _V.MATCH_CONFIG.UnderBackBackOffset
getgenv().UnderBackAutoFire = true
getgenv().UnderBackFireDelay = 0.08

getgenv().LoopEmoteEnabled = false
getgenv().EmoteAssetId = "507771019"

-- 追加機能：Spinbot / Anti-Aim、Tracers、Fly、Config Slot
getgenv().SpinbotEnabled = false
getgenv().SpinbotSpeed = 24
getgenv().TracersEnabled = false
getgenv().FlyEnabled = false
getgenv().FlySpeed = 60
getgenv().ConfigSlotName = "default"
getgenv().AutoLoadConfig = true

-- 視点固定＋別体（Ghost Body / Decoy）でオートファームする機能
getgenv().GhostBodyFarmEnabled = false
getgenv().GhostShowDecoy = true
getgenv().GhostAutoFire = true
getgenv().GhostFireDelay = 0.08
getgenv().GhostRadius = 7
getgenv().GhostYOffset = 2

-- 体のパーツを1か所にまとめる機能
getgenv().StackBodyPartsEnabled = false
getgenv().StackBodyPartsYOffset = 0

-- 自分の体のパーツを下に埋め込んで見えなくする機能
getgenv().BuryBodyUndergroundEnabled = false
getgenv().BuryBodyDepth = 14

-- 味方へのオートファーム誤爆対策（厳格な味方除外）
getgenv().StrictAllyProtection = true

-- Anti-Ban 保護機能
getgenv().AntiBanEnabled = false
getgenv().AntiBanSafeMode = true
getgenv().AntiBanBlockTeleport = false

-- AI スマート戦術ファーム
getgenv().AiSmartFarmEnabled = false
getgenv().AiSmartAutoFire = true
getgenv().AiSmartFireDelay = 0.08
getgenv().AiSmartRetreatHp = 35
getgenv().AiSmartEngageRange = 140

-- 試合開始・ロビー復帰時のスタート地点ズレ／即死防止システム
getgenv().LobbySafeGuardEnabled = true
getgenv().SpawnGraceSeconds = 3.5
getgenv().AutoPauseFarmInLobby = true
getgenv().SpawnMapTeleportGuard = true

-- マスター機能一括有効化＆幼い/小さいキャラ制限
getgenv().MasterAllFeaturesEnabled = false
getgenv().BlockYoungOrSmallChar = false
getgenv().MinCharHeightStuds = 3.8

-- 何人でも登録できる「仲間・対象外」リスト
getgenv().CustomAllyNames = getgenv().CustomAllyNames or {}

-- 選んだキーでチート全体を一時停止／再開するトグル設定（デフォルト: F6）
getgenv().CheatKeyToggleEnabled = true
getgenv().CheatPausedByKey = false
getgenv().CheatToggleKeyName = "F6"

-- 機種変更／ひこうき（Airplane / Vehicle / Device Spoof）モード設定
getgenv().DeviceSpoofMode = "None"
getgenv().AirplaneFlightAssist = true
getgenv().AirplaneSpeed = 95

_V.ESP_TAG = "Clean_ESP_Highlight"
_V.ESP_BILLBOARD_TAG = "Pegasus_Unnamed_ESP_Info"
local ST = {}
ST.isMouseHeld = false
ST.isRightMouseHeld = false
ST.lastAutoShotTime = 0
ST.lastSilentHitShotTime = 0
ST.lastUnderBackFireTime = 0
ST.autoFarmToken = 0
ST.autoFarmActive = false
ST.underBackSavedCFrame = nil
ST.underBackLockedTarget = nil
_V.savedCollide = {}
ST.currentEmoteTrack = nil
ST.currentEmoteId = ""
ST.uiVisible = true
_V.patchedTables = setmetatable({}, { __mode = "k" })
_V.patchedTools = setmetatable({}, { __mode = "k" })

ST.enemyShotDetectedUntil = 0
ST.dodgeSavedCFrame = nil
ST.dodgeRestoreActive = false
ST.lastEnemyShotAlert = 0

ST.lastAntiBackstabTime = 0
_V.enemyLastPositions = setmetatable({}, { __mode = "k" })
_V.enemyFarmDetectedUntil = setmetatable({}, { __mode = "k" })

_V.lastKnownSafeFloorPos = nil
_V.lastKnownSafeCFrame = nil

-- =====================================================================
-- test.txt 統合モジュール参照管理（Controllers / Modules / Remotes）
-- =====================================================================
local GameRefs = {
	SpectateController = nil,
	CameraController = nil,
	MechanicsController = nil,
	FighterController = nil,
	GunModule = nil,
	ClientItemModule = nil,
	ClientViewModelModule = nil,
	CosmeticLibrary = nil,
	PlayerDataController = nil,
	SmokeCloudController = nil,
	FlashModule = nil,
	EnumLibrary = nil,
	UseItemRemote = nil,
	StartShootingEnum = nil,
	OrigCamera = {
		ShakeEnabled = nil,
		BaseFOV = nil,
		ThirdPersonOverride = nil,
		POVState = nil,
		SpringTarget = nil,
		Captured = false,
	},
	OrigMechanics = {
		GetWalkSpeed = nil,
		Jump = nil,
		Slide = nil,
		Hooked = false,
	},
	OrigGunInfo = setmetatable({}, { __mode = "k" }),
	OrigRecoilFn = setmetatable({}, { __mode = "k" }),
	OrigStartShooting = nil,
	OrigTracerFn = setmetatable({}, { __mode = "k" }),
	OrigAttemptToFlash = nil,
	FlashSavedProps = setmetatable({}, { __mode = "k" }),
	SmokeSavedProps = setmetatable({}, { __mode = "k" }),
	SmokeModelCache = setmetatable({}, { __mode = "k" }),
}

_FN.safeRequire = function(mod)
	if not mod or not mod:IsA("ModuleScript") then
		return nil
	end
	for attempt = 1, 3 do
		local ok, res = pcall(require, mod)
		if ok and res ~= nil then
			return res
		end
		if attempt < 3 then
			task.wait(attempt * 0.1)
		end
	end
	return nil
end

_FN.refreshGameControllers = function()
	local scripts = LocalPlayer and LocalPlayer:FindFirstChild("PlayerScripts")
	if not scripts then return end
	local controllers = scripts:FindFirstChild("Controllers")
	local playerModules = scripts:FindFirstChild("Modules")
	if controllers then
		local sc = _FN.safeRequire(controllers:FindFirstChild("SpectateController"))
		if type(sc) == "table" then GameRefs.SpectateController = sc end
		local cc = _FN.safeRequire(controllers:FindFirstChild("CameraController"))
		if type(cc) == "table" then GameRefs.CameraController = cc end
		local mc = _FN.safeRequire(controllers:FindFirstChild("MechanicsController"))
		if type(mc) == "table" then GameRefs.MechanicsController = mc end
		local fc = _FN.safeRequire(controllers:FindFirstChild("FighterController"))
		if type(fc) == "table" then GameRefs.FighterController = fc end
	end
	if playerModules then
		local itemTypes = playerModules:FindFirstChild("ItemTypes")
		local gm = _FN.safeRequire(itemTypes and itemTypes:FindFirstChild("Gun"))
		if type(gm) == "table" then GameRefs.GunModule = gm end

		local repClasses = playerModules:FindFirstChild("ClientReplicatedClasses")
		local cfFolder = repClasses and repClasses:FindFirstChild("ClientFighter")
		local ciMod = cfFolder and cfFolder:FindFirstChild("ClientItem")
		local ci = _FN.safeRequire(ciMod)
		if type(ci) == "table" then GameRefs.ClientItemModule = ci end
		local cvm = _FN.safeRequire(ciMod and ciMod:FindFirstChild("ClientViewModel"))
		if type(cvm) == "table" then GameRefs.ClientViewModelModule = cvm end

		local fiFolder = cfFolder and cfFolder:FindFirstChild("FighterInterface")
		local flMod = _FN.safeRequire(fiFolder and fiFolder:FindFirstChild("Flashed"))
		if type(flMod) == "table" then GameRefs.FlashModule = flMod end

		local comps = playerModules:FindFirstChild("GameComponents")
		local smk = _FN.safeRequire(comps and comps:FindFirstChild("SmokeClouds"))
		if type(smk) == "table" then GameRefs.SmokeCloudController = smk end
	end
	local rsMods = ReplicatedStorage:FindFirstChild("Modules")
	local cosLib = _FN.safeRequire(rsMods and rsMods:FindFirstChild("CosmeticLibrary"))
	if type(cosLib) == "table" then GameRefs.CosmeticLibrary = cosLib end
	local enumLib = _FN.safeRequire(rsMods and rsMods:FindFirstChild("EnumLibrary"))
	if type(enumLib) == "table" then GameRefs.EnumLibrary = enumLib end

	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local repl = remotes and remotes:FindFirstChild("Replication")
	local rFighter = repl and repl:FindFirstChild("Fighter")
	local useRem = rFighter and rFighter:FindFirstChild("UseItem")
	if useRem and useRem:IsA("RemoteEvent") then
		GameRefs.UseItemRemote = useRem
	end
	if type(GameRefs.EnumLibrary) == "table" and type(GameRefs.EnumLibrary.ToEnum) == "function" and not GameRefs.StartShootingEnum then
		pcall(function()
			GameRefs.StartShootingEnum = GameRefs.EnumLibrary:ToEnum("StartShooting")
		end)
	end
end

task.spawn(function()
	for _ = 1, 20 do
		_FN.refreshGameControllers()
		if GameRefs.CameraController and GameRefs.MechanicsController and GameRefs.GunModule then
			break
		end
		task.wait(0.3)
	end
end)

_FN.getActiveLocalFighter = function()
	_FN.refreshGameControllers()
	local sc = GameRefs.SpectateController
	if type(sc) == "table" and type(sc.CurrentSubject) == "table" and type(sc.CurrentSubject.Input) == "function" then
		return sc.CurrentSubject
	end
	local fc = GameRefs.FighterController
	if type(fc) == "table" and type(fc.GetFighter) == "function" then
		local ok, f = pcall(fc.GetFighter, fc, LocalPlayer)
		if ok and type(f) == "table" then return f end
	end
	return nil
end

_FN.getEquippedWeaponObject = function()
	local f = _FN.getActiveLocalFighter()
	if type(f) == "table" and type(f.EquippedItem) == "table" then
		return f.EquippedItem
	end
	return nil
end

-- =====================================================================
-- 強力 NoSpread / NoRecoil / RapidFire / Melee（test.txt方式 + 自由倍率）
-- =====================================================================
_V.SPREAD_KEYS = {
	"ShootSpread", "QuickShotSpread", "ShootSpreadPerVelocityUnit", "ShootSpreadPerVelocityLimit",
	"Spread", "MaxSpread", "MinSpread", "HipfireSpread", "AdsSpread", "BaseSpread", "MoveSpread", "JumpSpread"
}
_V.RECOIL_KEYS = {
	"ShootRecoil", "Recoil", "RecoilControl", "CameraRecoil", "GunRecoil", "VerticalRecoil", "HorizontalRecoil", "RecoilKick"
}
_V.COOLDOWN_KEYS = {
	"ShootCooldown", "BurstCooldown", "QuickShotCooldown", "Cooldown", "FireDelay", "ShotDelay"
}

_FN.snapshotInfoTable = function(info)
	if type(info) ~= "table" then return nil end
	local snap = GameRefs.OrigGunInfo[info]
	if not snap then
		snap = {}
		for k, v in pairs(info) do
			if type(v) == "number" then
				snap[k] = v
			end
		end
		GameRefs.OrigGunInfo[info] = snap
	end
	return snap
end

_FN.applySpreadAndRecoilToWeaponObj = function(item)
	if type(item) ~= "table" then return end
	local info = item.Info
	if type(info) == "table" then
		local snap = _FN.snapshotInfoTable(info)
		if snap then
			local noSpreadActive = (getgenv().GunModEnabled and getgenv().GunNoSpread)
			local spreadMult = noSpreadActive and math.clamp(tonumber(getgenv().GunSpreadMultiplier) or 0, 0, 2) or 1

			for _, key in ipairs(_V.SPREAD_KEYS) do
				if type(snap[key]) == "number" then
					info[key] = snap[key] * spreadMult
				end
			end
			for k, origNum in pairs(snap) do
				local lk = string.lower(tostring(k))
				if string.find(lk, "spread", 1, true) and noSpreadActive then
					info[k] = origNum * spreadMult
				end
			end

			local noRecoilActive = (getgenv().GunModEnabled and getgenv().GunNoRecoil)
			local recoilMult = noRecoilActive and math.clamp(tonumber(getgenv().GunRecoilMultiplier) or 0, 0, 2) or 1
			for _, key in ipairs(_V.RECOIL_KEYS) do
				if type(snap[key]) == "number" then
					info[key] = snap[key] * recoilMult
				end
			end

			local rapidActive = (getgenv().GunModEnabled and getgenv().GunInstantCooldown)
			local rateMult = math.max(1, tonumber(getgenv().GunFireRateMultiplier) or 3)
			if rapidActive then
				for _, key in ipairs(_V.COOLDOWN_KEYS) do
					if type(snap[key]) == "number" and snap[key] > 0 then
						info[key] = math.max(snap[key] / rateMult, 0.005)
					end
				end
			end

			local meleeFast = (getgenv().MeleeFastEnabled == true)
			local meleeMult = math.max(1, tonumber(getgenv().MeleeSpeedMultiplier) or 3)
			if meleeFast and type(snap.AttackCooldown) == "number" then
				info.AttackCooldown = math.max(snap.AttackCooldown / meleeMult, 0.005)
			end
		end
	end

	-- _Recoil 関数のフック／復元（test.txt方式）
	local noRecoilFnActive = (getgenv().GunModEnabled and getgenv().GunNoRecoil and (tonumber(getgenv().GunRecoilMultiplier) or 0) <= 0.05)
	if noRecoilFnActive and type(item._Recoil) == "function" then
		if not GameRefs.OrigRecoilFn[item] then
			GameRefs.OrigRecoilFn[item] = item._Recoil
		end
		item._Recoil = function() end
	elseif not noRecoilFnActive and GameRefs.OrigRecoilFn[item] then
		item._Recoil = GameRefs.OrigRecoilFn[item]
		GameRefs.OrigRecoilFn[item] = nil
	end
end

_FN.applyNoSpreadToGcTables = function()
	if not (getgenv().GunModEnabled and getgenv().GunNoSpread) then return end
	if type(getgc) ~= "function" then return end
	local mult = math.clamp(tonumber(getgenv().GunSpreadMultiplier) or 0, 0, 2)
	pcall(function()
		for _, obj in ipairs(getgc(true)) do
			if type(obj) == "table" then
				for _, key in ipairs(_V.SPREAD_KEYS) do
					if type(obj[key]) == "number" and obj[key] ~= 0 then
						local snap = _FN.snapshotInfoTable(obj)
						if snap and type(snap[key]) == "number" then
							obj[key] = snap[key] * mult
						else
							obj[key] = 0
						end
					end
				end
			end
		end
	end)
end

-- =====================================================================
-- test.txt 統合：Camera / FOV / ThirdPerson / Mechanics / Flash / Smoke
-- =====================================================================
_FN.applyCameraAndVisualMods = function()
	_FN.refreshGameControllers()
	local cc = GameRefs.CameraController
	local cam = Workspace.CurrentCamera

	if type(cc) == "table" then
		if not GameRefs.OrigCamera.Captured then
			GameRefs.OrigCamera.Captured = true
			GameRefs.OrigCamera.ShakeEnabled = rawget(cc, "_shake_enabled")
			GameRefs.OrigCamera.BaseFOV = rawget(cc, "_base_fov")
			GameRefs.OrigCamera.ThirdPersonOverride = rawget(cc, "_third_person_override")
			local cs = rawget(cc, "CameraState")
			GameRefs.OrigCamera.POVState = type(cs) == "table" and rawget(cs, "_pov_state") or nil
			local ps = rawget(cc, "_pov_spring")
			GameRefs.OrigCamera.SpringTarget = type(ps) == "table" and rawget(ps, "Target") or nil
		end

		if getgenv().RemoveCameraShakeEnabled then
			cc._shake_enabled = false
			cc.ShakeCFrame = CFrame.identity
		elseif GameRefs.OrigCamera.ShakeEnabled ~= nil then
			cc._shake_enabled = GameRefs.OrigCamera.ShakeEnabled
		end

		if getgenv().CustomFovEnabled then
			local fovVal = math.clamp(tonumber(getgenv().CustomFovValue) or 80, 30, 140)
			cc._base_fov = fovVal
			if cam then cam.FieldOfView = fovVal end
		elseif type(GameRefs.OrigCamera.BaseFOV) == "number" then
			cc._base_fov = GameRefs.OrigCamera.BaseFOV
		end

		local cs = rawget(cc, "CameraState")
		local ps = rawget(cc, "_pov_spring")
		if getgenv().ThirdPersonEnabled and type(cs) == "table" and type(cs.States) == "table" and cs.States.ThirdPerson ~= nil then
			local dist = math.clamp(tonumber(getgenv().ThirdPersonDistance) or 8, 2, 40)
			if type(cc.SetThirdPersonOverride) == "function" then
				pcall(cc.SetThirdPersonOverride, cc, true)
			else
				cc._third_person_override = true
			end
			if type(cs._SetPOVState) == "function" then
				pcall(cs._SetPOVState, cs, cs.States.ThirdPerson)
			end
			if type(ps) == "table" then
				ps.Target = Vector3.new(3, 1.5, dist)
			end
		elseif not getgenv().ThirdPersonEnabled and GameRefs.OrigCamera.ThirdPersonOverride ~= nil then
			if type(cc.SetThirdPersonOverride) == "function" then
				pcall(cc.SetThirdPersonOverride, cc, GameRefs.OrigCamera.ThirdPersonOverride)
			else
				cc._third_person_override = GameRefs.OrigCamera.ThirdPersonOverride
			end
			if type(cs) == "table" and type(cs._SetPOVState) == "function" and GameRefs.OrigCamera.POVState ~= nil then
				pcall(cs._SetPOVState, cs, GameRefs.OrigCamera.POVState)
			end
			if type(ps) == "table" and GameRefs.OrigCamera.SpringTarget ~= nil then
				ps.Target = GameRefs.OrigCamera.SpringTarget
			end
		end
	elseif getgenv().CustomFovEnabled and cam then
		cam.FieldOfView = math.clamp(tonumber(getgenv().CustomFovValue) or 80, 30, 140)
	end
end

_FN.installMechanicsControllerHooks = function()
	local mc = GameRefs.MechanicsController
	if type(mc) ~= "table" or GameRefs.OrigMechanics.Hooked then return end
	if type(mc._GetWalkSpeed) ~= "function" or type(mc.Slide) ~= "function" then return end

	GameRefs.OrigMechanics.Hooked = true
	GameRefs.OrigMechanics.GetWalkSpeed = mc._GetWalkSpeed
	GameRefs.OrigMechanics.Slide = mc.Slide

	mc._GetWalkSpeed = function(self, forSliding, ...)
		local spd = GameRefs.OrigMechanics.GetWalkSpeed(self, forSliding, ...)
		if type(spd) == "number" then
			if spd > 0 and getgenv().WalkSpeedOverrideEnabled then
				spd = tonumber(getgenv().WalkSpeedValue) or spd
			end
			if forSliding then
				local sMult = tonumber(getgenv().SlideSpeedMultiplier) or 1
				if sMult > 1 then
					spd = spd * sMult
				end
			end
		end
		return spd
	end

	mc.Slide = function(self, ...)
		local durOverride = tonumber(getgenv().SlideDurationOverride) or 0
		if durOverride <= 0.1 then
			return GameRefs.OrigMechanics.Slide(self, ...)
		end
		local started = os.clock()
		local first = true
		while (os.clock() - started) < durOverride do
			if not first then
				self._sliding_cooldown = 0
			end
			first = false
			GameRefs.OrigMechanics.Slide(self, ...)
			if os.clock() - started >= durOverride then
				break
			end
			task.wait(0.05)
		end
	end
end

_FN.applyAntiFlashAndSmoke = function()
	if getgenv().AntiFlashEnabled then
		local fm = GameRefs.FlashModule
		if type(fm) == "table" and type(fm.AttemptToFlash) == "function" then
			if not GameRefs.OrigAttemptToFlash then
				GameRefs.OrigAttemptToFlash = fm.AttemptToFlash
			end
			fm.AttemptToFlash = function() return false end
		end
		local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if pg then
			local fg = pg:FindFirstChild("FlashbangGui")
			if fg and fg:IsA("ScreenGui") then fg.Enabled = false end
		end
		local fbCc = Lighting:FindFirstChild("Flashbang")
		if fbCc and fbCc:IsA("ColorCorrectionEffect") then
			fbCc.Enabled = false
		end
	elseif GameRefs.OrigAttemptToFlash and type(GameRefs.FlashModule) == "table" then
		GameRefs.FlashModule.AttemptToFlash = GameRefs.OrigAttemptToFlash
		GameRefs.OrigAttemptToFlash = nil
	end

	if getgenv().AntiSmokeEnabled then
		local f = _FN.getActiveLocalFighter()
		local iface = type(f) == "table" and f.FighterInterface
		local scr = type(iface) == "table" and iface.SmokeScreen
		if type(scr) == "table" then
			pcall(function()
				if scr._smoke_cloud_cover then scr._smoke_cloud_cover.Transparency = 1 end
				if scr._smoke_cloud_dof then scr._smoke_cloud_dof.Enabled = false end
				if scr._smoke_cloud_cc then scr._smoke_cloud_cc.Enabled = false end
			end)
		end
		local sc = GameRefs.SmokeCloudController
		if type(sc) == "table" and type(sc._smoke_clouds) == "table" then
			for _, cloud in pairs(sc._smoke_clouds) do
				local mdl = type(cloud) == "table" and cloud.Model
				if typeof(mdl) == "Instance" and mdl.Parent then
					for _, d in ipairs(mdl:GetDescendants()) do
						if d:IsA("BasePart") then
							d.Transparency = 1
							d.LocalTransparencyModifier = 1
						elseif d:IsA("ParticleEmitter") or d:IsA("Smoke") then
							d.Enabled = false
						end
					end
				end
			end
		end
	end
end

-- =====================================================================
-- ターゲット部位選択（Head / UpperTorso / Root / LowerTorso / Random）
-- =====================================================================
_V.AIM_PART_CANDIDATES = {
	Head = { "HitboxHead", "PhysicalHitboxHead", "HitboxHeadSmall", "Head", "HumanoidRootPart" },
	UpperTorso = { "HitboxBody", "HitboxBodySmall", "UpperTorso", "HumanoidRootPart" },
	HumanoidRootPart = { "HitboxBody", "HumanoidRootPart", "UpperTorso" },
	LowerTorso = { "HitboxBody", "HitboxBodySmall", "LowerTorso", "HumanoidRootPart" },
}
_V.RANDOM_AIM_PARTS = { "Head", "UpperTorso", "HumanoidRootPart", "LowerTorso" }

_FN.resolveSpecificAimPart = function(model, partChoice)
	if not model then return nil end
	local choice = tostring(partChoice or "Head")
	if choice == "Random" then
		choice = _V.RANDOM_AIM_PARTS[math.random(1, #_V.RANDOM_AIM_PARTS)]
	end
	local list = _V.AIM_PART_CANDIDATES[choice]
	if list then
		for _, n in ipairs(list) do
			local p = model:FindFirstChild(n)
			if p and p:IsA("BasePart") then return p end
		end
	end
	local _, hrp, head = getCharacterPartsFromModel(model)
	return head or hrp
end

_FN.toggleHubVisibility = function()
	ST.uiVisible = not ST.uiVisible
	local container = _FN.getGuiContainer()

	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("ScreenGui") then
			if child.Name == "LinoriaStyleHubGui" or not _V.preLoadGuis[child] then
				child.Enabled = ST.uiVisible
			end
		end
	end

	local plrGui = LocalPlayer:FindFirstChild("PlayerGui")
	if plrGui and plrGui ~= container then
		local fb = plrGui:FindFirstChild("LinoriaStyleHubGui")
		if fb and fb:IsA("ScreenGui") then
			fb.Enabled = ST.uiVisible
		end
	end
end

function getCharacterPartsFromModel(char)
	if not char then
		return nil, nil, nil, nil
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	return char, hrp, head, humanoid
end

function getCharacterParts(player)
	return getCharacterPartsFromModel(player and player.Character)
end

function getTargetAimPart(playerOrModel)
	if not playerOrModel then
		return nil
	end
	local prefPart = getgenv().SilentAimEnabled and getgenv().SilentAimTargetPart or getgenv().AimbotTargetPart
	if typeof(playerOrModel) == "Instance" and playerOrModel:IsA("Player") then
		return _FN.resolveSpecificAimPart(playerOrModel.Character, prefPart)
	end
	return _FN.resolveSpecificAimPart(playerOrModel, prefPart)
end

_FN.isAlive = function(player)
	local char, hrp, _, humanoid = getCharacterParts(player)
	if not char or not char.Parent or not hrp or not hrp.Parent or not humanoid or not humanoid.Parent then
		return false
	end
	if humanoid.Health <= 0 then
		return false
	end
	local state = humanoid:GetState()
	if state == Enum.HumanoidStateType.Dead then
		return false
	end
	return true
end

_FN.isModelAlive = function(model)
	if not model or not model.Parent then
		return false
	end
	local _, hrp, _, humanoid = getCharacterPartsFromModel(model)
	if not hrp or not hrp.Parent or not humanoid or not humanoid.Parent then
		return false
	end
	if humanoid.Health <= 0 then
		return false
	end
	if humanoid:GetState() == Enum.HumanoidStateType.Dead then
		return false
	end
	return true
end

_FN.normalizePlayerKey = function(nameOrPlr)
	if typeof(nameOrPlr) == "Instance" and nameOrPlr:IsA("Player") then
		return string.lower(tostring(nameOrPlr.Name or ""))
	end
	return string.lower(string.gsub(tostring(nameOrPlr or ""), "^%s*(.-)%s*$", "%1"))
end

_FN.isCustomAllyPlayer = function(playerOrModel)
	local list = getgenv().CustomAllyNames
	if type(list) ~= "table" then
		return false
	end
	local targetPlr = nil
	if typeof(playerOrModel) == "Instance" then
		if playerOrModel:IsA("Player") then
			targetPlr = playerOrModel
		elseif playerOrModel:IsA("Model") then
			targetPlr = Players:GetPlayerFromCharacter(playerOrModel)
		end
	end
	local checkKeys = {}
	if targetPlr then
		table.insert(checkKeys, string.lower(tostring(targetPlr.Name or "")))
		table.insert(checkKeys, string.lower(tostring(targetPlr.DisplayName or "")))
	elseif type(playerOrModel) == "string" then
		table.insert(checkKeys, _FN.normalizePlayerKey(playerOrModel))
	end

	for _, entry in ipairs(list) do
		local k = _FN.normalizePlayerKey(entry)
		if k ~= "" then
			for _, ck in ipairs(checkKeys) do
				if ck == k then
					return true
				end
			end
		end
	end
	return false
end

_FN.toggleCustomAlly = function(nameOrPlr)
	local key = _FN.normalizePlayerKey(nameOrPlr)
	if key == "" then
		return false, ""
	end
	getgenv().CustomAllyNames = getgenv().CustomAllyNames or {}
	local list = getgenv().CustomAllyNames
	for i = #list, 1, -1 do
		if _FN.normalizePlayerKey(list[i]) == key then
			table.remove(list, i)
			return false, key
		end
	end
	table.insert(list, key)
	return true, key
end

_FN.getCustomAllySummaryText = function()
	local list = getgenv().CustomAllyNames
	if type(list) ~= "table" or #list == 0 then
		return "Allies (Any count): None"
	end
	return "Allies (" .. tostring(#list) .. "): " .. table.concat(list, ", ")
end

_FN.isCharacterTooYoungOrSmall = function()
	if not getgenv().BlockYoungOrSmallChar then
		return false
	end
	local char, _, _, hum = getCharacterParts(LocalPlayer)
	if not char or not hum then
		return true
	end
	local minHeight = tonumber(getgenv().MinCharHeightStuds) or 3.8
	if hum.HipHeight > 0 and hum.HipHeight < (minHeight * 0.45) then
		return true
	end
	local ok, size = pcall(function()
		return char:GetExtentsSize()
	end)
	if ok and typeof(size) == "Vector3" and size.Y > 0 and size.Y < minHeight then
		return true
	end
	for _, attr in ipairs({ "IsChild", "IsYoung", "Young", "Child", "Kid", "Baby", "Toddler" }) do
		if LocalPlayer:GetAttribute(attr) == true or char:GetAttribute(attr) == true then
			return true
		end
	end
	return false
end

_FN.resolveKeyCodeFromName = function(nameStr)
	local cleaned = string.gsub(tostring(nameStr or "F6"), "^%s*(.-)%s*$", "%1")
	if cleaned == "" then
		return Enum.KeyCode.F6
	end
	local direct = Enum.KeyCode[cleaned]
	if typeof(direct) == "EnumItem" then
		return direct
	end
	local lower = string.lower(cleaned)
	for _, kc in ipairs(Enum.KeyCode:GetEnumItems()) do
		if string.lower(kc.Name) == lower then
			return kc
		end
	end
	return Enum.KeyCode.F6
end

_V.pauseCombatAndFarmForLobbyOrSpawn = nil
_V.clearHighlights = nil
_V.clearTracers = nil
_V.setConfigStatus = nil
_V.startAutoFarmLoop = nil
_V.stopAutoFarm = nil
_V.isMatchActive = nil
_V.buriedSavedHrpCf = nil
_V.ghostAnchorCFrame = nil

_FN.applyCheatMasterState = function(paused)
	getgenv().CheatPausedByKey = (paused == true)
	if getgenv().CheatPausedByKey then
		_V.pauseCombatAndFarmForLobbyOrSpawn()
		_V.clearHighlights()
		_V.clearTracers()
		_V.setConfigStatus("Cheats PAUSED [" .. tostring(getgenv().CheatToggleKeyName) .. "]")
	else
		_V.setConfigStatus("Cheats ACTIVE [" .. tostring(getgenv().CheatToggleKeyName) .. "]")
		if getgenv().AutoFarmEnabled and _V.isMatchActive() and not ST.autoFarmActive then
			_V.startAutoFarmLoop()
		end
	end
end

_FN.toggleCheatMasterByKey = function()
	if not getgenv().CheatKeyToggleEnabled then
		return
	end
	_FN.applyCheatMasterState(not getgenv().CheatPausedByKey)
end

_FN.canUseAnyFeature = function()
	if _FN.isCharacterTooYoungOrSmall() then
		return false
	end
	return true
end

_V.airplaneBodyVel = nil
_V.airplaneBodyGyro = nil

_FN.stopAirplaneMode = function()
	if _V.airplaneBodyVel then
		pcall(function() _V.airplaneBodyVel:Destroy() end)
		_V.airplaneBodyVel = nil
	end
	if _V.airplaneBodyGyro then
		pcall(function() _V.airplaneBodyGyro:Destroy() end)
		_V.airplaneBodyGyro = nil
	end
end

_FN.applyDeviceSpoof = function(modeName)
	local mode = tostring(modeName or "None")
	getgenv().DeviceSpoofMode = mode

	if mode ~= "Airplane" then
		_FN.stopAirplaneMode()
	end

	pcall(function()
		if mode == "Mobile" then
			LocalPlayer:SetAttribute("DeviceType", "Mobile")
			LocalPlayer:SetAttribute("IsMobile", true)
			LocalPlayer:SetAttribute("IsAirplane", false)
		elseif mode == "Console" then
			LocalPlayer:SetAttribute("DeviceType", "Console")
			LocalPlayer:SetAttribute("IsMobile", false)
			LocalPlayer:SetAttribute("IsAirplane", false)
		elseif mode == "Desktop" then
			LocalPlayer:SetAttribute("DeviceType", "Desktop")
			LocalPlayer:SetAttribute("IsMobile", false)
			LocalPlayer:SetAttribute("IsAirplane", false)
		elseif mode == "Airplane" then
			LocalPlayer:SetAttribute("DeviceType", "Airplane")
			LocalPlayer:SetAttribute("IsAirplane", true)
			LocalPlayer:SetAttribute("IsMobile", false)
		else
			LocalPlayer:SetAttribute("DeviceType", "Default")
			LocalPlayer:SetAttribute("IsAirplane", false)
		end
	end)

	_V.setConfigStatus("Device Mode: " .. mode)
end

_FN.updateAirplaneMode = function()
	if getgenv().DeviceSpoofMode ~= "Airplane" or not getgenv().AirplaneFlightAssist then
		_FN.stopAirplaneMode()
		return
	end
	if getgenv().CheatPausedByKey or not _FN.canUseAnyFeature() then
		_FN.stopAirplaneMode()
		return
	end

	local _, hrp, _, hum = getCharacterParts(LocalPlayer)
	local cam = Workspace.CurrentCamera
	if not hrp or not hum or hum.Health <= 0 or not cam then
		_FN.stopAirplaneMode()
		return
	end

	if not _V.airplaneBodyVel or not _V.airplaneBodyVel.Parent then
		_V.airplaneBodyVel = Instance.new("BodyVelocity")
		_V.airplaneBodyVel.Name = "PegasusAirplaneVel"
		_V.airplaneBodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		_V.airplaneBodyVel.Velocity = cam.CFrame.LookVector * (tonumber(getgenv().AirplaneSpeed) or 95)
		_V.airplaneBodyVel.Parent = hrp
	end
	if not _V.airplaneBodyGyro or not _V.airplaneBodyGyro.Parent then
		_V.airplaneBodyGyro = Instance.new("BodyGyro")
		_V.airplaneBodyGyro.Name = "PegasusAirplaneGyro"
		_V.airplaneBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		_V.airplaneBodyGyro.P = 1e4
		_V.airplaneBodyGyro.CFrame = cam.CFrame
		_V.airplaneBodyGyro.Parent = hrp
	end

	local speed = tonumber(getgenv().AirplaneSpeed) or 95
	local forward = cam.CFrame.LookVector
	local side = cam.CFrame.RightVector
	local dir = forward

	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		dir = (forward - side * 0.45).Unit
	elseif UserInputService:IsKeyDown(Enum.KeyCode.D) then
		dir = (forward + side * 0.45).Unit
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		dir = (-forward).Unit
	end

	_V.airplaneBodyVel.Velocity = dir * speed
	_V.airplaneBodyGyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + dir)
end

_FN.isAllyPlayer = function(player)
	if not player or player == LocalPlayer then
		return true
	end

	local myTeam = LocalPlayer.Team
	local theirTeam = player.Team
	if myTeam ~= nil and theirTeam ~= nil and myTeam == theirTeam then
		return true
	end

	if getgenv().StrictAllyProtection ~= false then
		if myTeam and theirTeam and myTeam.TeamColor == theirTeam.TeamColor then
			return true
		end
		local mySide = LocalPlayer:GetAttribute("Team") or LocalPlayer:GetAttribute("Side") or LocalPlayer:GetAttribute("Faction")
		local theirSide = player:GetAttribute("Team") or player:GetAttribute("Side") or player:GetAttribute("Faction")
		if mySide ~= nil and theirSide ~= nil and tostring(mySide) == tostring(theirSide) then
			return true
		end
		if theirTeam and type(theirTeam.Name) == "string" then
			local lowerTeam = string.lower(theirTeam.Name)
			for _, kw in ipairs({ "ally", "friend", "friendly", "teammate", "same", "survivor", "innocent", "guard", "defender" }) do
				if string.find(lowerTeam, kw, 1, true) then
					if myTeam and type(myTeam.Name) == "string" and string.find(string.lower(myTeam.Name), kw, 1, true) then
						return true
					end
				end
			end
		end
	end

	if theirTeam and type(theirTeam.Name) == "string" then
		local lowerTeam = string.lower(theirTeam.Name)
		for _, kw in ipairs(_V.MATCH_CONFIG.FriendlyTeamKeywords) do
			if string.find(lowerTeam, string.lower(kw), 1, true) then
				return true
			end
		end
	end

	if _FN.isCustomAllyPlayer(player) then
		return true
	end

	return false
end

_FN.isEnemy = function(player)
	if not player or player == LocalPlayer then
		return false
	end
	if not player.Character then
		return false
	end
	local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or humanoid:GetState() == Enum.HumanoidStateType.Dead then
		return false
	end
	if _FN.isAllyPlayer(player) then
		return false
	end
	if _V.MATCH_CONFIG.TeamCheckEnabled then
		local myTeam = LocalPlayer.Team
		local theirTeam = player.Team
		if myTeam ~= nil and theirTeam ~= nil and myTeam == theirTeam then
			return false
		end
	end
	return true
end

_V.lastSpawnClock = os.clock()
_V.lastMapJumpClock = 0
_V.lastObservedHrpPos = nil
_V.currentMatchStartCFrame = nil

_FN.isLobbyTeamOrState = function()
	local team = LocalPlayer.Team
	if team and type(team.Name) == "string" then
		local lowerName = string.lower(team.Name)
		for _, kw in ipairs(_V.MATCH_CONFIG.LobbyTeamKeywords) do
			if string.find(lowerName, kw, 1, true) then
				return true
			end
		end
	end

	local wsMatch = Workspace:GetAttribute("InMatch")
	if wsMatch == nil then
		wsMatch = Workspace:GetAttribute("MatchActive")
	end
	if type(wsMatch) == "boolean" and not wsMatch then
		return true
	end

	local plrMatch = LocalPlayer:GetAttribute("InMatch")
	if type(plrMatch) == "boolean" and not plrMatch then
		return true
	end

	local _, hrp = getCharacterParts(LocalPlayer)
	if hrp then
		for _, folderName in ipairs({ "Lobby", "SpawnLobby", "WaitingRoom", "LobbyArea", "MainMenu", "SpawnPad" }) do
			local lobbyObj = Workspace:FindFirstChild(folderName)
			if lobbyObj then
				if lobbyObj:IsA("BasePart") then
					if (hrp.Position - lobbyObj.Position).Magnitude < 80 then
						return true
					end
				elseif lobbyObj:IsA("Model") then
					local pivot = lobbyObj:GetPivot()
					if (hrp.Position - pivot.Position).Magnitude < 80 then
						return true
					end
				end
			end
		end
	end

	return false
end

_FN.updateSpawnAndMapTransitionTracker = function()
	local _, hrp, _, hum = getCharacterParts(LocalPlayer)
	if not hrp or not hum or hum.Health <= 0 then
		_V.lastObservedHrpPos = nil
		return
	end
	local curPos = hrp.Position
	if _V.lastObservedHrpPos and getgenv().SpawnMapTeleportGuard ~= false then
		local jumpDist = (curPos - _V.lastObservedHrpPos).Magnitude
		if jumpDist > 75 then
			_V.lastMapJumpClock = os.clock()
			_V.currentMatchStartCFrame = hrp.CFrame
			_V.lastKnownSafeFloorPos = curPos
			_V.lastKnownSafeCFrame = hrp.CFrame
			ST.underBackSavedCFrame = nil
			ST.dodgeSavedCFrame = nil
			_V.buriedSavedHrpCf = nil
			_V.ghostAnchorCFrame = nil
		end
	end
	_V.lastObservedHrpPos = curPos
	if not _V.currentMatchStartCFrame and not _FN.isLobbyTeamOrState() then
		_V.currentMatchStartCFrame = hrp.CFrame
	end
end

_FN.isInSpawnGracePeriod = function()
	if getgenv().LobbySafeGuardEnabled == false then
		return false
	end
	local grace = math.max(0, tonumber(getgenv().SpawnGraceSeconds) or 3.5)
	if grace <= 0 then
		return false
	end
	local now = os.clock()
	if (now - _V.lastSpawnClock) < grace then
		return true
	end
	if getgenv().SpawnMapTeleportGuard ~= false and (now - _V.lastMapJumpClock) < math.min(grace, 2.5) then
		return true
	end
	return false
end

_V.isMatchActive = function()
	if getgenv().CheatPausedByKey then
		return false
	end
	if not _FN.canUseAnyFeature() then
		return false
	end
	if getgenv().AutoPauseFarmInLobby ~= false and _FN.isLobbyTeamOrState() then
		return false
	end

	if not _V.MATCH_CONFIG.RequireInMatch then
		return true
	end

	if _FN.isLobbyTeamOrState() then
		return false
	end

	local _, hrp, _, humanoid = getCharacterParts(LocalPlayer)
	if not hrp or not humanoid or humanoid.Health <= 0 then
		return false
	end
	if hrp.Position.Y > _V.MATCH_CONFIG.MaxLobbyY then
		return false
	end

	return true
end

_V.destroyGhostDecoy = nil
_V.restoreBuriedBody = nil
_V.restoreNoClip = nil
_V.stopFly = nil

_V.pauseCombatAndFarmForLobbyOrSpawn = function()
	if type(_V.stopAutoFarm) == "function" then pcall(_V.stopAutoFarm) end
	ST.underBackSavedCFrame = nil
	ST.underBackLockedTarget = nil
	ST.dodgeRestoreActive = false
	ST.dodgeSavedCFrame = nil
	_V.buriedSavedHrpCf = nil
	_V.ghostAnchorCFrame = nil
	if type(_V.destroyGhostDecoy) == "function" then pcall(_V.destroyGhostDecoy) end
	if type(_V.restoreBuriedBody) == "function" then pcall(_V.restoreBuriedBody) end
	if type(_V.restoreNoClip) == "function" then pcall(_V.restoreNoClip) end
	if type(_V.stopFly) == "function" then pcall(_V.stopFly) end
end

_V.HAZARD_KEYWORDS = {
	"fire", "flame", "lava", "magma", "burn", "heat", "inferno", "ember",
	"kill", "death", "void", "spike", "acid", "poison", "hazard", "damage", "laser", "saw", "trap", "abyss", "pit"
}

local _hazardPartCache = setmetatable({}, { __mode = "k" })
local _hazardPosCache = {}
local _lastHazardCacheCleanup = 0

_FN.isHazardInstance = function(inst)
	if not inst or not inst:IsA("BasePart") then
		return false
	end
	local cached = _hazardPartCache[inst]
	if cached ~= nil then
		return cached
	end

	local result = false
	if inst:GetAttribute("Damage") or inst:GetAttribute("IsHazard") or inst:GetAttribute("KillBrick") or inst:GetAttribute("FireDamage") then
		result = true
	else
		local lowerName = string.lower(inst.Name)
		for _, kw in ipairs(_V.HAZARD_KEYWORDS) do
			if string.find(lowerName, kw, 1, true) then
				result = true
				break
			end
		end
		if not result then
			for _, child in ipairs(inst:GetChildren()) do
				if child:IsA("Fire") then
					result = true
					break
				elseif child:IsA("ParticleEmitter") then
					local cLower = string.lower(child.Name)
					for _, kw in ipairs(_V.HAZARD_KEYWORDS) do
						if string.find(cLower, kw, 1, true) then
							result = true
							break
						end
					end
					if result then break end
				end
			end
		end
	end

	_hazardPartCache[inst] = result
	return result
end

_FN.isPositionNearHazard = function(pos, radius)
	local checkRadius = radius or 8.0
	local now = os.clock()
	if now - _lastHazardCacheCleanup > 2.0 then
		_lastHazardCacheCleanup = now
		for k, entry in pairs(_hazardPosCache) do
			if now >= entry.expiresAt then
				_hazardPosCache[k] = nil
			end
		end
	end

	local qx = math.floor(pos.X * 0.5 + 0.5) * 2
	local qy = math.floor(pos.Y * 0.5 + 0.5) * 2
	local qz = math.floor(pos.Z * 0.5 + 0.5) * 2
	local key = string.format("%d:%d:%d:%.1f", qx, qy, qz, checkRadius)
	local cached = _hazardPosCache[key]
	if cached and now < cached.expiresAt then
		return cached.val
	end

	local hitHazard = false
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Exclude
	overlapParams.FilterDescendantsInstances = { LocalPlayer.Character }

	local parts = Workspace:GetPartBoundsInRadius(pos, checkRadius, overlapParams)
	for _, p in ipairs(parts) do
		if _FN.isHazardInstance(p) then
			hitHazard = true
			break
		end
	end

	if not hitHazard then
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = { LocalPlayer.Character }
		rayParams.IgnoreWater = true

		local downHit = Workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -18, 0), rayParams)
		if downHit and downHit.Instance and _FN.isHazardInstance(downHit.Instance) then
			hitHazard = true
		end
	end

	_hazardPosCache[key] = { val = hitHazard, expiresAt = now + 0.10 }
	return hitHazard
end

_FN.hasSolidGroundBelow = function(pos, maxDropDist)
	local drop = maxDropDist or 24
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { LocalPlayer.Character }
	rayParams.IgnoreWater = true

	local hit = Workspace:Raycast(pos + Vector3.new(0, 2.5, 0), Vector3.new(0, -drop, 0), rayParams)
	if hit and hit.Instance and hit.Instance.CanCollide and not _FN.isHazardInstance(hit.Instance) then
		return true, hit.Position.Y
	end
	return false, nil
end

_FN.updateSafeFloorCache = function()
	local _, hrp, _, hum = getCharacterParts(LocalPlayer)
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	local pos = hrp.Position
	if pos.Y < -35 or hrp.AssemblyLinearVelocity.Y < -85 then
		return
	end
	local hasFloor = _FN.hasSolidGroundBelow(pos, 14)
	if hasFloor and not _FN.isPositionNearHazard(pos, 6.5) and hum.FloorMaterial ~= Enum.Material.Air then
		_V.lastKnownSafeFloorPos = pos
		_V.lastKnownSafeCFrame = hrp.CFrame
	elseif hasFloor and not _FN.isPositionNearHazard(pos, 6.5) and not _V.lastKnownSafeFloorPos then
		_V.lastKnownSafeFloorPos = pos
		_V.lastKnownSafeCFrame = hrp.CFrame
	end
end

_FN.preventFallOrVoidDeath = function(fallbackPos)
	if getgenv().AutoFarmAntiFallGuard == false and getgenv().AutoFarmAntiVoidKill == false then
		return
	end
	local _, hrp, _, hum = getCharacterParts(LocalPlayer)
	if not hrp or not hum or hum.Health <= 0 then
		return
	end

	local pos = hrp.Position
	local velY = hrp.AssemblyLinearVelocity.Y
	local fallingFast = (getgenv().AutoFarmAntiFallGuard ~= false) and (velY < -65 or pos.Y < -25)
	local inVoid = (getgenv().AutoFarmAntiVoidKill ~= false) and (pos.Y < -18 or _FN.isPositionNearHazard(pos, 6.5))

	if fallingFast or inVoid then
		local rescuePos = fallbackPos or _V.lastKnownSafeFloorPos or (_V.currentMatchStartCFrame and _V.currentMatchStartCFrame.Position)
		if rescuePos then
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				hrp.CFrame = CFrame.new(rescuePos + Vector3.new(0, 3.5, 0))
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end)
		end
	end
end

getgenv().RefEspSettings = getgenv().RefEspSettings or {
	BoxOutlineColor = Color3.new(1, 1, 1),
	BoxColor = Color3.new(1, 1, 1),
	NameColor = Color3.new(1, 1, 1),
	HealthOutlineColor = Color3.new(0, 0, 0),
	HealthHighColor = Color3.new(0, 1, 0),
	HealthLowColor = Color3.new(1, 0, 0),
	CharSize = Vector2.new(4, 6),
	Teamcheck = false,
	WallCheck = false,
	Enabled = false,
	ShowBox = false,
	BoxType = "2D",
	ShowName = false,
	ShowHealth = false,
	ShowDistance = false,
	ShowSkeletons = false,
	ShowTracer = false,
	TracerColor = Color3.new(1, 1, 1),
	TracerThickness = 2,
	SkeletonsColor = Color3.new(1, 1, 1),
	TracerPosition = "Bottom",
}
getgenv().TargetNPCsEnabled = getgenv().TargetNPCsEnabled or false
getgenv().AimAtPartName = getgenv().AimAtPartName or "HumanoidRootPart"
getgenv().HeadSizeExpandEnabled = getgenv().HeadSizeExpandEnabled or false
getgenv().HeadSizeScale = getgenv().HeadSizeScale or 2.2

_FN.updateHeadSizeExpand = function()
	local scale = math.clamp(tonumber(getgenv().HeadSizeScale) or 2.2, 1, 10)
	local active = getgenv().HeadSizeExpandEnabled and _V.isMatchActive()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local head = plr.Character:FindFirstChild("Head")
			if head and head:IsA("BasePart") then
				local allowedTarget = _FN.isEnemy(plr) and not _FN.isAllyPlayer(plr) and not _FN.isCustomAllyPlayer(plr)
				if active and allowedTarget then
					if not head:GetAttribute("_OrigSize") then
						head:SetAttribute("_OrigSize", head.Size)
					end
					local orig = head:GetAttribute("_OrigSize")
					if typeof(orig) == "Vector3" then
						head.Size = orig * scale
						head.CanCollide = false
					end
				else
					local orig = head:GetAttribute("_OrigSize")
					if typeof(orig) == "Vector3" then
						head.Size = orig
					end
				end
			end
		end
	end
end

local _candidateCache = { list = {}, expiresAt = 0 }

_FN.getCandidateEntities = function()
	local now = os.clock()
	if now < _candidateCache.expiresAt and _candidateCache.list then
		return _candidateCache.list
	end

	local entities = {}
	local seen = {}

	for _, child in ipairs(Workspace:GetChildren()) do
		if getgenv().TargetNPCsEnabled and child:FindFirstChildOfClass("Humanoid") then
			if not seen[child] then
				seen[child] = true
				table.insert(entities, child)
			end
		elseif child.Name == "HurtEffect" then
			for _, hurtEntity in ipairs(child:GetChildren()) do
				if hurtEntity.ClassName ~= "Highlight" and not seen[hurtEntity] then
					seen[hurtEntity] = true
					table.insert(entities, hurtEntity)
				end
			end
		end
	end

	local rangeFolder = Workspace:FindFirstChild("ShootingRangeEntities")
	if rangeFolder then
		for _, desc in ipairs(rangeFolder:GetDescendants()) do
			local mdl = desc:IsA("Model") and desc or desc:FindFirstAncestorOfClass("Model")
			if mdl and mdl:FindFirstChildOfClass("Humanoid") and not seen[mdl] then
				seen[mdl] = true
				table.insert(entities, mdl)
			end
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if _FN.isEnemy(plr) and _FN.isAlive(plr) and plr.Character and not seen[plr.Character] then
			seen[plr.Character] = true
			table.insert(entities, plr.Character)
		end
	end

	_candidateCache.list = entities
	_candidateCache.expiresAt = now + 0.06
	return entities
end

_FN.isValidTargetModel = function(model)
	if not model or not model.Parent or model == LocalPlayer.Character then
		return false
	end
	if _FN.isCustomAllyPlayer(model) then
		return false
	end
	local matchedPlayer = Players:GetPlayerFromCharacter(model)
	if matchedPlayer then
		if not _FN.isEnemy(matchedPlayer) or _FN.isAllyPlayer(matchedPlayer) or _FN.isCustomAllyPlayer(matchedPlayer) or not _FN.isAlive(matchedPlayer) then
			return false
		end
	else
		if not _FN.isModelAlive(model) then
			return false
		end
		if getgenv().StrictAllyProtection ~= false then
			local isHurtTarget = (model.Parent and model.Parent.Name == "HurtEffect")
			local isDummy = model:IsDescendantOf(Workspace:FindFirstChild("ShootingRangeEntities") or Instance.new("Folder"))
			local enemyAttr = model:GetAttribute("IsEnemy") or model:GetAttribute("Hostile")
			if not isHurtTarget and not isDummy and enemyAttr ~= true then
				return false
			end
		end
	end
	local _, hrp, head, humanoid = getCharacterPartsFromModel(model)
	if not hrp or not head or not humanoid or humanoid.Health <= 0 then
		return false
	end
	if hrp.Position.Y < -25 then
		return false
	end
	return true
end

_V.DEFLECT_KEYWORDS = { "katana", "deflect", "parry", "reflect", "block", "sword", "blade" }
_V.KNIFE_KEYWORDS = { "knife", "dagger", "backstab", "kunai", "karambit", "shiv" }

_FN.modelHasWeaponKeyword = function(model, keywords)
	if not model then
		return false
	end
	for _, child in ipairs(model:GetChildren()) do
		if child:IsA("Tool") or child:IsA("Model") or child:IsA("Accessory") then
			local lower = string.lower(child.Name)
			for _, kw in ipairs(keywords) do
				if string.find(lower, kw, 1, true) then
					return true
				end
			end
		end
	end
	return false
end

_FN.isEnemyDeflecting = function(model)
	if not model then
		return false
	end

	for _, attrName in ipairs({ "Deflecting", "Parrying", "Blocking", "Reflecting", "IsDeflecting", "IsParrying", "IsBlocking" }) do
		if model:GetAttribute(attrName) == true then
			return true
		end
	end

	local hasKatana = _FN.modelHasWeaponKeyword(model, _V.DEFLECT_KEYWORDS)
	if not hasKatana then
		return false
	end

	for _, desc in ipairs(model:GetDescendants()) do
		local lower = string.lower(desc.Name)
		if string.find(lower, "deflect") or string.find(lower, "parry") or string.find(lower, "shield") or string.find(lower, "reflect") then
			if desc:IsA("BasePart") and desc.Transparency < 0.95 then
				return true
			elseif desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Trail") or desc:IsA("Highlight") then
				if desc.Enabled ~= false then
					return true
				end
			end
		end
	end

	local _, _, _, hum = getCharacterPartsFromModel(model)
	if hum then
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				local animName = string.lower(tostring(track.Name or ""))
				if string.find(animName, "deflect") or string.find(animName, "parry") or string.find(animName, "block") or string.find(animName, "guard") then
					return true
				end
			end
		end
	end

	return false
end

_FN.isEnemyHoldingKnife = function(model)
	return _FN.modelHasWeaponKeyword(model, _V.KNIFE_KEYWORDS)
end

_FN.updateEnemyFarmTracker = function(dt)
	local now = os.clock()
	local speedThresh = math.max(50, tonumber(getgenv().AntiEnemyFarmSpeedThreshold) or 135)
	local _, myHrp = getCharacterParts(LocalPlayer)

	for _, entity in ipairs(_FN.getCandidateEntities()) do
		if _FN.isValidTargetModel(entity) then
			local _, eHrp = getCharacterPartsFromModel(entity)
			if eHrp then
				local prevPos = _V.enemyLastPositions[entity]
				local curPos = eHrp.Position
				_V.enemyLastPositions[entity] = curPos

				if prevPos and dt and dt > 0 then
					local jumpDist = (curPos - prevPos).Magnitude
					local instSpeed = jumpDist / dt
					local nearMe = myHrp and ((curPos - myHrp.Position).Magnitude < 35)
					if (jumpDist > 16 and instSpeed > speedThresh) or (nearMe and jumpDist > 10 and instSpeed > speedThresh * 0.8) then
						_V.enemyFarmDetectedUntil[entity] = now + 2.0
					end
				end
			end
		end
	end
end

_FN.isEnemyUsingAutoFarm = function(model)
	if not model then
		return false
	end
	local untilTime = _V.enemyFarmDetectedUntil[model]
	return untilTime ~= nil and os.clock() <= untilTime
end

_FN.hasClearPathToPart = function(targetPart, targetModel)
	local camera = Workspace.CurrentCamera
	local _, myHrp = getCharacterParts(LocalPlayer)
	if not camera or not targetPart or not myHrp then
		return false
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { LocalPlayer.Character, targetModel }
	params.IgnoreWater = true

	local origin = camera.CFrame.Position
	local delta = targetPart.Position - origin
	local result = Workspace:Raycast(origin, delta, params)
	return result == nil or result.Instance:IsDescendantOf(targetModel)
end

_FN.getClosestScreenTarget = function()
	local camera = Workspace.CurrentCamera
	local myChar = LocalPlayer.Character
	if not camera or not myChar then
		return nil
	end

	local closestModel = nil
	local closestDist = math.huge
	local center = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)
	local fovMax = tonumber(getgenv().AimbotFovRadius) or 140
	local useFovFilter = getgenv().FovCircleEnabled == true

	for _, entity in ipairs(_FN.getCandidateEntities()) do
		if _FN.isValidTargetModel(entity) then
			if getgenv().AntiDeflectEnabled and _FN.isEnemyDeflecting(entity) then
				continue
			end
			local aimPart = _FN.resolveSpecificAimPart(entity, getgenv().SilentAimTargetPart)
			if aimPart then
				if getgenv().SilentHitWallCheck and not _FN.hasClearPathToPart(aimPart, entity) then
					continue
				end
				local screenPos, onScreen = camera:WorldToViewportPoint(aimPart.Position)
				if onScreen and screenPos.Z > 0 then
					local dist = (center - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
					if (not useFovFilter or dist <= fovMax) and dist < closestDist then
						closestDist = dist
						closestModel = entity
					end
				end
			end
		end
	end

	return closestModel
end

_FN.getSilentAimPosition = function()
	if not getgenv().SilentAimEnabled or not _V.isMatchActive() then
		return nil
	end
	local chance = math.clamp(tonumber(getgenv().SilentAimHitChance) or 100, 0, 100)
	if chance < 100 and math.random(1, 100) > chance then
		return nil
	end
	local closest = _FN.getClosestScreenTarget()
	if not closest then
		return nil
	end
	if getgenv().AntiDeflectEnabled and _FN.isEnemyDeflecting(closest) then
		return nil
	end
	local aimPart = _FN.resolveSpecificAimPart(closest, getgenv().SilentAimTargetPart)
	return aimPart and aimPart.Position or nil
end

_FN.rewriteAnyRayArgs = function(args, aimPos)
	if type(args) ~= "table" or not aimPos then
		return args, false
	end

	local changed = false
	local origin = typeof(args[1]) == "Vector3" and args[1] or (Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position)

	if typeof(args[1]) == "Ray" and origin then
		local rayOrigin = args[1].Origin
		local rayDir = args[1].Direction
		local newDir = (aimPos - rayOrigin)
		if newDir.Magnitude > 0.01 then
			args[1] = Ray.new(rayOrigin, newDir.Unit * math.max(rayDir.Magnitude, newDir.Magnitude))
			changed = true
		end
		return args, changed
	end

	if not origin then
		return args, false
	end

	for i = 2, math.min(#args, 4) do
		if typeof(args[i]) == "Vector3" then
			local vec = args[i]
			local toTarget = aimPos - origin
			if toTarget.Magnitude > 0.01 then
				if vec.Magnitude <= 1.5 or vec.Magnitude < toTarget.Magnitude * 0.25 then
					args[i] = toTarget.Unit * math.max(vec.Magnitude, toTarget.Magnitude)
				else
					args[i] = aimPos
				end
				changed = true
				break
			end
		end
	end

	return args, changed
end

-- =====================================================================
-- 強化された武器改造（Gun Mods + 強力 NoSpread）
-- =====================================================================
_V.GUN_ZERO_KEYS = {
	"ShootRecoil", "Recoil", "RecoilControl", "CameraRecoil", "GunRecoil", "VerticalRecoil", "HorizontalRecoil",
	"ShootSpread", "Spread", "MaxSpread", "MinSpread", "HipfireSpread", "AdsSpread", "BaseSpread",
	"ShootCooldown", "QuickShotCooldown", "Cooldown", "FireDelay", "ShotDelay", "ReloadTime", "EquipTime", "DrawTime"
}

_V.GUN_SPEED_KEYS = {
	"ProjectileSpeed", "BulletSpeed", "MuzzleVelocity", "Velocity"
}

_FN.applyGunModsToTable = function(tbl, depth)
	if type(tbl) ~= "table" or (depth or 0) > 3 or _V.patchedTables[tbl] then
		return false
	end

	local modified = false
	local spreadMult = (getgenv().GunNoSpread) and math.clamp(tonumber(getgenv().GunSpreadMultiplier) or 0, 0, 2) or 1
	local recoilMult = (getgenv().GunNoRecoil) and math.clamp(tonumber(getgenv().GunRecoilMultiplier) or 0, 0, 2) or 1

	for k, v in pairs(tbl) do
		local keyStr = tostring(k)
		if type(v) == "number" then
			if getgenv().GunNoRecoil and (string.find(keyStr, "Recoil") or string.find(keyStr, "recoil")) then
				tbl[k] = v * recoilMult
				modified = true
			elseif getgenv().GunNoSpread and (string.find(keyStr, "Spread") or string.find(keyStr, "spread")) then
				tbl[k] = v * spreadMult
				modified = true
			elseif getgenv().GunInstantCooldown and (string.find(keyStr, "Cooldown") or string.find(keyStr, "cooldown") or string.find(keyStr, "Delay")) then
				local rateMult = math.max(1, tonumber(getgenv().GunFireRateMultiplier) or 3)
				tbl[k] = v > 0 and math.max(v / rateMult, 0.005) or 0
				modified = true
			elseif getgenv().GunFastBullet and (string.find(keyStr, "Speed") or string.find(keyStr, "Velocity")) and v > 0 and v < 50000 then
				tbl[k] = tonumber(getgenv().GunBulletSpeed) or 99999999
				modified = true
			elseif getgenv().GunInfiniteAmmo and (string.find(keyStr, "Ammo") or string.find(keyStr, "Mag") or string.find(keyStr, "Clip")) then
				tbl[k] = math.max(v, 999)
				modified = true
			end
		elseif type(v) == "boolean" and getgenv().GunFullAuto then
			if string.find(keyStr, "Auto") or string.find(keyStr, "Automatic") then
				tbl[k] = true
				modified = true
			end
		elseif type(v) == "table" and (keyStr == "Info" or keyStr == "Stats" or keyStr == "Config" or keyStr == "Gun" or (depth or 0) < 2) then
			if _FN.applyGunModsToTable(v, (depth or 0) + 1) then
				modified = true
			end
		end
	end

	for _, zk in ipairs(_V.GUN_ZERO_KEYS) do
		if type(tbl[zk]) == "number" then
			if zk:find("Recoil") and getgenv().GunNoRecoil then
				tbl[zk] = tbl[zk] * recoilMult
				modified = true
			elseif zk:find("Spread") and getgenv().GunNoSpread then
				tbl[zk] = tbl[zk] * spreadMult
				modified = true
			elseif (zk:find("Cooldown") or zk:find("Delay") or zk:find("Reload")) and getgenv().GunInstantCooldown then
				local rateMult = math.max(1, tonumber(getgenv().GunFireRateMultiplier) or 3)
				tbl[zk] = tbl[zk] > 0 and math.max(tbl[zk] / rateMult, 0.005) or 0
				modified = true
			end
		end
	end

	for _, sk in ipairs(_V.GUN_SPEED_KEYS) do
		if type(tbl[sk]) == "number" and getgenv().GunFastBullet then
			tbl[sk] = tonumber(getgenv().GunBulletSpeed) or 99999999
			modified = true
		end
	end

	if modified then
		_V.patchedTables[tbl] = true
	end
	return modified
end

_FN.applyGunModsToTool = function(tool)
	if not tool or not tool:IsA("Tool") then
		return
	end
	local spreadVal = getgenv().GunNoSpread and (math.clamp(tonumber(getgenv().GunSpreadMultiplier) or 0, 0, 2)) or 1
	local recoilVal = getgenv().GunNoRecoil and (math.clamp(tonumber(getgenv().GunRecoilMultiplier) or 0, 0, 2)) or 1
	for _, attrName in ipairs({ "Recoil", "ShootRecoil", "Spread", "ShootSpread", "Cooldown", "ShootCooldown", "FireRate" }) do
		if tool:GetAttribute(attrName) ~= nil then
			pcall(function()
				if string.find(attrName, "Recoil") then
					tool:SetAttribute(attrName, recoilVal)
				elseif string.find(attrName, "Spread") then
					tool:SetAttribute(attrName, spreadVal)
				else
					tool:SetAttribute(attrName, 0)
				end
			end)
		end
	end
	for _, child in ipairs(tool:GetDescendants()) do
		if child:IsA("NumberValue") or child:IsA("IntValue") then
			local n = string.lower(child.Name)
			if string.find(n, "recoil") then
				pcall(function() child.Value = child.Value * recoilVal end)
			elseif string.find(n, "spread") then
				pcall(function() child.Value = child.Value * spreadVal end)
			elseif string.find(n, "cooldown") or string.find(n, "delay") then
				pcall(function() child.Value = 0 end)
			elseif getgenv().GunFastBullet and (string.find(n, "speed") or string.find(n, "velocity")) then
				pcall(function()
					child.Value = tonumber(getgenv().GunBulletSpeed) or 99999999
				end)
			elseif getgenv().GunInfiniteAmmo and (string.find(n, "ammo") or string.find(n, "mag") or string.find(n, "clip")) then
				pcall(function()
					child.Value = math.max(child.Value, 999)
				end)
			end
		elseif child:IsA("BoolValue") and getgenv().GunFullAuto then
			if string.find(string.lower(child.Name), "auto") then
				pcall(function()
					child.Value = true
				end)
			end
		end
	end
	_V.patchedTools[tool] = true
end

_FN.runGunModsSweep = function()
	local eqObj = _FN.getEquippedWeaponObject()
	if eqObj then
		_FN.applySpreadAndRecoilToWeaponObj(eqObj)
	end

	if not (getgenv().GunModEnabled or getgenv().MeleeFastEnabled) or not _V.isMatchActive() then
		return
	end

	local char = LocalPlayer.Character
	if char then
		for _, item in ipairs(char:GetChildren()) do
			if item:IsA("Tool") then
				_FN.applyGunModsToTool(item)
			end
		end
	end

	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") then
				_FN.applyGunModsToTool(item)
			end
		end
	end

	if type(getgc) == "function" then
		pcall(function()
			for _, obj in ipairs(getgc(true)) do
				if type(obj) == "table" then
					_FN.applyGunModsToTable(obj, 0)
				end
			end
		end)
	end
end

_V.lastGcSweepTime = 0
task.spawn(function()
	while true do
		task.wait(0.35)
		local eqObj = _FN.getEquippedWeaponObject()
		if eqObj then
			_FN.applySpreadAndRecoilToWeaponObj(eqObj)
		end
		if (getgenv().GunModEnabled or getgenv().MeleeFastEnabled) and _V.isMatchActive() then
			local now = os.clock()
			if now - _V.lastGcSweepTime >= 1.5 then
				_V.lastGcSweepTime = now
				_FN.runGunModsSweep()
			else
				local char = LocalPlayer.Character
				if char then
					for _, item in ipairs(char:GetChildren()) do
						if item:IsA("Tool") and not _V.patchedTools[item] then
							_FN.applyGunModsToTool(item)
						end
					end
				end
			end
		end
	end
end)

-- 0. ClientItem.Input フック
task.spawn(function()
	pcall(function()
		if getgenv()._ClientItemHooked or type(hookfunction) ~= "function" then
			return
		end

		local playerScripts = LocalPlayer:WaitForChild("PlayerScripts", 30)
		local modules = playerScripts and playerScripts:WaitForChild("Modules", 30)
		local clientReplicated = modules and modules:WaitForChild("ClientReplicatedClasses", 30)
		local clientFighter = clientReplicated and clientReplicated:WaitForChild("ClientFighter", 30)
		local clientItemModule = clientFighter and clientFighter:WaitForChild("ClientItem", 30)
		if not clientItemModule then
			return
		end

		local clientItem = require(clientItemModule)
		if type(clientItem) ~= "table" or type(clientItem.Input) ~= "function" then
			return
		end

		getgenv()._ClientItemHooked = true

		local oldInput
		oldInput = hookfunction(clientItem.Input, function(...)
			local args = { ... }

			if getgenv().GunModEnabled and _V.isMatchActive() then
				local patched1 = _FN.applyGunModsToTable(args[1], 0)
				local patched2 = _FN.applyGunModsToTable(args[2], 0)
				local patched3 = _FN.applyGunModsToTable(args[3], 0)
				if getgenv().SilentAimDebug then
					print("[GunMod] Input hooked | Patched:", patched1 or patched2 or patched3)
				end
			end

			return oldInput(table.unpack(args))
		end)
	end)
end)

-- 0.5. GunItem.StartShooting フック
getgenv().GunStartShootingMod = true

task.spawn(function()
	pcall(function()
		if getgenv()._GunStartShootingHooked or type(hookfunction) ~= "function" then
			return
		end

		local playerScripts = LocalPlayer:WaitForChild("PlayerScripts", 30)
		local modules = playerScripts and playerScripts:WaitForChild("Modules", 30)
		local clientReplicated = modules and modules:WaitForChild("ClientReplicatedClasses", 30)
		local clientFighter = clientReplicated and clientReplicated:WaitForChild("ClientFighter", 30)
		local clientItemFolder = clientFighter and clientFighter:WaitForChild("ClientItem", 30)
		local gunItemModule = clientItemFolder and clientItemFolder:FindFirstChild("GunItem")
		if not gunItemModule then
			return
		end

		local GunItem = require(gunItemModule)
		if type(GunItem) ~= "table" or type(GunItem.StartShooting) ~= "function" then
			return
		end

		getgenv()._GunStartShootingHooked = true

		local oldStartShooting
		oldStartShooting = hookfunction(GunItem.StartShooting, function(self, ...)
			local res = { oldStartShooting(self, ...) }
			if getgenv().GunModEnabled and getgenv().GunStartShootingMod and _V.isMatchActive() then
				if self and self.ClientFighter and self.ClientFighter.IsLocalPlayer then
					res[4] = true
				end
			end
			return table.unpack(res)
		end)
	end)
end)

-- =====================================================================
-- 置き換え用: test.txt 方式 Silent Aim & Aimbot
-- =====================================================================
local TARGET_UPDATE_INTERVAL = 1 / 30
local CFRAME_X_KEY = utf8.char(0)
local CFRAME_Y_KEY = utf8.char(1)
local CFRAME_Z_KEY = utf8.char(2)
local CFRAME_RX_KEY = utf8.char(3)
local CFRAME_RY_KEY = utf8.char(4)
local CFRAME_RZ_KEY = utf8.char(5)
local CAMERA_AIM_KEY = utf8.char(1)
local CAMERA_HIT_KEY = utf8.char(2)
local CAMERA_OFFSET_KEY = utf8.char(3)

local AimState = {
	TargetPart = nil,
	TargetModel = nil,
	TargetPlayer = nil,
	NextTargetUpdate = 0,
	NextGunHookCheck = 0,
	NextSilentItemUpdate = 0,
	ActiveItem = nil,
	OriginalTracerRaw = nil,
	InstalledTracer = nil,
	GunModule = nil,
	OriginalStartShooting = nil,
	InstalledStartShooting = nil,
	AimWasEnabled = false,
	Dummies = {},
}

getgenv().CameraAimbotSmoothness = getgenv().CameraAimbotSmoothness or 6

local function decodeCameraCFrame(value)
	if typeof(value) == "CFrame" then return value end
	if type(value) ~= "table" then return nil end
	local x, y, z = rawget(value, CFRAME_X_KEY), rawget(value, CFRAME_Y_KEY), rawget(value, CFRAME_Z_KEY)
	local rx, ry, rz = rawget(value, CFRAME_RX_KEY), rawget(value, CFRAME_RY_KEY), rawget(value, CFRAME_RZ_KEY)
	if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number"
		or type(rx) ~= "number" or type(ry) ~= "number" or type(rz) ~= "number" then
		return nil
	end
	return CFrame.new(x, y, z) * CFrame.fromOrientation(rx, ry, rz)
end

local function encodeCameraCFrame(value)
	local rx, ry, rz = value:ToOrientation()
	return {
		[CFRAME_X_KEY] = value.X,
		[CFRAME_Y_KEY] = value.Y,
		[CFRAME_Z_KEY] = value.Z,
		[CFRAME_RX_KEY] = rx,
		[CFRAME_RY_KEY] = ry,
		[CFRAME_RZ_KEY] = rz,
	}
end

-- ダミー（ShootingRangeEntities）登録
local function registerDummy(instance)
	local model = instance:IsA("Model") and instance or instance:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then
		AimState.Dummies[model] = true
	end
end

local function indexDummyFolder(folder)
	table.clear(AimState.Dummies)
	if not folder then return end
	registerDummy(folder)
	for _, inst in ipairs(folder:GetDescendants()) do
		registerDummy(inst)
	end
	folder.DescendantAdded:Connect(registerDummy)
	folder.DescendantRemoving:Connect(function(inst)
		local model = inst:IsA("Model") and inst or inst:FindFirstAncestorOfClass("Model")
		if model and (inst:IsA("Humanoid") or inst == model) then
			AimState.Dummies[model] = nil
		end
	end)
end

local shootingRangeFolder = Workspace:FindFirstChild("ShootingRangeEntities")
if shootingRangeFolder then indexDummyFolder(shootingRangeFolder) end
Workspace.ChildAdded:Connect(function(child)
	if child.Name == "ShootingRangeEntities" then
		indexDummyFolder(child)
	end
end)

local function isSameTeamRivals(player)
	if not player or player == LocalPlayer then
		return player == LocalPlayer
	end
	local myTeamId = LocalPlayer:GetAttribute("TeamID")
	local theirTeamId = player:GetAttribute("TeamID")
	if myTeamId ~= nil and theirTeamId ~= nil then
		return myTeamId == theirTeamId
	end
	return LocalPlayer.Team ~= nil and player.Team ~= nil and LocalPlayer.Team == player.Team
end

local function isSilentTargetPlayer(player)
	if not player or player == LocalPlayer then return false end
	if _FN.isCustomAllyPlayer(player) then return false end
	if _V.MATCH_CONFIG.TeamCheckEnabled and isSameTeamRivals(player) then
		return false
	end
	local myEnv = LocalPlayer:GetAttribute("EnvironmentID")
	local theirEnv = player:GetAttribute("EnvironmentID")
	return myEnv == nil or theirEnv == nil or theirEnv == myEnv
end

local aimPartNames = {
	Head = { "HitboxHead", "PhysicalHitboxHead", "HitboxHeadSmall", "Head", "HumanoidRootPart" },
	UpperTorso = { "HitboxBody", "HitboxBodySmall", "UpperTorso", "HumanoidRootPart" },
	HumanoidRootPart = { "HitboxBody", "HumanoidRootPart", "UpperTorso" },
	LowerTorso = { "HitboxBody", "HitboxBodySmall", "LowerTorso", "HumanoidRootPart" },
}
local randomAimParts = { "Head", "UpperTorso", "HumanoidRootPart", "LowerTorso" }

local function resolveAimPartByName(character, aimPart)
	local names = character and aimPartNames[aimPart]
	if not names then return nil end
	for _, name in ipairs(names) do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

local function resolveAimPart(character)
	local selected = getgenv().SilentAimEnabled and getgenv().SilentAimTargetPart or getgenv().AimbotTargetPart
	if selected == "Random" then
		selected = "HumanoidRootPart"
	end
	return resolveAimPartByName(character, selected or "Head")
end

local function resolveShotTarget()
	local selected = getgenv().SilentAimTargetPart or "Head"
	if selected ~= "Random" then
		return AimState.TargetPart
	end
	local first = math.random(1, #randomAimParts)
	for offset = 0, #randomAimParts - 1 do
		local idx = (first + offset - 1) % #randomAimParts + 1
		local part = resolveAimPartByName(AimState.TargetModel, randomAimParts[idx])
		if part then return part end
	end
	return AimState.TargetPart
end

local aimRayParams = RaycastParams.new()
aimRayParams.FilterType = Enum.RaycastFilterType.Exclude
aimRayParams.IgnoreWater = true

local function canSeeTarget(currentCamera, targetPart, targetModel)
	aimRayParams.FilterDescendantsInstances = { LocalPlayer.Character, currentCamera }
	local origin = currentCamera.CFrame.Position
	local result = Workspace:Raycast(origin, targetPart.Position - origin, aimRayParams)
	return result == nil or result.Instance == targetPart or result.Instance:IsDescendantOf(targetModel)
end

local function scoreTarget(currentCamera, center, radiusSquared, character)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return nil end
	local part = resolveAimPart(character)
	if not part then return nil end

	local point, onScreen = currentCamera:WorldToViewportPoint(part.Position)
	if not onScreen or point.Z <= 0 then return nil end

	local dx = point.X - center.X
	local dy = point.Y - center.Y
	local distSq = dx * dx + dy * dy
	if distSq > radiusSquared then return nil end

	if getgenv().AimbotWallCheck and not canSeeTarget(currentCamera, part, character) then
		return nil
	end
	return part, distSq
end

local function clearSilentTarget()
	AimState.TargetPart = nil
	AimState.TargetModel = nil
	AimState.TargetPlayer = nil
end

local function refreshSilentTarget(currentCamera, center)
	if not currentCamera then
		clearSilentTarget()
		return
	end

	local radius = tonumber(getgenv().AimbotFovRadius) or 150
	local bestDistSq = radius * radius
	local curModel = AimState.TargetModel
	local curPlayer = AimState.TargetPlayer
	local curEligible = (curPlayer ~= nil and isSilentTargetPlayer(curPlayer) and curPlayer.Character == curModel)
		or (curPlayer == nil and curModel ~= nil and AimState.Dummies[curModel] == true)

	if curEligible and curModel and curModel.Parent then
		local part = scoreTarget(currentCamera, center, bestDistSq, curModel)
		if part then
			AimState.TargetPart = part
			return
		end
	end

	clearSilentTarget()

	for _, player in ipairs(Players:GetPlayers()) do
		if isSilentTargetPlayer(player) then
			local part, distSq = scoreTarget(currentCamera, center, bestDistSq, player.Character)
			if part then
				bestDistSq = distSq
				AimState.TargetPart = part
				AimState.TargetModel = player.Character
				AimState.TargetPlayer = player
			end
		end
	end

	for dummy in pairs(AimState.Dummies) do
		if dummy.Parent then
			local part, distSq = scoreTarget(currentCamera, center, bestDistSq, dummy)
			if part then
				bestDistSq = distSq
				AimState.TargetPart = part
				AimState.TargetModel = dummy
				AimState.TargetPlayer = nil
			end
		else
			AimState.Dummies[dummy] = nil
		end
	end
end

local function targetIsValid()
	local part, model = AimState.TargetPart, AimState.TargetModel
	if typeof(part) ~= "Instance" or not part:IsA("BasePart") or not part.Parent
		or typeof(model) ~= "Instance" or not part:IsDescendantOf(model) then
		return false
	end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	return AimState.TargetPlayer == nil or isSilentTargetPlayer(AimState.TargetPlayer)
end

local function redirectCameraData(cameraData)
	if not targetIsValid() then return nil end
	local hitChance = math.clamp(tonumber(getgenv().SilentAimHitChance) or 100, 0, 100)
	if math.random(1, 100) > hitChance then return nil end

	local target = resolveShotTarget()
	if not target then return nil end

	local aimData = cameraData[CAMERA_AIM_KEY]
	local offsetData = cameraData[CAMERA_OFFSET_KEY]
	local aimCFrame = decodeCameraCFrame(aimData)
	if not aimCFrame then return nil end

	local origin = getgenv().SilentAimEnabled and (target.Position - Vector3.new(0, 2, 0)) or aimCFrame.Position
	local redirectedAim = CFrame.lookAt(origin, target.Position)
	cameraData[CAMERA_AIM_KEY] = type(aimData) == "table" and encodeCameraCFrame(redirectedAim) or redirectedAim
	cameraData[CAMERA_HIT_KEY] = target
	cameraData[CAMERA_OFFSET_KEY] = type(offsetData) == "table" and encodeCameraCFrame(CFrame.identity) or CFrame.identity
	return target
end

local function isCameraData(value)
	return type(value) == "table"
		and rawget(value, CFRAME_X_KEY) ~= nil
		and rawget(value, CAMERA_AIM_KEY) ~= nil
end

local function redirectLocalTracerData(tracerData, target)
	if typeof(target) ~= "Instance" or not target:IsA("BasePart") or not target.Parent or type(tracerData) ~= "table" then
		return
	end
	local raycastResults = tracerData.RaycastResults
	if type(raycastResults) ~= "table" then return end
	for _, result in pairs(raycastResults) do
		if type(result) == "table" and typeof(result.Position) == "Vector3" then
			result.Position = target.Position
			result.Instance = target
		end
	end
end

local function restoreSilentItem()
	local item = AimState.ActiveItem
	if type(item) == "table" and rawget(item, "_Tracers") == AimState.InstalledTracer then
		item._Tracers = AimState.OriginalTracerRaw
	end
	AimState.ActiveItem = nil
	AimState.OriginalTracerRaw = nil
	AimState.InstalledTracer = nil
end

local function restoreGunStartShooting()
	local mod = AimState.GunModule
	if type(mod) == "table" and rawget(mod, "StartShooting") == AimState.InstalledStartShooting then
		mod.StartShooting = AimState.OriginalStartShooting
	end
	AimState.GunModule = nil
	AimState.OriginalStartShooting = nil
	AimState.InstalledStartShooting = nil
end

local function packResults(...)
	return { n = select("#", ...), ... }
end

local function installGunStartShooting()
	local gm = GameRefs.GunModule
	if type(gm) ~= "table" or type(gm.StartShooting) ~= "function" then return false end
	if AimState.GunModule == gm and rawget(gm, "StartShooting") == AimState.InstalledStartShooting then
		return true
	end

	restoreGunStartShooting()
	local original = gm.StartShooting
	local function startShooting(item, ...)
		local results = packResults(original(item, ...))
		local cameraData = results[3]

		if getgenv().SilentAimEnabled and _V.isMatchActive()
			and type(item) == "table"
			and type(item.ClientFighter) == "table"
			and item.ClientFighter.IsLocalPlayer
			and isCameraData(cameraData) then
			pcall(redirectCameraData, cameraData)
		end
		return table.unpack(results, 1, results.n)
	end

	AimState.GunModule = gm
	AimState.OriginalStartShooting = original
	AimState.InstalledStartShooting = startShooting
	gm.StartShooting = startShooting
	return true
end

local function bindSilentItem(item)
	if type(item) == "table" and AimState.ActiveItem == item
		and (AimState.InstalledTracer == nil or rawget(item, "_Tracers") == AimState.InstalledTracer) then
		return
	end

	restoreSilentItem()
	if type(item) ~= "table" or type(item.Info) ~= "table" or item.Info.MaxAmmo == nil then
		return
	end

	local origTracerRaw = rawget(item, "_Tracers")
	local resolvedTracer = item._Tracers
	local tracerCallback
	if type(resolvedTracer) == "function" then
		tracerCallback = function(self, tracerData, ...)
			if getgenv().SilentAimEnabled and _V.isMatchActive() then
				local target = targetIsValid() and resolveShotTarget() or nil
				pcall(redirectLocalTracerData, tracerData, target)
			end
			return resolvedTracer(self, tracerData, ...)
		end
	end

	AimState.ActiveItem = item
	AimState.NextTargetUpdate = 0
	AimState.OriginalTracerRaw = origTracerRaw
	AimState.InstalledTracer = tracerCallback
	if tracerCallback then
		item._Tracers = tracerCallback
	end
end

local function updateCameraAimbotTest(currentCamera, deltaTime)
	if not getgenv().AimbotEnabled or not _V.isMatchActive() or not currentCamera or not targetIsValid() then
		return
	end
	local cc = GameRefs.CameraController
	if type(cc) ~= "table" or type(cc.MimicRotation) ~= "function" then
		return
	end
	local targetPart = AimState.TargetPart
	local camPos = currentCamera.CFrame.Position
	if (targetPart.Position - camPos).Magnitude <= 0.001 then
		return
	end
	local targetRot = CFrame.lookAt(camPos, targetPart.Position).Rotation
	local smoothness = math.max(tonumber(getgenv().CameraAimbotSmoothness) or 6, 1)
	local alpha = smoothness <= 1
		and 1
		or 1 - math.exp(-30 * math.clamp(deltaTime or 0, 0, 0.1) / smoothness)
	local smoothedRot = currentCamera.CFrame.Rotation:Lerp(targetRot, alpha)
	pcall(cc.MimicRotation, cc, smoothedRot)
end

-- 既存 _FN.getSilentAimPosition 互換（他機能からの参照用）
_FN.getSilentAimPosition = function()
	if _V.isMatchActive() and getgenv().VoidSpamEnabled and getgenv().VoidSpamBulletAssist ~= false then
		local vsPos = _FN.getVoidSpamAimPosition()
		if vsPos then
			return vsPos
		end
	end
	if not getgenv().SilentAimEnabled or not _V.isMatchActive() then return nil end
	return (targetIsValid() and resolveShotTarget() and resolveShotTarget().Position) or nil
end

-- 既存 _FN.getAimbotTarget 互換
_FN.getAimbotTarget = function()
	return targetIsValid() and AimState.TargetPart or nil
end

-- メインループ（RenderStepped）に接続
RunService.RenderStepped:Connect(function(deltaTime)
	if getgenv().CheatPausedByKey or not _V.isMatchActive() then
		if AimState.AimWasEnabled then
			clearSilentTarget()
			restoreSilentItem()
			restoreGunStartShooting()
			AimState.AimWasEnabled = false
		end
		return
	end

	local silentOn = getgenv().SilentAimEnabled == true
	local aimbotOn = getgenv().AimbotEnabled == true
	if not silentOn and not aimbotOn then
		if AimState.AimWasEnabled then
			clearSilentTarget()
			restoreSilentItem()
			restoreGunStartShooting()
			AimState.AimWasEnabled = false
		end
		return
	end

	AimState.AimWasEnabled = true
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local center = cam.ViewportSize * 0.5
	local now = os.clock()

	if silentOn then
		if now >= AimState.NextGunHookCheck then
			AimState.NextGunHookCheck = now + 1
			_FN.refreshGameControllers()
			installGunStartShooting()
		end
		if now >= AimState.NextSilentItemUpdate then
			AimState.NextSilentItemUpdate = now + 0.1
			bindSilentItem(_FN.getEquippedWeaponObject())
		end
	else
		if AimState.ActiveItem or AimState.GunModule then
			restoreSilentItem()
			restoreGunStartShooting()
		end
	end

	if now >= AimState.NextTargetUpdate then
		AimState.NextTargetUpdate = now + TARGET_UPDATE_INTERVAL
		refreshSilentTarget(cam, center)
	end

	if aimbotOn then
		updateCameraAimbotTest(cam, deltaTime)
	end
end)

-- FOV サークル描画
_V.fovCircle = nil
if type(Drawing) == "table" and type(Drawing.new) == "function" then
	pcall(function()
		_V.fovCircle = Drawing.new("Circle")
		_V.fovCircle.Thickness = 1.5
		_V.fovCircle.NumSides = 64
		_V.fovCircle.Radius = tonumber(getgenv().AimbotFovRadius) or 140
		_V.fovCircle.Color = _V.THEME.Accent
		_V.fovCircle.Transparency = 0.85
		_V.fovCircle.Filled = false
		_V.fovCircle.Visible = false
	end)
end

_FN.updateFovCircle = function()
	if not _V.fovCircle then
		return
	end
	local camera = Workspace.CurrentCamera
	if not camera or not getgenv().FovCircleEnabled or not _V.isMatchActive() then
		_V.fovCircle.Visible = false
		return
	end
	_V.fovCircle.Radius = tonumber(getgenv().AimbotFovRadius) or 140
	_V.fovCircle.Position = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)
	_V.fovCircle.Visible = true
end

-- 敵発砲検出＆一時復帰
_FN.triggerEnemyShotDodge = function(sourceDesc)
	if not getgenv().EnemyShotReturnEnabled or not _V.isMatchActive() then
		return
	end
	local _, myHrp, _, myHum = getCharacterParts(LocalPlayer)
	if not myHrp or not myHum or myHum.Health <= 0 then
		return
	end

	local now = os.clock()
	local dur = math.max(0.05, tonumber(getgenv().EnemyShotReturnDuration) or 0.45)

	if not ST.dodgeRestoreActive or not ST.dodgeSavedCFrame then
		ST.dodgeSavedCFrame = myHrp.CFrame
	end
	ST.dodgeRestoreActive = true
	ST.enemyShotDetectedUntil = now + dur

	if getgenv().SilentAimDebug and (now - ST.lastEnemyShotAlert > 0.25) then
		ST.lastEnemyShotAlert = now
		print("[Dodge] Enemy shot detected (" .. tostring(sourceDesc) .. ") -> Returning for " .. tostring(dur) .. "s")
	end
end

Workspace.DescendantAdded:Connect(function(desc)
	if not getgenv().EnemyShotReturnEnabled or not _V.isMatchActive() then
		return
	end
	if not (desc:IsA("BasePart") or desc:IsA("Beam") or desc:IsA("Trail") or desc:IsA("ParticleEmitter")) then
		return
	end

	local nameLower = string.lower(desc.Name)
	local isBulletLike = string.find(nameLower, "bullet")
		or string.find(nameLower, "tracer")
		or string.find(nameLower, "beam")
		or string.find(nameLower, "projectile")
		or string.find(nameLower, "bolt")
		or string.find(nameLower, "shell")
		or string.find(nameLower, "muzzle")

	local partPos = nil
	if desc:IsA("BasePart") then
		partPos = desc.Position
	elseif desc.Parent and desc.Parent:IsA("BasePart") then
		partPos = desc.Parent.Position
	end

	if not partPos then
		return
	end

	for _, entity in ipairs(_FN.getCandidateEntities()) do
		if _FN.isValidTargetModel(entity) then
			local _, eHrp, eHead = getCharacterPartsFromModel(entity)
			local refPos = (eHead and eHead.Position) or (eHrp and eHrp.Position)
			if refPos and (partPos - refPos).Magnitude <= _V.MATCH_CONFIG.EnemyShotDetectRadius then
				if isBulletLike or (desc:IsA("BasePart") and desc.Anchored == false and desc.AssemblyLinearVelocity.Magnitude > 45) then
					_FN.triggerEnemyShotDodge(desc.Name)
					break
				end
			end
		end
	end
end)

_FN.updateEnemyShotReturn = function()
	if not getgenv().EnemyShotReturnEnabled or not _V.isMatchActive() then
		ST.dodgeRestoreActive = false
		ST.dodgeSavedCFrame = nil
		return
	end

	local _, myHrp, _, myHum = getCharacterParts(LocalPlayer)
	if not myHrp or not myHum or myHum.Health <= 0 then
		ST.dodgeRestoreActive = false
		ST.dodgeSavedCFrame = nil
		return
	end

	local now = os.clock()
	if ST.dodgeRestoreActive and ST.dodgeSavedCFrame then
		if now <= ST.enemyShotDetectedUntil then
			myHrp.CFrame = ST.dodgeSavedCFrame
		else
			ST.dodgeRestoreActive = false
			ST.dodgeSavedCFrame = nil
		end
	end
end

_FN.updateAntiBackstab = function()
	if not getgenv().AntiBackstabEnabled or not _V.isMatchActive() then
		return
	end

	local myChar, myHrp, _, myHum = getCharacterParts(LocalPlayer)
	if not myChar or not myHrp or not myHum or myHum.Health <= 0 then
		return
	end

	local range = math.max(4, tonumber(getgenv().AntiBackstabRange) or 12)
	local cd = math.max(0.05, tonumber(getgenv().AntiBackstabCooldown) or 0.22)
	local myPos = myHrp.Position
	local myLook = myHrp.CFrame.LookVector

	local threatHrp = nil
	local closestDist = range

	for _, entity in ipairs(_FN.getCandidateEntities()) do
		if _FN.isValidTargetModel(entity) then
			local _, eHrp = getCharacterPartsFromModel(entity)
			if eHrp then
				local toEnemy = eHrp.Position - myPos
				local dist = toEnemy.Magnitude
				if dist > 0.1 and dist <= closestDist then
					local dir = toEnemy.Unit
					local isBehind = myLook:Dot(dir) < 0.25
					local hasKnife = _FN.isEnemyHoldingKnife(entity)
					if isBehind or (hasKnife and dist <= range * 0.85) then
						closestDist = dist
						threatHrp = eHrp
					end
				end
			end
		end
	end

	if threatHrp then
		local aimPos = Vector3.new(threatHrp.Position.X, myPos.Y, threatHrp.Position.Z)
		myHrp.CFrame = CFrame.lookAt(myPos, aimPos)

		local now = os.clock()
		if now - ST.lastAntiBackstabTime >= cd then
			ST.lastAntiBackstabTime = now
			local awayDir = (myPos - threatHrp.Position)
			awayDir = Vector3.new(awayDir.X, 0, awayDir.Z)
			if awayDir.Magnitude < 0.05 then
				awayDir = -myLook
			else
				awayDir = awayDir.Unit
			end

			local dodgeVec = awayDir * 8 + Vector3.new(0, 5.5, 0)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { myChar }
			params.IgnoreWater = true

			local hit = Workspace:Raycast(myPos, dodgeVec, params)
			local targetPos = hit and (myPos + dodgeVec.Unit * math.max(1.5, (hit.Position - myPos).Magnitude - 2)) or (myPos + dodgeVec)
			if not _FN.isPositionNearHazard(targetPos, 6.5) then
				myHrp.CFrame = CFrame.lookAt(targetPos, threatHrp.Position)
			end
		end
	end
end

_FN.isCursorOverHubUi = function()
	local gui = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
	local hubGui = nil
	if type(gethui) == "function" then
		pcall(function()
			local g = gethui()
			if g then hubGui = g:FindFirstChild("LinoriaStyleHubGui") end
		end)
	end
	if not hubGui then
		pcall(function() hubGui = CoreGui:FindFirstChild("LinoriaStyleHubGui") end)
	end
	if not hubGui and gui then
		hubGui = gui:FindFirstChild("LinoriaStyleHubGui")
	end
	if hubGui and hubGui:IsA("ScreenGui") and hubGui.Enabled then
		local mainWin = hubGui:FindFirstChild("MainWindow")
		if mainWin and mainWin:IsA("Frame") and mainWin.Visible then
			local mPos = UserInputService:GetMouseLocation()
			local topLeft = mainWin.AbsolutePosition
			local size = mainWin.AbsoluteSize
			if mPos.X >= topLeft.X and mPos.X <= topLeft.X + size.X and mPos.Y >= topLeft.Y and mPos.Y <= topLeft.Y + size.Y then
				return true
			end
		end
	end
	return false
end

_FN.fireEquippedToolSignal = function()
	local char = LocalPlayer.Character
	if not char then
		return false
	end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Tool") then
			pcall(function()
				if type(child.Activate) == "function" then
					child:Activate()
				end
			end)
			for _, desc in ipairs(child:GetDescendants()) do
				if desc:IsA("RemoteEvent") then
					local n = string.lower(desc.Name)
					if string.find(n, "fire") or string.find(n, "shoot") or string.find(n, "attack") or string.find(n, "hit") or string.find(n, "cast") or string.find(n, "trigger") or string.find(n, "input") then
						pcall(function()
							desc:FireServer()
						end)
					end
				elseif desc:IsA("BindableEvent") then
					local n = string.lower(desc.Name)
					if string.find(n, "fire") or string.find(n, "shoot") or string.find(n, "attack") or string.find(n, "trigger") or string.find(n, "activate") then
						pcall(function()
							desc:Fire()
						end)
					end
				end
			end
			return true
		end
	end
	return false
end

_FN.triggerPrimaryFire = function()
	if _FN.isCursorOverHubUi() then
		return
	end

	local firedTool = _FN.fireEquippedToolSignal()

	if type(VirtualInputManager) ~= "userdata" and type(VirtualInputManager) ~= "table" then
		pcall(function()
			VirtualInputManager = game:GetService("VirtualInputManager")
		end)
	end
	if VirtualInputManager and type(VirtualInputManager.SendMouseButtonEvent) == "function" then
		local cam = Workspace.CurrentCamera
		local cx = cam and (cam.ViewportSize.X * 0.5) or 500
		local cy = cam and (cam.ViewportSize.Y * 0.5) or 300
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
			task.delay(0.02, function()
				pcall(function()
					VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
				end)
			end)
		end)
		return
	end

	if firedTool then
		return
	end

	if type(mouse1click) == "function" then
		pcall(mouse1click)
	end
end

_FN.canSilentHitTarget = function()
	local camera = Workspace.CurrentCamera
	local _, myHrp, _, myHum = getCharacterParts(LocalPlayer)
	if not camera or not myHrp or not myHum or myHum.Health <= 0 then
		return false
	end

	local closest = _FN.getClosestScreenTarget()
	if not closest then
		return false
	end

	if getgenv().AntiDeflectEnabled and _FN.isEnemyDeflecting(closest) then
		return false
	end

	local aimPart = _FN.resolveSpecificAimPart(closest, getgenv().SilentAimTargetPart)
	if not aimPart then
		return false
	end

	local _, onScreen = camera:WorldToViewportPoint(aimPart.Position)
	if not onScreen then
		return false
	end

	if getgenv().SilentHitWallCheck and not _FN.hasClearPathToPart(aimPart, closest) then
		return false
	end

	return true
end

_FN.updateSilentHitAutoShoot = function()
	if not getgenv().SilentHitAutoShoot or not _V.isMatchActive() then
		return
	end
	local delaySec = math.max(0.02, tonumber(getgenv().SilentHitDelay) or 0.08)
	local now = os.clock()
	if now - ST.lastSilentHitShotTime < delaySec then
		return
	end
	if _FN.canSilentHitTarget() then
		ST.lastSilentHitShotTime = now
		_FN.triggerPrimaryFire()
	end
end

_FN.hasTargetUnderCrosshair = function()
	local camera = Workspace.CurrentCamera
	local myChar = LocalPlayer.Character
	if not camera or not myChar then
		return false
	end

	local center = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)
	for _, entity in ipairs(_FN.getCandidateEntities()) do
		if _FN.isValidTargetModel(entity) then
			if getgenv().AntiDeflectEnabled and _FN.isEnemyDeflecting(entity) then
				continue
			end
			local part = _FN.resolveSpecificAimPart(entity, getgenv().AimbotTargetPart)
			if part then
				local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
				if onScreen then
					local dist2D = (center - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
					if dist2D <= 95 then
						return true
					end
				end
			end
		end
	end
	return false
end

_FN.updateAutoShoot = function()
	if not getgenv().AutoShootEnabled or not _V.isMatchActive() then
		return
	end
	local delaySec = math.max(0.02, tonumber(getgenv().AutoShootDelay) or 0.08)
	local now = os.clock()
	if now - ST.lastAutoShotTime < delaySec then
		return
	end
	if _FN.hasTargetUnderCrosshair() then
		ST.lastAutoShotTime = now
		_FN.triggerPrimaryFire()
	end
end

_FN.applyBodyAngle = function()
	if not getgenv().BodyAngleEnabled or not _V.isMatchActive() then
		return
	end
	local char, hrp, _, humanoid = getCharacterParts(LocalPlayer)
	if not char or not hrp or not humanoid or humanoid.Health <= 0 then
		return
	end

	local deg = tonumber(getgenv().BodyTiltDeg) or 0
	local rad = math.rad(deg)
	local pos = hrp.Position
	local _, yRot, _ = hrp.CFrame:ToEulerAnglesYXZ()
	hrp.CFrame = CFrame.new(pos) * CFrame.Angles(0, yRot, rad)
end

_FN.applyMovementOverrides = function()
	local _, _, _, humanoid = getCharacterParts(LocalPlayer)
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	if getgenv().WalkSpeedOverrideEnabled then
		humanoid.WalkSpeed = tonumber(getgenv().WalkSpeedValue) or 16
	end
	if getgenv().JumpPowerOverrideEnabled then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = tonumber(getgenv().JumpPowerValue) or 50
	end
end

_FN.normalizeAssetId = function(raw)
	local digits = string.match(tostring(raw or ""), "%d+")
	if not digits or digits == "" then
		return nil
	end
	return "rbxassetid://" .. digits
end

_FN.stopEmote = function()
	if ST.currentEmoteTrack then
		pcall(function()
			ST.currentEmoteTrack:Stop(0.1)
			ST.currentEmoteTrack:Destroy()
		end)
		ST.currentEmoteTrack = nil
	end
	ST.currentEmoteId = ""
end

_FN.updateLoopEmote = function()
	if not getgenv().LoopEmoteEnabled then
		if ST.currentEmoteTrack then
			_FN.stopEmote()
		end
		return
	end

	local formattedId = _FN.normalizeAssetId(getgenv().EmoteAssetId)
	if not formattedId then
		_FN.stopEmote()
		return
	end

	local _, _, _, humanoid = getCharacterParts(LocalPlayer)
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	if not ST.currentEmoteTrack or ST.currentEmoteId ~= formattedId or not ST.currentEmoteTrack.Parent then
		_FN.stopEmote()
		local anim = Instance.new("Animation")
		anim.AnimationId = formattedId

		local ok, track = pcall(function()
			return animator:LoadAnimation(anim)
		end)
		anim:Destroy()

		if ok and track then
			track.Priority = Enum.AnimationPriority.Action4
			track.Looped = true
			track:Play(0.1)
			ST.currentEmoteTrack = track
			ST.currentEmoteId = formattedId
		end
	elseif not ST.currentEmoteTrack.IsPlaying then
		ST.currentEmoteTrack.Looped = true
		ST.currentEmoteTrack:Play(0.05)
	end
end

_FN.hasLineOfSight = function(targetHead, targetChar)
	if not getgenv().AimbotWallCheck then
		return true
	end
	return _FN.hasClearPathToPart(targetHead, targetChar)
end

-- =====================================================================
-- 拡張 ESP（Name / HP / Distance / Weapon / Status / Highlight / Tracers）
-- =====================================================================
_FN.getPlayerEquippedWeaponLabel = function(player)
	local fc = GameRefs.FighterController
	if type(fc) == "table" and type(fc.GetFighter) == "function" then
		local ok, fighter = pcall(fc.GetFighter, fc, player)
		local item = ok and type(fighter) == "table" and fighter.EquippedItem
		if type(item) == "table" and type(item.Name) == "string" and item.Name ~= "" then
			return item.Name
		end
	end
	local char = player and player.Character
	if char then
		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("Tool") then
				return ch.Name
			end
		end
	end
	return nil
end

_FN.ensurePlayerInfoEsp = function(player)
	local char = player and player.Character
	local _, myHrp = getCharacterParts(LocalPlayer)
	local _, tHrp, tHead, tHum = getCharacterPartsFromModel(char)
	local anchor = tHead or tHrp
	if not char or not anchor then
		return
	end

	local maxDist = tonumber(getgenv().ESPMaxDistance) or 1500
	local distVal = (myHrp and tHrp) and (myHrp.Position - tHrp.Position).Magnitude or 0
	if distVal > maxDist then
		local existingBb = char:FindFirstChild(_V.ESP_BILLBOARD_TAG)
		if existingBb then existingBb:Destroy() end
		return
	end

	local bb = char:FindFirstChild(_V.ESP_BILLBOARD_TAG)
	if not bb then
		bb = Instance.new("BillboardGui")
		bb.Name = _V.ESP_BILLBOARD_TAG
		bb.Adornee = anchor
		bb.AlwaysOnTop = true
		bb.Size = UDim2.fromOffset(220, 44)
		bb.StudsOffset = Vector3.new(0, 2.6, 0)
		bb.Parent = char

		local lbl = Instance.new("TextLabel")
		lbl.Name = "InfoLabel"
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextStrokeTransparency = 0.25
		lbl.Font = _V.UI_FONT_BOLD
		lbl.TextSize = tonumber(getgenv().ESPTextSize) or 12
		lbl.Parent = bb
	end

	local lbl = bb:FindFirstChild("InfoLabel")
	if lbl and lbl:IsA("TextLabel") then
		lbl.TextSize = tonumber(getgenv().ESPTextSize) or 12
		local parts = {}
		if getgenv().ESPShowName ~= false then
			table.insert(parts, tostring(player.DisplayName or player.Name))
		end
		if getgenv().ESPShowHealth ~= false and tHum then
			table.insert(parts, string.format("HP:%d", math.floor(tHum.Health)))
		end
		if getgenv().ESPShowDistance ~= false and myHrp and tHrp then
			table.insert(parts, string.format("%dm", math.floor(distVal)))
		end
		if getgenv().ESPShowWeapon ~= false then
			local wep = _FN.getPlayerEquippedWeaponLabel(player)
			if wep then
				table.insert(parts, "[" .. wep .. "]")
			end
		end

		local statusTag = ""
		if _FN.isEnemyDeflecting(char) then
			statusTag = " [DEFLECT!]"
			lbl.TextColor3 = Color3.fromRGB(255, 210, 70)
		elseif _FN.isEnemyUsingAutoFarm(char) then
			statusTag = " [FARMER]"
			lbl.TextColor3 = Color3.fromRGB(255, 95, 95)
		elseif _FN.isEnemyHoldingKnife(char) then
			statusTag = " [KNIFE]"
			lbl.TextColor3 = Color3.fromRGB(255, 140, 60)
		elseif tostring(getgenv().ESPColorMode) == "Visibility" then
			local vis = _FN.hasClearPathToPart(anchor, char)
			lbl.TextColor3 = vis and Color3.fromRGB(80, 255, 120) or Color3.fromRGB(255, 80, 80)
		else
			lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		end

		lbl.Text = table.concat(parts, " | ") .. statusTag
	end
end

_FN.applyHighlight = function(player)
	local char = player and player.Character
	if not char then
		return
	end

	local hl = char:FindFirstChild(_V.ESP_TAG)
	if not hl then
		hl = Instance.new("Highlight")
		hl.Name = _V.ESP_TAG
		hl.Adornee = char
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillTransparency = 0.5
		hl.OutlineTransparency = 0
		hl.Parent = char
	end

	if _FN.isEnemyDeflecting(char) then
		hl.FillColor = Color3.fromRGB(255, 200, 40)
		hl.OutlineColor = Color3.fromRGB(255, 240, 120)
	elseif _FN.isEnemyUsingAutoFarm(char) then
		hl.FillColor = Color3.fromRGB(255, 45, 45)
		hl.OutlineColor = Color3.fromRGB(255, 160, 160)
	elseif tostring(getgenv().ESPColorMode) == "Visibility" then
		local _, tHrp, tHead = getCharacterPartsFromModel(char)
		local vis = _FN.hasClearPathToPart(tHead or tHrp, char)
		hl.FillColor = vis and Color3.fromRGB(0, 255, 90) or Color3.fromRGB(255, 55, 55)
		hl.OutlineColor = vis and Color3.fromRGB(140, 255, 180) or Color3.fromRGB(255, 140, 140)
	else
		hl.FillColor = Color3.fromRGB(255, 55, 145)
		hl.OutlineColor = _V.THEME.Accent
	end

	if getgenv().ESPInfoEnabled then
		_FN.ensurePlayerInfoEsp(player)
	else
		local existingBb = char:FindFirstChild(_V.ESP_BILLBOARD_TAG)
		if existingBb then
			existingBb:Destroy()
		end
	end
end

_V.clearHighlights = function()
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if char then
			local existing = char:FindFirstChild(_V.ESP_TAG)
			if existing then
				existing:Destroy()
			end
			local existingBb = char:FindFirstChild(_V.ESP_BILLBOARD_TAG)
			if existingBb then
				existingBb:Destroy()
			end
		end
	end
end

_FN.updateESP = function()
	if not getgenv().ESPEnabled or not _V.isMatchActive() then
		_V.clearHighlights()
		return
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if _FN.isEnemy(plr) and plr.Character then
			_FN.applyHighlight(plr)
		elseif plr.Character then
			local existing = plr.Character:FindFirstChild(_V.ESP_TAG)
			if existing then
				existing:Destroy()
			end
			local existingBb = plr.Character:FindFirstChild(_V.ESP_BILLBOARD_TAG)
			if existingBb then
				existingBb:Destroy()
			end
		end
	end
end

Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function()
		if getgenv().ESPEnabled and _V.isMatchActive() and _FN.isEnemy(plr) then
			task.wait(0.1)
			_FN.applyHighlight(plr)
		end
	end)
end)

_V.lastVoidSpamMoveTick = 0
_V.lastVoidSpamFireTick = 0
_V.voidSpamTargetPlr = nil

_FN.getVoidSpamTarget = function()
	if type(_FN.getSmartAutoFarmTarget) == "function" then
		local t = _FN.getSmartAutoFarmTarget()
		if t then return t end
	end
	if type(_FN.getNearestEnemyPlayer) == "function" then
		return _FN.getNearestEnemyPlayer()
	end
	return nil
end

_FN.getVoidSpamAimPosition = function()
	if not getgenv().VoidSpamEnabled or not _V.isMatchActive() then
		return nil
	end
	local plr = _V.voidSpamTargetPlr
	if not plr or not plr.Character then
		plr = _FN.getVoidSpamTarget()
		_V.voidSpamTargetPlr = plr
	end
	if not plr or not plr.Character then
		return nil
	end
	local _, tHrp, tHead, tHum = getCharacterParts(plr)
	if not tHrp or not tHum or tHum.Health <= 0 then
		return nil
	end
	local aimPart = tHead or tHrp
	if type(_FN.resolveSpecificAimPart) == "function" then
		local resolved = _FN.resolveSpecificAimPart(plr.Character, getgenv().SilentAimTargetPart or "Head")
		if resolved and resolved:IsA("BasePart") then
			aimPart = resolved
		end
	end
	if type(_FN.getPredictedAimPos) == "function" then
		return _FN.getPredictedAimPos(plr.Character, tHrp, aimPart)
	end
	return aimPart.Position
end

_FN.updateVoidSpam = function()
	if not getgenv().VoidSpamEnabled or not _V.isMatchActive() then
		_V.voidSpamTargetPlr = nil
		return
	end
	if getgenv().LobbySafeGuardEnabled ~= false and _FN.isInSpawnGracePeriod() then
		return
	end

	local _, myHrp, _, myHum = getCharacterParts(LocalPlayer)
	if not myHrp or not myHum or myHum.Health <= 0 then
		return
	end

	local targetPlr = _FN.getVoidSpamTarget()
	_V.voidSpamTargetPlr = targetPlr
	if not targetPlr or not targetPlr.Character then
		return
	end

	local _, tHrp, tHead, tHum = getCharacterParts(targetPlr)
	if not tHrp or not tHum or tHum.Health <= 0 then
		return
	end

	local now = os.clock()
	local baseMoveDelay = math.max(0.01, tonumber(getgenv().VoidSpamMoveDelay) or 0.04)
	local actualMoveDelay = baseMoveDelay
	if getgenv().VoidSpamRandomDelay then
		actualMoveDelay = math.max(0.01, baseMoveDelay * (0.5 + math.random() * 1.1))
	end

	if now - _V.lastVoidSpamMoveTick >= actualMoveDelay then
		_V.lastVoidSpamMoveTick = now

		local belowDist = math.max(2, tonumber(getgenv().VoidSpamHideBelow) or 14)
		local horizOff = tonumber(getgenv().VoidSpamHideOffset) or 6
		local ang = os.clock() * 4.5
		local desiredY = tHrp.Position.Y - belowDist

		-- 床下（Y <= -35 付近）に潜り込みすぎて奈落死・床遮蔽で弾が通らなくなるのを防止
		if getgenv().VoidSpamSafeFloorGuard ~= false and desiredY < -35 then
			desiredY = math.max(-35, tHrp.Position.Y - math.min(belowDist, 10))
		end

		local hidePos = Vector3.new(
			tHrp.Position.X + math.cos(ang) * horizOff,
			desiredY,
			tHrp.Position.Z + math.sin(ang) * horizOff
		)

		local aimPos = _FN.getVoidSpamAimPosition() or ((tHead and tHead.Position) or tHrp.Position)
		pcall(function()
			myHrp.AssemblyLinearVelocity = Vector3.zero
			myHrp.CFrame = CFrame.lookAt(hidePos, aimPos)
		end)
	end

	if getgenv().VoidSpamAutoFire then
		local fireDelay = math.max(0.02, tonumber(getgenv().VoidSpamFireDelay) or 0.06)
		if now - _V.lastVoidSpamFireTick >= fireDelay then
			_V.lastVoidSpamFireTick = now
			if type(_FN.tryAutoFarmFire) == "function" then
				pcall(_FN.tryAutoFarmFire, targetPlr.Character)
			elseif type(_FN.triggerPrimaryFire) == "function" then
				pcall(_FN.triggerPrimaryFire)
			end
		end
	end
end

_FN.getNearestEnemyPlayer = function()
	local _, myHrp = getCharacterParts(LocalPlayer)
	if not myHrp then
		return nil
	end

	local bestPlayer = nil
	local bestDist = math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if _FN.isEnemy(plr) and _FN.isAlive(plr) then
			local _, targetHrp = getCharacterParts(plr)
			if targetHrp and targetHrp.Position.Y > -25 then
				local dist = (myHrp.Position - targetHrp.Position).Magnitude
				if dist < bestDist then
					bestDist = dist
					bestPlayer = plr
				end
			end
		end
	end

	return bestPlayer
end

_FN.generateRandomOffset = function()
	local maxR = math.max(_V.MATCH_CONFIG.AutoFarmMinRadius + 0.5, tonumber(getgenv().AutoFarmMaxRadius) or _V.MATCH_CONFIG.AutoFarmMaxRadius)
	local minR = math.min(_V.MATCH_CONFIG.AutoFarmMinRadius, maxR - 0.5)
	local radius = minR + math.random() * (maxR - minR)
	local angle = math.random() * math.pi * 2
	local yOffset = _V.MATCH_CONFIG.AutoFarmMinYOffset + math.random() * (_V.MATCH_CONFIG.AutoFarmMaxYOffset - _V.MATCH_CONFIG.AutoFarmMinYOffset)

	return Vector3.new(
		math.cos(angle) * radius,
		yOffset,
		math.sin(angle) * radius
	)
end

_FN.isEnemyCombatActive = function(model)
	if not model then
		return false
	end
	if _FN.isEnemyUsingAutoFarm(model) or _FN.isEnemyDeflecting(model) or _FN.isEnemyHoldingKnife(model) then
		return true
	end
	local _, _, _, hum = getCharacterPartsFromModel(model)
	if hum and (hum.MoveDirection.Magnitude > 0.1 or hum.Jump) then
		return true
	end
	return false
end

_FN.getSafeNearPosition = function(targetChar, targetHrp, randomOffset)
	local origin = targetHrp.Position
	local desiredPos = origin + randomOffset
	local delta = desiredPos - origin

	if delta.Magnitude <= 0.01 then
		return origin + Vector3.new(0, 3.5, 0)
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { LocalPlayer.Character, targetChar }
	params.IgnoreWater = true

	local wallHit = Workspace:Raycast(origin, delta, params)
	local safePos = desiredPos
	if wallHit then
		local hitDist = (wallHit.Position - origin).Magnitude
		local clampedDist = math.max(1.5, hitDist - _V.MATCH_CONFIG.WallPadding)
		safePos = origin + delta.Unit * clampedDist
	end

	local floorOrigin = safePos + Vector3.new(0, 3.5, 0)
	local floorHit = Workspace:Raycast(floorOrigin, Vector3.new(0, -10, 0), params)
	if floorHit then
		if _FN.isHazardInstance(floorHit.Instance) then
			safePos = Vector3.new(origin.X, math.max(origin.Y + 4.0, safePos.Y + 4.0), origin.Z)
		else
			local minStandY = floorHit.Position.Y + 3.2
			if safePos.Y < minStandY then
				safePos = Vector3.new(safePos.X, minStandY, safePos.Z)
			end
		end
	else
		if safePos.Y < origin.Y + 1.5 then
			safePos = Vector3.new(safePos.X, origin.Y + 3.5, safePos.Z)
		end
	end

	if _FN.isPositionNearHazard(safePos, 7.5) then
		local fallback = _V.lastKnownSafeFloorPos or (origin + Vector3.new(0, 5.5, 0))
		safePos = Vector3.new(fallback.X, math.max(fallback.Y + 2.0, origin.Y + 2.5), fallback.Z)
	end

	return safePos
end

_FN.findSafeFarmPosition = function(targetChar, targetHrp, preferredOffset)
	local baseOffset = preferredOffset or Vector3.new(0, 3.5, -6)
	return _FN.getSafeNearPosition(targetChar, targetHrp, baseOffset)
end

_FN.getUnderBackPosition = function(targetChar, targetHrp)
	local backDist = math.max(0.5, tonumber(getgenv().UnderBackBackOffset) or _V.MATCH_CONFIG.UnderBackBackOffset)
	local downDist = math.max(0.5, tonumber(getgenv().UnderBackYOffset) or _V.MATCH_CONFIG.UnderBackYOffset)

	local flatLook = Vector3.new(targetHrp.CFrame.LookVector.X, 0, targetHrp.CFrame.LookVector.Z)
	if flatLook.Magnitude < 0.01 then
		flatLook = Vector3.new(0, 0, -1)
	else
		flatLook = flatLook.Unit
	end

	local origin = targetHrp.Position
	local desiredPos = origin - (flatLook * backDist) - Vector3.new(0, downDist, 0)
	local safePos = _FN.getSafeNearPosition(targetChar, targetHrp, desiredPos - origin)
	if _FN.isPositionNearHazard(safePos, 7.0) and _V.lastKnownSafeFloorPos then
		return _V.lastKnownSafeFloorPos + Vector3.new(0, 3.0, 0)
	end
	return safePos
end

_FN.updateUnderBackHold = function()
	local safeToRun = _V.isMatchActive() and not (getgenv().LobbySafeGuardEnabled ~= false and _FN.isInSpawnGracePeriod())
	local shouldHold = getgenv().UnderBackHoldEnabled and ST.isRightMouseHeld and safeToRun and _FN.isAlive(LocalPlayer)

	if not shouldHold then
		if ST.underBackSavedCFrame then
			local _, myHrp = getCharacterParts(LocalPlayer)
			if myHrp and _FN.isAlive(LocalPlayer) and getgenv().AutoFarmReturnEnabled and safeToRun then
				myHrp.AssemblyLinearVelocity = Vector3.zero
				myHrp.CFrame = ST.underBackSavedCFrame
			end
			ST.underBackSavedCFrame = nil
		end
		ST.underBackLockedTarget = nil
		return
	end

	local _, myHrp = getCharacterParts(LocalPlayer)
	if not myHrp then
		return
	end

	if not ST.underBackSavedCFrame then
		ST.underBackSavedCFrame = _V.lastKnownSafeCFrame or myHrp.CFrame
	end

	if not ST.underBackLockedTarget or not _FN.isAlive(ST.underBackLockedTarget) or not _FN.isEnemy(ST.underBackLockedTarget) then
		ST.underBackLockedTarget = _FN.getNearestEnemyPlayer()
	end

	if ST.underBackLockedTarget and _FN.isAlive(ST.underBackLockedTarget) then
		local tChar, tHrp = getCharacterParts(ST.underBackLockedTarget)
		local aimPart = getTargetAimPart(ST.underBackLockedTarget)
		if tChar and tHrp and aimPart then
			local spotPos = _FN.getUnderBackPosition(tChar, tHrp)
			local aimPos = aimPart.Position

			myHrp.AssemblyLinearVelocity = Vector3.zero
			myHrp.CFrame = CFrame.lookAt(spotPos, aimPos)

			local camera = Workspace.CurrentCamera
			if camera then
				camera.CFrame = CFrame.lookAt(camera.CFrame.Position, aimPos)
			end

			local deflecting = getgenv().AntiDeflectEnabled and _FN.isEnemyDeflecting(tChar)
			if getgenv().UnderBackAutoFire and not deflecting then
				local delaySec = math.max(0.02, tonumber(getgenv().UnderBackFireDelay) or 0.08)
				local now = os.clock()
				if now - ST.lastUnderBackFireTime >= delaySec then
					ST.lastUnderBackFireTime = now
					_FN.triggerPrimaryFire()
				end
			end
		end
	end
end

_V.stopAutoFarm = function()
	ST.autoFarmToken += 1
	ST.autoFarmActive = false
end

_V.lastAutoFarmFireClock = 0
_V.autoFarmOrbitAngle = 0

_FN.getSmartAutoFarmTarget = function()
	local _, myHrp = getCharacterParts(LocalPlayer)
	if not myHrp then
		return nil
	end

	local bestTarget = nil
	local bestScore = -math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if _FN.isEnemy(plr) and _FN.isAlive(plr) then
			local tChar, tHrp, tHead, tHum = getCharacterParts(plr)
			if tChar and tHrp and tHum and tHrp.Position.Y > -25 then
				if getgenv().AntiDeflectEnabled and _FN.isEnemyDeflecting(tChar) then
					continue
				end
				local dist = (myHrp.Position - tHrp.Position).Magnitude
				local hpPct = (tHum.Health / math.max(1, tHum.MaxHealth)) * 100
				local score = 200 - dist
				if getgenv().AutoFarmPrioritizeLowHp and hpPct <= 50 then
					score += (50 - hpPct) * 1.2
				end
				local aimPart = tHead or tHrp
				if aimPart and _FN.hasClearPathToPart(aimPart, tChar) then
					score += 25
				end
				if score > bestScore then
					bestScore = score
					bestTarget = plr
				end
			end
		end
	end

	return bestTarget or _FN.getNearestEnemyPlayer()
end

_FN.getPredictedAimPos = function(targetChar, targetHrp, aimPart)
	local basePos = aimPart and aimPart.Position or targetHrp.Position
	local lead = math.clamp(tonumber(getgenv().AutoFarmLeadFactor) or 0.14, 0, 0.5)
	local vel = targetHrp and targetHrp.AssemblyLinearVelocity or Vector3.zero
	if vel.Magnitude > 1 then
		return basePos + (vel * lead)
	end
	return basePos
end

_FN.tryAutoFarmFire = function(targetChar)
	if not getgenv().AutoFarmAutoFire then
		return
	end
	if getgenv().AntiDeflectEnabled and _FN.isEnemyDeflecting(targetChar) then
		return
	end
	local delaySec = math.max(0.02, tonumber(getgenv().AutoFarmFireDelay) or 0.06)
	local now = os.clock()
	if now - _V.lastAutoFarmFireClock >= delaySec then
		_V.lastAutoFarmFireClock = now
		_FN.triggerPrimaryFire()
	end
end

_FN.getEvadeSpotAboveOrSide = function(myHrp, targetChar, targetHrp)
	local dist = math.max(12, (tonumber(getgenv().AutoFarmMaxRadius) or 9) + 6)
	local bestPos = nil
	local bestScore = -math.huge

	for k = 1, 8 do
		_V.autoFarmOrbitAngle += 0.785398
		local yCand = (k % 2 == 0) and 8.5 or 5.0
		local rawCandidate = targetHrp.Position + Vector3.new(
			math.cos(_V.autoFarmOrbitAngle) * dist,
			yCand,
			math.sin(_V.autoFarmOrbitAngle) * dist
		)
		local safeCand = _FN.findSafeFarmPosition(targetChar, targetHrp, rawCandidate - targetHrp.Position)
		if not _FN.isPositionNearHazard(safeCand, 8.5) then
			local score = (safeCand - targetHrp.Position).Magnitude
			local tHead = targetChar:FindFirstChild("Head") or targetHrp
			if _FN.hasClearPathToPart(tHead, targetChar) then
				score += 30
			end
			if score > bestScore then
				bestScore = score
				bestPos = safeCand
			end
		end
	end

	if bestPos then
		return bestPos
	end
	if _V.lastKnownSafeFloorPos then
		return _V.lastKnownSafeFloorPos + Vector3.new(0, 3.5, 0)
	end
	return _FN.findSafeFarmPosition(targetChar, targetHrp, Vector3.new(0, 8, 0))
end

_V.startAutoFarmLoop = function()
	_V.stopAutoFarm()
	if not getgenv().AutoFarmEnabled or not _V.isMatchActive() then
		return
	end

	ST.autoFarmToken += 1
	local currentToken = ST.autoFarmToken
	ST.autoFarmActive = true

	task.spawn(function()
		while ST.autoFarmActive and (currentToken == ST.autoFarmToken) and getgenv().AutoFarmEnabled do
			if not _V.isMatchActive() or not _FN.isAlive(LocalPlayer) or (getgenv().LobbySafeGuardEnabled ~= false and _FN.isInSpawnGracePeriod()) then
				task.wait(0.12)
				continue
			end

			local _, startHrp = getCharacterParts(LocalPlayer)
			local returnCFrame = _V.lastKnownSafeCFrame or (startHrp and startHrp.CFrame)
			local target = _FN.getSmartAutoFarmTarget()

			if target and _FN.isAlive(target) and returnCFrame then
				local randomOffset = _FN.generateRandomOffset()
				local stayTime = math.max(0.06, tonumber(getgenv().AutoFarmStayTime) or 0.14)
				local elapsed = 0
				local lastSafePos = nil
				local lastPosEvalClock = 0

				while elapsed < stayTime and ST.autoFarmActive and (currentToken == ST.autoFarmToken) do
					if not getgenv().AutoFarmEnabled or not _V.isMatchActive() or not _FN.isAlive(LocalPlayer) or not _FN.isAlive(target) or not _FN.isEnemy(target) then
						break
					end
					local _, myHrp, _, curHum = getCharacterParts(LocalPlayer)
					local targetChar, targetHrp = getCharacterParts(target)
					local aimPart = getTargetAimPart(target)
					if not myHrp or not targetHrp or not targetChar or not curHum or curHum.Health <= 0 then
						break
					end
					if targetHrp.Position.Y < -25 then
						break
					end

					local nowClock = os.clock()
					local safePos = lastSafePos
					if not safePos or (nowClock - lastPosEvalClock) >= 0.04 then
						lastPosEvalClock = nowClock
						local hpPct = (curHum.Health / math.max(1, curHum.MaxHealth)) * 100
						if getgenv().AutoFarmLowHpEvade and hpPct <= (tonumber(getgenv().AutoFarmRetreatHp) or 30) then
							safePos = _FN.getEvadeSpotAboveOrSide(myHrp, targetChar, targetHrp)
						else
							_V.autoFarmOrbitAngle += 0.14
							local strafe = Vector3.new(math.cos(_V.autoFarmOrbitAngle) * 2.0, 0, math.sin(_V.autoFarmOrbitAngle) * 2.0)
							safePos = _FN.getSafeNearPosition(targetChar, targetHrp, randomOffset + strafe)
							if (myHrp.Position - targetHrp.Position).Magnitude < 3.5 or _FN.isPositionNearHazard(safePos, 7.2) then
								safePos = _FN.getEvadeSpotAboveOrSide(myHrp, targetChar, targetHrp)
								if _FN.isPositionNearHazard(safePos, 7.2) and _V.lastKnownSafeFloorPos then
									safePos = _V.lastKnownSafeFloorPos + Vector3.new(0, 3.5, 0)
								end
							end
						end
						lastSafePos = safePos
					end

					local aimPos = _FN.getPredictedAimPos(targetChar, targetHrp, aimPart)
					pcall(function()
						myHrp.AssemblyLinearVelocity = Vector3.zero
						myHrp.AssemblyAngularVelocity = Vector3.zero
						myHrp.CFrame = CFrame.lookAt(safePos, aimPos)
						local cam = Workspace.CurrentCamera
						if cam then
							cam.CFrame = CFrame.lookAt(cam.CFrame.Position, aimPos)
						end
					end)
					_FN.tryAutoFarmFire(targetChar)

					local dt = RunService.Heartbeat:Wait()
					elapsed += dt
				end

				if getgenv().AutoFarmReturnEnabled and ST.autoFarmActive and (currentToken == ST.autoFarmToken) then
					local _, myHrp = getCharacterParts(LocalPlayer)
					if myHrp and _FN.isAlive(LocalPlayer) and returnCFrame then
						pcall(function()
							myHrp.AssemblyLinearVelocity = Vector3.zero
							myHrp.CFrame = returnCFrame
						end)
					end
				end
			else
				task.wait(0.1)
			end

			local interval = math.max(0.025, tonumber(getgenv().AutoFarmLoopInterval) or 0.035)
			local waitElapsed = 0
			while waitElapsed < interval and ST.autoFarmActive and (currentToken == ST.autoFarmToken) and getgenv().AutoFarmEnabled do
				waitElapsed += RunService.Heartbeat:Wait()
			end
		end

		ST.autoFarmActive = false
	end)
end

_FN.getAimbotTarget = function()
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end

	local chance = math.clamp(tonumber(getgenv().AimbotHitChance) or 100, 0, 100)
	if chance < 100 and math.random(1, 100) > chance then
		return nil
	end

	local bestTarget = nil
	local bestScore = math.huge
	local lookDir = camera.CFrame.LookVector
	local camPos = camera.CFrame.Position
	local maxFov = tonumber(getgenv().AimbotFovRadius) or 140
	local center = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)

	for _, plr in ipairs(Players:GetPlayers()) do
		if _FN.isEnemy(plr) and _FN.isAlive(plr) then
			local char = plr.Character
			local aimPart = _FN.resolveSpecificAimPart(char, getgenv().AimbotTargetPart)
			if aimPart and _FN.hasLineOfSight(aimPart, char) then
				if getgenv().AntiDeflectEnabled and _FN.isEnemyDeflecting(char) then
					continue
				end
				local screenPos, onScreen = camera:WorldToViewportPoint(aimPart.Position)
				local screenDist = onScreen and (center - Vector2.new(screenPos.X, screenPos.Y)).Magnitude or math.huge
				if not getgenv().FovCircleEnabled or screenDist <= maxFov then
					local toPart = (aimPart.Position - camPos).Unit
					local dot = lookDir:Dot(toPart)
					if dot > 0.45 then
						local dist = (aimPart.Position - camPos).Magnitude
						local score = dist * (1.2 - dot)
						if score < bestScore then
							bestScore = score
							bestTarget = aimPart
						end
					end
				end
			end
		end
	end

	return bestTarget
end

_FN.applyNoClip = function()
	local char = LocalPlayer.Character
	if not char then
		return
	end

	for _, desc in ipairs(char:GetDescendants()) do
		if desc:IsA("BasePart") then
			if _V.savedCollide[desc] == nil then
				_V.savedCollide[desc] = desc.CanCollide
			end
			desc.CanCollide = false
		end
	end
end

_V.restoreNoClip = function()
	for part, canCollide in pairs(_V.savedCollide) do
		if part and part.Parent then
			part.CanCollide = canCollide
		end
		_V.savedCollide[part] = nil
	end
end

_FN.applySpinbot = function(dt)
	if not getgenv().SpinbotEnabled or not _V.isMatchActive() then
		return
	end
	if getgenv().UnderBackHoldEnabled and ST.isRightMouseHeld then
		return
	end
	local _, hrp, _, hum = getCharacterParts(LocalPlayer)
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	local speed = tonumber(getgenv().SpinbotSpeed) or 24
	local rot = math.rad(speed * 360 * (dt or 0.016))
	hrp.CFrame = hrp.CFrame * CFrame.Angles(0, rot, 0)
end

_V.flyBodyVel = nil
_V.flyBodyGyro = nil

_V.stopFly = function()
	if _V.flyBodyVel then
		pcall(function() _V.flyBodyVel:Destroy() end)
		_V.flyBodyVel = nil
	end
	if _V.flyBodyGyro then
		pcall(function() _V.flyBodyGyro:Destroy() end)
		_V.flyBodyGyro = nil
	end
end

_FN.updateFly = function()
	if not getgenv().FlyEnabled or not _V.isMatchActive() then
		_V.stopFly()
		return
	end
	local _, hrp, _, hum = getCharacterParts(LocalPlayer)
	local cam = Workspace.CurrentCamera
	if not hrp or not hum or hum.Health <= 0 or not cam then
		_V.stopFly()
		return
	end

	if not _V.flyBodyVel or not _V.flyBodyVel.Parent then
		_V.flyBodyVel = Instance.new("BodyVelocity")
		_V.flyBodyVel.Name = "PegasusFlyVel"
		_V.flyBodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		_V.flyBodyVel.Velocity = Vector3.zero
		_V.flyBodyVel.Parent = hrp
	end
	if not _V.flyBodyGyro or not _V.flyBodyGyro.Parent then
		_V.flyBodyGyro = Instance.new("BodyGyro")
		_V.flyBodyGyro.Name = "PegasusFlyGyro"
		_V.flyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		_V.flyBodyGyro.P = 1e4
		_V.flyBodyGyro.CFrame = cam.CFrame
		_V.flyBodyGyro.Parent = hrp
	end

	local speed = tonumber(getgenv().FlySpeed) or 60
	local moveDir = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		moveDir += cam.CFrame.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		moveDir -= cam.CFrame.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		moveDir += cam.CFrame.RightVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		moveDir -= cam.CFrame.RightVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
		moveDir += Vector3.new(0, 1, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
		moveDir -= Vector3.new(0, 1, 0)
	end

	if moveDir.Magnitude > 0.01 then
		_V.flyBodyVel.Velocity = moveDir.Unit * speed
	else
		_V.flyBodyVel.Velocity = Vector3.zero
	end
	_V.flyBodyGyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + cam.CFrame.LookVector)
end

_V.tracerLines = {}
_V.clearTracers = function()
	for _, line in pairs(_V.tracerLines) do
		pcall(function()
			line.Visible = false
			line:Remove()
		end)
	end
	table.clear(_V.tracerLines)
end

_FN.updateTracers = function()
	if type(Drawing) ~= "table" or type(Drawing.new) ~= "function" then
		return
	end
	if not getgenv().TracersEnabled or not _V.isMatchActive() then
		_V.clearTracers()
		return
	end
	local cam = Workspace.CurrentCamera
	if not cam then
		_V.clearTracers()
		return
	end

	local enemies = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if _FN.isEnemy(plr) and _FN.isAlive(plr) then
			local _, eHrp = getCharacterParts(plr)
			if eHrp then
				table.insert(enemies, { plr = plr, hrp = eHrp })
			end
		end
	end

	for i = #enemies + 1, #_V.tracerLines do
		pcall(function()
			_V.tracerLines[i].Visible = false
			_V.tracerLines[i]:Remove()
		end)
		_V.tracerLines[i] = nil
	end

	local fromPos = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y)
	for i, item in ipairs(enemies) do
		local line = _V.tracerLines[i]
		if not line then
			local ok, created = pcall(function()
				local l = Drawing.new("Line")
				l.Thickness = 1.5
				l.Transparency = 0.85
				return l
			end)
			if ok and created then
				line = created
				_V.tracerLines[i] = line
			end
		end
		if line then
			local screenPos, onScreen = cam:WorldToViewportPoint(item.hrp.Position)
			if onScreen then
				line.From = fromPos
				line.To = Vector2.new(screenPos.X, screenPos.Y)
				if _FN.isEnemyDeflecting(item.plr.Character) then
					line.Color = Color3.fromRGB(255, 200, 40)
				elseif _FN.isEnemyUsingAutoFarm(item.plr.Character) then
					line.Color = Color3.fromRGB(255, 60, 60)
				else
					line.Color = _V.THEME.Accent
				end
				line.Visible = true
			else
				line.Visible = false
			end
		end
	end
end

_FN.hopServer = function()
	pcall(function()
		local HttpService = game:GetService("HttpService")
		local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=50", game.PlaceId)
		local raw = game:HttpGet(url)
		local data = HttpService:JSONDecode(raw)
		if data and type(data.data) == "table" then
			for _, srv in ipairs(data.data) do
				if tostring(srv.id) ~= tostring(game.JobId) and tonumber(srv.playing) and tonumber(srv.maxPlayers) and srv.playing < srv.maxPlayers then
					_V.TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
					return
				end
			end
		end
		_V.TeleportService:Teleport(game.PlaceId, LocalPlayer)
	end)
end

-- 設定保存・読み込みシステム
_V.CONFIG_FOLDER = "PegasusHubConfigs"
_V.memoryConfigs = {}
_V.configStatusLabel = nil

_V.CONFIG_KEYS = {
	"TeamCheck", "SilentAim", "SilentAimWallbang", "SilentAimTargetPart", "SilentAimHitChance",
	"SilentHitAutoShoot", "SilentHitWallCheck", "SilentHitDelay",
	"Aimbot", "AimbotMode", "AimbotTargetPart", "AimbotWallCheck", "AimbotHitChance",
	"FovCircle", "FovRadius", "Smoothness",
	"GunModMaster", "NoRecoil", "RecoilMultiplier", "NoSpread", "SpreadMultiplier",
	"NoCooldown", "FireRateMultiplier", "FastBullet", "InfiniteAmmo", "ForceFullAuto", "GunStartShootingMod",
	"MeleeFast", "MeleeSpeedMultiplier",
	"AutoShoot", "AutoShootDelay", "DebugLog",
	"AutoFarmLoop", "ReturnToStart", "RandomRadius", "StayDuration", "LoopInterval",
	"UnderBackHold", "UnderBackFire", "UnderBackFireDelay", "UnderOffset", "BackOffset",
	"EnemyESP", "ESPInfo", "ESPShowName", "ESPShowHealth", "ESPShowDistance", "ESPShowWeapon",
	"ESPMaxDistance", "ESPTextSize", "ESPColorMode", "Tracers",
	"AntiFlash", "AntiSmoke", "RemoveCameraShake", "CustomFovEnabled", "CustomFovValue",
	"ThirdPersonEnabled", "ThirdPersonDistance", "SlideSpeedMultiplier", "SlideDurationOverride", "DirectionalSlideEnabled",
	"InfiniteJump", "Bhop", "NoClip", "CFrameWalk", "CFrameSpeed",
	"CustomWalkSpeed", "WalkSpeed", "CustomJumpPower", "JumpPower", "Fly", "FlySpeed",
	"AntiBackstab", "KnifeRange", "AntiKatanaDeflect", "AntiEnemyFarm",
	"DodgeOnShot", "ShotReturnTime", "BodyAngleTilt", "BodyTiltAngle", "Spinbot", "SpinbotSpeed",
	"LoopEmote", "EmoteId", "RequireInMatch", "GhostBodyFarm", "GhostDecoy", "GhostAutoFire", "GhostRadius", "GhostYOffset",
	"StackBodyParts", "StackPartsYOffset", "BuryBodyUnderground", "BuryDepth", "StrictAllyProtection",
	"AntiBan", "AntiBanSafeMode", "AntiBanBlockTeleport", "AiSmartFarm", "AiSmartAutoFire", "AiSmartRetreatHp", "AiSmartEngageRange",
	"LobbySafeGuard", "SpawnGraceSeconds", "AutoPauseFarmInLobby", "SpawnMapTeleportGuard",
	"AutoFarmAntiFallGuard", "AutoFarmAntiVoidKill",
	"VoidSpamEnabled", "VoidSpamHideBelow", "VoidSpamHideOffset", "VoidSpamSafeFloorGuard", "VoidSpamBulletAssist", "VoidSpamMoveDelay", "VoidSpamRandomDelay", "VoidSpamAutoFire", "VoidSpamFireDelay",
	"VoidSpamEnabled", "VoidSpamMinBelow", "VoidSpamMaxBelow", "VoidSpamMinOffset", "VoidSpamMaxOffset", "VoidSpamChangeRate", "VoidSpamDelay", "VoidSpamRandomDelay",
	"RandomTpEnabled", "RandomTpDistance", "RandomTpHeight", "RandomTpStayTime"
}

_V.setConfigStatus = function(msg)
	if _V.configStatusLabel then
		_V.configStatusLabel.Text = "Status: " .. tostring(msg)
	end
end

_FN.sanitizeSlot = function(name)
	local cleaned = string.gsub(tostring(name or "default"), "[^%w_%-]", "_")
	if cleaned == "" then
		cleaned = "default"
	end
	return cleaned
end

_FN.getConfigFilePath = function(slotName)
	return _V.CONFIG_FOLDER .. "/" .. _FN.sanitizeSlot(slotName) .. ".json"
end

_FN.serializeConfigTable = function(tbl)
	local HttpService = game:GetService("HttpService")
	return HttpService:JSONEncode(tbl)
end

_FN.deserializeConfigTable = function(rawStr)
	local HttpService = game:GetService("HttpService")
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(rawStr)
	end)
	if ok and type(decoded) == "table" then
		return decoded
	end
	return nil
end

_FN.collectCurrentConfig = function()
	local out = {}
	for _, key in ipairs(_V.CONFIG_KEYS) do
		local ctrl = Library.Controls[key]
		if ctrl and type(ctrl.Get) == "function" then
			out[key] = ctrl.Get()
		end
	end
	return out
end

_FN.applyConfigData = function(data)
	if type(data) ~= "table" then
		return false
	end
	for key, val in pairs(data) do
		local ctrl = Library.Controls[key]
		if ctrl and type(ctrl.Set) == "function" then
			pcall(function()
				ctrl.Set(val, true)
			end)
		end
	end
	return true
end

_FN.saveConfig = function(slotName)
	local clean = _FN.sanitizeSlot(slotName)
	local payload = _FN.collectCurrentConfig()
	_V.memoryConfigs[clean] = payload

	if type(writefile) == "function" then
		local ok = pcall(function()
			if type(isfolder) == "function" and type(makefolder) == "function" then
				if not isfolder(_V.CONFIG_FOLDER) then
					makefolder(_V.CONFIG_FOLDER)
				end
			end
			writefile(_FN.getConfigFilePath(clean), _FN.serializeConfigTable(payload))
		end)
		if ok then
			_V.setConfigStatus("Saved [" .. clean .. "]")
			return true
		else
			_V.setConfigStatus("Saved in RAM [" .. clean .. "]")
			return true
		end
	end

	_V.setConfigStatus("Saved in RAM [" .. clean .. "]")
	return true
end

_FN.loadConfig = function(slotName)
	local clean = _FN.sanitizeSlot(slotName)

	if type(isfile) == "function" and type(readfile) == "function" then
		local okFile, raw = pcall(function()
			if isfile(_FN.getConfigFilePath(clean)) then
				return readfile(_FN.getConfigFilePath(clean))
			end
			return nil
		end)
		if okFile and type(raw) == "string" then
			local parsed = _FN.deserializeConfigTable(raw)
			if parsed and _FN.applyConfigData(parsed) then
				_V.setConfigStatus("Loaded [" .. clean .. "]")
				return true
			end
		end
	end

	if _V.memoryConfigs[clean] and _FN.applyConfigData(_V.memoryConfigs[clean]) then
		_V.setConfigStatus("Loaded RAM [" .. clean .. "]")
		return true
	end

	_V.setConfigStatus("Not found [" .. clean .. "]")
	return false
end

_FN.deleteConfig = function(slotName)
	local clean = _FN.sanitizeSlot(slotName)
	_V.memoryConfigs[clean] = nil
	if type(isfile) == "function" and type(delfile) == "function" then
		pcall(function()
			local p = _FN.getConfigFilePath(clean)
			if isfile(p) then
				delfile(p)
			end
		end)
	end
	_V.setConfigStatus("Deleted [" .. clean .. "]")
end

-- 視点固定＋別体（Ghost Body / Decoy）オートファームシステム
_V.ghostDecoyModel = nil
_V.lastGhostFireTime = 0
_V.ghostAngle = 0

_V.destroyGhostDecoy = function()
	if _V.ghostDecoyModel then
		pcall(function()
			_V.ghostDecoyModel:Destroy()
		end)
		_V.ghostDecoyModel = nil
	end
end

_FN.stopGhostBodyFarm = function()
	if _V.ghostAnchorCFrame then
		local _, myHrp = getCharacterParts(LocalPlayer)
		if myHrp and _FN.isAlive(LocalPlayer) then
			myHrp.AssemblyLinearVelocity = Vector3.zero
			myHrp.CFrame = _V.ghostAnchorCFrame
		end
	end
	_V.ghostAnchorCFrame = nil
	_V.destroyGhostDecoy()
end

_FN.updateGhostBodyFarm = function(dt)
	local safeToGhost = _V.isMatchActive() and not (getgenv().LobbySafeGuardEnabled ~= false and _FN.isInSpawnGracePeriod())
	if not getgenv().GhostBodyFarmEnabled or not safeToGhost or not _FN.isAlive(LocalPlayer) then
		if _V.ghostAnchorCFrame or _V.ghostDecoyModel then
			if type(_V.restoreBuriedBody) == "function" then
				pcall(_V.restoreBuriedBody)
			end
			_FN.stopGhostBodyFarm()
		end
		return
	end

	local myChar, myHrp = getCharacterParts(LocalPlayer)
	if not myChar or not myHrp then
		return
	end

	if not _V.ghostAnchorCFrame then
		_V.ghostAnchorCFrame = _V.lastKnownSafeCFrame or myHrp.CFrame
	end

	local camera = Workspace.CurrentCamera
	local fixedCamCFrame = camera and camera.CFrame

	local target = _FN.getNearestEnemyPlayer()

	if target and _FN.isAlive(target) then
		local tChar, tHrp = getCharacterParts(target)
		local aimPart = getTargetAimPart(target)
		if tChar and tHrp and aimPart then
			_V.ghostAngle += (dt or 0.016) * 5.5
			local radius = math.max(2, tonumber(getgenv().GhostRadius) or 7)
			local yOff = tonumber(getgenv().GhostYOffset) or 2
			local rawPos = tHrp.Position + Vector3.new(math.cos(_V.ghostAngle) * radius, yOff, math.sin(_V.ghostAngle) * radius)
			local safePos = _FN.findSafeFarmPosition(tChar, tHrp, rawPos - tHrp.Position)
			if _FN.isPositionNearHazard(safePos, 7.0) and _V.lastKnownSafeFloorPos then
				safePos = _V.lastKnownSafeFloorPos + Vector3.new(0, 3.5, 0)
			end
			local bodyCFrame = CFrame.lookAt(safePos, aimPart.Position)

			myHrp.AssemblyLinearVelocity = Vector3.zero
			myHrp.CFrame = bodyCFrame

			local deflecting = getgenv().AntiDeflectEnabled and _FN.isEnemyDeflecting(tChar)
			if getgenv().GhostAutoFire and not deflecting then
				local delaySec = math.max(0.02, tonumber(getgenv().GhostFireDelay) or 0.08)
				local now = os.clock()
				if now - _V.lastGhostFireTime >= delaySec then
					_V.lastGhostFireTime = now
					_FN.triggerPrimaryFire()
				end
			end
		end
	end

	_V.destroyGhostDecoy()

	if camera and fixedCamCFrame then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.new(_V.ghostAnchorCFrame.Position + Vector3.new(0, 1.5, 0)) * (fixedCamCFrame - fixedCamCFrame.Position)
	end
end

_FN.updateStackBodyParts = function()
	if not getgenv().StackBodyPartsEnabled or not _V.isMatchActive() then
		return
	end
	local char, hrp, _, hum = getCharacterParts(LocalPlayer)
	if not char or not hrp or not hum or hum.Health <= 0 then
		return
	end

	local yOff = tonumber(getgenv().StackBodyPartsYOffset) or 0
	local centerCf = CFrame.new(hrp.Position + Vector3.new(0, yOff, 0))

	for _, desc in ipairs(char:GetDescendants()) do
		if desc:IsA("BasePart") and desc ~= hrp then
			pcall(function()
				desc.Anchored = false
				desc.CanCollide = false
				desc.Massless = true
				desc.CFrame = centerCf
				desc.AssemblyLinearVelocity = Vector3.zero
				desc.AssemblyAngularVelocity = Vector3.zero
			end)
		end
	end
end

_V.buriedSavedParts = {}

_V.restoreBuriedBody = function()
	if next(_V.buriedSavedParts) then
		for part, info in pairs(_V.buriedSavedParts) do
			if part and part.Parent then
				pcall(function()
					part.LocalTransparencyModifier = info.trans or 0
					part.CanCollide = info.collide
				end)
			end
			_V.buriedSavedParts[part] = nil
		end
	end
	if _V.buriedSavedHrpCf then
		local _, hrp, _, hum = getCharacterParts(LocalPlayer)
		if hrp and hum and hum.Health > 0 then
			pcall(function()
				hrp.CFrame = _V.buriedSavedHrpCf
			end)
		end
		_V.buriedSavedHrpCf = nil
	end
end

_FN.updateBuryBodyUnderground = function()
	if not getgenv().BuryBodyUndergroundEnabled or not _V.isMatchActive() then
		if next(_V.buriedSavedParts) or _V.buriedSavedHrpCf then
			_V.restoreBuriedBody()
		end
		return
	end

	local char, hrp, _, hum = getCharacterParts(LocalPlayer)
	if not char or not hrp or not hum or hum.Health <= 0 then
		return
	end

	if not _V.buriedSavedHrpCf then
		_V.buriedSavedHrpCf = hrp.CFrame
	end

	local depth = math.max(2, tonumber(getgenv().BuryBodyDepth) or 14)
	local basePos = _V.buriedSavedHrpCf.Position
	local undergroundPos = Vector3.new(basePos.X, basePos.Y - depth, basePos.Z)

	for _, desc in ipairs(char:GetDescendants()) do
		if desc:IsA("BasePart") then
			if _V.buriedSavedParts[desc] == nil then
				_V.buriedSavedParts[desc] = {
					trans = desc.LocalTransparencyModifier,
					collide = desc.CanCollide,
				}
			end
			pcall(function()
				desc.CanCollide = false
				desc.LocalTransparencyModifier = 1
				if desc ~= hrp then
					desc.CFrame = CFrame.new(undergroundPos)
				end
			end)
		end
	end

	hrp.CFrame = CFrame.new(undergroundPos) * (_V.buriedSavedHrpCf - basePos)
end

_V.antiBanHooked = false
_V.antiBanAlertCount = 0
_V.lastAntiBanAlertTime = 0

_FN.logAntiBanNotice = function(reason)
	local now = os.clock()
	_V.antiBanAlertCount += 1
	if getgenv().SilentAimDebug and (now - _V.lastAntiBanAlertTime > 1.0) then
		_V.lastAntiBanAlertTime = now
		print("[Anti-Ban #" .. tostring(_V.antiBanAlertCount) .. "] " .. tostring(reason))
	end
end

_FN.setupAntiBanHooks = function()
	if _V.antiBanHooked then
		return
	end
	_V.antiBanHooked = true

	pcall(function()
		if type(hookfunction) == "function" and LocalPlayer then
			local oldKick = LocalPlayer.Kick
			if type(oldKick) == "function" then
				hookfunction(LocalPlayer.Kick, function(self, ...)
					if getgenv().AntiBanEnabled then
						_FN.logAntiBanNotice("Blocked LocalPlayer:Kick()")
						return nil
					end
					return oldKick(self, ...)
				end)
			end
		end
	end)

	pcall(function()
		if type(hookmetamethod) == "function" then
			local oldNc
			oldNc = hookmetamethod(game, "__namecall", function(self, ...)
				local method = getnamecallmethod()
				if getgenv().AntiBanEnabled then
					if method == "Kick" or (method == "Destroy" and self == LocalPlayer) then
						_FN.logAntiBanNotice("Blocked __namecall:" .. tostring(method))
						return nil
					end
					if getgenv().AntiBanBlockTeleport and (method == "Teleport" or method == "TeleportToPlaceInstance") then
						_FN.logAntiBanNotice("Blocked Teleport:" .. tostring(method))
						return nil
					end
					if getgenv().AntiBanSafeMode and (method == "FireServer" or method == "InvokeServer") then
						local rName = string.lower(tostring(self and self.Name or ""))
						if string.find(rName, "anticheat") or string.find(rName, "anti_cheat") or string.find(rName, "ban") or string.find(rName, "exploit") or string.find(rName, "flag") or string.find(rName, "detect") then
							_FN.logAntiBanNotice("Suppressed suspicious remote: " .. tostring(self:GetFullName()))
							return nil
						end
					end
				end
				return oldNc(self, ...)
			end)
		end
	end)
end

task.spawn(_FN.setupAntiBanHooks)

_FN.updateAntiBanSafeClamp = function()
	if not getgenv().AntiBanEnabled or not getgenv().AntiBanSafeMode then
		return
	end
	if tonumber(getgenv().GunBulletSpeed) and tonumber(getgenv().GunBulletSpeed) > 5000 then
		getgenv().GunBulletSpeed = 2500
	end
	if tonumber(getgenv().WalkSpeedValue) and tonumber(getgenv().WalkSpeedValue) > 65 then
		getgenv().WalkSpeedValue = 65
	end
	if tonumber(getgenv().JumpPowerValue) and tonumber(getgenv().JumpPowerValue) > 120 then
		getgenv().JumpPowerValue = 120
	end
end

_V.lastAiFireTime = 0
_V.aiOrbitPhase = 0
_V.aiCurrentState = "IDLE"

_FN.scoreAiTarget = function(myPos, myHpPct, entity)
	if not _FN.isValidTargetModel(entity) then
		return -math.huge, nil
	end
	local tChar, tHrp, tHead, tHum = getCharacterPartsFromModel(entity)
	local aimPart = tHead or tHrp
	if not tChar or not tHrp or not tHum or not aimPart then
		return -math.huge, nil
	end

	local dist = (tHrp.Position - myPos).Magnitude
	local maxEngage = math.max(30, tonumber(getgenv().AiSmartEngageRange) or 140)
	if dist > maxEngage * 2.5 then
		return -math.huge, nil
	end

	local score = 100 - dist

	local enemyHpPct = (tHum.Health / math.max(1, tHum.MaxHealth)) * 100
	if enemyHpPct <= 45 then
		score += 28
	end

	if _FN.hasClearPathToPart(aimPart, tChar) then
		score += 22
	else
		score -= 15
	end

	if myHpPct <= (tonumber(getgenv().AiSmartRetreatHp) or 35) then
		score -= dist * 0.45
	end

	if _FN.isEnemyDeflecting(tChar) then
		score -= 40
	end

	return score, { char = tChar, hrp = tHrp, aimPart = aimPart, hum = tHum, dist = dist }
end

_FN.selectBestAiTarget = function(myPos, myHpPct)
	local bestScore = -math.huge
	local bestInfo = nil

	for _, entity in ipairs(_FN.getCandidateEntities()) do
		local sc, info = _FN.scoreAiTarget(myPos, myHpPct, entity)
		if info and sc > bestScore then
			bestScore = sc
			bestInfo = info
		end
	end

	return bestInfo
end

_FN.computeAiTacticalSpot = function(myChar, myPos, myHpPct, info, dt)
	local retreatHp = tonumber(getgenv().AiSmartRetreatHp) or 35
	local tHrp = info.hrp
	local tChar = info.char
	local aimPart = info.aimPart

	_V.aiOrbitPhase += (dt or 0.016) * 3.8

	local toEnemy = tHrp.Position - myPos
	local flatDir = Vector3.new(toEnemy.X, 0, toEnemy.Z)
	if flatDir.Magnitude < 0.05 then
		flatDir = Vector3.new(0, 0, -1)
	else
		flatDir = flatDir.Unit
	end

	if myHpPct <= retreatHp then
		_V.aiCurrentState = "RETREAT_KITE"
		local kitePos = tHrp.Position - flatDir * 15 + Vector3.new(math.cos(_V.aiOrbitPhase) * 6, 4.5, math.sin(_V.aiOrbitPhase) * 6)
		return _FN.findSafeFarmPosition(tChar, tHrp, kitePos - tHrp.Position), aimPart.Position, false
	end

	if _FN.isEnemyDeflecting(tChar) then
		_V.aiCurrentState = "EVADE_DEFLECT"
		local sideVec = Vector3.new(-flatDir.Z, 0, flatDir.X) * 9 + Vector3.new(0, 3.5, 0)
		return _FN.findSafeFarmPosition(tChar, tHrp, sideVec), aimPart.Position, false
	end

	if _FN.isEnemyHoldingKnife(tChar) or _FN.isEnemyUsingAutoFarm(tChar) or _FN.isEnemyCombatActive(tChar) then
		_V.aiCurrentState = "TACTICAL_SPACE"
		local spaceOffset = -flatDir * 9.5 + Vector3.new(math.cos(_V.aiOrbitPhase) * 4.5, 5.0, math.sin(_V.aiOrbitPhase) * 4.5)
		return _FN.findSafeFarmPosition(tChar, tHrp, spaceOffset), aimPart.Position, true
	end

	_V.aiCurrentState = "FLANK_ENGAGE"
	local orbitRadius = 8.0
	local yHeight = 3.0
	local rawOffset = Vector3.new(math.cos(_V.aiOrbitPhase) * orbitRadius, yHeight, math.sin(_V.aiOrbitPhase) * orbitRadius)
	local safePos = _FN.findSafeFarmPosition(tChar, tHrp, rawOffset)

	if not _FN.hasClearPathToPart(aimPart, tChar) then
		_V.aiCurrentState = "HIGH_GROUND_PEEK"
		safePos = _FN.findSafeFarmPosition(tChar, tHrp, rawOffset + Vector3.new(0, 4.5, 0))
	end

	return safePos, aimPart.Position, true
end

_FN.updateAiSmartFarm = function(dt)
	if not getgenv().AiSmartFarmEnabled or not _V.isMatchActive() or (getgenv().LobbySafeGuardEnabled ~= false and _FN.isInSpawnGracePeriod()) then
		_V.aiCurrentState = "IDLE"
		return
	end

	local myChar, myHrp, _, myHum = getCharacterParts(LocalPlayer)
	if not myChar or not myHrp or not myHum or myHum.Health <= 0 then
		_V.aiCurrentState = "IDLE"
		return
	end

	local myHpPct = (myHum.Health / math.max(1, myHum.MaxHealth)) * 100
	local targetInfo = _FN.selectBestAiTarget(myHrp.Position, myHpPct)
	if not targetInfo then
		_V.aiCurrentState = "SEARCHING"
		return
	end

	local spotPos, aimPos, shouldFire = _FN.computeAiTacticalSpot(myChar, myHrp.Position, myHpPct, targetInfo, dt)
	if _FN.isPositionNearHazard(spotPos, 7.0) and _V.lastKnownSafeFloorPos then
		spotPos = _V.lastKnownSafeFloorPos + Vector3.new(0, 3.5, 0)
	end
	myHrp.AssemblyLinearVelocity = Vector3.zero
	myHrp.CFrame = CFrame.lookAt(spotPos, aimPos)

	local camera = Workspace.CurrentCamera
	if camera and (getgenv().AimbotEnabled or ST.isMouseHeld) then
		camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, aimPos), 0.35)
	end

	if shouldFire and getgenv().AiSmartAutoFire and not _FN.isEnemyDeflecting(targetInfo.char) then
		local delaySec = math.max(0.03, tonumber(getgenv().AiSmartFireDelay) or 0.08)
		local now = os.clock()
		if now - _V.lastAiFireTime >= delaySec then
			_V.lastAiFireTime = now
			_FN.triggerPrimaryFire()
		end
	end
end

_V.allyStatusLabel = nil
_FN.refreshAllyStatusLabel = function()
	if _V.allyStatusLabel then
		_V.allyStatusLabel.Text = _FN.getCustomAllySummaryText()
	end
end

_FN.enableAllHubFeatures = function()
	if _FN.isCharacterTooYoungOrSmall() then
		return false
	end
	local enableFlags = {
		"SilentAim", "SilentHitAutoShoot", "Aimbot", "FovCircle",
		"GunModMaster", "NoRecoil", "NoSpread", "NoCooldown", "FastBullet",
		"AutoFarmLoop", "ReturnToStart", "UnderBackHold", "UnderBackFire",
		"GhostBodyFarm", "GhostAutoFire", "AiSmartFarm", "AiSmartAutoFire",
		"EnemyESP", "ESPInfo", "Tracers",
		"AntiBackstab", "AntiKatanaDeflect", "AntiEnemyFarm", "DodgeOnShot",
		"StrictAllyProtection", "LobbySafeGuard", "AutoPauseFarmInLobby", "SpawnMapTeleportGuard",
		"AutoFarmAntiFallGuard", "AutoFarmAntiVoidKill"
	}
	for _, flagName in ipairs(enableFlags) do
		local ctrl = Library.Controls[flagName]
		if ctrl and type(ctrl.Set) == "function" then
			pcall(function()
				ctrl.Set(true, true)
			end)
		end
	end
	getgenv().MasterAllFeaturesEnabled = true
	return true
end

-- =====================================================================
-- Skin Changer & Unlock All (Finisher / Profile / Icon / ViewModel 統合)
-- =====================================================================
getgenv().SkinChangerEnabled = true
getgenv().SkinChangerPersist = true
getgenv().SkinChangerBypassAC = true
getgenv().SkinChangerFinisher = true
getgenv().SkinChangerProfile = true

task.spawn(function()
	pcall(function()
		if not getgenv().SkinChangerBypassAC then return end
		if type(hookfunction) == "function" and type(getrenv) == "function" then
			local renv = getrenv()
			if type(renv) == "table" and type(renv.setmetatable) == "function" and type(newcclosure) == "function" then
				local oldSetMt
				oldSetMt = hookfunction(renv.setmetatable, newcclosure(function(tbl, mt)
					if getgenv().SkinChangerEnabled and getgenv().SkinChangerBypassAC and mt and typeof(mt) == "table" and rawget(mt, "__mode") == "kv" then
						local okTr, tr = pcall(debug.traceback)
						if okTr and type(tr) == "string" and tr:find("MiscellaneousController") then
							return oldSetMt({ 1, 2, 3 }, {})
						end
					end
					return oldSetMt(tbl, mt)
				end))
			end
		end
	end)
end)

task.spawn(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	task.wait(3.0)
	if not getgenv().SkinChangerEnabled then return end

	local rs = game:GetService("ReplicatedStorage")
	local http = game:GetService("HttpService")
	local lp = Players.LocalPlayer
	local pscripts = lp and lp:FindFirstChild("PlayerScripts")
	local ctrl = pscripts and pscripts:FindFirstChild("Controllers")
	local mods = rs:WaitForChild("Modules", 10)
	if not mods or not ctrl then return end

	local enumLib
	pcall(function()
		local m = mods:FindFirstChild("EnumLibrary")
		if m then enumLib = require(m) end
		if enumLib and type(enumLib.WaitForEnumBuilder) == "function" then
			enumLib:WaitForEnumBuilder()
		end
	end)

	local cosLib, itmLib, datCtrl
	pcall(function()
		local cm = mods:FindFirstChild("CosmeticLibrary")
		if cm then cosLib = require(cm) end
	end)
	pcall(function()
		local im = mods:FindFirstChild("ItemLibrary")
		if im then itmLib = require(im) end
	end)
	pcall(function()
		local dm = ctrl:FindFirstChild("PlayerDataController")
		if dm then datCtrl = require(dm) end
	end)

	if not cosLib or not datCtrl or type(cosLib.Cosmetics) ~= "table" then
		return
	end

	local eq, favs = {}, {}
	local buildingWep = nil
	local cfgFile = "rivals_unlocker_config.json"
	local saveLock = false

	local function mkCosmetic(nm, ctype, opts)
		local base = cosLib.Cosmetics[nm]
		if not base then return nil end
		local d = {}
		for k, v in pairs(base) do d[k] = v end
		d.Name = nm
		d.Type = d.Type or ctype
		d.Seed = d.Seed or math.random(1, 1000000)
		if enumLib and type(enumLib.ToEnum) == "function" then
			local okE, eid = pcall(enumLib.ToEnum, enumLib, nm)
			if okE and eid then
				d.Enum = eid
				d.ObjectID = d.ObjectID or eid
			end
		end
		if opts then
			if opts.inverted ~= nil then d.Inverted = opts.inverted end
			if opts.favoritesOnly ~= nil then d.OnlyUseFavorites = opts.favoritesOnly end
		end
		return d
	end

	local function stripForSave()
		local out = {}
		for wn, cos in pairs(eq) do
			out[wn] = {}
			for ct, cd in pairs(cos) do
				if cd and cd.Name then
					out[wn][ct] = {
						Name = cd.Name,
						Inverted = cd.Inverted,
						OnlyUseFavorites = cd.OnlyUseFavorites,
					}
				end
			end
		end
		return { equipped = out, favorites = favs }
	end

	local function loadCosmeticCfg()
		if not getgenv().SkinChangerPersist then return end
		if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
		local ok1, ex = pcall(isfile, cfgFile)
		if not ok1 or not ex then return end
		local ok2, raw = pcall(readfile, cfgFile)
		if not ok2 or type(raw) ~= "string" or raw == "" then return end
		local ok3, dec = pcall(http.JSONDecode, http, raw)
		if not ok3 or type(dec) ~= "table" then return end
		if type(dec.favorites) == "table" then
			favs = dec.favorites
		end
		if type(dec.equipped) == "table" then
			eq = {}
			for wn, cos in pairs(dec.equipped) do
				if type(cos) == "table" then
					eq[wn] = {}
					for ct, sd in pairs(cos) do
						if type(sd) == "table" and sd.Name and cosLib.Cosmetics[sd.Name] then
							local cloned = mkCosmetic(sd.Name, ct, {
								inverted = sd.Inverted,
								favoritesOnly = sd.OnlyUseFavorites,
							})
							if cloned then
								eq[wn][ct] = cloned
							end
						end
					end
					if not next(eq[wn]) then eq[wn] = nil end
				end
			end
		end
	end

	local function saveCosmeticCfg()
		if not getgenv().SkinChangerPersist then return end
		if type(writefile) ~= "function" or saveLock then return end
		saveLock = true
		task.spawn(function()
			task.wait(1)
			local payload = stripForSave()
			local ok, enc = pcall(http.JSONEncode, http, payload)
			if ok and type(enc) == "string" then
				pcall(writefile, cfgFile, enc)
			end
			saveLock = false
		end)
	end

	loadCosmeticCfg()

	local cosTypes = { "Skin", "Wrap", "Charm", "Finisher", "Dance", "Emote" }
	local function isCosType(cosObj)
		if not cosObj then return false end
		for _, t in ipairs(cosTypes) do
			if cosObj.Type == t then return true end
		end
		return false
	end

	pcall(function()
		cosLib.OwnsCosmeticNormally = function(self, inv, nm, wep)
			if not getgenv().SkinChangerEnabled then return false end
			local c = cosLib.Cosmetics[nm]
			if c and isCosType(c) then return true end
			return false
		end
		cosLib.OwnsCosmeticUniversally = function(self, inv, nm, wep)
			if not getgenv().SkinChangerEnabled then return false end
			local c = cosLib.Cosmetics[nm]
			if c and isCosType(c) then return true end
			return false
		end
		cosLib.OwnsCosmeticForWeapon = function(self, inv, nm, wep)
			if not getgenv().SkinChangerEnabled then return false end
			local c = cosLib.Cosmetics[nm]
			if c and isCosType(c) then return true end
			return false
		end
		local origOwns = cosLib.OwnsCosmetic
		if type(origOwns) == "function" then
			cosLib.OwnsCosmetic = function(self, inv, nm, wep)
				if not getgenv().SkinChangerEnabled then
					return origOwns(self, inv, nm, wep)
				end
				if type(nm) == "string" and (nm:find("MISSING_") or nm == "Bubble Gun") then
					return origOwns(self, inv, nm, wep)
				end
				local c = cosLib.Cosmetics[nm]
				if c and isCosType(c) then return true end
				return origOwns(self, inv, nm, wep)
			end
		end
	end)

	task.spawn(function()
		local ready = false
		for _ = 1, 120 do
			if type(datCtrl) == "table" and type(datCtrl.Get) == "function" and datCtrl.CurrentData ~= nil then
				ready = true
				break
			end
			task.wait(0.25)
		end
		if not ready then
			return
		end

		pcall(function()
			local origGet = datCtrl.Get
			if type(origGet) == "function" then
				datCtrl.Get = function(self, key)
					local targetSelf = (type(self) == "table") and self or datCtrl
					local okG, val = pcall(origGet, targetSelf, key)
					if not okG then
						return nil
					end
					if not getgenv().SkinChangerEnabled then
						return val
					end
					if key == "CosmeticInventory" then
						local prx = {}
						if type(val) == "table" then
							for k, v in pairs(val) do
								local c = cosLib.Cosmetics[k]
								if c and isCosType(c) then prx[k] = v end
							end
						end
						return setmetatable(prx, {
							__index = function(_, k)
								local c = cosLib.Cosmetics[k]
								if c and isCosType(c) then return true end
								return nil
							end
						})
					end
					if key == "FavoritedCosmetics" then
						local res = type(val) == "table" and table.clone(val) or {}
						for wep, fv in pairs(favs) do
							res[wep] = res[wep] or {}
							for nm, isFav in pairs(fv) do
								local c = cosLib.Cosmetics[nm]
								if c and isCosType(c) then
									res[wep][nm] = isFav
								end
							end
						end
						return res
					end
					return val
				end
			end

			local origGetWep = datCtrl.GetWeaponData
			if type(origGetWep) == "function" then
				datCtrl.GetWeaponData = function(self, wn)
					local targetSelf = (type(self) == "table") and self or datCtrl
					local okW, d = pcall(origGetWep, targetSelf, wn)
					if not okW or not d then return nil end
					if not getgenv().SkinChangerEnabled then return d end
					local m = {}
					for k, v in pairs(d) do m[k] = v end
					m.Name = wn
					if eq[wn] then
						for ct, cd in pairs(eq[wn]) do
							m[ct] = cd
						end
					end
					return m
				end
			end
		end)
		end)

	pcall(function()
		local remotes = rs:FindFirstChild("Remotes")
		local dataRem = remotes and remotes:FindFirstChild("Data")
		local equipRem = dataRem and dataRem:FindFirstChild("EquipCosmetic")
		local favRem = dataRem and dataRem:FindFirstChild("FavoriteCosmetic")
		local useRem = dataRem and dataRem:FindFirstChild("UseItem")
		if (equipRem or favRem or useRem) and type(hookmetamethod) == "function" then
			local prevNc
			prevNc = hookmetamethod(game, "__namecall", function(self, ...)
				if getgenv().SkinChangerEnabled and getnamecallmethod() == "FireServer" then
					local a = { ... }
					if equipRem and self == equipRem then
						local wn, ct, cn, opts = a[1], a[2], a[3], a[4] or {}
						if cn and cn ~= "None" and cn ~= "" then
							local okInv, inv = pcall(function() return datCtrl:Get("CosmeticInventory") end)
							if not okInv then inv = nil end
							if inv and rawget(inv, cn) then
								return prevNc(self, ...)
							end
						end
						eq[wn] = eq[wn] or {}
						if not cn or cn == "None" or cn == "" then
							eq[wn][ct] = nil
							if not next(eq[wn]) then eq[wn] = nil end
						else
							local cloned = mkCosmetic(cn, ct, {
								inverted = opts.IsInverted,
								favoritesOnly = opts.OnlyUseFavorites,
							})
							if cloned then eq[wn][ct] = cloned end
						end
						task.defer(function()
							pcall(function()
								if datCtrl.CurrentData and type(datCtrl.CurrentData.Replicate) == "function" then
									datCtrl.CurrentData:Replicate("WeaponInventory")
								end
							end)
						end)
						saveCosmeticCfg()
						return
					end

					if favRem and self == favRem then
						local cos = cosLib.Cosmetics[a[2]]
						if cos then
							favs[a[1]] = favs[a[1]] or {}
							favs[a[1]][a[2]] = a[3] or nil
							task.spawn(function()
								pcall(function()
									if datCtrl.CurrentData and type(datCtrl.CurrentData.Replicate) == "function" then
										datCtrl.CurrentData:Replicate("FavoritedCosmetics")
									end
								end)
							end)
							saveCosmeticCfg()
						end
						return
					end

					if useRem and self == useRem then
						local itemObj = a[1]
						if type(itemObj) == "table" and itemObj.Name then
							local cos = cosLib.Cosmetics[itemObj.Name]
							if cos and isCosType(cos) then
								return
							end
						end
					end
				end
				return prevNc(self, ...)
			end)
		end
	end)

	pcall(function()
		local cliItemMod = pscripts:FindFirstChild("Modules")
		cliItemMod = cliItemMod and cliItemMod:FindFirstChild("ClientReplicatedClasses")
		cliItemMod = cliItemMod and cliItemMod:FindFirstChild("ClientFighter")
		cliItemMod = cliItemMod and cliItemMod:FindFirstChild("ClientItem")
		if not cliItemMod then return end

		local cliItem = require(cliItemMod)
		if cliItem and type(cliItem._CreateViewModel) == "function" then
			local origCVM = cliItem._CreateViewModel
			cliItem._CreateViewModel = function(self, vmRef)
				local wn = self.Name
				local wp = self.ClientFighter and self.ClientFighter.Player
				buildingWep = (wp == lp) and wn or nil
				if getgenv().SkinChangerEnabled and wp == lp and eq[wn] and type(self.ToEnum) == "function" then
					local dk = self:ToEnum("Data")
					if vmRef and vmRef[dk] then
						if eq[wn].Skin then
							vmRef[dk][self:ToEnum("Skin")] = eq[wn].Skin
							vmRef[dk][self:ToEnum("Name")] = eq[wn].Skin.Name
						end
						if eq[wn].Charm then vmRef[dk][self:ToEnum("Charm")] = eq[wn].Charm end
						if eq[wn].Wrap then vmRef[dk][self:ToEnum("Wrap")] = eq[wn].Wrap end
					elseif vmRef and vmRef.Data then
						if eq[wn].Skin then vmRef.Data.Skin = eq[wn].Skin; vmRef.Data.Name = eq[wn].Skin.Name end
						if eq[wn].Charm then vmRef.Data.Charm = eq[wn].Charm end
						if eq[wn].Wrap then vmRef.Data.Wrap = eq[wn].Wrap end
					end
				end
				local r = origCVM(self, vmRef)
				buildingWep = nil
				return r
			end
		end

		local vmMod = cliItemMod:FindFirstChild("ClientViewModel")
		if vmMod then
			local CVM = require(vmMod)
			if CVM and type(CVM.new) == "function" then
				local origNew = CVM.new
				CVM.new = function(repData, cliItm)
					local wp = cliItm and cliItm.ClientFighter and cliItm.ClientFighter.Player
					local wn = buildingWep or (cliItm and cliItm.Name)
					if getgenv().SkinChangerEnabled and wp == lp and wn and eq[wn] and type(repData) == "table" then
						local rcMod = mods:FindFirstChild("ReplicatedClass")
						if rcMod then
							local RC = require(rcMod)
							if RC and type(RC.ToEnum) == "function" then
								local dk = RC:ToEnum("Data")
								repData[dk] = repData[dk] or {}
								local cos = eq[wn]
								if cos.Skin then repData[dk][RC:ToEnum("Skin")] = cos.Skin end
								if cos.Charm then repData[dk][RC:ToEnum("Charm")] = cos.Charm end
								if cos.Wrap then repData[dk][RC:ToEnum("Wrap")] = cos.Wrap end
							end
						end
					end
					return origNew(repData, cliItm)
				end
			end
		end
	end)

	pcall(function()
		if itmLib and type(itmLib.GetViewModelImageFromWeaponData) == "function" then
			local origImg = itmLib.GetViewModelImageFromWeaponData
			itmLib.GetViewModelImageFromWeaponData = function(self, wepDat, highRes)
				if getgenv().SkinChangerEnabled and type(wepDat) == "table" and wepDat.Name and eq[wepDat.Name] and eq[wepDat.Name].Skin then
					local sk = eq[wepDat.Name].Skin
					local img = sk.ImageHighResolution or sk.Image
					if img then return img end
				end
				return origImg(self, wepDat, highRes)
			end
		end
	end)

	pcall(function()
		local remotes = rs:FindFirstChild("Remotes")
		local miscRem = remotes and remotes:FindFirstChild("Misc")
		local vpRem = miscRem and miscRem:FindFirstChild("ViewProfile")
		if vpRem and type(hookfunction) == "function" then
			local origFetch = vpRem.Fetch
			if type(origFetch) == "function" then
				vpRem.Fetch = function(self, targetPlr, ...)
					local res = origFetch(self, targetPlr, ...)
					if getgenv().SkinChangerEnabled and getgenv().SkinChangerProfile and targetPlr == lp and type(res) == "table" and type(res.EquippedWeapons) == "table" then
						for wn, wd in pairs(res.EquippedWeapons) do
							if eq[wn] and type(wd) == "table" then
								for ct, cd in pairs(eq[wn]) do
									wd[ct] = cd
								end
							end
						end
					end
					return res
				end
			end
		end
	end)

	pcall(function()
		local ceMod = pscripts:FindFirstChild("Modules")
		ceMod = ceMod and ceMod:FindFirstChild("ClientReplicatedClasses")
		ceMod = ceMod and ceMod:FindFirstChild("ClientEntity")
		if not ceMod then return end
		local CE = require(ceMod)
		if CE and type(CE._PlayFinisher) == "function" then
			local origFin = CE._PlayFinisher
			CE._PlayFinisher = function(self, finData, killWep, killerEntity, ...)
				if getgenv().SkinChangerEnabled and getgenv().SkinChangerFinisher then
					local killerPlr = killerEntity and killerEntity.Player
					if not killerPlr and type(killerEntity) == "table" and killerEntity.Name then
						killerPlr = Players:FindFirstChild(tostring(killerEntity.Name))
					end
					if killerPlr == lp then
						local wn = type(killWep) == "table" and killWep.Name or tostring(killWep or "")
						if wn ~= "" and eq[wn] and eq[wn].Finisher then
							finData = eq[wn].Finisher
						end
					end
				end
				return origFin(self, finData, killWep, killerEntity, ...)
			end
		end
	end)
end)

getgenv().ViewModelSkinSwapEnabled = getgenv().ViewModelSkinSwapEnabled ~= false
getgenv().SkyboxPresetEnabled = getgenv().SkyboxPresetEnabled or false
getgenv().SelectedSkyboxPreset = getgenv().SelectedSkyboxPreset or "Default"

_V.SKYBOX_PRESETS = {
	["Default"] = { SkyboxBk = "rbxassetid://91458024", SkyboxDn = "rbxassetid://91457980", SkyboxFt = "rbxassetid://91458024", SkyboxLf = "rbxassetid://91458024", SkyboxRt = "rbxassetid://91458024", SkyboxUp = "rbxassetid://91458002" },
	["Neptune"] = { SkyboxBk = "rbxassetid://218955819", SkyboxDn = "rbxassetid://218953419", SkyboxFt = "rbxassetid://218954524", SkyboxLf = "rbxassetid://218958493", SkyboxRt = "rbxassetid://218957134", SkyboxUp = "rbxassetid://218950090" },
	["Among Us"] = { SkyboxBk = "rbxassetid://5752463190", SkyboxDn = "rbxassetid://5752463190", SkyboxFt = "rbxassetid://5752463190", SkyboxLf = "rbxassetid://5752463190", SkyboxRt = "rbxassetid://5752463190", SkyboxUp = "rbxassetid://5752463190" },
	["Nebula"] = { SkyboxBk = "rbxassetid://159454299", SkyboxDn = "rbxassetid://159454296", SkyboxFt = "rbxassetid://159454293", SkyboxLf = "rbxassetid://159454286", SkyboxRt = "rbxassetid://159454300", SkyboxUp = "rbxassetid://159454288" },
	["Vaporwave"] = { SkyboxBk = "rbxassetid://1417494030", SkyboxDn = "rbxassetid://1417494146", SkyboxFt = "rbxassetid://1417494253", SkyboxLf = "rbxassetid://1417494402", SkyboxRt = "rbxassetid://1417494499", SkyboxUp = "rbxassetid://1417494643" },
	["Clouds"] = { SkyboxBk = "rbxassetid://570557514", SkyboxDn = "rbxassetid://570557775", SkyboxFt = "rbxassetid://570557559", SkyboxLf = "rbxassetid://570557620", SkyboxRt = "rbxassetid://570557672", SkyboxUp = "rbxassetid://570557727" },
	["Twilight"] = { SkyboxBk = "rbxassetid://264908339", SkyboxDn = "rbxassetid://264907909", SkyboxFt = "rbxassetid://264909420", SkyboxLf = "rbxassetid://264909758", SkyboxRt = "rbxassetid://264908886", SkyboxUp = "rbxassetid://264907379" },
	["DaBaby"] = { SkyboxBk = "rbxassetid://7245418472", SkyboxDn = "rbxassetid://7245418472", SkyboxFt = "rbxassetid://7245418472", SkyboxLf = "rbxassetid://7245418472", SkyboxRt = "rbxassetid://7245418472", SkyboxUp = "rbxassetid://7245418472" },
	["Minecraft"] = { SkyboxBk = "rbxassetid://1876545003", SkyboxDn = "rbxassetid://1876544331", SkyboxFt = "rbxassetid://1876542941", SkyboxLf = "rbxassetid://1876543392", SkyboxRt = "rbxassetid://1876543764", SkyboxUp = "rbxassetid://1876544642" },
	["Chill"] = { SkyboxBk = "rbxassetid://5084575798", SkyboxDn = "rbxassetid://5084575916", SkyboxFt = "rbxassetid://5103949679", SkyboxLf = "rbxassetid://5103948542", SkyboxRt = "rbxassetid://5103948784", SkyboxUp = "rbxassetid://5084576400" },
	["Redshift"] = { SkyboxBk = "rbxassetid://401664839", SkyboxDn = "rbxassetid://401664862", SkyboxFt = "rbxassetid://401664960", SkyboxLf = "rbxassetid://401664881", SkyboxRt = "rbxassetid://401664901", SkyboxUp = "rbxassetid://401664936" },
	["Blue Stars"] = { SkyboxBk = "rbxassetid://149397684", SkyboxDn = "rbxassetid://149397686", SkyboxFt = "rbxassetid://149397688", SkyboxLf = "rbxassetid://149397692", SkyboxRt = "rbxassetid://149397697", SkyboxUp = "rbxassetid://149397702" },
	["Blue Aurora"] = { SkyboxBk = "rbxassetid://12063984", SkyboxDn = "rbxassetid://12064107", SkyboxFt = "rbxassetid://12064152", SkyboxLf = "rbxassetid://12064121", SkyboxRt = "rbxassetid://12064115", SkyboxUp = "rbxassetid://12064131" },
}

_V.SKYBOX_PRESET_NAMES = {
	"Default", "Neptune", "Among Us", "Nebula", "Vaporwave", "Clouds",
	"Twilight", "DaBaby", "Minecraft", "Chill", "Redshift", "Blue Stars", "Blue Aurora",
}

_V.activeWeapons = {}
_V.VM_SKIN_MAPPINGS = {
	{ "Assault Rifle", "AKEY-47", true },
	{ "Handgun", "Blaster", true },
	{ "Grenade", "Water Balloon", true },
	{ "Uzi", "Electro Uzi", true },
	{ "Scythe", "Anchor", true },
	{ "Molotov", "Coffee", true },
	{ "Fists", "Pumpkin Claws", true },
	{ "Katana", "Saber", true },
}

_FN.getViewModelsFolder = function()
	local ps = LocalPlayer and LocalPlayer:FindFirstChild("PlayerScripts")
	local assets = ps and ps:FindFirstChild("Assets")
	return assets and assets:FindFirstChild("ViewModels") or nil
end

_FN.swapWeaponSkins = function(normalWeaponName, skinName, state)
	if not normalWeaponName then return false end
	local assetFolder = _FN.getViewModelsFolder()
	if not assetFolder then return false end
	local normalWeapon = assetFolder:FindFirstChild(normalWeaponName)
	if not normalWeapon then return false end

	if state then
		if skinName then
			local skin = assetFolder:FindFirstChild(skinName)
			if not skin then return false end
			normalWeapon:ClearAllChildren()
			for _, child in ipairs(skin:GetChildren()) do
				local ok, newChild = pcall(function() return child:Clone() end)
				if ok and newChild then newChild.Parent = normalWeapon end
			end
			_V.activeWeapons[normalWeaponName] = true
			return true
		end
	else
		_V.activeWeapons[normalWeaponName] = nil
	end
	return false
end

_FN.applyAllViewModelSkins = function()
	if not getgenv().ViewModelSkinSwapEnabled then return end
	pcall(function()
		for _, entry in ipairs(_V.VM_SKIN_MAPPINGS) do
			_FN.swapWeaponSkins(entry[1], entry[2], entry[3])
		end
	end)
end

task.spawn(function()
	while true do
		task.wait(1.5)
		if getgenv().ViewModelSkinSwapEnabled then
			_FN.applyAllViewModelSkins()
		end
	end
end)

_V.originalSkySnapshot = nil

_FN.applySkyboxPreset = function(presetName)
	local preset = _V.SKYBOX_PRESETS[tostring(presetName or "Default")] or _V.SKYBOX_PRESETS["Default"]
	if not preset then return false end
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if not sky then
		sky = Instance.new("Sky")
		sky.Name = "PegasusSky"
		sky.Parent = Lighting
	end
	if not _V.originalSkySnapshot then
		_V.originalSkySnapshot = {
			SkyboxBk = sky.SkyboxBk, SkyboxDn = sky.SkyboxDn, SkyboxFt = sky.SkyboxFt,
			SkyboxLf = sky.SkyboxLf, SkyboxRt = sky.SkyboxRt, SkyboxUp = sky.SkyboxUp,
		}
	end
	sky.SkyboxBk = preset.SkyboxBk
	sky.SkyboxDn = preset.SkyboxDn
	sky.SkyboxFt = preset.SkyboxFt
	sky.SkyboxLf = preset.SkyboxLf
	sky.SkyboxRt = preset.SkyboxRt
	sky.SkyboxUp = preset.SkyboxUp
	return true
end

_FN.updateSkyboxPreset = function()
	if not getgenv().SkyboxPresetEnabled then return end
	pcall(function() _FN.applySkyboxPreset(getgenv().SelectedSkyboxPreset) end)
end

-- =====================================================================
-- UI構築（高自由度コントロール追加）
-- =====================================================================
_V.Window = Library:MakeWindow({
	Name = "Pegasus",
})

_V.MainTab = _V.Window:MakeTab({ Name = "main" })
_V.FarmTab = _V.Window:MakeTab({ Name = "farm" })
_V.VisualsTab = _V.Window:MakeTab({ Name = "visuals" })
_V.CharTab = _V.Window:MakeTab({ Name = "character" })
_V.MiscTab = _V.Window:MakeTab({ Name = "misc" })

-- main タブ
_V.AimSec = _V.MainTab:AddSection("Aimbot & Silent", "Left")
_V.AimSec:AddToggle({
	Name = "Target NPCs (Non-Player)",
	Flag = "TargetNPCs",
	Default = false,
	Callback = function(val) getgenv().TargetNPCsEnabled = val end,
})
_V.AimSec:AddToggle({
	Name = "Head Size Expand",
	Flag = "HeadSizeExpand",
	Default = false,
	Callback = function(val)
		getgenv().HeadSizeExpandEnabled = val
		_FN.updateHeadSizeExpand()
	end,
})
_V.AimSec:AddSlider({
	Name = "Head Size Scale",
	Flag = "HeadSizeScale",
	Min = 1.0,
	Max = 6.0,
	Default = 2.2,
	Increment = 0.2,
	Callback = function(val)
		getgenv().HeadSizeScale = val
		_FN.updateHeadSizeExpand()
	end,
})
_V.AimSec:AddToggle({
	Name = "Team Check",
	Flag = "TeamCheck",
	Default = true,
	Callback = function(val) _V.MATCH_CONFIG.TeamCheckEnabled = val end,
})
_V.AimSec:AddDropdown({
	Name = "Silent Aim Hit Part",
	Flag = "SilentAimTargetPart",
	Values = { "Head", "UpperTorso", "HumanoidRootPart", "LowerTorso", "Random" },
	Default = "Head",
	Callback = function(val) getgenv().SilentAimTargetPart = tostring(val or "Head") end,
})
_V.AimSec:AddSlider({
	Name = "Silent Aim Hit Chance %",
	Flag = "SilentAimHitChance",
	Min = 0,
	Max = 100,
	Default = 100,
	Increment = 5,
	Callback = function(val) getgenv().SilentAimHitChance = val end,
})
_V.AimSec:AddToggle({
	Name = "Silent Aim",
	Flag = "SilentAim",
	Default = false,
	Callback = function(val) getgenv().SilentAimEnabled = val end,
})
_V.AimSec:AddToggle({
	Name = "Silent Hit Auto Shoot",
	Flag = "SilentHitAutoShoot",
	Default = false,
	Callback = function(val) getgenv().SilentHitAutoShoot = val end,
})
_V.AimSec:AddToggle({
	Name = "Silent Hit Wall Check",
	Flag = "SilentHitWallCheck",
	Default = false,
	Callback = function(val) getgenv().SilentHitWallCheck = val end,
})
_V.AimSec:AddSlider({
	Name = "Silent Hit Delay",
	Flag = "SilentHitDelay",
	Min = 0.01,
	Max = 2.0,
	Default = 0.08,
	Increment = 0.02,
	Callback = function(val) getgenv().SilentHitDelay = val end,
})
_V.AimSec:AddDropdown({
	Name = "Aimbot Hit Part",
	Flag = "AimbotTargetPart",
	Values = { "Head", "UpperTorso", "HumanoidRootPart", "LowerTorso", "Random" },
	Default = "Head",
	Callback = function(val) getgenv().AimbotTargetPart = tostring(val or "Head") end,
})
_V.AimSec:AddToggle({
	Name = "Aimbot Wall Check",
	Flag = "AimbotWallCheck",
	Default = true,
	Callback = function(val) getgenv().AimbotWallCheck = val end,
})
_V.AimSec:AddSlider({
	Name = "Aimbot Hit Chance %",
	Flag = "AimbotHitChance",
	Min = 0,
	Max = 100,
	Default = 100,
	Increment = 5,
	Callback = function(val) getgenv().AimbotHitChance = val end,
})
_V.AimSec:AddToggle({
	Name = "Aimbot (Hold LMB)",
	Flag = "Aimbot",
	Default = false,
	Callback = function(val) getgenv().AimbotEnabled = val end,
})
_V.AimSec:AddToggle({
	Name = "FOV Circle",
	Flag = "FovCircle",
	Default = false,
	Callback = function(val) getgenv().FovCircleEnabled = val end,
})
_V.AimSec:AddSlider({
	Name = "FOV Radius",
	Flag = "FovRadius",
	Min = 10,
	Max = 1500,
	Default = 140,
	Increment = 5,
	Callback = function(val) getgenv().AimbotFovRadius = val end,
})
_V.AimSec:AddSlider({
	Name = "Aimbot Smoothness",
	Flag = "Smoothness",
	Min = 0.01,
	Max = 1.0,
	Default = 0.6,
	Increment = 0.01,
	Callback = function(val) getgenv().Smoothness = val end,
})

_V.GunSec = _V.MainTab:AddSection("Weapon & NoSpread", "Right")
_V.GunSec:AddToggle({
	Name = "Gun Mods Master",
	Flag = "GunModMaster",
	Default = false,
	Callback = function(val)
		getgenv().GunModEnabled = val
		if val then
			_FN.runGunModsSweep()
		end
	end,
})
_V.GunSec:AddToggle({
	Name = "No Spread (Zero/Custom)",
	Flag = "NoSpread",
	Default = true,
	Callback = function(val)
		getgenv().GunNoSpread = val
		if val then
			_FN.runGunModsSweep()
			_FN.applyNoSpreadToGcTables()
		end
	end,
})
_V.GunSec:AddSlider({
	Name = "Spread Multiplier (0=None)",
	Flag = "SpreadMultiplier",
	Min = 0.0,
	Max = 1.0,
	Default = 0.0,
	Increment = 0.05,
	Callback = function(val)
		getgenv().GunSpreadMultiplier = val
		_FN.runGunModsSweep()
	end,
})
_V.GunSec:AddToggle({
	Name = "No Recoil",
	Flag = "NoRecoil",
	Default = true,
	Callback = function(val)
		getgenv().GunNoRecoil = val
		_FN.runGunModsSweep()
	end,
})
_V.GunSec:AddSlider({
	Name = "Recoil Multiplier (0=None)",
	Flag = "RecoilMultiplier",
	Min = 0.0,
	Max = 1.0,
	Default = 0.0,
	Increment = 0.05,
	Callback = function(val)
		getgenv().GunRecoilMultiplier = val
		_FN.runGunModsSweep()
	end,
})
_V.GunSec:AddToggle({
	Name = "No Cooldown / Rapid Fire",
	Flag = "NoCooldown",
	Default = true,
	Callback = function(val)
		getgenv().GunInstantCooldown = val
		_FN.runGunModsSweep()
	end,
})
_V.GunSec:AddSlider({
	Name = "Fire Rate Multiplier",
	Flag = "FireRateMultiplier",
	Min = 1.0,
	Max = 10.0,
	Default = 3.0,
	Increment = 0.5,
	Callback = function(val)
		getgenv().GunFireRateMultiplier = val
		_FN.runGunModsSweep()
	end,
})
_V.GunSec:AddToggle({
	Name = "Fast Melee Attack",
	Flag = "MeleeFast",
	Default = false,
	Callback = function(val)
		getgenv().MeleeFastEnabled = val
		_FN.runGunModsSweep()
	end,
})
_V.GunSec:AddSlider({
	Name = "Melee Speed Multiplier",
	Flag = "MeleeSpeedMultiplier",
	Min = 1.0,
	Max = 10.0,
	Default = 3.0,
	Increment = 0.5,
	Callback = function(val)
		getgenv().MeleeSpeedMultiplier = val
		_FN.runGunModsSweep()
	end,
})
_V.GunSec:AddToggle({
	Name = "Fast Bullet Speed",
	Flag = "FastBullet",
	Default = true,
	Callback = function(val) getgenv().GunFastBullet = val end,
})
_V.GunSec:AddToggle({
	Name = "Infinite Ammo / Mag",
	Flag = "InfiniteAmmo",
	Default = false,
	Callback = function(val) getgenv().GunInfiniteAmmo = val end,
})
_V.GunSec:AddToggle({
	Name = "Force Full Auto",
	Flag = "ForceFullAuto",
	Default = false,
	Callback = function(val) getgenv().GunFullAuto = val end,
})
_V.GunSec:AddToggle({
	Name = "StartShooting Mod (Force Hit)",
	Flag = "GunStartShootingMod",
	Default = true,
	Callback = function(val) getgenv().GunStartShootingMod = val end,
})
_V.GunSec:AddButton({
	Name = "Scan & Patch Weapons Now",
	Callback = function()
		_FN.runGunModsSweep()
		_FN.applyNoSpreadToGcTables()
	end,
})
_V.GunSec:AddToggle({
	Name = "Auto Shoot (Crosshair)",
	Flag = "AutoShoot",
	Default = false,
	Callback = function(val) getgenv().AutoShootEnabled = val end,
})
_V.GunSec:AddSlider({
	Name = "Auto Shoot Delay",
	Flag = "AutoShootDelay",
	Min = 0.01,
	Max = 2.0,
	Default = 0.08,
	Increment = 0.02,
	Callback = function(val) getgenv().AutoShootDelay = val end,
})
_V.GunSec:AddToggle({
	Name = "Debug Console Log",
	Flag = "DebugLog",
	Default = false,
	Callback = function(val) getgenv().SilentAimDebug = val end,
})

-- farm タブ
_V.stopHighLockFarm = nil

_V.Farm1Sec = _V.FarmTab:AddSection("Auto Farm 1 (Loop)", "Left")
_V.Farm1Sec:AddToggle({
	Name = "Auto Farm Loop",
	Flag = "AutoFarmLoop",
	Default = false,
	Callback = function(val)
		getgenv().AutoFarmEnabled = val
		if val then
			_V.startAutoFarmLoop()
		else
			_V.stopAutoFarm()
			if type(_V.stopHighLockFarm) == "function" then pcall(_V.stopHighLockFarm) end
		end
	end,
})
_V.Farm1Sec:AddToggle({
	Name = "Anti-Fall Rescue (No Void Death)",
	Flag = "AutoFarmAntiFallGuard",
	Default = true,
	Callback = function(val) getgenv().AutoFarmAntiFallGuard = val end,
})
_V.Farm1Sec:AddToggle({
	Name = "Anti-Void / Hazard Guard",
	Flag = "AutoFarmAntiVoidKill",
	Default = true,
	Callback = function(val) getgenv().AutoFarmAntiVoidKill = val end,
})
_V.Farm1Sec:AddToggle({
	Name = "High-Lock on LMB (Y+8)",
	Flag = "HighLockOnLMB",
	Default = false,
	Callback = function(val)
		getgenv().AutoFarmHighLockOnClick = val
		if not val and type(_V.stopHighLockFarm) == "function" then pcall(_V.stopHighLockFarm) end
	end,
})
_V.Farm1Sec:AddToggle({
	Name = "Auto Farm Auto Fire",
	Flag = "AutoFarmAutoFire",
	Default = true,
	Callback = function(val) getgenv().AutoFarmAutoFire = val end,
})
_V.Farm1Sec:AddToggle({
	Name = "Low-HP Evade & Hazard Guard",
	Flag = "AutoFarmLowHpEvade",
	Default = true,
	Callback = function(val) getgenv().AutoFarmLowHpEvade = val end,
})
_V.Farm1Sec:AddSlider({
	Name = "Auto Farm Retreat HP %",
	Flag = "AutoFarmRetreatHp",
	Min = 10,
	Max = 80,
	Default = 30,
	Increment = 5,
	Callback = function(val) getgenv().AutoFarmRetreatHp = val end,
})
_V.Farm1Sec:AddSlider({
	Name = "Auto Farm Lead Aim",
	Flag = "AutoFarmLeadFactor",
	Min = 0,
	Max = 0.5,
	Default = 0.14,
	Increment = 0.02,
	Callback = function(val) getgenv().AutoFarmLeadFactor = val end,
})
_V.Farm1Sec:AddToggle({
	Name = "Return to Start Pos",
	Flag = "ReturnToStart",
	Default = true,
	Callback = function(val) getgenv().AutoFarmReturnEnabled = val end,
})
_V.Farm1Sec:AddSlider({
	Name = "Random Radius",
	Flag = "RandomRadius",
	Min = 1,
	Max = 120,
	Default = _V.MATCH_CONFIG.AutoFarmMaxRadius,
	Increment = 0.5,
	Callback = function(val) getgenv().AutoFarmMaxRadius = val end,
})
_V.Farm1Sec:AddSlider({
	Name = "Stay Duration",
	Flag = "StayDuration",
	Min = 0.05,
	Max = 30,
	Default = 0.14,
	Increment = 0.01,
	Callback = function(val) getgenv().AutoFarmStayTime = val end,
})
_V.Farm1Sec:AddSlider({
	Name = "Loop Interval",
	Flag = "LoopInterval",
	Min = 0.02,
	Max = 30,
	Default = 0.03,
	Increment = 0.01,
	Callback = function(val) getgenv().AutoFarmLoopInterval = val end,
})

_V.Farm2Sec = _V.FarmTab:AddSection("Auto Farm 2 (Hold RMB)", "Right")
_V.Farm2Sec:AddToggle({
	Name = "Under-Back (Hold Right Click)",
	Flag = "UnderBackHold",
	Default = false,
	Callback = function(val)
		getgenv().UnderBackHoldEnabled = val
		if not val then
			ST.underBackSavedCFrame = nil
			ST.underBackLockedTarget = nil
		end
	end,
})
_V.Farm2Sec:AddToggle({
	Name = "Auto Fire While Holding",
	Flag = "UnderBackFire",
	Default = true,
	Callback = function(val) getgenv().UnderBackAutoFire = val end,
})
_V.Farm2Sec:AddSlider({
	Name = "Auto Fire Delay",
	Flag = "UnderBackFireDelay",
	Min = 0.01,
	Max = 2.0,
	Default = 0.08,
	Increment = 0.02,
	Callback = function(val) getgenv().UnderBackFireDelay = val end,
})
_V.Farm2Sec:AddSlider({
	Name = "Under Offset (Down)",
	Flag = "UnderOffset",
	Min = 0.5,
	Max = 80,
	Default = _V.MATCH_CONFIG.UnderBackYOffset,
	Increment = 0.5,
	Callback = function(val) getgenv().UnderBackYOffset = val end,
})
_V.Farm2Sec:AddSlider({
	Name = "Back Offset (Behind)",
	Flag = "BackOffset",
	Min = 0.5,
	Max = 60,
	Default = _V.MATCH_CONFIG.UnderBackBackOffset,
	Increment = 0.5,
	Callback = function(val) getgenv().UnderBackBackOffset = val end,
})
_V.Farm2Sec:AddLabel("Hold RMB: Under-back + Lock + Fire")
_V.Farm2Sec:AddLabel("Release RMB: Return to start pos")

_V.VoidSpamSec = _V.FarmTab:AddSection("Void Spam (Hidden Attack)", "Right")
_V.VoidSpamSec:AddToggle({
	Name = "Void Spam Enabled",
	Default = false,
	Flag = "VoidSpamEnabled",
	Callback = function(val) getgenv().VoidSpamEnabled = val end,
})
_V.VoidSpamSec:AddSlider({
	Name = "Hide Below Distance",
	Min = 4, Max = 80, Default = 14, Increment = 1,
	Flag = "VoidSpamHideBelow",
	Callback = function(val) getgenv().VoidSpamHideBelow = val end,
})
_V.VoidSpamSec:AddSlider({
	Name = "Hide Horizontal Offset",
	Min = 0, Max = 30, Default = 6, Increment = 0.5,
	Flag = "VoidSpamHideOffset",
	Callback = function(val) getgenv().VoidSpamHideOffset = val end,
})
_V.VoidSpamSec:AddToggle({
	Name = "Void Kill Guard",
	Default = true,
	Flag = "VoidSpamSafeFloorGuard",
	Callback = function(val) getgenv().VoidSpamSafeFloorGuard = val end,
})
_V.VoidSpamSec:AddToggle({
	Name = "Bullet Hit Assist",
	Default = true,
	Flag = "VoidSpamBulletAssist",
	Callback = function(val) getgenv().VoidSpamBulletAssist = val end,
})
_V.VoidSpamSec:AddSlider({
	Name = "Move Delay",
	Min = 0.01, Max = 0.3, Default = 0.04, Increment = 0.01,
	Flag = "VoidSpamMoveDelay",
	Callback = function(val) getgenv().VoidSpamMoveDelay = val end,
})
_V.VoidSpamSec:AddToggle({
	Name = "Random Move Delay",
	Default = true,
	Flag = "VoidSpamRandomDelay",
	Callback = function(val) getgenv().VoidSpamRandomDelay = val end,
})
_V.VoidSpamSec:AddToggle({
	Name = "Void Spam Auto Fire",
	Default = true,
	Flag = "VoidSpamAutoFire",
	Callback = function(val) getgenv().VoidSpamAutoFire = val end,
})
_V.VoidSpamSec:AddSlider({
	Name = "Fire Delay",
	Min = 0.02, Max = 0.3, Default = 0.06, Increment = 0.01,
	Flag = "VoidSpamFireDelay",
	Callback = function(val) getgenv().VoidSpamFireDelay = val end,
})

_V.GhostSec = _V.FarmTab:AddSection("Ghost Body Farm (Fixed View)", "Right")
_V.GhostSec:AddToggle({
	Name = "Ghost Body Farm (Keep View)",
	Flag = "GhostBodyFarm",
	Default = false,
	Callback = function(val)
		getgenv().GhostBodyFarmEnabled = val
		if not val then
			_FN.stopGhostBodyFarm()
			local cam = Workspace.CurrentCamera
			local _, _, _, hum = getCharacterParts(LocalPlayer)
			if cam and hum then
				cam.CameraSubject = hum
				cam.CameraType = Enum.CameraType.Custom
			end
		end
	end,
})
_V.GhostSec:AddToggle({
	Name = "Show 2nd Body Decoy",
	Flag = "GhostDecoy",
	Default = true,
	Callback = function(val)
		getgenv().GhostShowDecoy = val
		if not val then
			_V.destroyGhostDecoy()
		end
	end,
})
_V.GhostSec:AddToggle({
	Name = "Ghost Auto Fire",
	Flag = "GhostAutoFire",
	Default = true,
	Callback = function(val) getgenv().GhostAutoFire = val end,
})
_V.GhostSec:AddSlider({
	Name = "Ghost Orbit Radius",
	Flag = "GhostRadius",
	Min = 1,
	Max = 100,
	Default = 7,
	Increment = 0.5,
	Callback = function(val) getgenv().GhostRadius = val end,
})
_V.GhostSec:AddSlider({
	Name = "Ghost Y Offset",
	Flag = "GhostYOffset",
	Min = -50,
	Max = 60,
	Default = 2,
	Increment = 0.5,
	Callback = function(val) getgenv().GhostYOffset = val end,
})
_V.GhostSec:AddLabel("View stays fixed while body farms")

_V.AiFarmSec = _V.FarmTab:AddSection("AI Smart Farm", "Left")
_V.AiFarmSec:AddToggle({
	Name = "AI Smart Tactical Farm",
	Flag = "AiSmartFarm",
	Default = false,
	Callback = function(val)
		getgenv().AiSmartFarmEnabled = val
	end,
})
_V.AiFarmSec:AddToggle({
	Name = "AI Smart Auto Fire",
	Flag = "AiSmartAutoFire",
	Default = true,
	Callback = function(val)
		getgenv().AiSmartAutoFire = val
	end,
})
_V.AiFarmSec:AddSlider({
	Name = "AI Retreat HP %",
	Flag = "AiSmartRetreatHp",
	Min = 10,
	Max = 80,
	Default = 35,
	Increment = 5,
	Callback = function(val)
		getgenv().AiSmartRetreatHp = val
	end,
})
_V.AiFarmSec:AddSlider({
	Name = "AI Engage Range",
	Flag = "AiSmartEngageRange",
	Min = 30,
	Max = 300,
	Default = 140,
	Increment = 10,
	Callback = function(val)
		getgenv().AiSmartEngageRange = val
	end,
})
_V.AiFarmSec:AddLabel("AI flanks, kites low HP, avoids deflect")

-- visuals タブ
_V.VisSec = _V.VisualsTab:AddSection("Visuals & ESP", "Left")
_V.VisSec:AddToggle({
	Name = "Enemy ESP (Highlight)",
	Flag = "EnemyESP",
	Default = false,
	Callback = function(val)
		getgenv().ESPEnabled = val
		_FN.updateESP()
	end,
})
_V.VisSec:AddToggle({
	Name = "Enemy Info (Name / HP / Dist / Wep)",
	Flag = "ESPInfo",
	Default = true,
	Callback = function(val)
		getgenv().ESPInfoEnabled = val
		_FN.updateESP()
	end,
})
_V.VisSec:AddToggle({
	Name = "ESP Show Name",
	Flag = "ESPShowName",
	Default = true,
	Callback = function(val) getgenv().ESPShowName = val end,
})
_V.VisSec:AddToggle({
	Name = "ESP Show Health",
	Flag = "ESPShowHealth",
	Default = true,
	Callback = function(val) getgenv().ESPShowHealth = val end,
})
_V.VisSec:AddToggle({
	Name = "ESP Show Distance",
	Flag = "ESPShowDistance",
	Default = true,
	Callback = function(val) getgenv().ESPShowDistance = val end,
})
_V.VisSec:AddToggle({
	Name = "ESP Show Weapon",
	Flag = "ESPShowWeapon",
	Default = true,
	Callback = function(val) getgenv().ESPShowWeapon = val end,
})
_V.VisSec:AddDropdown({
	Name = "ESP Color Mode",
	Flag = "ESPColorMode",
	Values = { "Status", "Visibility" },
	Default = "Status",
	Callback = function(val) getgenv().ESPColorMode = tostring(val or "Status") end,
})
_V.VisSec:AddSlider({
	Name = "ESP Max Distance",
	Flag = "ESPMaxDistance",
	Min = 100,
	Max = 5000,
	Default = 1500,
	Increment = 50,
	Callback = function(val) getgenv().ESPMaxDistance = val end,
})
_V.VisSec:AddSlider({
	Name = "ESP Text Size",
	Flag = "ESPTextSize",
	Min = 9,
	Max = 24,
	Default = 12,
	Increment = 1,
	Callback = function(val) getgenv().ESPTextSize = val end,
})
_V.VisSec:AddToggle({
	Name = "Enemy Tracers (Lines)",
	Flag = "Tracers",
	Default = false,
	Callback = function(val)
		getgenv().TracersEnabled = val
		if not val then
			_V.clearTracers()
		end
	end,
})
_V.VisSec:AddToggle({
	Name = "Anti Flashbang",
	Flag = "AntiFlash",
	Default = false,
	Callback = function(val)
		getgenv().AntiFlashEnabled = val
		_FN.applyAntiFlashAndSmoke()
	end,
})
_V.VisSec:AddToggle({
	Name = "Anti Smoke Screen",
	Flag = "AntiSmoke",
	Default = false,
	Callback = function(val)
		getgenv().AntiSmokeEnabled = val
		_FN.applyAntiFlashAndSmoke()
	end,
})
_V.VisSec:AddToggle({
	Name = "Remove Camera Shake",
	Flag = "RemoveCameraShake",
	Default = false,
	Callback = function(val)
		getgenv().RemoveCameraShakeEnabled = val
		_FN.applyCameraAndVisualMods()
	end,
})
_V.VisSec:AddToggle({
	Name = "Custom Camera FOV",
	Flag = "CustomFovEnabled",
	Default = false,
	Callback = function(val)
		getgenv().CustomFovEnabled = val
		_FN.applyCameraAndVisualMods()
	end,
})
_V.VisSec:AddSlider({
	Name = "Camera FOV Value",
	Flag = "CustomFovValue",
	Min = 50,
	Max = 120,
	Default = 80,
	Increment = 1,
	Callback = function(val)
		getgenv().CustomFovValue = val
		_FN.applyCameraAndVisualMods()
	end,
})
_V.VisSec:AddToggle({
	Name = "Third Person Override",
	Flag = "ThirdPersonEnabled",
	Default = false,
	Callback = function(val)
		getgenv().ThirdPersonEnabled = val
		_FN.applyCameraAndVisualMods()
	end,
})
_V.VisSec:AddSlider({
	Name = "Third Person Distance",
	Flag = "ThirdPersonDistance",
	Min = 3,
	Max = 25,
	Default = 8,
	Increment = 0.5,
	Callback = function(val)
		getgenv().ThirdPersonDistance = val
		_FN.applyCameraAndVisualMods()
	end,
})

_V.SkinChangerSec = _V.VisualsTab:AddSection("Skin Changer & Visuals", "Right")
_V.SkinChangerSec:AddToggle({
	Name = "Unlock All Cosmetics (Master)",
	Flag = "SkinChangerMaster",
	Default = true,
	Callback = function(val)
		getgenv().SkinChangerEnabled = val
	end,
})
_V.SkinChangerSec:AddToggle({
	Name = "Persist Skin Config",
	Flag = "SkinChangerPersist",
	Default = true,
	Callback = function(val)
		getgenv().SkinChangerPersist = val
	end,
})
_V.SkinChangerSec:AddToggle({
	Name = "Custom Finisher Override",
	Flag = "SkinChangerFinisher",
	Default = true,
	Callback = function(val)
		getgenv().SkinChangerFinisher = val
	end,
})
_V.SkinChangerSec:AddToggle({
	Name = "Profile Skin Display",
	Flag = "SkinChangerProfile",
	Default = true,
	Callback = function(val)
		getgenv().SkinChangerProfile = val
	end,
})
_V.SkinChangerSec:AddToggle({
	Name = "ViewModel Skin Swap (Auto)",
	Flag = "ViewModelSkinSwap",
	Default = true,
	Callback = function(val)
		getgenv().ViewModelSkinSwapEnabled = val
		if val then
			_FN.applyAllViewModelSkins()
		end
	end,
})
_V.SkinChangerSec:AddButton({
	Name = "Apply ViewModel Skins Now",
	Callback = function()
		getgenv().ViewModelSkinSwapEnabled = true
		_FN.applyAllViewModelSkins()
	end,
})
_V.SkinChangerSec:AddToggle({
	Name = "Skybox Presets Enabled",
	Flag = "SkyboxEnabled",
	Default = false,
	Callback = function(val)
		getgenv().SkyboxPresetEnabled = val
		if val then
			_FN.updateSkyboxPreset()
		end
	end,
})
_V.SkinChangerSec:AddDropdown({
	Name = "Skybox Preset",
	Flag = "SkyboxPreset",
	Values = _V.SKYBOX_PRESET_NAMES,
	Default = "Default",
	Callback = function(val)
		getgenv().SelectedSkyboxPreset = tostring(val or "Default")
		if getgenv().SkyboxPresetEnabled then
			_FN.updateSkyboxPreset()
		end
	end,
})
_V.SkinChangerSec:AddButton({
	Name = "Apply Skybox Now",
	Callback = function()
		getgenv().SkyboxPresetEnabled = true
		_FN.updateSkyboxPreset()
	end,
})

-- character タブ
_V.CharSec = _V.CharTab:AddSection("Character & Movement", "Left")
_V.CharSec:AddToggle({
	Name = "Infinite Jump",
	Flag = "InfiniteJump",
	Default = false,
	Callback = function(val) getgenv().InfiniteJumpEnabled = val end,
})
_V.CharSec:AddToggle({
	Name = "Auto Bhop",
	Flag = "Bhop",
	Default = false,
	Callback = function(val) getgenv().BhopEnabled = val end,
})
_V.CharSec:AddToggle({
	Name = "NoClip",
	Flag = "NoClip",
	Default = false,
	Callback = function(val)
		getgenv().NoClipEnabled = val
		if not val then
			_V.restoreNoClip()
		end
	end,
})
_V.CharSec:AddToggle({
	Name = "CFrame Walk",
	Flag = "CFrameWalk",
	Default = false,
	Callback = function(val) getgenv().CFrameWalkEnabled = val end,
})
_V.CharSec:AddSlider({
	Name = "CFrame Speed",
	Flag = "CFrameSpeed",
	Min = 0.05,
	Max = 5,
	Default = 0.25,
	Increment = 0.05,
	Callback = function(val) getgenv().CFrameWalkSpeed = val end,
})
_V.CharSec:AddToggle({
	Name = "Custom WalkSpeed",
	Flag = "CustomWalkSpeed",
	Default = false,
	Callback = function(val) getgenv().WalkSpeedOverrideEnabled = val end,
})
_V.CharSec:AddSlider({
	Name = "WalkSpeed",
	Flag = "WalkSpeed",
	Min = 8,
	Max = 200,
	Default = 16,
	Increment = 1,
	Callback = function(val) getgenv().WalkSpeedValue = val end,
})
_V.CharSec:AddToggle({
	Name = "Custom JumpPower",
	Flag = "CustomJumpPower",
	Default = false,
	Callback = function(val) getgenv().JumpPowerOverrideEnabled = val end,
})
_V.CharSec:AddSlider({
	Name = "JumpPower",
	Flag = "JumpPower",
	Min = 16,
	Max = 250,
	Default = 50,
	Increment = 1,
	Callback = function(val) getgenv().JumpPowerValue = val end,
})
_V.CharSec:AddSlider({
	Name = "Slide Speed Multiplier",
	Flag = "SlideSpeedMultiplier",
	Min = 1.0,
	Max = 5.0,
	Default = 1.0,
	Increment = 0.2,
	Callback = function(val) getgenv().SlideSpeedMultiplier = val end,
})
_V.CharSec:AddSlider({
	Name = "Slide Duration Override (s)",
	Flag = "SlideDurationOverride",
	Min = 0.0,
	Max = 5.0,
	Default = 0.0,
	Increment = 0.2,
	Callback = function(val) getgenv().SlideDurationOverride = val end,
})
_V.CharSec:AddToggle({
	Name = "Directional Slide (Move Dir)",
	Flag = "DirectionalSlideEnabled",
	Default = false,
	Callback = function(val) getgenv().DirectionalSlideEnabled = val end,
})
_V.CharSec:AddToggle({
	Name = "Fly (WASD + Space/Ctrl)",
	Flag = "Fly",
	Default = false,
	Callback = function(val)
		getgenv().FlyEnabled = val
		if not val then
			_V.stopFly()
		end
	end,
})
_V.CharSec:AddSlider({
	Name = "Fly Speed",
	Flag = "FlySpeed",
	Min = 10,
	Max = 250,
	Default = 60,
	Increment = 5,
	Callback = function(val) getgenv().FlySpeed = val end,
})
_V.CharSec:AddToggle({
	Name = "Stack Body Parts (1 Spot)",
	Flag = "StackBodyParts",
	Default = false,
	Callback = function(val) getgenv().StackBodyPartsEnabled = val end,
})
_V.CharSec:AddSlider({
	Name = "Stack Parts Y Offset",
	Flag = "StackPartsYOffset",
	Min = -20,
	Max = 20,
	Default = 0,
	Increment = 0.5,
	Callback = function(val) getgenv().StackBodyPartsYOffset = val end,
})
_V.CharSec:AddToggle({
	Name = "Bury Body Underground (Hide)",
	Flag = "BuryBodyUnderground",
	Default = false,
	Callback = function(val)
		getgenv().BuryBodyUndergroundEnabled = val
		if not val then
			_V.restoreBuriedBody()
		end
	end,
})
_V.CharSec:AddSlider({
	Name = "Bury Depth (Down)",
	Flag = "BuryDepth",
	Min = 2,
	Max = 60,
	Default = 14,
	Increment = 1,
	Callback = function(val) getgenv().BuryDepth = val end,
})

_V.CounterSec = _V.CharTab:AddSection("Anti-Farm & Counters", "Right")
_V.CounterSec:AddToggle({
	Name = "Anti-Backstab / Knife",
	Flag = "AntiBackstab",
	Default = false,
	Callback = function(val) getgenv().AntiBackstabEnabled = val end,
})
_V.CounterSec:AddSlider({
	Name = "Knife Threat Range",
	Flag = "KnifeRange",
	Min = 5,
	Max = 35,
	Default = 12,
	Increment = 1,
	Callback = function(val) getgenv().AntiBackstabRange = val end,
})
_V.CounterSec:AddToggle({
	Name = "Anti-Katana Deflect",
	Flag = "AntiKatanaDeflect",
	Default = false,
	Callback = function(val) getgenv().AntiDeflectEnabled = val end,
})
_V.CounterSec:AddToggle({
	Name = "Anti-Enemy AutoFarm",
	Flag = "AntiEnemyFarm",
	Default = false,
	Callback = function(val) getgenv().AntiEnemyFarmEnabled = val end,
})
_V.CounterSec:AddToggle({
	Name = "Dodge on Enemy Shot",
	Flag = "DodgeOnShot",
	Default = false,
	Callback = function(val)
		getgenv().EnemyShotReturnEnabled = val
		if not val then
			ST.dodgeRestoreActive = false
			ST.dodgeSavedCFrame = nil
		end
	end,
})
_V.CounterSec:AddSlider({
	Name = "Shot Return Time (s)",
	Flag = "ShotReturnTime",
	Min = 0.1,
	Max = 3.0,
	Default = 0.45,
	Increment = 0.05,
	Callback = function(val) getgenv().EnemyShotReturnDuration = val end,
})
_V.CounterSec:AddToggle({
	Name = "Body Angle Tilt",
	Flag = "BodyAngleTilt",
	Default = false,
	Callback = function(val) getgenv().BodyAngleEnabled = val end,
})
_V.CounterSec:AddSlider({
	Name = "Body Tilt Angle",
	Flag = "BodyTiltAngle",
	Min = -90,
	Max = 90,
	Default = 35,
	Increment = 1,
	Callback = function(val) getgenv().BodyTiltDeg = val end,
})
_V.CounterSec:AddToggle({
	Name = "Spinbot / Anti-Aim",
	Flag = "Spinbot",
	Default = false,
	Callback = function(val) getgenv().SpinbotEnabled = val end,
})
_V.CounterSec:AddSlider({
	Name = "Spinbot Speed",
	Flag = "SpinbotSpeed",
	Min = 1,
	Max = 60,
	Default = 24,
	Increment = 1,
	Callback = function(val) getgenv().SpinbotSpeed = val end,
})

-- misc タブ
_V.MiscLeftSec = _V.MiscTab:AddSection("Emote & Server", "Left")
_V.MiscLeftSec:AddToggle({
	Name = "Loop Emote",
	Flag = "LoopEmote",
	Default = false,
	Callback = function(val)
		getgenv().LoopEmoteEnabled = val
		if not val then
			_FN.stopEmote()
		end
	end,
})
_V.MiscLeftSec:AddTextbox({
	Name = "Emote Animation ID",
	Flag = "EmoteId",
	Default = "507771019",
	TextDisappear = false,
	Callback = function(val)
		getgenv().EmoteAssetId = tostring(val or "")
		if getgenv().LoopEmoteEnabled then
			_FN.stopEmote()
		end
	end,
})
_V.MiscLeftSec:AddToggle({
	Name = "Require In-Match",
	Flag = "RequireInMatch",
	Default = false,
	Callback = function(val) _V.MATCH_CONFIG.RequireInMatch = val end,
})
_V.MiscLeftSec:AddToggle({
	Name = "Strict Ally Protection",
	Flag = "StrictAllyProtection",
	Default = true,
	Callback = function(val) getgenv().StrictAllyProtection = val end,
})
_V.MiscLeftSec:AddTextbox({
	Name = "Add/Remove Ally Name (Any #)",
	Flag = "CustomAllyInput",
	Default = "",
	TextDisappear = true,
	Callback = function(val)
		local trimmed = string.gsub(tostring(val or ""), "^%s*(.-)%s*$", "%1")
		if trimmed ~= "" then
			local added, key = _FN.toggleCustomAlly(trimmed)
			_FN.refreshAllyStatusLabel()
			_V.setConfigStatus((added and "Added ally: " or "Removed ally: ") .. key)
		end
	end,
})
_V.allyStatusLabel = _V.MiscLeftSec:AddLabel(_FN.getCustomAllySummaryText())
_V.MiscLeftSec:AddButton({
	Name = "Clear Custom Ally List",
	Callback = function()
		getgenv().CustomAllyNames = {}
		_FN.refreshAllyStatusLabel()
		_V.setConfigStatus("Cleared custom ally list")
	end,
})
_V.MiscLeftSec:AddToggle({
	Name = "Lobby & Spawn SafeGuard",
	Flag = "LobbySafeGuard",
	Default = true,
	Callback = function(val) getgenv().LobbySafeGuardEnabled = val end,
})
_V.MiscLeftSec:AddSlider({
	Name = "Spawn Grace Seconds",
	Flag = "SpawnGraceSeconds",
	Min = 0,
	Max = 10,
	Default = 3.5,
	Increment = 0.5,
	Callback = function(val) getgenv().SpawnGraceSeconds = val end,
})
_V.MiscLeftSec:AddToggle({
	Name = "Auto Pause Farm in Lobby",
	Flag = "AutoPauseFarmInLobby",
	Default = true,
	Callback = function(val) getgenv().AutoPauseFarmInLobby = val end,
})
_V.MiscLeftSec:AddToggle({
	Name = "Map / Spawn Jump Guard",
	Flag = "SpawnMapTeleportGuard",
	Default = true,
	Callback = function(val) getgenv().SpawnMapTeleportGuard = val end,
})
_V.MiscLeftSec:AddToggle({
	Name = "Block Young/Small Char",
	Flag = "BlockYoungOrSmallChar",
	Default = false,
	Callback = function(val)
		getgenv().BlockYoungOrSmallChar = val
		if val and _FN.isCharacterTooYoungOrSmall() then
			_V.pauseCombatAndFarmForLobbyOrSpawn()
		end
	end,
})
_V.MiscLeftSec:AddToggle({
	Name = "Cheat Pause Key Toggle",
	Flag = "CheatKeyToggleEnabled",
	Default = true,
	Callback = function(val) getgenv().CheatKeyToggleEnabled = val end,
})
_V.MiscLeftSec:AddTextbox({
	Name = "Pause Key (e.g. F6, F7, G)",
	Flag = "CheatToggleKeyName",
	Default = "F6",
	TextDisappear = false,
	Callback = function(val)
		local cleaned = string.gsub(tostring(val or "F6"), "^%s*(.-)%s*$", "%1")
		if cleaned == "" then cleaned = "F6" end
		getgenv().CheatToggleKeyName = cleaned
		_V.setConfigStatus("Pause Key set: " .. cleaned)
	end,
})
_V.MiscLeftSec:AddButton({
	Name = "Pause / Resume All Cheats Now",
	Callback = function()
		_FN.toggleCheatMasterByKey()
	end,
})
_V.MiscLeftSec:AddButton({
	Name = "ENABLE ALL FEATURES NOW",
	Callback = function()
		if _FN.enableAllHubFeatures() then
			_V.setConfigStatus("ALL FEATURES ENABLED")
		else
			_V.setConfigStatus("Blocked by Young/Small guard")
		end
	end,
})
_V.MiscLeftSec:AddDropdown({
	Name = "Device / Plane Mode",
	Flag = "DeviceSpoofMode",
	Values = { "None", "Mobile", "Console", "Desktop", "Airplane" },
	Default = "None",
	Callback = function(val) _FN.applyDeviceSpoof(val) end,
})
_V.MiscLeftSec:AddToggle({
	Name = "Airplane Flight Assist",
	Flag = "AirplaneFlightAssist",
	Default = true,
	Callback = function(val)
		getgenv().AirplaneFlightAssist = val
		if not val then _FN.stopAirplaneMode() end
	end,
})
_V.MiscLeftSec:AddSlider({
	Name = "Airplane Speed",
	Flag = "AirplaneSpeed",
	Min = 30,
	Max = 250,
	Default = 95,
	Increment = 5,
	Callback = function(val) getgenv().AirplaneSpeed = val end,
})
_V.MiscLeftSec:AddButton({
	Name = "Server Hop",
	Callback = _FN.hopServer,
})

_V.AntiBanSec = _V.MiscTab:AddSection("Anti-Ban Protection", "Right")
_V.AntiBanSec:AddToggle({
	Name = "Anti-Ban Shield (Kick/AC)",
	Flag = "AntiBan",
	Default = false,
	Callback = function(val)
		getgenv().AntiBanEnabled = val
		_FN.setupAntiBanHooks()
		if val then
			_FN.updateAntiBanSafeClamp()
			_V.setConfigStatus("Anti-Ban Shield ON")
		else
			_V.setConfigStatus("Anti-Ban Shield OFF")
		end
	end,
})
_V.AntiBanSec:AddToggle({
	Name = "Safe Limit Clamp (Anti-Detect)",
	Flag = "AntiBanSafeMode",
	Default = true,
	Callback = function(val)
		getgenv().AntiBanSafeMode = val
		if val and getgenv().AntiBanEnabled then
			_FN.updateAntiBanSafeClamp()
		end
	end,
})
_V.AntiBanSec:AddToggle({
	Name = "Block Forced Teleport",
	Flag = "AntiBanBlockTeleport",
	Default = false,
	Callback = function(val)
		getgenv().AntiBanBlockTeleport = val
	end,
})
_V.AntiBanSec:AddLabel("Blocks Kick & flags suspicious remotes")

_V.ConfigSec = _V.MiscTab:AddSection("Config Save / Load", "Right")
_V.ConfigSec:AddTextbox({
	Name = "Config Slot Name",
	Flag = "ConfigSlot",
	Default = "default",
	TextDisappear = false,
	Callback = function(val)
		getgenv().ConfigSlotName = tostring(val or "default")
	end,
})
_V.ConfigSec:AddButton({
	Name = "Save Config",
	Callback = function()
		_FN.saveConfig(getgenv().ConfigSlotName)
	end,
})
_V.ConfigSec:AddButton({
	Name = "Load Config",
	Callback = function()
		_FN.loadConfig(getgenv().ConfigSlotName)
	end,
})
_V.ConfigSec:AddButton({
	Name = "Delete Config",
	Callback = function()
		_FN.deleteConfig(getgenv().ConfigSlotName)
	end,
})
_V.configStatusLabel = _V.ConfigSec:AddLabel("Status: Ready")

-- =====================================================================
-- 入力・キャラクター・メインループ
-- =====================================================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.RightShift then
		_FN.toggleHubVisibility()
		return
	end
	if not gameProcessed and getgenv().CheatKeyToggleEnabled then
		local targetKey = _FN.resolveKeyCodeFromName(getgenv().CheatToggleKeyName)
		if input.KeyCode == targetKey then
			_FN.toggleCheatMasterByKey()
			return
		end
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		ST.isMouseHeld = true
		if getgenv().AutoFarmHighLockOnClick and _V.isMatchActive() and not (getgenv().LobbySafeGuardEnabled ~= false and _FN.isInSpawnGracePeriod()) then
			-- クリック時高所ロック補助
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		ST.isRightMouseHeld = true
	elseif input.KeyCode == Enum.KeyCode.Space and getgenv().InfiniteJumpEnabled and _V.isMatchActive() then
		local _, _, _, humanoid = getCharacterParts(LocalPlayer)
		if humanoid and humanoid.Health > 0 then
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		ST.isMouseHeld = false
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		ST.isRightMouseHeld = false
	end
end)

_FN.bindCharacter = function(char)
	if not char then
		return
	end
	_V.lastSpawnClock = os.clock()
	_V.lastObservedHrpPos = nil
	ST.underBackSavedCFrame = nil
	ST.underBackLockedTarget = nil
	ST.dodgeRestoreActive = false
	ST.dodgeSavedCFrame = nil
	_V.buriedSavedHrpCf = nil
	_V.ghostAnchorCFrame = nil

	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
	if hum then
		hum.Died:Connect(function()
			_V.pauseCombatAndFarmForLobbyOrSpawn()
		end)
		hum.StateChanged:Connect(function(_, newState)
			if newState == Enum.HumanoidStateType.Dead then
				_V.pauseCombatAndFarmForLobbyOrSpawn()
			end
		end)
	end

	task.defer(function()
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp and not _FN.isLobbyTeamOrState() then
			_V.currentMatchStartCFrame = hrp.CFrame
			_V.lastKnownSafeFloorPos = hrp.Position
			_V.lastKnownSafeCFrame = hrp.CFrame
		end
	end)

	char.ChildAdded:Connect(function(child)
		if child:IsA("Tool") and getgenv().GunModEnabled and _V.isMatchActive() then
			_FN.applyGunModsToTool(child)
		end
	end)
end

if LocalPlayer.Character then
	_FN.bindCharacter(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(_FN.bindCharacter)

_V.lastEspUpdate = 0
_V.lastDirectionSlideClock = 0


_V.highLockActive = false
_V.highLockSavedCf = nil
_V.lastHighLockFire = 0

_V.stopHighLockFarm = function()
	if _V.highLockActive then
		_V.highLockActive = false
		if _V.highLockSavedCf and getgenv().AutoFarmReturnEnabled and _FN.isAlive(LocalPlayer) and _V.isMatchActive() then
			local _, myHrp = getCharacterParts(LocalPlayer)
			if myHrp then
				pcall(function()
					myHrp.AssemblyLinearVelocity = Vector3.zero
					myHrp.CFrame = _V.highLockSavedCf
				end)
			end
		end
	end
	_V.highLockSavedCf = nil
end

_FN.updateHighLockOnClick = function()
	local active = getgenv().AutoFarmHighLockOnClick
		and ST.isMouseHeld
		and _V.isMatchActive()
		and not (getgenv().LobbySafeGuardEnabled ~= false and _FN.isInSpawnGracePeriod())
		and _FN.isAlive(LocalPlayer)

	if not active then
		if _V.highLockActive then
			_V.stopHighLockFarm()
		end
		return
	end

	local _, myHrp = getCharacterParts(LocalPlayer)
	if not myHrp then return end

	if not _V.highLockSavedCf then
		_V.highLockSavedCf = _V.lastKnownSafeCFrame or myHrp.CFrame
	end
	_V.highLockActive = true

	local target = (type(_FN.getSmartAutoFarmTarget) == "function" and _FN.getSmartAutoFarmTarget()) or _FN.getNearestEnemyPlayer()
	if target and _FN.isAlive(target) then
		local tChar, tHrp = getCharacterParts(target)
		local aimPart = getTargetAimPart(target)
		if tChar and tHrp and aimPart then
			local yOff = tonumber(getgenv().AutoFarmHighYOffset) or 8
			local desiredOff = Vector3.new(0, yOff, 0)
			local safePos = _FN.getSafeNearPosition(tChar, tHrp, desiredOff)
			if _FN.isPositionNearHazard(safePos, 7.0) and _V.lastKnownSafeFloorPos then
				safePos = _V.lastKnownSafeFloorPos + Vector3.new(0, 3.5, 0)
			end
			local aimPos = _FN.getPredictedAimPos(tChar, tHrp, aimPart)
			pcall(function()
				myHrp.AssemblyLinearVelocity = Vector3.zero
				myHrp.CFrame = CFrame.lookAt(safePos, aimPos)
				local cam = Workspace.CurrentCamera
				if cam then
					cam.CFrame = CFrame.lookAt(cam.CFrame.Position, aimPos)
				end
			end)
			if getgenv().AutoFarmAutoFire then
				local now = os.clock()
				local delaySec = math.max(0.02, tonumber(getgenv().AutoFarmFireDelay) or 0.06)
				if now - _V.lastHighLockFire >= delaySec then
					_V.lastHighLockFire = now
					_FN.triggerPrimaryFire()
				end
			end
		end
	end
end


_FN.syncGhostDecoy = function(anchorCf)
	if not getgenv().GhostBodyFarmEnabled or not getgenv().GhostShowDecoy or not anchorCf or not _V.isMatchActive() then
		_V.destroyGhostDecoy()
		return
	end
	local myChar = LocalPlayer and LocalPlayer.Character
	if not myChar then return end

	if not _V.ghostDecoyModel or not _V.ghostDecoyModel.Parent then
		_V.destroyGhostDecoy()
		local okM, mdl = pcall(function()
			local m = Instance.new("Model")
			m.Name = "PegasusGhostDecoy"
			local hrp = Instance.new("Part")
			hrp.Name = "HumanoidRootPart"
			hrp.Size = Vector3.new(2, 2, 1)
			hrp.Anchored = true
			hrp.CanCollide = false
			hrp.Transparency = 0.55
			hrp.Material = Enum.Material.Neon
			hrp.Color = _V.THEME.Accent
			hrp.Parent = m
			m.PrimaryPart = hrp

			local head = Instance.new("Part")
			head.Name = "Head"
			head.Size = Vector3.new(1.2, 1.2, 1.2)
			head.Anchored = true
			head.CanCollide = false
			head.Transparency = 0.5
			head.Material = Enum.Material.Neon
			head.Color = _V.THEME.Accent
			head.CFrame = hrp.CFrame * CFrame.new(0, 1.6, 0)
			head.Parent = m

			m.Parent = Workspace
			return m
		end)
		if okM and mdl then
			_V.ghostDecoyModel = mdl
		end
	end

	if _V.ghostDecoyModel and _V.ghostDecoyModel.PrimaryPart then
		pcall(function()
			_V.ghostDecoyModel:PivotTo(anchorCf)
		end)
	end
end

RunService.RenderStepped:Connect(function(dt)
	if getgenv().CheatPausedByKey then
		_FN.updateFovCircle()
		return
	end

	_FN.updateSpawnAndMapTransitionTracker()
	_FN.updateSafeFloorCache()
	_FN.preventFallOrVoidDeath(_V.lastKnownSafeFloorPos)

	if getgenv().BlockYoungOrSmallChar and _FN.isCharacterTooYoungOrSmall() then
		_V.pauseCombatAndFarmForLobbyOrSpawn()
		_FN.updateFovCircle()
		return
	end

	if getgenv().AutoPauseFarmInLobby ~= false and _FN.isLobbyTeamOrState() then
		_V.pauseCombatAndFarmForLobbyOrSpawn()
	end

	if getgenv().AutoFarmEnabled and _V.isMatchActive() and not ST.autoFarmActive and not (getgenv().LobbySafeGuardEnabled ~= false and _FN.isInSpawnGracePeriod()) then
		_V.startAutoFarmLoop()
	end

	_FN.updateAntiBanSafeClamp()
	_FN.installMechanicsControllerHooks()
	_FN.applyCameraAndVisualMods()
	_FN.applyAntiFlashAndSmoke()
	_FN.updateFovCircle()
	_FN.updateEnemyFarmTracker(dt)
	_FN.updateAntiBackstab()
	_FN.updateEnemyShotReturn()
	_FN.updateUnderBackHold()
	_FN.updateGhostBodyFarm(dt)
	_FN.updateHighLockOnClick()
	_FN.syncGhostDecoy(_V.ghostAnchorCFrame)
		_FN.updateVoidSpam()
	_FN.updateAiSmartFarm(dt)
	_FN.updateStackBodyParts()
	_FN.updateBuryBodyUnderground()
	_FN.updateAirplaneMode()
	_FN.updateHeadSizeExpand()

	-- Directional Slide（test.txt方式）
	if getgenv().DirectionalSlideEnabled and _V.isMatchActive() then
		local now = os.clock()
		if now - _V.lastDirectionSlideClock >= 0.03 then
			_V.lastDirectionSlideClock = now
			local mc = GameRefs.MechanicsController
			local _, hrp = getCharacterParts(LocalPlayer)
			if type(mc) == "table" and mc.IsSliding and hrp then
				local f = mc.LocalFighter
				if type(f) == "table" and type(f.GetMoveVector) == "function" then
					local ok, mv = pcall(f.GetMoveVector, f, true, true, hrp.CFrame.LookVector)
					if ok and typeof(mv) == "Vector3" then
						local flat = Vector3.new(mv.X, 0, mv.Z)
						if flat.Magnitude > 0.05 then
							local dir = flat.Unit
							hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + dir)
							if mc._sliding_velocity and mc._sliding_velocity.Parent then
								local curV = mc._sliding_velocity.Velocity
								local spd = math.max(Vector3.new(curV.X, 0, curV.Z).Magnitude, 16)
								mc._sliding_velocity.Velocity = dir * spd + Vector3.new(0, curV.Y, 0)
							end
						end
					end
				end
			end
		end
	end

	local now = os.clock()
	if now - _V.lastEspUpdate >= 0.08 then
		_V.lastEspUpdate = now
		_FN.updateESP()
		_FN.updateTracers()
	end

	if getgenv().CFrameWalkEnabled and _V.isMatchActive() and not ST.dodgeRestoreActive then
		local char, hrp, _, humanoid = getCharacterParts(LocalPlayer)
		if char and hrp and humanoid and humanoid.Health > 0 and humanoid.MoveDirection.Magnitude > 0.01 then
			local stepDist = tonumber(getgenv().CFrameWalkSpeed) or 0.25
			hrp.CFrame = hrp.CFrame + (humanoid.MoveDirection.Unit * stepDist)
		end
	end

	if getgenv().BhopEnabled and _V.isMatchActive() then
		local _, _, _, humanoid = getCharacterParts(LocalPlayer)
		if humanoid and humanoid.Health > 0 and humanoid.MoveDirection.Magnitude > 0.01 and humanoid.FloorMaterial ~= Enum.Material.Air then
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end

	if getgenv().NoClipEnabled and _V.isMatchActive() then
		_FN.applyNoClip()
	else
		_V.restoreNoClip()
	end

	_FN.updateFly()
	_FN.applyBodyAngle()
	_FN.applySpinbot(dt)
	_FN.applyMovementOverrides()
	_FN.updateLoopEmote()
	_FN.updateSilentHitAutoShoot()
	_FN.updateAutoShoot()

	if getgenv().AimbotEnabled and ST.isMouseHeld and _V.isMatchActive() and not ST.dodgeRestoreActive then
		local camera = Workspace.CurrentCamera
		local targetPart = _FN.getAimbotTarget()
		if camera and targetPart then
			local aimPos = targetPart.Position
			local camPos = camera.CFrame.Position
			local targetCFrame = CFrame.new(camPos, aimPos)

			if tostring(getgenv().AimbotMode) == "MimicRotation" and type(GameRefs.CameraController) == "table" and type(GameRefs.CameraController.MimicRotation) == "function" then
				local alpha = math.clamp(tonumber(getgenv().Smoothness) or 0.6, 0.05, 1)
				local rot = camera.CFrame.Rotation:Lerp(targetCFrame.Rotation, alpha)
				pcall(GameRefs.CameraController.MimicRotation, GameRefs.CameraController, rot)
			else
				local rawSmooth = tonumber(getgenv().Smoothness) or 0.6
				local alpha = math.clamp(1 - (rawSmooth * 0.85), 0.05, 1)
				camera.CFrame = camera.CFrame:Lerp(targetCFrame, alpha)
			end
		end
	end
end)


task.spawn(function()
	task.wait(0.8)
	if getgenv().AutoLoadConfig and type(_FN.loadConfig) == "function" then
		pcall(function()
			_FN.loadConfig(getgenv().ConfigSlotName or "default")
		end)
	end
end)
