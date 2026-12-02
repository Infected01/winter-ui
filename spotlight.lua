local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer
local DEFAULT_MINIMIZE_URL = "https://raw.githubusercontent.com/NaturalX01/image/main/6862b101a5da07dc442561b5_947795648_PS51149-8.jpg"
local FALLBACK_ASSET_ID = "rbxassetid://135013062326831"

local ChristmasUI = {}
ChristmasUI.__index = ChristmasUI

local T = {
	BgDeep      = Color3.fromRGB(6,  14, 28),
	BgMid       = Color3.fromRGB(11, 25, 48),
	BgTop       = Color3.fromRGB(16, 36, 68),
	Topbar      = Color3.fromRGB(14, 32, 62),
	TabBar      = Color3.fromRGB(9,  19, 38),
	Element     = Color3.fromRGB(16, 34, 62),
	ElementHov  = Color3.fromRGB(26, 52, 90),
	ActiveTab   = Color3.fromRGB(175, 224, 255),
	Accent      = Color3.fromRGB(150, 210, 255),
	AccentDim   = Color3.fromRGB(95, 165, 215),
	White       = Color3.fromRGB(242, 250, 255),
	WhiteDim    = Color3.fromRGB(175, 206, 236),
	Border      = Color3.fromRGB(135, 198, 242),
	BorderDim   = Color3.fromRGB(65, 118, 172),
	ToggleOff   = Color3.fromRGB(26, 46, 76),
	ToggleOn    = Color3.fromRGB(85, 178, 238),
	SliderFill  = Color3.fromRGB(110, 192, 245),
}

local function Create(cls, props)
	local o = Instance.new(cls)
	for k, v in pairs(props) do
		o[k] = v
	end
	return o
end

local function Gradient(parent, c0, c1, rot)
	return Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c0),
			ColorSequenceKeypoint.new(1, c1),
		}),
		Rotation = rot or 180,
		Parent = parent,
	})
end

local function MakeDraggable(handle, frame)
	local drag, dInput, dStart, sPos
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = true
			dStart = i.Position
			sPos = frame.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					drag = false
				end
			end)
		end
	end)
	handle.InputChanged:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			dInput = i
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if i == dInput and drag then
			local d = i.Position - dStart
			frame.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
		end
	end)
end

local function ApplyRemoteImage(imgObj, url, fallbackId)
	if not imgObj then
		return
	end
	local safeFallback = fallbackId or FALLBACK_ASSET_ID
	imgObj.Image = safeFallback

	if not url or url == "" then
		pcall(function()
			ContentProvider:PreloadAsync({ imgObj })
		end)
		return
	end

	task.spawn(function()
		local ext = url:match("%.([a-zA-Z0-9]+)[?#]?.*$") or "jpg"
		local fileName = "ChristmasUI_Minimize_" .. tostring(math.abs(url:len() * 131 + #ext * 17)) .. "." .. string.lower(ext)

		if writefile and getcustomasset then
			local ok, rawBytes = pcall(function()
				return game:HttpGet(url)
			end)
			if ok and rawBytes and #rawBytes > 128 and not rawBytes:find("404: Not Found") then
				local saveOk = pcall(function()
					writefile(fileName, rawBytes)
				end)
				if saveOk then
					local assetOk, customAsset = pcall(function()
						return getcustomasset(fileName)
					end)
					if assetOk and customAsset and customAsset ~= "" and imgObj and imgObj.Parent then
						imgObj.Image = customAsset
						pcall(function()
							ContentProvider:PreloadAsync({ imgObj })
						end)
						return
					end
				end
			end
		end

		if imgObj and imgObj.Parent then
			imgObj.Image = safeFallback
			pcall(function()
				ContentProvider:PreloadAsync({ imgObj })
			end)
		end
	end)
end

local trackedStrokes = {}
local shaderStarted = false
local function RegisterFrostStroke(stroke, baseThick, baseTransp)
	table.insert(trackedStrokes, {
		s = stroke,
		thick = baseThick or 1.4,
		transp = baseTransp or 0.25,
	})
	if not shaderStarted then
		shaderStarted = true
		task.spawn(function()
			local t = 0
			while true do
				task.wait(0.05)
				t += 0.05
				local pulse = (math.sin(t * 1.6) + 1) * 0.5
				for i = #trackedStrokes, 1, -1 do
					local item = trackedStrokes[i]
					if item.s and item.s.Parent then
						item.s.Color = T.Border:Lerp(T.White, pulse * 0.65)
						item.s.Thickness = item.thick + pulse * 0.45
						item.s.Transparency = math.clamp(item.transp - pulse * 0.12, 0.05, 0.9)
					else
						table.remove(trackedStrokes, i)
					end
				end
			end
		end)
	end
end

local function SnowBlizzard(parent)
	local layer = Create("Frame", {
		Name = "BlizzardLayer",
		Parent = parent,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
	})
	local flakes = {}
	local syms = { "❄", "❅", "❄️", "❅", "❄️", "❅" }

	for i = 1, 85 do
		local isFar = (i % 3 == 0)
		local sz = isFar and math.random(6, 10) or math.random(11, 18)
		local f = Create("TextLabel", {
			Parent = layer,
			BackgroundTransparency = 1,
			Position = UDim2.new(math.random(), 0, math.random(), 0),
			Size = UDim2.new(0, sz, 0, sz),
			Font = Enum.Font.GothamBold,
			Text = syms[math.random(#syms)],
			TextColor3 = T.White,
			TextSize = sz,
			TextTransparency = isFar and math.random(42, 72) / 100 or math.random(12, 40) / 100,
			ZIndex = 2,
		})
		table.insert(flakes, {
			l = f,
			vy = isFar and math.random(25, 44) or math.random(46, 84),
			vx = isFar and math.random(15, 30) or math.random(28, 56),
			phase = math.random() * math.pi * 2,
			rot = math.random(-32, 32),
		})
	end

	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not parent.Parent then
			conn:Disconnect()
			return
		end
		if not parent.Visible then
			return
		end
		local h = math.max(parent.AbsoluteSize.Y, 100)
		local w = math.max(parent.AbsoluteSize.X, 100)
		for _, f in ipairs(flakes) do
			f.phase += dt * 2.1
			local nx = f.l.Position.X.Offset + (f.vx + math.sin(f.phase) * 11) * dt
			local ny = f.l.Position.Y.Offset + f.vy * dt
			if ny > h + 18 then
				ny = -18
				nx = math.random(-20, w)
			end
			if nx > w + 18 then
				nx = -14
			end
			f.l.Position = UDim2.new(0, nx, 0, ny)
			f.l.Rotation += f.rot * dt
		end
	end)
end

local function FrostLine(parent)
	local line = Create("Frame", {
		Parent = parent,
		Position = UDim2.new(0, 12, 1, -2),
		Size = UDim2.new(1, -24, 0, 2),
		BackgroundColor3 = T.White,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = line })
	local grad = Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, T.AccentDim),
			ColorSequenceKeypoint.new(0.5, T.White),
			ColorSequenceKeypoint.new(1, T.AccentDim),
		}),
		Parent = line,
	})
	task.spawn(function()
		while line.Parent do
			TweenService:Create(grad, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Offset = Vector2.new(0.25, 0)
			}):Play()
			task.wait(1.8)
			TweenService:Create(grad, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Offset = Vector2.new(-0.25, 0)
			}):Play()
			task.wait(1.8)
		end
	end)
