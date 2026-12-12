-- WindUI 模块：直接使用外部已有的 Window
do
	local RS = game:GetService("RunService")
	local lp = game.Players.LocalPlayer
	local pg = lp:WaitForChild("PlayerGui")

	local dead = false
	local conns = {}
	local dat = {}

	local function tr(c)
		conns[#conns+1] = c
		return c
	end

	local function clear()
		dead = true
		for _,c in next, conns do pcall(function() c:Disconnect() end) end
		conns = {}
		for npc,e in next, dat do
			if e.f and e.f.Parent then e.f:Destroy() end
			if e.b and e.b.Parent then e.b:Destroy() end
		end
		dat = {}
		local g = pg:FindFirstChild("ESP_GUI")
		if g then g:Destroy() end
	end

	if type(_G.__npcEspCleanup) == "function" then pcall(_G.__npcEspCleanup) end
	_G.__npcEspCleanup = clear
	Window:OnDestroy(clear)

	-- 传送
	local OY = 2
	local SPAWN = "interactive_present_xmas"

	local function topCF(o)
		if not o or not o.Parent then return end
		if o:IsA("BasePart") then
			return CFrame.new(o.Position + Vector3.new(0, o.Size.Y/2 + OY, 0))
		end
		local ok,cf,sz = pcall(function() return o:GetBoundingBox() end)
		if ok and cf and sz then
			return CFrame.new(cf.Position + Vector3.new(0, sz.Y/2 + OY, 0))
		end
	end

	local function tp(o)
		local cf = topCF(o)
		if not cf then return end
		if lp.Character then lp.Character:PivotTo(cf) end
	end

	local Tab1 = Window:Tab({Title = "圣诞节礼盒传送", Icon = "gift"})
	local G1 = Tab1:Section({Title = "礼盒列表", Box = true, Opened = true})

	local sMap = {}
	local sSig = ""

	local selectedSpawn = "等待礼盒..."
	local sDrop = G1:Dropdown({
		Title = "选择礼盒",
		Values = {"等待礼盒..."},
		Value = selectedSpawn,
		Multi = false,
		SearchBarEnabled = true,
		Callback = function(v)
			selectedSpawn = v
		end,
	})

	G1:Button({
		Title = "传送到礼盒",
		Callback = function()
			local k = selectedSpawn
			if type(k) == "table" then for x in next, k do k = x break end end
			local o = sMap[k]
			if o and o.Parent then tp(o) end
		end,
	})

	local function refSpawn()
		local g = workspace:FindFirstChild("Game")
		local c = g and g:FindFirstChild("Current")
		local s = c and c:FindFirstChild("Spawned")
		local list = {}
		if s then
			for _,o in ipairs(s:GetDescendants()) do
				if (o:IsA("BasePart") or o:IsA("Model")) and o.Name == SPAWN then
					local skip = false
					for _,p in ipairs(list) do
						if o:IsDescendantOf(p) then skip = true break end
					end
					if not skip then list[#list+1] = o end
				end
			end
		end

		local m = {}
		local d = {}
		for _,o in ipairs(list) do
			local k = o.Name
			local i = 1
			while m[k] do i = i + 1 k = o.Name.." ("..i..")" end
			m[k] = o
			d[#d+1] = k
		end
		if #d == 0 then d = {"等待礼盒..."} end

		local sig = table.concat(d, "|")
		if sig ~= sSig then
			sSig = sig
			sMap = m
			local cur = selectedSpawn
			local ok = false
			for _,v in ipairs(d) do if v == cur then ok = true break end end
			local nextValue = ok and cur or d[1]
			pcall(function()
				sDrop:Refresh(d)
				sDrop:Select(nextValue)
			end)
			selectedSpawn = nextValue
		end
	end

	refSpawn()
	task.spawn(function()
		while not dead do
			task.wait(2)
			if dead then break end
			pcall(refSpawn)
		end
	end)

	-- 透视
	local Tab2 = Window:Tab({Title = "NPC透视", Icon = "eye"})
	local G2 = Tab2:Section({Title = "透视设置", Box = true, Opened = true})

	local on = true
	local CLEN = 10
	local TH = 1.5

	local RED = Color3.fromRGB(255,70,70)
	local YEL = Color3.fromRGB(255,210,60)
	local GRN = Color3.fromRGB(80,255,120)

	local function hcol(r)
		r = math.clamp(r, 0, 1)
		if r < 0.5 then return YEL:Lerp(RED, 1 - r*2) end
		return GRN:Lerp(YEL, (1 - r)*2)
	end

	local function espGui()
		local g = pg:FindFirstChild("ESP_GUI")
		if not g then
			g = Instance.new("ScreenGui")
			g.Name = "ESP_GUI"
			g.ResetOnSpawn = false
			g.IgnoreGuiInset = true
			g.DisplayOrder = 999
			g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			g.Parent = pg
		end
		return g
	end

	local function corners(parent, e)
		for _,a in ipairs({{0,0},{1,0},{0,1},{1,1}}) do
			local ax, ay = a[1], a[2]
			local h = Instance.new("Frame")
			h.AnchorPoint = Vector2.new(ax, ay)
			h.Position = UDim2.fromScale(ax, ay)
			h.Size = UDim2.fromOffset(CLEN, TH)
			h.BackgroundColor3 = GRN
			h.BorderSizePixel = 0
			h.ZIndex = 10
			h.Parent = parent
			e.bars[#e.bars+1] = h
			local v = Instance.new("Frame")
			v.AnchorPoint = Vector2.new(ax, ay)
			v.Position = UDim2.fromScale(ax, ay)
			v.Size = UDim2.fromOffset(TH, CLEN)
			v.BackgroundColor3 = GRN
			v.BorderSizePixel = 0
			v.ZIndex = 10
			v.Parent = parent
			e.bars[#e.bars+1] = v
		end
	end

	local function mkESP(npc)
		local e = {bars = {}}
		local f = Instance.new("Frame")
		f.Name = "ESP_FRAME"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Visible = on
		f.ZIndex = 10
		f.Parent = espGui()
		e.f = f
		corners(f, e)

		local anc = npc:FindFirstChild("HumanoidRootPart", true) or npc:FindFirstChild("Head", true)
		if anc then
			local b = Instance.new("BillboardGui")
			b.Name = "ESP_BB"
			b.Adornee = anc
			b.Size = UDim2.new(0, 220, 0, 22)
			b.StudsOffset = Vector3.new(0, 3, 0)
			b.AlwaysOnTop = true
			b.LightInfluence = 0
			b.MaxDistance = 500
			b.Enabled = on
			local l = Instance.new("TextLabel")
			l.Name = "Name"
			l.Size = UDim2.fromScale(1,1)
			l.BackgroundTransparency = 1
			l.Font = Enum.Font.GothamBold
			l.TextSize = 13
			l.TextColor3 = Color3.new(1,1,1)
			l.TextStrokeTransparency = 0.4
			l.RichText = true
			l.Text = npc.Name
			l.Parent = b
			b.Parent = pg
			e.b = b
			e.l = l
			e.a = anc
		end

		dat[npc] = e
		tr(npc.Destroying:Connect(function()
			local x = dat[npc]
			if not x then return end
			if x.f and x.f.Parent then x.f:Destroy() end
			if x.b and x.b.Parent then x.b:Destroy() end
			dat[npc] = nil
		end))
		return e
	end

	G2:Toggle({
		Title = "启用透视",
		Value = true,
		Callback = function(v)
			on = v
			for _,e in next, dat do
				if e.f and e.f.Parent then e.f.Visible = v end
				if e.b and e.b.Parent then e.b.Enabled = v end
			end
		end,
	})

	local function bounds(cf, sz)
		local cam = workspace.CurrentCamera
		if not cam then return end
		local nx, ny = 1/0, 1/0
		local xx, xy = -1/0, -1/0
		local seen = false
		for _,x in ipairs({-0.5, 0.5}) do
			for _,y in ipairs({-0.5, 0.5}) do
				for _,z in ipairs({-0.5, 0.5}) do
					local w = (cf * CFrame.new(x*sz.X, y*sz.Y, z*sz.Z)).Position
					local p, ok = cam:WorldToViewportPoint(w)
					if ok and p.Z > 0 then
						seen = true
						if p.X < nx then nx = p.X end
						if p.Y < ny then ny = p.Y end
						if p.X > xx then xx = p.X end
						if p.Y > xy then xy = p.Y end
					end
				end
			end
		end
		if not seen then return end
		if xx - nx < 2 or xy - ny < 2 then return end
		return nx, ny, xx, xy
	end

	local function update()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local ch = lp.Character
		local rt = ch and ch:FindFirstChild("HumanoidRootPart")

		local rm = {}
		for npc,e in next, dat do
			if not npc.Parent then rm[#rm+1] = npc end
		end
		for _,npc in ipairs(rm) do
			local e = dat[npc]
			if e then
				if e.f and e.f.Parent then e.f:Destroy() end
				if e.b and e.b.Parent then e.b:Destroy() end
			end
			dat[npc] = nil
		end

		if not on then return end

		for npc,e in next, dat do
			if not npc.Parent then continue end

			if not e.f or not e.f.Parent then
				local ne = mkESP(npc)
				e.f = ne.f
				e.bars = ne.bars
				e.b = ne.b
				e.l = ne.l
				e.a = ne.a
			end

			local h = npc:FindFirstChildOfClass("Humanoid") or npc:FindFirstChild("Humanoid", true)
			local col = GRN
			if h then col = hcol(h.Health / math.max(h.MaxHealth, 1)) end
			for _,bar in ipairs(e.bars) do
				if bar and bar.Parent then bar.BackgroundColor3 = col end
			end

			local ok, cf, sz = pcall(function() return npc:GetBoundingBox() end)
			if ok and cf and sz then
				local nx, ny, xx, xy = bounds(cf, sz)
				if nx then
					e.f.Visible = true
					e.f.Position = UDim2.fromOffset(math.floor(nx), math.floor(ny))
					e.f.Size = UDim2.fromOffset(math.floor(xx-nx), math.floor(xy-ny))
				else
					e.f.Visible = false
				end
			else
				e.f.Visible = false
			end

			if rt and e.a and e.a:IsA("BasePart") and e.l and e.l.Parent then
				local d = (e.a.Position - rt.Position).Magnitude
				e.l.Text = string.format('<b>%s</b>  <font color="#aaaaaa">[%dm]</font>', npc.Name, math.floor(d))
			end
		end
	end

	tr(RS.RenderStepped:Connect(function()
		if dead then return end
		pcall(update)
	end))

	task.spawn(function()
		while not dead do
			task.wait(1)
			if dead then break end
			local g = workspace:FindFirstChild("Game")
			local c = g and g:FindFirstChild("Current")
			local s = c and c:FindFirstChild("Spawned")
			local n = s and s:FindFirstChild("NPCs")
			local en = n and n:FindFirstChild("enemies")
			if en then
				for _,ch in ipairs(en:GetChildren()) do
					if ch:IsA("Model") and not dat[ch] then mkESP(ch) end
				end
			end
		end
	end)

	-- 击杀
	local Tab3 = Window:Tab({Title = "全图击杀", Icon = "sword"})
	local G3 = Tab3:Section({Title = "击杀设置", Box = true, Opened = true})
	local killOn = false

	G3:Toggle({
		Title = "启用全图击杀",
		Value = false,
		Callback = function(v) killOn = v end,
	})

	task.spawn(function()
		while not dead do
			task.wait(0.1)
			if dead then break end
			if not killOn then continue end

			local ch = lp.Character
			if not ch then continue end
			local t = ch:FindFirstChildOfClass("Tool")
			if not t then continue end
			local se = t:FindFirstChild("ServerEvents")
			if not se then continue end
			local fi = se:FindFirstChild("Fired")
			local rh = se:FindFirstChild("RegisterHit")
			if not fi or not rh then continue end

			local g = workspace:FindFirstChild("Game")
			local c = g and g:FindFirstChild("Current")
			local s = c and c:FindFirstChild("Spawned")
			local n = s and s:FindFirstChild("NPCs")
			local en = n and n:FindFirstChild("enemies")
			if not en then continue end

			for _,npc in ipairs(en:GetChildren()) do
				if npc:IsA("Model") then
					local hd = npc:FindFirstChild("Head")
					local h = npc:FindFirstChildOfClass("Humanoid")
					if hd and h and h.Health > 0 then
						pcall(function()
							fi:FireServer()
							rh:FireServer(
								{{amount = 9e9, target = npc, is_friendly = false, part = hd, cast_results = nil}},
								{{normal = Vector3.new(0,0,0), part = hd, distance = 0, material = Enum.Material.Plastic, pos = hd.Position}}
							)
						end)
					end
				end
			end
		end
	end)
end