end

local function Footer(parent, footerText)
	local f = Create("Frame", {
		Parent = parent,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -6),
		Size = UDim2.new(1, -16, 0, 18),
		BackgroundColor3 = T.BgDeep,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 4,
		ClipsDescendants = true,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 7), Parent = f })
	Create("UIStroke", { Color = T.BorderDim, Thickness = 1, Transparency = 0.5, Parent = f })
	local txt = footerText or "❄  Merry Christmas  •  Stay Frosty  ❅   "
	local span = 340
	local lbs = {}
	for i = 1, 3 do
		local l = Create("TextLabel", {
			Parent = f,
			Position = UDim2.new(0, (i - 1) * span, 0, 0),
			Size = UDim2.new(0, span, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = txt,
			TextColor3 = T.AccentDim,
			TextSize = 9,
			ZIndex = 5,
		})
		table.insert(lbs, l)
	end
	RunService.RenderStepped:Connect(function(dt)
		if not f.Parent then
			return
		end
		for _, l in ipairs(lbs) do
			local nx = l.Position.X.Offset - 34 * dt
			if nx < -span then
				nx = nx + (span * #lbs)
			end
			l.Position = UDim2.new(0, nx, 0, 0)
		end
	end)
end

local pageAnimGen = 0

local function AnimatePageIn(page, dir)
	pageAnimGen += 1
	local gen = pageAnimGen

	page.Visible = true
	page.Position = UDim2.new(0, (dir or 1) * 18, 0, 0)
	TweenService:Create(page, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(0, 0, 0, 0)
	}):Play()

	local items = {}
	for _, c in ipairs(page:GetChildren()) do
		if c:IsA("GuiObject") and not c:IsA("UIListLayout") and not c:IsA("UIPadding") then
			table.insert(items, c)
		end
	end
	table.sort(items, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)

	for idx, item in ipairs(items) do
		local origT = item:GetAttribute("BaseBgTransp")
		if origT == nil then
			origT = item.BackgroundTransparency
			item:SetAttribute("BaseBgTransp", origT)
		end
		item.BackgroundTransparency = math.clamp(origT + 0.25, 0, 1)

		local targets = {}
		for _, d in ipairs(item:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				local bt = d:GetAttribute("BaseTextTransp")
				if bt == nil then
					bt = d.TextTransparency
					d:SetAttribute("BaseTextTransp", bt)
				end
				d.TextTransparency = math.clamp(bt + 0.65, 0, 1)
				table.insert(targets, { kind = "text", obj = d, target = bt })
			elseif d:IsA("UIStroke") then
				local st = d:GetAttribute("BaseStrokeTransp")
				if st == nil then
					st = d.Transparency
					d:SetAttribute("BaseStrokeTransp", st)
				end
				d.Transparency = math.clamp(st + 0.3, 0, 1)
				table.insert(targets, { kind = "stroke", obj = d, target = st })
			elseif d:IsA("ImageLabel") then
				local it = d:GetAttribute("BaseImgTransp")
				if it == nil then
					it = d.ImageTransparency
					d:SetAttribute("BaseImgTransp", it)
				end
				d.ImageTransparency = math.clamp(it + 0.65, 0, 1)
				table.insert(targets, { kind = "image", obj = d, target = it })
			end
		end

		local delayTime = math.min((idx - 1) * 0.02, 0.12)
		task.delay(delayTime, function()
			if gen ~= pageAnimGen or not item.Parent or not page.Visible then
				return
			end
			TweenService:Create(item, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				BackgroundTransparency = origT
			}):Play()

			for _, tg in ipairs(targets) do
				if tg.obj and tg.obj.Parent then
					if tg.kind == "text" then
						TweenService:Create(tg.obj, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
							TextTransparency = tg.target
						}):Play()
					elseif tg.kind == "stroke" then
						TweenService:Create(tg.obj, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
							Transparency = tg.target
						}):Play()
					elseif tg.kind == "image" then
						TweenService:Create(tg.obj, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
							ImageTransparency = tg.target
						}):Play()
					end
				end
			end
		end)
	end
end

local function CreateTabPicker(SG, Reopen, tabsRef, onPick, onCancel)
	local Overlay = Create("TextButton", {
		Name = "TabPickerOverlay",
		Parent = SG,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(4, 10, 22),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 20,
		Visible = false,
	})

	local ShaderBg = Create("Frame", {
		Name = "TabPickerShader",
		Parent = Overlay,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = T.BgDeep,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 20,
	})
	Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, T.BgTop),
			ColorSequenceKeypoint.new(0.5, T.BgMid),
			ColorSequenceKeypoint.new(1, T.BgDeep),
		}),
		Rotation = 135,
		Parent = ShaderBg,
	})

	local Container = Create("Frame", {
		Name = "TabPickerContainer",
		Parent = SG,
		Size = UDim2.new(0, 160, 0, 10),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = T.BgDeep,
		BackgroundTransparency = 0.25,
		ZIndex = 21,
		Visible = false,
		ClipsDescendants = false,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = Container })
	local pickerStroke = Create("UIStroke", {
		Color = T.Border,
		Thickness = 1.4,
		Transparency = 0.25,
		Parent = Container,
	})
	RegisterFrostStroke(pickerStroke, 1.4, 0.25)

	local pickerGen = 0
	local cardList = {}

	local function HidePicker(instant, restoreReopen)
		pickerGen += 1
		if instant then
			Container.Visible = false
			Overlay.Visible = false
			Overlay.BackgroundTransparency = 1
			ShaderBg.BackgroundTransparency = 1
			if restoreReopen and onCancel then
				onCancel()
			end
			return
		end

		TweenService:Create(Overlay, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1
		}):Play()
		TweenService:Create(ShaderBg, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1
		}):Play()

		TweenService:Create(Container, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1
		}):Play()
		TweenService:Create(pickerStroke, TweenInfo.new(0.12), { Transparency = 1 }):Play()

		for _, card in ipairs(cardList) do
			if card.Parent then
				TweenService:Create(card, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Position = UDim2.new(0, -14, card.Position.Y.Scale, card.Position.Y.Offset),
					BackgroundTransparency = 1,
				}):Play()
				for _, d in ipairs(card:GetDescendants()) do
					if d:IsA("TextLabel") then
						TweenService:Create(d, TweenInfo.new(0.1), { TextTransparency = 1 }):Play()
					elseif d:IsA("Frame") and d ~= card then
						TweenService:Create(d, TweenInfo.new(0.1), { BackgroundTransparency = 1 }):Play()
					elseif d:IsA("UIStroke") then
						TweenService:Create(d, TweenInfo.new(0.1), { Transparency = 1 }):Play()
					end
				end
			end
		end

		local curGen = pickerGen
		task.delay(0.16, function()
			if curGen == pickerGen then
				Container.Visible = false
				Overlay.Visible = false
				if restoreReopen and onCancel then
					onCancel()
				end
			end
		end)
	end

	local function ShowPicker()
		pickerGen += 1
		local curGen = pickerGen

		for _, c in ipairs(Container:GetChildren()) do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
		cardList = {}

		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(480, 820)
		local isPortrait = vp.Y > vp.X
		local pickerW = isPortrait and math.clamp(math.floor(vp.X * 0.42), 150, 210) or math.clamp(math.floor(vp.X * 0.24), 155, 210)
		local cardH = math.clamp(math.floor(vp.Y * 0.052), 34, 42)
		local gap = 6
		local totalH = #tabsRef * (cardH + gap) - gap + 12

		local rbPos = Reopen.AbsolutePosition
		local rbSize = Reopen.AbsoluteSize
		local startX = rbPos.X
		local startY = rbPos.Y - totalH - 8

		if startY < 8 then
			startY = rbPos.Y + rbSize.Y + 8
		end
		if startY + totalH > vp.Y - 8 then
			startY = math.max(8, vp.Y - totalH - 8)
		end
		if startX + pickerW > vp.X - 8 then
			startX = math.max(8, vp.X - pickerW - 8)
		elseif startX < 8 then
			startX = 8
		end

		Overlay.Size = UDim2.new(0, vp.X, 0, vp.Y)
		Overlay.Position = UDim2.new(0.5, 0, 0.5, 0)
		ShaderBg.Size = UDim2.new(0, vp.X, 0, vp.Y)

		Container.Position = UDim2.new(0, startX, 0, startY)
		Container.Size = UDim2.new(0, pickerW, 0, totalH)
		Container.BackgroundTransparency = 0.25
		pickerStroke.Transparency = 0.25
		Container.Visible = true
		Overlay.Visible = true
		Overlay.BackgroundTransparency = 1
		ShaderBg.BackgroundTransparency = 1

		TweenService:Create(Overlay, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.45
		}):Play()
		TweenService:Create(ShaderBg, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.72
		}):Play()

		for idx, tabData in ipairs(tabsRef) do
			local yOff = (idx - 1) * (cardH + gap) + 6
			local card = Create("Frame", {
				Parent = Container,
				Position = UDim2.new(0, -14, 0, yOff),
				Size = UDim2.new(1, -12, 0, cardH),
				BackgroundColor3 = tabData.isActive and T.ElementHov or T.BgMid,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 22,
			})
			Create("UICorner", { CornerRadius = UDim.new(0, 9), Parent = card })
			local stroke = Create("UIStroke", {
				Color = tabData.isActive and T.Accent or T.BorderDim,
				Thickness = 1,
				Transparency = 1,
				Parent = card,
			})

			Create("TextLabel", {
				Parent = card,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(0, 20, 1, 0),
				Font = Enum.Font.GothamBold,
				Text = "❄",
				TextColor3 = T.Accent,
				TextSize = 13,
				TextTransparency = 1,
				ZIndex = 23,
			})

			local nameLbl = Create("TextLabel", {
				Parent = card,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 32, 0, 0),
				Size = UDim2.new(1, -46, 1, 0),
				Font = Enum.Font.GothamSemibold,
				Text = tabData.name,
				TextColor3 = T.White,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTransparency = 1,
				ZIndex = 23,
			})

			local dot = Create("Frame", {
				Parent = card,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -9, 0.5, 0),
				Size = UDim2.new(0, 6, 0, 6),
				BackgroundColor3 = tabData.isActive and T.Accent or T.BorderDim,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 23,
			})
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })

			local tapBtn = Create("TextButton", {
				Parent = card,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 24,
			})

			local capturedIdx = idx
			tapBtn.MouseButton1Click:Connect(function()
				TweenService:Create(card, TweenInfo.new(0.08), {
					BackgroundColor3 = T.Accent,
					BackgroundTransparency = 0.25,
				}):Play()
				HidePicker(false, false)
				task.delay(0.1, function()
					onPick(capturedIdx)
				end)
			end)

			tapBtn.MouseEnter:Connect(function()
				TweenService:Create(card, TweenInfo.new(0.1), {
					BackgroundColor3 = T.ElementHov,
					BackgroundTransparency = 0.1,
				}):Play()
				TweenService:Create(nameLbl, TweenInfo.new(0.1), { TextColor3 = T.Accent }):Play()
			end)
			tapBtn.MouseLeave:Connect(function()
				TweenService:Create(card, TweenInfo.new(0.1), {
					BackgroundColor3 = tabData.isActive and T.ElementHov or T.BgMid,
					BackgroundTransparency = 0.15,
				}):Play()
				TweenService:Create(nameLbl, TweenInfo.new(0.1), { TextColor3 = T.White }):Play()
			end)

			table.insert(cardList, card)

			local staggerDelay = math.min((idx - 1) * 0.035, 0.18)
			task.delay(staggerDelay, function()
				if curGen ~= pickerGen or not card.Parent then
					return
				end
				TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					Position = UDim2.new(0, 6, 0, yOff),
					BackgroundTransparency = 0.15,
				}):Play()
				TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 0.3 }):Play()
				TweenService:Create(dot, TweenInfo.new(0.18), {
					BackgroundTransparency = tabData.isActive and 0 or 0.5
				}):Play()
				for _, d in ipairs(card:GetDescendants()) do
					if d:IsA("TextLabel") then
						TweenService:Create(d, TweenInfo.new(0.16), { TextTransparency = 0 }):Play()
					end
				end
			end)
		end
	end

	Overlay.MouseButton1Click:Connect(function()
		HidePicker(false, true)
	end)

	return ShowPicker, HidePicker
end

function ChristmasUI:CreateWindow(cfg)
	cfg = cfg or {}
	local Title = cfg.Title or "Winter Hub"
	local SubTitle = cfg.SubTitle or "Blizzard Edition"
	local FooterText = cfg.Footer
	local MinimizeUrl = cfg.IconUrl or DEFAULT_MINIMIZE_URL
	local FallbackIcon = cfg.Icon or FALLBACK_ASSET_ID
	local IconSize = cfg.IconSize or UDim2.new(0, 48, 0, 48)
	local IconScaleType = cfg.IconScaleType or Enum.ScaleType.Crop

	local SG = Create("ScreenGui", {
		Name = "WinterUI_" .. math.random(1000, 9999),
		Parent = (gethui and gethui()) or CoreGui,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
	})

	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
	local MIN_W, MIN_H = 300, 210
	local MAX_W = math.max(MIN_W, vp.X - 24)
	local MAX_H = math.max(MIN_H, vp.Y - 24)
	local currentW = math.clamp(cfg.Width or math.min(vp.X - 20, 460), MIN_W, MAX_W)
	local currentH = math.clamp(cfg.Height or math.clamp(vp.Y * 0.48, 275, 325), MIN_H, MAX_H)

	local MF = Create("Frame", {
		Parent = SG,
		Name = "Main",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, math.floor((vp.X - currentW) * 0.5), 0, math.floor((vp.Y - currentH) * 0.5)),
		Size = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = T.BgDeep,
		BackgroundTransparency = 0.08,
		ClipsDescendants = true,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 14), Parent = MF })
	Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, T.BgTop),
			ColorSequenceKeypoint.new(0.5, T.BgMid),
			ColorSequenceKeypoint.new(1, T.BgDeep),
		}),
		Rotation = 155,
		Parent = MF,
	})
	local mainStroke = Create("UIStroke", { Color = T.Border, Thickness = 1.6, Transparency = 0.2, Parent = MF })
	RegisterFrostStroke(mainStroke, 1.6, 0.2)
	SnowBlizzard(MF)
	Footer(MF, FooterText)

	local ResizeLayer = Create("Frame", {
		Parent = MF,
		Name = "ResizeLayer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 12,
	})

	local EDGE_THICK = 10
	local CORNER_SZ = 16

	local function CreateResizeHandle(name, size, pos, anchor, dirX, dirY, isCorner)
		local handle = Create("TextButton", {
			Parent = ResizeLayer,
			Name = name,
			AnchorPoint = anchor,
			Size = size,
			Position = pos,
			BackgroundColor3 = T.Accent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = isCorner and 14 or 13,
		})
		if isCorner then
			Create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = handle })
		end

		local indicator = Create("Frame", {
			Parent = handle,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = isCorner and UDim2.new(0, 6, 0, 6) or (dirX ~= 0 and UDim2.new(0, 2, 0.45, 0) or UDim2.new(0.45, 0, 0, 2)),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundColor3 = T.Accent,
			BackgroundTransparency = isCorner and 0.45 or 0.78,
			BorderSizePixel = 0,
			ZIndex = 15,
		})
		Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = indicator })

		local resizing = false
		local activeInput = nil
		local startMouse = nil
		local startPos = nil
		local startSize = nil

		handle.InputBegan:Connect(function(input)
			if not MF.Visible then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = true
				activeInput = input
				startMouse = input.Position
				startPos = Vector2.new(MF.Position.X.Offset, MF.Position.Y.Offset)
				startSize = Vector2.new(MF.AbsoluteSize.X, MF.AbsoluteSize.Y)
				TweenService:Create(indicator, TweenInfo.new(0.1), { BackgroundTransparency = 0.08 }):Play()
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if resizing and (input == activeInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
				local screen = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 450)
				local maxW = math.max(MIN_W, screen.X - 16)
				local maxH = math.max(MIN_H, screen.Y - 16)
				local delta = input.Position - startMouse
				local newW = startSize.X
				local newH = startSize.Y
				local newX = startPos.X
				local newY = startPos.Y

				if dirX == 1 then
					newW = math.clamp(startSize.X + delta.X, MIN_W, maxW)
				elseif dirX == -1 then
					local clampedW = math.clamp(startSize.X - delta.X, MIN_W, maxW)
					newX = startPos.X + (startSize.X - clampedW)
					newW = clampedW
				end

				if dirY == 1 then
					newH = math.clamp(startSize.Y + delta.Y, MIN_H, maxH)
				elseif dirY == -1 then
					local clampedH = math.clamp(startSize.Y - delta.Y, MIN_H, maxH)
					newY = startPos.Y + (startSize.Y - clampedH)
					newH = clampedH
				end

				currentW = math.round(newW)
				currentH = math.round(newH)
				MF.Position = UDim2.new(0, math.round(newX), 0, math.round(newY))
				MF.Size = UDim2.new(0, currentW, 0, currentH)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if resizing and (input == activeInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
				resizing = false
				activeInput = nil
				TweenService:Create(indicator, TweenInfo.new(0.15), {
					BackgroundTransparency = isCorner and 0.45 or 0.78
				}):Play()
			end
		end)
	end

	CreateResizeHandle("ResizeLeft", UDim2.new(0, EDGE_THICK, 1, -CORNER_SZ * 2), UDim2.new(0, 0, 0.5, 0), Vector2.new(0, 0.5), -1, 0, false)
	CreateResizeHandle("ResizeRight", UDim2.new(0, EDGE_THICK, 1, -CORNER_SZ * 2), UDim2.new(1, 0, 0.5, 0), Vector2.new(1, 0.5), 1, 0, false)
	CreateResizeHandle("ResizeTop", UDim2.new(1, -CORNER_SZ * 2, 0, EDGE_THICK), UDim2.new(0.5, 0, 0, 0), Vector2.new(0.5, 0), 0, -1, false)
	CreateResizeHandle("ResizeBottom", UDim2.new(1, -CORNER_SZ * 2, 0, EDGE_THICK), UDim2.new(0.5, 0, 1, 0), Vector2.new(0.5, 1), 0, 1, false)
	CreateResizeHandle("ResizeTL", UDim2.new(0, CORNER_SZ, 0, CORNER_SZ), UDim2.new(0, 0, 0, 0), Vector2.new(0, 0), -1, -1, true)
	CreateResizeHandle("ResizeTR", UDim2.new(0, CORNER_SZ, 0, CORNER_SZ), UDim2.new(1, 0, 0, 0), Vector2.new(1, 0), 1, -1, true)
	CreateResizeHandle("ResizeBL", UDim2.new(0, CORNER_SZ, 0, CORNER_SZ), UDim2.new(0, 0, 1, 0), Vector2.new(0, 1), -1, 1, true)
	CreateResizeHandle("ResizeBR", UDim2.new(0, CORNER_SZ, 0, CORNER_SZ), UDim2.new(1, 0, 1, 0), Vector2.new(1, 1), 1, 1, true)

	local TB = Create("Frame", {
		Parent = MF,
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundColor3 = T.Topbar,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 14), Parent = TB })
	FrostLine(TB)

	Create("TextLabel", {
		Parent = TB,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 4),
		Size = UDim2.new(0.68, 0, 0, 20),
		Font = Enum.Font.GothamBold,
		Text = "❄  " .. Title,
		TextColor3 = T.White,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})
	Create("TextLabel", {
		Parent = TB,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 23),
		Size = UDim2.new(0.68, 0, 0, 15),
		Font = Enum.Font.Gotham,
		Text = "❅  " .. SubTitle,
		TextColor3 = T.AccentDim,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})

	local CloseBtn = Create("TextButton", {
		Parent = TB,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0, 26, 0, 26),
		BackgroundColor3 = T.Element,
		BackgroundTransparency = 0.35,
		Font = Enum.Font.GothamBold,
		Text = "✕",
		TextColor3 = T.White,
		TextSize = 12,
		AutoButtonColor = false,
		ZIndex = 5,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 7), Parent = CloseBtn })
	Create("UIStroke", { Color = T.BorderDim, Thickness = 1, Transparency = 0.4, Parent = CloseBtn })

	local MinBtn = Create("TextButton", {
		Parent = TB,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -42, 0.5, 0),
		Size = UDim2.new(0, 26, 0, 26),
		BackgroundColor3 = T.Element,
		BackgroundTransparency = 0.35,
		Font = Enum.Font.GothamBold,
		Text = "—",
		TextColor3 = T.White,
		TextSize = 12,
		AutoButtonColor = false,
		ZIndex = 5,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 7), Parent = MinBtn })
	Create("UIStroke", { Color = T.BorderDim, Thickness = 1, Transparency = 0.4, Parent = MinBtn })

	local Reopen = Create("ImageButton", {
		Parent = SG,
		Name = "Reopen",
		Position = UDim2.new(0.05, 0, 0.75, 0),
		Size = IconSize,
		BackgroundColor3 = T.Topbar,
		BackgroundTransparency = 0.14,
		Image = FallbackIcon,
		ScaleType = IconScaleType,
		Visible = false,
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 25,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = Reopen })
	local reopenStroke = Create("UIStroke", { Color = T.Border, Thickness = 1.6, Transparency = 0.15, Parent = Reopen })
	RegisterFrostStroke(reopenStroke, 1.6, 0.15)
	ApplyRemoteImage(Reopen, MinimizeUrl, FallbackIcon)
	MakeDraggable(Reopen, Reopen)
	MakeDraggable(TB, MF)

	local TabBar = Create("ScrollingFrame", {
		Parent = MF,
		Name = "TabBar",
		Position = UDim2.new(0, 10, 0, 52),
		Size = UDim2.new(1, -20, 0, 30),
		BackgroundColor3 = T.TabBar,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = T.Accent,
		ScrollingDirection = Enum.ScrollingDirection.X,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ZIndex = 4,
	})
	Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = TabBar })
	Create("UIStroke", { Color = T.BorderDim, Thickness = 1, Transparency = 0.55, Parent = TabBar })
	Create("UIPadding", {
		PaddingLeft = UDim.new(0, 5),
		PaddingRight = UDim.new(0, 5),
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 4),
		Parent = TabBar,
	})
	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		Parent = TabBar,
	})

	local Pages = Create("Frame", {
		Parent = MF,
		Name = "Pages",
		Position = UDim2.new(0, 10, 0, 88),
		Size = UDim2.new(1, -20, 1, -116),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 4,
	})

	local Win = { Tabs = {}, FirstTab = true, CurrentIndex = 1 }
	local pickerTabsRef = {}
	local ShowPicker, HidePicker

	local function Open(jumpToIdx)
		if HidePicker then
			HidePicker(true, false)
		end
		MF.Visible = true
		Reopen.Visible = false
		ResizeLayer.Visible = true
		MF.Size = UDim2.new(0, 0, 0, 0)
		TweenService:Create(MF, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, currentW, 0, currentH)
		}):Play()
		if jumpToIdx then
			task.delay(0.08, function()
				local t = Win.Tabs[jumpToIdx]
				if t then
					t.selectFn()
				end
			end)
		end
	end

	local function Close(destroy)
		if HidePicker then
			HidePicker(true, false)
		end
		ResizeLayer.Visible = false
		local tw = TweenService:Create(MF, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0)
		})
		tw:Play()
		tw.Completed:Connect(function()
			if destroy then
				SG:Destroy()
			else
				MF.Visible = false
				Reopen.Visible = true
			end
		end)
	end

	CloseBtn.MouseButton1Click:Connect(function()
		Close(true)
	end)
	MinBtn.MouseButton1Click:Connect(function()
		Close(false)
	end)

	Reopen.MouseButton1Click:Connect(function()
		for i, td in ipairs(pickerTabsRef) do
			td.isActive = (i == Win.CurrentIndex)
		end
		Reopen.Visible = false
		if ShowPicker then
			ShowPicker()
		end
	end)

	local pickerReady = false

	function Win:CreateTab(name)
		local tabIndex = #Win.Tabs + 1

		local Btn = Create("TextButton", {
			Parent = TabBar,
			Size = UDim2.new(0, 76, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = T.Element,
			BackgroundTransparency = 0.48,
			Font = Enum.Font.GothamSemibold,
			Text = name,
			TextColor3 = T.WhiteDim,
			TextSize = 11,
			AutoButtonColor = false,
			ZIndex = 5,
		})
		Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Btn })
		Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = Btn })

		local Pg = Create("ScrollingFrame", {
			Parent = Pages,
			Name = name .. "_Pg",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = T.Accent,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
			ZIndex = 4,
		})
		Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = Pg })
		Create("UIPadding", { PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), Parent = Pg })

		local function Sel()
			local direction = (tabIndex >= Win.CurrentIndex) and 1 or -1
			Win.CurrentIndex = tabIndex
			for _, t in pairs(Win.Tabs) do
				t.Pg.Visible = false
				t.Pg.Position = UDim2.new(0, 0, 0, 0)
				TweenService:Create(t.Btn, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					BackgroundColor3 = T.Element,
					TextColor3 = T.WhiteDim,
					BackgroundTransparency = 0.48,
				}):Play()
			end
			TweenService:Create(Btn, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				BackgroundColor3 = T.ActiveTab,
				TextColor3 = T.BgDeep,
				BackgroundTransparency = 0.12,
			}):Play()
			AnimatePageIn(Pg, direction)
		end

		Btn.MouseButton1Click:Connect(Sel)
		table.insert(Win.Tabs, { Btn = Btn, Pg = Pg, selectFn = Sel })
		table.insert(pickerTabsRef, { name = name, isActive = (tabIndex == 1), selectFn = Sel })

		if Win.FirstTab then
			Win.FirstTab = false
			Pg.Visible = true
			Btn.BackgroundColor3 = T.ActiveTab
			Btn.TextColor3 = T.BgDeep
			Btn.BackgroundTransparency = 0.12
		end

		if not pickerReady then
			pickerReady = true
			task.defer(function()
				ShowPicker, HidePicker = CreateTabPicker(
					SG,
					Reopen,
					pickerTabsRef,
					function(idx)
						Open(idx)
					end,
					function()
						if not MF.Visible then
							Reopen.Visible = true
						end
					end
				)
			end)
		end

		local El = {}

		local function BaseEl(h)
			local f = Create("Frame", {
				Parent = Pg,
				Size = UDim2.new(1, 0, 0, h),
				BackgroundColor3 = T.Element,
				BackgroundTransparency = 0.48,
				ZIndex = 5,
			})
			Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = f })
			Create("UIStroke", { Color = T.BorderDim, Thickness = 1, Transparency = 0.45, Parent = f })
			return f
		end

		function El:CreateProfile(o)
			o = o or {}
			local targetPlayer = o.Player or LocalPlayer
			local displayName = o.Name or (targetPlayer and targetPlayer.DisplayName) or "Player"
			local userName = o.Username or (targetPlayer and ("@" .. targetPlayer.Name)) or "@Player"
			local userId = o.UserId or (targetPlayer and targetPlayer.UserId)

			local f = BaseEl(54)

			local avatar = Create("Frame", {
				Parent = f,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.new(0, 38, 0, 38),
				BackgroundColor3 = T.Topbar,
				BackgroundTransparency = 0.1,
				ClipsDescendants = true,
				ZIndex = 6,
			})
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = avatar })
			Create("UIStroke", { Color = T.Accent, Thickness = 1.3, Transparency = 0.25, Parent = avatar })

			local letterLbl = Create("TextLabel", {
				Parent = avatar,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = string.upper(string.sub(displayName, 1, 1)),
				TextColor3 = T.White,
				TextSize = 15,
				ZIndex = 6,
			})

			local avatarImg = Create("ImageLabel", {
				Parent = avatar,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Image = "",
				ZIndex = 7,
			})
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = avatarImg })

			local nameLbl = Create("TextLabel", {
				Parent = f,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 56, 0, 9),
				Size = UDim2.new(1, -68, 0, 18),
				Font = Enum.Font.GothamBold,
				Text = displayName,
				TextColor3 = T.White,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 6,
			})

			local subLbl = Create("TextLabel", {
				Parent = f,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 56, 0, 28),
				Size = UDim2.new(1, -68, 0, 15),
				Font = Enum.Font.Gotham,
				Text = userName .. (userId and ("  •  ID: " .. tostring(userId)) or ""),
				TextColor3 = T.AccentDim,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 6,
			})

			local function loadThumb(uid)
				local numId = tonumber(uid)
				if not numId then
					avatarImg.Image = ""
					return
				end
				task.spawn(function()
					local ok, content, isReady = pcall(function()
						return Players:GetUserThumbnailAsync(
							numId,
							Enum.ThumbnailType.HeadShot,
							Enum.ThumbnailSize.Size100x100
						)
					end)
					if avatarImg and avatarImg.Parent then
						avatarImg.Image = (ok and isReady and content) and content or ""
					end
				end)
			end

			loadThumb(userId)

			return {
				Set = function(_, newOpts)
					newOpts = newOpts or {}
					if newOpts.Name and nameLbl and nameLbl.Parent then
						nameLbl.Text = tostring(newOpts.Name)
						if letterLbl and letterLbl.Parent then
							letterLbl.Text = string.upper(string.sub(tostring(newOpts.Name), 1, 1))
						end
					end
					if (newOpts.Username or newOpts.UserId) and subLbl and subLbl.Parent then
						local uName = newOpts.Username or userName
						local uId = newOpts.UserId or userId
						userName = uName
						userId = uId
						subLbl.Text = tostring(uName) .. (uId and ("  •  ID: " .. tostring(uId)) or "")
						if newOpts.UserId then
							loadThumb(newOpts.UserId)
						end
					end
				end
			}
		end

		function El:CreateStat(o)
			o = o or {}
			local f = BaseEl(36)
			Create("TextLabel", {
				Parent = f,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 12, 0, 0),
				Size = UDim2.new(0.55, 0, 1, 0),
				Font = Enum.Font.GothamMedium,
				Text = o.Name or "Stat",
				TextColor3 = T.White,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 6,
			})
			local valLbl = Create("TextLabel", {
				Parent = f,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.new(0.4, 0, 1, 0),
				Font = Enum.Font.GothamBold,
				Text = tostring(o.Default or "--"),
				TextColor3 = T.Accent,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 6,
			})
			return {
				Set = function(_, newVal)
					if valLbl and valLbl.Parent then
						valLbl.Text = tostring(newVal)
					end
				end
			}
		end

		function El:CreateButton(o)
			o = o or {}
			local f = BaseEl(36)
			Create("TextLabel", {
				Parent = f,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 12, 0, 0),
				Size = UDim2.new(0.82, 0, 1, 0),
				Font = Enum.Font.GothamMedium,
				Text = o.Name or "Button",
				TextColor3 = T.White,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 6,
			})
			Create("TextLabel", {
				Parent = f,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.new(0, 20, 0, 20),
				Font = Enum.Font.GothamBold,
				Text = "›",
				TextColor3 = T.Accent,
				TextSize = 18,
				ZIndex = 6,
			})
			local btn = Create("TextButton", {
				Parent = f,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 7,
			})
			btn.MouseButton1Click:Connect(function()
				TweenService:Create(f, TweenInfo.new(0.1), {
					BackgroundColor3 = T.AccentDim,
					BackgroundTransparency = 0.25,
				}):Play()
				task.wait(0.12)
				TweenService:Create(f, TweenInfo.new(0.14), {
					BackgroundColor3 = T.Element,
					BackgroundTransparency = 0.48,
				}):Play()
				;(o.Callback or function() end)()
			end)
		end

		function El:CreateToggle(o)
			o = o or {}
			local State = o.Default or false
			local f = BaseEl(36)
			Create("TextLabel", {
				Parent = f,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 12, 0, 0),
				Size = UDim2.new(0.72, 0, 1, 0),
				Font = Enum.Font.GothamMedium,
				Text = o.Name or "Toggle",
				TextColor3 = T.White,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 6,
			})
			local Bg = Create("Frame", {
				Parent = f,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.new(0, 42, 0, 22),
				BackgroundColor3 = State and T.ToggleOn or T.ToggleOff,
				BackgroundTransparency = 0.15,
				ZIndex = 6,
			})
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Bg })
			local Kn = Create("Frame", {
				Parent = Bg,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = State and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
				Size = UDim2.new(0, 18, 0, 18),
				BackgroundColor3 = T.White,
				ZIndex = 7,
			})
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Kn })

			local function Upd(v)
				State = v
				TweenService:Create(Bg, TweenInfo.new(0.18), {
					BackgroundColor3 = v and T.ToggleOn or T.ToggleOff
				}):Play()
				TweenService:Create(Kn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = v and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
				}):Play()
				;(o.Callback or function() end)(v)
			end

			local btn = Create("TextButton", {
				Parent = f,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 7,
			})
			btn.MouseButton1Click:Connect(function()
				Upd(not State)
			end)
			if State then
				(o.Callback or function() end)(true)
			end
		end

		function El:CreateSlider(o)
			o = o or {}
			local Min = o.Min or 0
			local Max = o.Max or 100
			local Val = math.clamp(o.Default or Min, Min, Max)
			local f = BaseEl(48)

			Create("TextLabel", {
				Parent = f,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 12, 0, 5),
				Size = UDim2.new(0.7, 0, 0, 18),
				Font = Enum.Font.GothamMedium,
				Text = o.Name or "Slider",
				TextColor3 = T.White,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 6,
			})
			local VL = Create("TextLabel", {
				Parent = f,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -12, 0, 5),
				Size = UDim2.new(0.25, 0, 0, 18),
				Font = Enum.Font.GothamBold,
				Text = tostring(Val),
				TextColor3 = T.Accent,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 6,
			})
			local Track = Create("TextButton", {
				Parent = f,
				Position = UDim2.new(0, 12, 0, 30),
				Size = UDim2.new(1, -24, 0, 8),
				BackgroundColor3 = T.ToggleOff,
				BackgroundTransparency = 0.25,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 6,
			})
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Track })

			local ip = (Val - Min) / (Max - Min)
			local Fill = Create("Frame", {
				Parent = Track,
				Size = UDim2.new(ip, 0, 1, 0),
				BackgroundColor3 = T.SliderFill,
				ZIndex = 7,
			})
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Fill })
			Gradient(Fill, Color3.fromRGB(80, 155, 215), T.White, 0)

			local Dot = Create("Frame", {
				Parent = Fill,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.new(0, 14, 0, 14),
				BackgroundColor3 = T.White,
				ZIndex = 8,
			})
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Dot })
			Create("UIStroke", { Color = T.Accent, Thickness = 1.2, Parent = Dot })

			local sl = false
			local function Set(pos)
				local rx = math.clamp((pos.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
				Val = math.floor(Min + (Max - Min) * rx)
				VL.Text = tostring(Val)
				Fill.Size = UDim2.new(rx, 0, 1, 0)
				;(o.Callback or function() end)(Val)
			end

			Track.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					sl = true
					Set(i.Position)
				end
			end)
			UserInputService.InputChanged:Connect(function(i)
				if sl and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
					Set(i.Position)
				end
			end)
			UserInputService.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					sl = false
				end
			end)
		end

		function El:CreateDropdown(o)
			o = o or {}
			local Items = o.Items or {}
			local Sel = o.Default or (Items[1] or "None")
			local Open = false

			local f = Create("Frame", {
				Parent = Pg,
				Size = UDim2.new(1, 0, 0, 36),
				BackgroundColor3 = T.Element,
				BackgroundTransparency = 0.48,
				ClipsDescendants = true,
				ZIndex = 5,
			})
			Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = f })
			Create("UIStroke", { Color = T.BorderDim, Thickness = 1, Transparency = 0.45, Parent = f })

			local Hdr = Create("TextButton", {
				Parent = f,
				Size = UDim2.new(1, 0, 0, 36),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 6,
			})
			local Lbl = Create("TextLabel", {
				Parent = Hdr,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 12, 0, 0),
				Size = UDim2.new(0.84, 0, 1, 0),
				Font = Enum.Font.GothamMedium,
				Text = (o.Name or "Dropdown") .. " : " .. tostring(Sel),
				TextColor3 = T.White,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7,
			})
			local Arr = Create("TextLabel", {
				Parent = Hdr,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.new(0, 18, 0, 18),
				Font = Enum.Font.GothamBold,
				Text = "▼",
				TextColor3 = T.Accent,
				TextSize = 11,
				ZIndex = 7,
			})

			local IS = Create("ScrollingFrame", {
				Parent = f,
				Position = UDim2.new(0, 8, 0, 40),
				Size = UDim2.new(1, -16, 0, 96),
				BackgroundColor3 = T.BgDeep,
				BackgroundTransparency = 0.42,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = T.Accent,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ZIndex = 6,
			})
			Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = IS })
			Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = IS })
			Create("UIPadding", {
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 4),
				Parent = IS,
			})

			for _, item in ipairs(Items) do
				local ob = Create("TextButton", {
					Parent = IS,
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundColor3 = T.ElementHov,
					BackgroundTransparency = 0.35,
					Font = Enum.Font.Gotham,
					Text = tostring(item),
					TextColor3 = T.White,
					TextSize = 12,
					AutoButtonColor = false,
					ZIndex = 7,
				})
				Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = ob })
				ob.MouseButton1Click:Connect(function()
					Sel = item
					Lbl.Text = (o.Name or "Dropdown") .. " : " .. tostring(Sel)
					Open = false
					TweenService:Create(Arr, TweenInfo.new(0.18), { Rotation = 0 }):Play()
					TweenService:Create(f, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Size = UDim2.new(1, 0, 0, 36)
					}):Play()
					;(o.Callback or function() end)(Sel)
				end)
			end

			Hdr.MouseButton1Click:Connect(function()
				Open = not Open
				local mh = math.min(#Items * 30 + 10, 100)
				TweenService:Create(Arr, TweenInfo.new(0.18), { Rotation = Open and 180 or 0 }):Play()
				TweenService:Create(f, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = Open and UDim2.new(1, 0, 0, 42 + mh) or UDim2.new(1, 0, 0, 36)
				}):Play()
			end)
		end

		return El
	end

	task.defer(function()
		MF.Visible = true
		Reopen.Visible = false
		ResizeLayer.Visible = true
		MF.Size = UDim2.new(0, 0, 0, 0)
		TweenService:Create(MF, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, currentW, 0, currentH)
		}):Play()
	end)

	return Win
end

return ChristmasUI
