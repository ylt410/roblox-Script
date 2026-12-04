local runService, tweenService, userInputService, localPlayer

local dropKickAnimationTrack, theme, gradients, icons
local flingConfig, isDropKickPlaying

local mainGui, mainFrame, dropKickButton, discordInviteButton
local discordCopyBusy, dragEnabled, isMainDragging, kickButtonBusy
local sprintKey, kickKey, kickHotkeyBusy

local sprintActive, sprintEnabled, isSprinting, isSprintIdle
local sprintRunTrack, sprintIdleTrack, sprintSpeed, originalWalkSpeed, fovEnabled

local configToggleButton, isConfigButtonDragging
local configDragStartY, configDragStartOffsetY, viewportHeight
local configTabPanel, changelogTypeColors, changelogTypeLabels
local changelogPanel, changelogScroll, creditsPanel, discordCodeLabel, discordCopyButton
local settingsPanel, settingsScroll

local sprintSettingLabel, sprintToggleTrack, sprintToggleKnob
local sprintKeyButton, sprintSpeedInput, kickKeyButton, flingForceInput, flingYUpInput
local dragSettingLabel, dragToggleTrack, dragToggleKnob

local sprintGui, sprintFloatFrame, sprintFloatLabel
local sprintFloatToggleTrack, sprintFloatToggleKnob, sprintFloatWasDragged
local protectedAnimationIds, sprintMonitorConnection, lastSprintState
local isBindingSprintKey, isBindingKickKey, isConfigPanelOpen

local lerpColor, playTween, showToast, applyTextStroke
local addAnimatedGradient, disableCharacterCollisions, animateTextColor, addAnimatedStroke
local stopSprintAnimations, hideAllPanels, resetSprintFloatVisual, stopSprintIdleAnimation
local startSprintIdleAnimation, startSprintMonitor, disableSprint, enableSprint
local updateDragToggleVisual, stopSprintRunAnimation, updateConfigPanelPosition, setConfigPanelOpen
local setupLocalCharacterCollisions, getRootPart, performDropKick, updateSprintToggleVisual
local setSprintFloatActiveVisual, tweenFieldOfView, startSprintRunAnimation, disconnectSprintMonitor
local toggleSprint, setupCharacterDeathListener, setSprintFeatureEnabled, updateConfigButtonIcon

if (getgenv()).LJZG_DROPKICK then

  local existingDropKickGui = ((game:GetService("Players")).LocalPlayer:WaitForChild("PlayerGui")):FindFirstChild("DropKickGui_LJZG")

  if existingDropKickGui then
    local existingDropKickMain = existingDropKickGui:FindFirstChild("Main")

    if existingDropKickMain then
      local viewportSize = workspace.CurrentCamera.ViewportSize

      local existingGuiTweenService = game:GetService("TweenService")

      ;(existingGuiTweenService:Create(existingDropKickMain, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = (UDim2.new(
          0, viewportSize.X / 2 - existingDropKickMain.AbsoluteSize.X / 2, 0,
          viewportSize.Y / 2 - existingDropKickMain.AbsoluteSize.Y / 2
        )),
      })):Play()
    end
  end

  return
else
  (getgenv()).LJZG_DROPKICK = true

  task.delay(0.5, function()
    pcall(function()

      local starterGui = game:GetService("StarterGui")

      starterGui:SetCore("SendNotification", {
        Title = "DropKick",
        Text = "已加载 · 已修复并优化",
        Duration = 5,
      })

      return
    end)

    return
  end)

  local players = game:GetService("Players")

  runService = game:GetService("RunService")

  tweenService = game:GetService("TweenService")

  userInputService = game:GetService("UserInputService")
  localPlayer = players.LocalPlayer
  dropKickAnimationTrack = nil

  ;(getgenv()).KICKFLING_COOLDOWN = (getgenv()).KICKFLING_COOLDOWN or false
  ;(getgenv()).KICKFLING_COOLDOWN_SEC = (getgenv()).KICKFLING_COOLDOWN_SEC or 0

  theme = {
    Background = Color3.fromRGB(2, 8, 22),
    BackgroundTransparency = 0.25,
    Surface = Color3.fromRGB(8, 18, 38),
    SurfaceTransparency = 0.2,
    Text = Color3.fromRGB(245, 250, 255),
    TextDim = Color3.fromRGB(170, 200, 240),
    DeepBlue = Color3.fromRGB(40, 80, 200),
    RoyalBlue = Color3.fromRGB(60, 120, 240),
    Accent = Color3.fromRGB(80, 160, 255),
    Cyan = Color3.fromRGB(160, 235, 255),
    Purple = Color3.fromRGB(140, 120, 255),
    Pink = Color3.fromRGB(180, 160, 255),
    Success = Color3.fromRGB(100, 255, 200),
    Warning = Color3.fromRGB(255, 200, 100),
  }

  gradients = {
    Aurora = (ColorSequence.new({
      (ColorSequenceKeypoint.new(0, theme.Purple)), (ColorSequenceKeypoint.new(0.5, theme.Accent)),
      ColorSequenceKeypoint.new(1, theme.Cyan),
    })),
  }

  icons = {
    arrowLeft = "rbxassetid://119781639572794",
    arrowRight = "rbxassetid://98901772643464",
  }

  function lerpColor(colorA, colorB, alpha)

    return Color3.new(
      colorA.R + (colorB.R - colorA.R) * alpha, colorA.G + (colorB.G - colorA.G) * alpha, colorA.B + (colorB.B - colorA.B) * alpha
    )
  end

  function playTween(target, tweenInfo, properties)

    (tweenService:Create(target, tweenInfo, properties)):Play()
    return
  end

  function showToast(message, messageColor)
    local text = messageColor or theme.Text

    local parent = localPlayer.WaitForChild(localPlayer, "PlayerGui")

    local toastFrame = Instance.new("Frame")
    toastFrame.Size = UDim2.new(0, 250, 0, 40)
    toastFrame.Position = UDim2.new(0.5, -125, 0.8, 0)
    toastFrame.BackgroundColor3 = theme.Background
    toastFrame.BackgroundTransparency = 0.15
    toastFrame.BorderSizePixel = 0
    toastFrame.Parent = parent

    ;(Instance.new("UICorner", toastFrame)).CornerRadius = UDim.new(0, 8)

    local toastLabel = Instance.new("TextLabel")
    toastLabel.Size = UDim2.new(1, 0, 1, 0)
    toastLabel.BackgroundTransparency = 1
    toastLabel.Text = message
    toastLabel.TextColor3 = text
    toastLabel.TextSize = 14
    toastLabel.Font = Enum.Font.GothamBold
    toastLabel.TextStrokeTransparency = 0.5
    toastLabel.TextStrokeColor3 = theme.Accent
    toastLabel.Parent = toastFrame

    toastFrame:TweenPosition((UDim2.new(0.5, -125, 0.75, 0)), Enum.TweenInfo.new(
      0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out
    ))

    task.delay(2, function()

      toastFrame:TweenPosition((UDim2.new(0.5, -125, 0.85, 0)), Enum.TweenInfo.new(
        0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.In
      ))

      task.delay(0.3, function()
        toastFrame:Destroy()
        return
      end)

      return
    end)

    return
  end

  function applyTextStroke(textObject)

    if not textObject then
      return
    else
      local isTextLabel = textObject:IsA("TextLabel")

      local textBox = isTextLabel

      if not isTextLabel then
        local isTextButton = textObject:IsA("TextButton")

        textBox = isTextButton or textObject:IsA("TextBox")
      end

      if textBox then
        textObject.TextStrokeColor3 = theme.Accent

        local textSize = textObject.TextSize

        if textSize <= 14 then
          textObject.TextStrokeTransparency = 0.65
        else
          if textSize <= 18 then
            textObject.TextStrokeTransparency = 0.45
          else
            textObject.TextStrokeTransparency = 0.25
          end
        end
      end

      return
    end
  end

  function addAnimatedGradient(parent, rotation)

    local gradientRotation = rotation
    gradientRotation = gradientRotation or 45

    local uiGradient = Instance.new("UIGradient")
    uiGradient.Color = gradients.Aurora
    uiGradient.Rotation = gradientRotation
    uiGradient.Parent = parent

    task.spawn(function()

      while true do

        local gradientParentAlive = parent

        if parent then
          local gradientTargetParent = parent.Parent

          local liveGradientParent = gradientTargetParent

          if gradientTargetParent then

            liveGradientParent = uiGradient and uiGradient.Parent
          end

          gradientParentAlive = liveGradientParent
        end

        if gradientParentAlive then
          for i = gradientRotation, gradientRotation + 360, 2 do
            if not uiGradient.Parent then
              break
            else
              uiGradient.Rotation = i
              task.wait(0.03)
            end
          end
        else
          break
        end
      end

      return
    end)

    return uiGradient
  end

  function disableCharacterCollisions(character)

    for index, value in ipairs(character:GetDescendants()) do
      if (value:IsA("BasePart")) then
        value.CanCollide = false
      end
    end

    return
  end

  function animateTextColor(textObject, firstColor, secondColor, cycleDuration, startDelay)
    local firstTextColor = firstColor
    local cyan = secondColor
    local textCycleDuration = cycleDuration
    local textStartDelay = startDelay

    local purple = firstTextColor or theme.Purple
    firstTextColor = purple

    cyan = cyan or theme.Cyan
    textCycleDuration = textCycleDuration or 1.2
    textStartDelay = textStartDelay or 0

    task.spawn(function()

      if textStartDelay > 0 then
        task.wait(textStartDelay)
      end

      while true do

        if textObject and textObject.Parent then
          playTween(textObject, TweenInfo.new(textCycleDuration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            TextColor3 = cyan,
          })

          task.wait(textCycleDuration)

          playTween(textObject, TweenInfo.new(textCycleDuration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            TextColor3 = firstTextColor,
          })

          task.wait(textCycleDuration)
        else
          break
        end
      end

      return
    end)

    return
  end

  function addAnimatedStroke(parent, thickness)

    local uiStroke = Instance.new("UIStroke")
    uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    uiStroke.Thickness = thickness or 1.5
    uiStroke.Transparency = 0
    uiStroke.Color = Color3.new(1, 1, 1)
    uiStroke.Parent = parent

    local strokeGradient = Instance.new("UIGradient")
    strokeGradient.Color = gradients.Aurora
    strokeGradient.Rotation = 0
    strokeGradient.Parent = uiStroke

    task.spawn(function()
      local strokeRotationAngle = 0

      while true do

        if uiStroke and uiStroke.Parent then
          strokeRotationAngle = (strokeRotationAngle + 2) % 360
          strokeGradient.Rotation = strokeRotationAngle
          task.wait(0.04)
        else
          break
        end
      end

      return
    end)

    return uiStroke
  end

  local getPlayers = players.GetPlayers

  local function setupPlayerCollisions(player)

    if player == localPlayer then
      return
    else
      if player.Character then
        disableCharacterCollisions(player.Character)
      end

      player.CharacterAdded:Connect(function(character)
        task.wait(0.1)
        disableCharacterCollisions(character)

        character.DescendantAdded:Connect(function(descendant)

          if (descendant:IsA("BasePart")) then
            descendant.CanCollide = false
          end

          return
        end)

        return
      end)

      return
    end
  end

  for playerIndex, otherPlayer in ipairs(getPlayers(players)) do
    setupPlayerCollisions(otherPlayer)
  end

  players.PlayerAdded:Connect(setupPlayerCollisions)

  function setupLocalCharacterCollisions(character)

    for descendantIndex, characterPart in ipairs(character:GetDescendants()) do
      if (characterPart:IsA("BasePart")) then
        characterPart.CanCollide = false
      end
    end

    character.DescendantAdded:Connect(function(addedDescendant)

      if (addedDescendant:IsA("BasePart")) then
        addedDescendant.CanCollide = false
      end

      return
    end)

    return
  end

  localPlayer.CharacterAdded:Connect(function(spawnedLocalCharacter)
    task.wait(0.1)
    setupLocalCharacterCollisions(spawnedLocalCharacter)
    return
  end)

  if localPlayer.Character then
    setupLocalCharacterCollisions(localPlayer.Character)
  end

  function getRootPart(character)

    return character and character:FindFirstChild("HumanoidRootPart")
  end

  flingConfig = { force = 40, yUp = 300 }

  local function startFlingPhysicsLoop()
    task.spawn(function()
      local verticalNudge = 0.1

      while true do

        runService.Heartbeat:Wait()

        local physicsCharacter = localPlayer.Character

        local rootPart = getRootPart(physicsCharacter)

        while true do
          local characterReady = physicsCharacter

          if physicsCharacter then
            local physicsCharacterParent = physicsCharacter.Parent

            local physicsRootParent = physicsCharacterParent

            if physicsCharacterParent then

              physicsRootParent = rootPart and rootPart.Parent
            end

            characterReady = physicsRootParent
          end

          if not characterReady then

            runService.Heartbeat:Wait()
            physicsCharacter = localPlayer.Character
            rootPart = getRootPart(physicsCharacter)
          else
            break
          end
        end

        local velocity = rootPart.Velocity

        rootPart.Velocity = velocity * flingConfig.force + Vector3.new(0, flingConfig.yUp, 0)

        runService.RenderStepped:Wait()

        local characterReadyAfterRender = physicsCharacter

        if physicsCharacter then
          local renderCharacterParent = physicsCharacter.Parent

          local renderRootParent = renderCharacterParent

          if renderCharacterParent then

            renderRootParent = rootPart and rootPart.Parent
          end

          characterReadyAfterRender = renderRootParent
        end

        if characterReadyAfterRender then
          rootPart.Velocity = velocity
        end

        runService.Stepped:Wait()

        local characterReadyAfterStep = physicsCharacter

        if physicsCharacter then
          local steppedCharacterParent = physicsCharacter.Parent

          local steppedRootParent = steppedCharacterParent

          if steppedCharacterParent then

            steppedRootParent = rootPart and rootPart.Parent
          end

          characterReadyAfterStep = steppedRootParent
        end

        if characterReadyAfterStep then
          rootPart.Velocity = velocity + Vector3.new(0, verticalNudge, 0)
          verticalNudge = verticalNudge * -1
        end
      end
    end)

    return
  end

  startFlingPhysicsLoop()

  isDropKickPlaying = false

  function stopSprintAnimations()
    if sprintTrack then
      pcall(function()

        sprintTrack:Stop(0)
        return
      end)

      sprintTrack = nil
    end

    if idleSprintTrack then
      pcall(function()

        idleSprintTrack:Stop(0)
        return
      end)

      idleSprintTrack = nil
    end

    sprintRunning = false
    sprintIdling = false
    _lastAnimState = nil
    return
  end

  function performDropKick(button)
    local kickCharacter = localPlayer.Character

    local humanoid = kickCharacter and kickCharacter:FindFirstChildOfClass("Humanoid")
    local waitForChild, animation

    if not humanoid then
      return
    else
      if not (kickCharacter:FindFirstChild("HumanoidRootPart")) then
        return
      else
        local animator = humanoid:FindFirstChildOfClass("Animator")

        waitForChild = animator or humanoid:WaitForChild("Animator", 3)

        if not waitForChild then
          return
        else
          isDropKickPlaying = true
          stopSprintAnimations()

          if dropKickAnimationTrack then
            pcall(function()

              dropKickAnimationTrack:Stop()
              return
            end)
          end

          animation = Instance.new("Animation")
          animation.AnimationId = "rbxassetid://133566007754001"

          local animationLoaded, loadedDropKickTrack

          animationLoaded, loadedDropKickTrack = pcall(function()
            return waitForChild:LoadAnimation(animation)
          end)

          if animationLoaded and loadedDropKickTrack then
            dropKickAnimationTrack = loadedDropKickTrack
            dropKickAnimationTrack.Priority = Enum.AnimationPriority.Action

            dropKickAnimationTrack:Play()
          end

          playTween(button, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = Color3.fromRGB(255, 80, 40),
          })

          task.delay(0.15, function()
            playTween(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
              BackgroundColor3 = (lerpColor(theme.Surface, theme.Accent, 0.1)),
            })

            return
          end)

          task.delay(2, function()
            isDropKickPlaying = false
            _lastAnimState = nil
            return
          end)

          return
        end
      end
    end
  end

  local playerGui = localPlayer:WaitForChild("PlayerGui")

  local existingMainGui = playerGui:FindFirstChild("KickFlingGui_LJZG")

  if existingMainGui then
    local existingMainFrame = existingMainGui:FindFirstChild("MainFrame")

    if existingMainFrame then
      local existingViewportSize = workspace.CurrentCamera.ViewportSize

      ;(tweenService:Create(existingMainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
        Position = (UDim2.new(0, existingViewportSize.X / 2 - 110, 0, existingViewportSize.Y / 2 - 60)),
      })):Play()
    end

    return
  else
    local changelogTabButton, creditsTabButton, settingsTabButton, developerInfo, creditsScroll, developerCard, discordCard, sprintSettingRow, sprintSettingButton,
      dragSettingRow, dragSettingButton, sprintFloatButton

    mainGui = Instance.new("ScreenGui")
    mainGui.Name = "KickFlingGui_LJZG"
    mainGui.ResetOnSpawn = false
    mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    mainGui.Parent = playerGui

    mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 220, 0, 130)
    mainFrame.Position = UDim2.new(0.5, -110, 0.5, -65)
    mainFrame.BackgroundColor3 = theme.Background
    mainFrame.BackgroundTransparency = theme.BackgroundTransparency
    mainFrame.BorderSizePixel = 0

    do
      mainFrame.Parent = mainGui
      ;(Instance.new("UICorner", mainFrame)).CornerRadius = UDim.new(0, 14)
      addAnimatedStroke(mainFrame, 1.5)

      local titleLabel = Instance.new("TextLabel")
      titleLabel.Size = UDim2.new(1, 0, 0, 28)
      titleLabel.Position = UDim2.new(0, 0, 0, 0)
      titleLabel.BackgroundTransparency = 1
      titleLabel.Text = "DropKick  •  作者 LJZG"
      titleLabel.TextColor3 = theme.Purple
      titleLabel.TextSize = 11
      titleLabel.Font = Enum.Font.GothamBold
      titleLabel.Parent = mainFrame

      applyTextStroke(titleLabel)
      animateTextColor(titleLabel, theme.Purple, theme.Cyan, 1.2, 0)
      addAnimatedGradient(titleLabel, 45)
    end

    do
      local headerDivider = Instance.new("Frame")
      headerDivider.Size = UDim2.new(1, -20, 0, 1)
      headerDivider.Position = UDim2.new(0, 10, 0, 28)
      headerDivider.BackgroundColor3 = Color3.new(1, 1, 1)
      headerDivider.BackgroundTransparency = 0
      headerDivider.BorderSizePixel = 0
      headerDivider.Parent = mainFrame

      local headerGradient = Instance.new("UIGradient")
      headerGradient.Color = gradients.Aurora
      headerGradient.Rotation = 0
      headerGradient.Parent = headerDivider
    end

    dropKickButton = Instance.new("TextButton")
    dropKickButton.Size = UDim2.new(1, -20, 0, 40)
    dropKickButton.Position = UDim2.new(0, 10, 0, 36)
    dropKickButton.BackgroundColor3 = lerpColor(theme.Surface, theme.Accent, 0.1)
    dropKickButton.BackgroundTransparency = theme.SurfaceTransparency + 0.15
    dropKickButton.BorderSizePixel = 0
    dropKickButton.Text = "DropKick"
    dropKickButton.TextColor3 = theme.Text
    dropKickButton.TextSize = 15
    dropKickButton.Font = Enum.Font.GothamBold
    dropKickButton.Parent = mainFrame

    applyTextStroke(dropKickButton)
    animateTextColor(dropKickButton, theme.Purple, theme.Cyan, 1.2, 0.3)
    addAnimatedGradient(dropKickButton, 45)
    ;(Instance.new("UICorner", dropKickButton)).CornerRadius = UDim.new(0, 8)
    addAnimatedStroke(dropKickButton, 1)

    discordInviteButton = Instance.new("TextButton")
    discordInviteButton.Size = UDim2.new(0.7, 0, 0, 22)
    discordInviteButton.Position = UDim2.new(0.15, 0, 0, 98)
    discordInviteButton.BackgroundTransparency = 1
    discordInviteButton.Text = "discord.gg/rdwCqUp3AW"
    discordInviteButton.TextColor3 = theme.TextDim
    discordInviteButton.TextSize = 13
    discordInviteButton.Font = Enum.Font.Gotham
    discordInviteButton.BorderSizePixel = 0
    discordInviteButton.Parent = mainFrame

    applyTextStroke(discordInviteButton)
    discordCopyBusy = false

    discordInviteButton.MouseButton1Click:Connect(function()
      if discordCopyBusy then
        return
      else
        discordCopyBusy = true

        pcall(function()
          setclipboard("discord.gg/rdwCqUp3AW")
          return
        end)

        discordInviteButton.Text = "已复制！"
        playTween(discordInviteButton, TweenInfo.new(0.1), { TextColor3 = theme.Success })

        task.delay(1.5, function()
          discordInviteButton.Text = "discord.gg/rdwCqUp3AW"
          playTween(discordInviteButton, TweenInfo.new(0.3), { TextColor3 = theme.TextDim })
          discordCopyBusy = false
          return
        end)

        return
      end
    end)

    discordInviteButton.MouseEnter:Connect(function()
      if not discordCopyBusy then
        playTween(discordInviteButton, TweenInfo.new(0.15), { TextColor3 = theme.Cyan })
      end

      return
    end)

    discordInviteButton.MouseLeave:Connect(function()
      if not discordCopyBusy then
        playTween(discordInviteButton, TweenInfo.new(0.15), { TextColor3 = theme.TextDim })
      end

      return
    end)

    dragEnabled = true
    isMainDragging = false
    mainFrame.Active = true

    mainFrame.InputBegan:Connect(function(input)
      local mainDragStartPosition, mainFrameStartPosition, mainDragMoveConnection, mainDragEndConnection

      if not dragEnabled then
        return
      else
        if isMainDragging then
          return
        else

          if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
          else
            isMainDragging = true
            mainDragStartPosition = input.Position
            mainFrameStartPosition = mainFrame.Position
            mainDragMoveConnection = nil

            if input.UserInputType == Enum.UserInputType.Touch then

              mainDragMoveConnection = (input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.Change then
                  local touchPosition = input.Position

                  mainFrame.Position = UDim2.new(
                    mainFrameStartPosition.X.Scale, mainFrameStartPosition.X.Offset - (mainDragStartPosition.X - touchPosition.X),
                    mainFrameStartPosition.Y.Scale, mainFrameStartPosition.Y.Offset - (mainDragStartPosition.Y - touchPosition.Y)
                  )
                end

                return
              end))
            else

              mainDragMoveConnection = (userInputService.InputChanged:Connect(function(mainMouseInput)

                if mainMouseInput.UserInputType ~= Enum.UserInputType.MouseMovement then
                  return
                else
                  mainFrame.Position = UDim2.new(mainFrameStartPosition.X.Scale, mainFrameStartPosition.X.Offset
                    - (mainDragStartPosition.X - mainMouseInput.Position.X), mainFrameStartPosition.Y.Scale, mainFrameStartPosition.Y.Offset
                    - (mainDragStartPosition.Y - mainMouseInput.Position.Y))

                  return
                end
              end))
            end

            mainDragEndConnection = nil

            mainDragEndConnection = (input.Changed:Connect(function()

              if input.UserInputState == Enum.UserInputState.End then
                isMainDragging = false

                mainDragMoveConnection:Disconnect()

                mainDragEndConnection:Disconnect()
              end

              return
            end))

            return
          end
        end
      end
    end)

    kickButtonBusy = false

    if (getgenv()).KICKFLING_COOLDOWN then
      task.spawn(function()

        while (getgenv()).KICKFLING_COOLDOWN do

          dropKickButton.Text = "DropKick (" .. (getgenv()).KICKFLING_COOLDOWN_SEC .. "s)"
          playTween(dropKickButton, TweenInfo.new(0.1), { TextColor3 = theme.TextDim })
          task.wait(1)
        end

        dropKickButton.Text = "DropKick"
        playTween(dropKickButton, TweenInfo.new(0.2), { TextColor3 = theme.Text })
        return
      end)
    end

    dropKickButton.MouseButton1Click:Connect(function()

      if kickButtonBusy or (getgenv()).KICKFLING_COOLDOWN then
        return
      else
        kickButtonBusy = true
        ;(getgenv()).KICKFLING_COOLDOWN = true

        task.spawn(function()
          performDropKick(dropKickButton)
          kickButtonBusy = false
          local cooldownSteps = math.max(1, math.ceil(2))
          local cooldownStepDuration = 2 / cooldownSteps

          for j = cooldownSteps, 1, -1 do
            (getgenv()).KICKFLING_COOLDOWN_SEC = j
            dropKickButton.Text = "DropKick (" .. j .. "s)"
            playTween(dropKickButton, TweenInfo.new(0.1), { TextColor3 = theme.TextDim })
            task.wait(cooldownStepDuration)
          end

          ;(getgenv()).KICKFLING_COOLDOWN = false
          ;(getgenv()).KICKFLING_COOLDOWN_SEC = 0

          dropKickButton.Text = "DropKick"
          playTween(dropKickButton, TweenInfo.new(0.2), { TextColor3 = theme.Text })
          return
        end)

        return
      end
    end)

    dropKickButton.MouseEnter:Connect(function()
      playTween(dropKickButton, TweenInfo.new(0.15), { BackgroundTransparency = 0.05 })
      return
    end)

    dropKickButton.MouseLeave:Connect(function()
      playTween(dropKickButton, TweenInfo.new(0.15), {
        BackgroundTransparency = theme.SurfaceTransparency + 0.15,
      })

      return
    end)

    mainFrame.BackgroundTransparency = 1

    playTween(mainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
      BackgroundTransparency = theme.BackgroundTransparency,
    })

    sprintKey = Enum.KeyCode.E
    kickKey = Enum.KeyCode.Q
    kickHotkeyBusy = false
    sprintActive = false
    sprintEnabled = false
    isSprinting = false
    isSprintIdle = false
    sprintRunTrack = nil
    sprintIdleTrack = nil
    sprintSpeed = 32
    originalWalkSpeed = nil
    fovEnabled = false

    configToggleButton = Instance.new("ImageButton")
    configToggleButton.Name = "FloatCfgBtn"
    configToggleButton.Size = UDim2.new(0, 36, 0, 36)
    configToggleButton.Position = UDim2.new(0, 10, 0.5, -18)
    configToggleButton.BackgroundColor3 = lerpColor(theme.Surface, theme.Purple, 0.12)
    configToggleButton.BackgroundTransparency = 0.45
    configToggleButton.BorderSizePixel = 0
    configToggleButton.Image = icons.arrowLeft
    configToggleButton.ImageColor3 = theme.Text
    configToggleButton.ImageTransparency = 0.4
    configToggleButton.ScaleType = Enum.ScaleType.Fit
    configToggleButton.ZIndex = 20
    configToggleButton.Parent = mainGui

    ;(Instance.new("UICorner", configToggleButton)).CornerRadius = UDim.new(0, 9)
    addAnimatedStroke(configToggleButton, 1.5)

    configToggleButton.MouseEnter:Connect(function()
      playTween(configToggleButton, TweenInfo.new(0.15), {
        BackgroundTransparency = 0.3,
        ImageTransparency = 0.2,
      })

      return
    end)

    configToggleButton.MouseLeave:Connect(function()
      playTween(configToggleButton, TweenInfo.new(0.15), {
        BackgroundTransparency = 0.45,
        ImageTransparency = 0.4,
      })

      return
    end)

    isConfigButtonDragging = false
    configDragStartY = 0
    configDragStartOffsetY = 0
    viewportHeight = 0
    configToggleButton.Active = true

    configToggleButton.InputBegan:Connect(function(configDragInput)
      local configDragMoveConnection, configDragEndConnection

      if not dragEnabled then
        return
      else
        if isConfigButtonDragging then
          return
        else

          if configDragInput.UserInputType ~= Enum.UserInputType.MouseButton1
            and configDragInput.UserInputType ~= Enum.UserInputType.Touch then
            return
          else
            isConfigButtonDragging = true
            configDragStartY = configDragInput.Position.Y
            configDragStartOffsetY = configToggleButton.Position.Y.Offset
            viewportHeight = workspace.CurrentCamera.ViewportSize.Y
            configDragMoveConnection = nil

            if configDragInput.UserInputType == Enum.UserInputType.Touch then

              configDragMoveConnection = (configDragInput.Changed:Connect(function()
                if configDragInput.UserInputState == Enum.UserInputState.Change then
                  local touchConfigY

                  touchConfigY = math.clamp(
                    configDragStartOffsetY + (configDragInput.Position.Y - configDragStartY), 0, viewportHeight - configToggleButton.AbsoluteSize.Y
                  )

                  configToggleButton.Position = UDim2.new(0, 10, 0, touchConfigY)
                end

                return
              end))
            else

              configDragMoveConnection = (userInputService.InputChanged:Connect(function(configMouseInput)

                if configMouseInput.UserInputType ~= Enum.UserInputType.MouseMovement then
                  return
                else
                  local mouseConfigY

                  mouseConfigY = math.clamp(
                    configDragStartOffsetY + (configMouseInput.Position.Y - configDragStartY), 0, viewportHeight - configToggleButton.AbsoluteSize.Y
                  )

                  configToggleButton.Position = UDim2.new(0, 10, 0, mouseConfigY)
                  return
                end
              end))
            end

            configDragEndConnection = nil

            configDragEndConnection = (configDragInput.Changed:Connect(function()

              if configDragInput.UserInputState == Enum.UserInputState.End then
                isConfigButtonDragging = false

                configDragMoveConnection:Disconnect()

                configDragEndConnection:Disconnect()
              end

              return
            end))

            return
          end
        end
      end
    end)

    configTabPanel = Instance.new("Frame")
    configTabPanel.Name = "TabPanel"
    configTabPanel.Size = UDim2.new(0, 170, 0, 200)
    configTabPanel.Position = UDim2.new(0, 10000, 0, 10000)
    configTabPanel.BackgroundColor3 = theme.Background
    configTabPanel.BackgroundTransparency = theme.BackgroundTransparency
    configTabPanel.BorderSizePixel = 0

    do
      configTabPanel.Visible = false
      configTabPanel.ZIndex = 10
      configTabPanel.Parent = mainGui

      ;(Instance.new("UICorner", configTabPanel)).CornerRadius = UDim.new(0, 14)
      addAnimatedStroke(configTabPanel, 1.5)

      local menuTitleLabel = Instance.new("TextLabel")
      menuTitleLabel.Size = UDim2.new(1, 0, 0, 28)
      menuTitleLabel.Position = UDim2.new(0, 0, 0, 0)
      menuTitleLabel.BackgroundTransparency = 1
      menuTitleLabel.Text = "菜单"
      menuTitleLabel.TextColor3 = theme.Purple
      menuTitleLabel.TextSize = 11
      menuTitleLabel.Font = Enum.Font.GothamBold
      menuTitleLabel.ZIndex = 11
      menuTitleLabel.Parent = configTabPanel

      applyTextStroke(menuTitleLabel)
      animateTextColor(menuTitleLabel, theme.Purple, theme.Cyan, 1.2, 0)
      addAnimatedGradient(menuTitleLabel, 45)
    end

    do
      local menuDivider = Instance.new("Frame")
      menuDivider.Size = UDim2.new(1, -20, 0, 1)
      menuDivider.Position = UDim2.new(0, 10, 0, 28)
      menuDivider.BackgroundColor3 = Color3.new(1, 1, 1)
      menuDivider.BackgroundTransparency = 0
      menuDivider.BorderSizePixel = 0
      menuDivider.ZIndex = 11
      menuDivider.Parent = configTabPanel

      ;(Instance.new("UIGradient", menuDivider)).Color = gradients.Aurora

      local function createTabButton(label, yPosition)
        local tabButton = Instance.new("TextButton")

        tabButton.Name = label .. "TabBtn"
        tabButton.Size = UDim2.new(1, -20, 0, 40)
        tabButton.Position = UDim2.new(0, 10, 0, yPosition)
        tabButton.BackgroundColor3 = lerpColor(theme.Surface, theme.Purple, 0.12)
        tabButton.BackgroundTransparency = 0.3
        tabButton.BorderSizePixel = 0
        tabButton.Text = label
        tabButton.TextColor3 = theme.Text
        tabButton.TextSize = 13
        tabButton.Font = Enum.Font.GothamBold
        tabButton.ZIndex = 11
        tabButton.Parent = configTabPanel

        ;(Instance.new("UICorner", tabButton)).CornerRadius = UDim.new(0, 8)
        addAnimatedStroke(tabButton, 1)
        applyTextStroke(tabButton)

        tabButton.MouseEnter:Connect(function()
          playTween(tabButton, TweenInfo.new(0.15), { BackgroundTransparency = 0.15 })
          return
        end)

        tabButton.MouseLeave:Connect(function()
          playTween(tabButton, TweenInfo.new(0.15), { BackgroundTransparency = 0.3 })
          return
        end)

        return tabButton
      end

      changelogTabButton = createTabButton("更新日志", 36)
      creditsTabButton = createTabButton("鸣谢", 84)
      settingsTabButton = createTabButton("设置", 132)
    end

    local function createPopupPanel(title)
      local popupFrame = Instance.new("Frame")

      popupFrame.Size = UDim2.new(0, 300, 0, 260)
      popupFrame.Position = UDim2.new(0.5, -150, 0.5, -130)
      popupFrame.BackgroundColor3 = theme.Background
      popupFrame.BackgroundTransparency = theme.BackgroundTransparency
      popupFrame.BorderSizePixel = 0
      popupFrame.Visible = false
      popupFrame.ZIndex = 50
      popupFrame.Parent = mainGui

      ;(Instance.new("UICorner", popupFrame)).CornerRadius = UDim.new(0, 14)
      addAnimatedStroke(popupFrame, 1.5)

      local popupTitleLabel = Instance.new("TextLabel")
      popupTitleLabel.Size = UDim2.new(1, 0, 0, 28)
      popupTitleLabel.Position = UDim2.new(0, 0, 0, 0)
      popupTitleLabel.BackgroundTransparency = 1
      popupTitleLabel.Text = title
      popupTitleLabel.TextColor3 = theme.Purple
      popupTitleLabel.TextSize = 11
      popupTitleLabel.Font = Enum.Font.GothamBold
      popupTitleLabel.ZIndex = 51
      popupTitleLabel.Parent = popupFrame

      applyTextStroke(popupTitleLabel)
      animateTextColor(popupTitleLabel, theme.Purple, theme.Cyan, 1.2, 0)
      addAnimatedGradient(popupTitleLabel, 45)

      local popupDivider = Instance.new("Frame")
      popupDivider.Size = UDim2.new(1, -20, 0, 1)
      popupDivider.Position = UDim2.new(0, 10, 0, 28)
      popupDivider.BackgroundColor3 = Color3.new(1, 1, 1)
      popupDivider.BackgroundTransparency = 0
      popupDivider.BorderSizePixel = 0
      popupDivider.ZIndex = 51
      popupDivider.Parent = popupFrame

      ;(Instance.new("UIGradient", popupDivider)).Color = gradients.Aurora

      local closeButton = Instance.new("TextButton")
      closeButton.Size = UDim2.new(0, 60, 0, 24)
      closeButton.Position = UDim2.new(0.5, -30, 1, -32)
      closeButton.BackgroundColor3 = lerpColor(theme.Surface, Color3.fromRGB(255, 60, 60), 0.15)
      closeButton.BackgroundTransparency = 0.25
      closeButton.BorderSizePixel = 0
      closeButton.Text = "关闭"
      closeButton.TextColor3 = Color3.fromRGB(255, 120, 120)
      closeButton.TextSize = 11
      closeButton.Font = Enum.Font.GothamBold
      closeButton.ZIndex = 51
      closeButton.Parent = popupFrame

      ;(Instance.new("UICorner", closeButton)).CornerRadius = UDim.new(0, 6)
      addAnimatedStroke(closeButton, 1)
      applyTextStroke(closeButton)

      closeButton.MouseEnter:Connect(function()
        playTween(closeButton, TweenInfo.new(0.15), { BackgroundTransparency = 0.1 })
        return
      end)

      closeButton.MouseLeave:Connect(function()
        playTween(closeButton, TweenInfo.new(0.15), { BackgroundTransparency = 0.25 })
        return
      end)

      closeButton.MouseButton1Click:Connect(function()
        popupFrame.Visible = false
        return
      end)

      return popupFrame
    end

    changelogTypeColors = {
      new = Color3.fromRGB(85, 200, 130),
      fix = Color3.fromRGB(230, 90, 90),
      improve = theme.Accent,
    }

    changelogTypeLabels = { new = "新增", fix = "修复", improve = "优化" }
    changelogPanel = createPopupPanel("更新日志")

    changelogScroll = Instance.new("ScrollingFrame")
    changelogScroll.Size = UDim2.new(1, -16, 0, 188)
    changelogScroll.Position = UDim2.new(0, 8, 0, 34)
    changelogScroll.BackgroundTransparency = 1
    changelogScroll.BorderSizePixel = 0
    changelogScroll.ScrollBarThickness = 3
    changelogScroll.ScrollBarImageColor3 = theme.Accent
    changelogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    changelogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y

    do
      changelogScroll.ScrollingDirection = Enum.ScrollingDirection.Y
      changelogScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
      changelogScroll.ZIndex = 51
      changelogScroll.Parent = changelogPanel

      local uiListLayout = Instance.new("UIListLayout")
      uiListLayout.Padding = UDim.new(0, 14)
      uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
      uiListLayout.Parent = changelogScroll

      local uiPadding = Instance.new("UIPadding")
      uiPadding.PaddingTop = UDim.new(0, 6)
      uiPadding.PaddingBottom = UDim.new(0, 10)
      uiPadding.PaddingLeft = UDim.new(0, 4)
      uiPadding.PaddingRight = UDim.new(0, 8)
      uiPadding.Parent = changelogScroll
    end

    do

      local function createChangelogEntry(versionData, layoutOrder)
        local versionCard = Instance.new("Frame")

        versionCard.Name = versionData.version
        versionCard.BackgroundColor3 = lerpColor(theme.Surface, theme.Accent, 0.08)
        versionCard.BackgroundTransparency = 0.25
        versionCard.BorderSizePixel = 0
        versionCard.AutomaticSize = Enum.AutomaticSize.Y
        versionCard.Size = UDim2.new(1, 0, 0, 0)
        versionCard.LayoutOrder = layoutOrder
        versionCard.ZIndex = 52
        versionCard.Parent = changelogScroll

        ;(Instance.new("UICorner", versionCard)).CornerRadius = UDim.new(0, 10)
        addAnimatedStroke(versionCard, 1)

        local versionCardPadding = Instance.new("UIPadding")
        versionCardPadding.PaddingTop = UDim.new(0, 10)
        versionCardPadding.PaddingBottom = UDim.new(0, 12)
        versionCardPadding.PaddingLeft = UDim.new(0, 10)
        versionCardPadding.PaddingRight = UDim.new(0, 10)
        versionCardPadding.Parent = versionCard

        local versionCardLayout = Instance.new("UIListLayout")
        versionCardLayout.Padding = UDim.new(0, 8)
        versionCardLayout.SortOrder = Enum.SortOrder.LayoutOrder
        versionCardLayout.Parent = versionCard

        local versionHeader = Instance.new("Frame")
        versionHeader.BackgroundTransparency = 1
        versionHeader.Size = UDim2.new(1, 0, 0, 24)
        versionHeader.LayoutOrder = 1
        versionHeader.ZIndex = 53
        versionHeader.Parent = versionCard

        local versionBadge = Instance.new("Frame")
        versionBadge.BackgroundColor3 = theme.Accent
        versionBadge.Size = UDim2.new(0, 0, 1, 0)
        versionBadge.AutomaticSize = Enum.AutomaticSize.X
        versionBadge.ZIndex = 53
        versionBadge.Parent = versionHeader

        ;(Instance.new("UICorner", versionBadge)).CornerRadius = UDim.new(0, 6)
        addAnimatedStroke(versionBadge, 1)

        local versionBadgePadding = Instance.new("UIPadding")
        versionBadgePadding.PaddingLeft = UDim.new(0, 10)
        versionBadgePadding.PaddingRight = UDim.new(0, 10)
        versionBadgePadding.Parent = versionBadge

        local versionLabel = Instance.new("TextLabel")
        versionLabel.BackgroundTransparency = 1
        versionLabel.Size = UDim2.new(0, 0, 1, 0)
        versionLabel.AutomaticSize = Enum.AutomaticSize.X
        versionLabel.Text = versionData.version
        versionLabel.TextColor3 = Color3.new(1, 1, 1)
        versionLabel.TextSize = 12
        versionLabel.Font = Enum.Font.GothamBold
        versionLabel.ZIndex = 54
        versionLabel.Parent = versionBadge

        applyTextStroke(versionLabel)
        local versionTagLabel

        if versionData.tag then
          versionTagLabel = Instance.new("TextLabel")
          versionTagLabel.BackgroundTransparency = 1
          versionTagLabel.Size = UDim2.new(0, 0, 1, 0)
          versionTagLabel.AutomaticSize = Enum.AutomaticSize.X
          versionTagLabel.Text = versionData.tag
          versionTagLabel.TextColor3 = Color3.fromRGB(85, 200, 130)
          versionTagLabel.TextSize = 10
          versionTagLabel.Font = Enum.Font.GothamBold
          versionTagLabel.TextXAlignment = Enum.TextXAlignment.Left
          versionTagLabel.ZIndex = 53
          versionTagLabel.Parent = versionHeader

          applyTextStroke(versionTagLabel)

          ;(versionBadge:GetPropertyChangedSignal("AbsoluteSize")):Connect(function()
            versionTagLabel.Position = UDim2.new(0, versionBadge.AbsoluteSize.X + 8, 0, 0)
            return
          end)

          task.defer(function()
            versionTagLabel.Position = UDim2.new(0, versionBadge.AbsoluteSize.X + 8, 0, 0)
            return
          end)
        end

        local entryDivider = Instance.new("Frame")
        entryDivider.Size = UDim2.new(1, 0, 0, 1)
        entryDivider.BackgroundColor3 = theme.TextDim
        entryDivider.BackgroundTransparency = 0.8
        entryDivider.BorderSizePixel = 0
        entryDivider.LayoutOrder = 2
        entryDivider.ZIndex = 53
        entryDivider.Parent = versionCard

        for entryIndex, entryData in ipairs(versionData.entries) do
          local changelogRow = Instance.new("Frame")
          changelogRow.BackgroundTransparency = 1
          changelogRow.Size = UDim2.new(1, 0, 0, 0)
          changelogRow.AutomaticSize = Enum.AutomaticSize.Y
          changelogRow.LayoutOrder = entryIndex + 2
          changelogRow.ZIndex = 53
          changelogRow.Parent = versionCard

          local typeBadge = Instance.new("Frame")

          typeBadge.BackgroundColor3 = changelogTypeColors[entryData.type] or theme.Accent
          typeBadge.BackgroundTransparency = 0.7
          typeBadge.Size = UDim2.new(0, 0, 0, 18)
          typeBadge.AutomaticSize = Enum.AutomaticSize.X
          typeBadge.ZIndex = 54
          typeBadge.Parent = changelogRow

          ;(Instance.new("UICorner", typeBadge)).CornerRadius = UDim.new(0, 5)
          addAnimatedStroke(typeBadge, 1)

          local typeBadgePadding = Instance.new("UIPadding")
          typeBadgePadding.PaddingLeft = UDim.new(0, 6)
          typeBadgePadding.PaddingRight = UDim.new(0, 6)
          typeBadgePadding.Parent = typeBadge

          local typeBadgeLabel = Instance.new("TextLabel")
          typeBadgeLabel.BackgroundTransparency = 1
          typeBadgeLabel.Size = UDim2.new(0, 0, 1, 0)
          typeBadgeLabel.AutomaticSize = Enum.AutomaticSize.X

          local typeLabel = changelogTypeLabels[entryData.type]

          local upper = typeLabel

          if not typeLabel then

            upper = entryData.type:upper()
          end

          typeBadgeLabel.Text = upper
          typeBadgeLabel.TextColor3 = Color3.new(1, 1, 1)
          typeBadgeLabel.TextSize = 9
          typeBadgeLabel.Font = Enum.Font.GothamBold
          typeBadgeLabel.ZIndex = 55
          typeBadgeLabel.Parent = typeBadge

          applyTextStroke(typeBadgeLabel)

          local changelogTextLabel = Instance.new("TextLabel")
          changelogTextLabel.BackgroundTransparency = 1
          changelogTextLabel.Position = UDim2.new(0, typeBadge.AbsoluteSize.X + 10, 0, 0)
          changelogTextLabel.Size = UDim2.new(1, -(typeBadge.AbsoluteSize.X + 10), 0, 0)
          changelogTextLabel.AutomaticSize = Enum.AutomaticSize.Y
          changelogTextLabel.Text = entryData.text
          changelogTextLabel.TextColor3 = theme.TextDim
          changelogTextLabel.TextSize = 11
          changelogTextLabel.Font = Enum.Font.Gotham
          changelogTextLabel.TextXAlignment = Enum.TextXAlignment.Left
          changelogTextLabel.TextYAlignment = Enum.TextYAlignment.Center
          changelogTextLabel.TextWrapped = true
          changelogTextLabel.ZIndex = 54
          changelogTextLabel.Parent = changelogRow

          ;(typeBadge:GetPropertyChangedSignal("AbsoluteSize")):Connect(function()
            changelogTextLabel.Position = UDim2.new(0, typeBadge.AbsoluteSize.X + 10, 0, 0)
            changelogTextLabel.Size = UDim2.new(1, -(typeBadge.AbsoluteSize.X + 10), 0, 0)
            return
          end)

          task.defer(function()
            changelogTextLabel.Position = UDim2.new(0, typeBadge.AbsoluteSize.X + 10, 0, 0)
            changelogTextLabel.Size = UDim2.new(1, -(typeBadge.AbsoluteSize.X + 10), 0, 0)
            return
          end)
        end

        return
      end

      for versionIndex, changelogVersion in ipairs({
        {
          version = "v3.0",
          tag = "最新",
          entries = {
            { text = "DropKick 不再重置玩家", type = "fix" },
            { text = "新增图标", type = "new" }, { text = "新增 3 个标签页", type = "new" },
            { text = "性能优化", type = "improve" },
            { text = "以及一些其他细节", type = "new" },
          },
        },
        {
          version = "v2.0",
          entries = {
            { text = "冲刺系统", type = "new" }, { text = "配置按钮", type = "new" },
            { text = "Fling 力度", type = "new" }, { text = "上升力度", type = "new" },
            { text = "以及更多！", type = "new" },
          },
        },
        {
          version = "v1.0",
          entries = {
            { text = "初始版本", type = "new" }, { text = "无敌模式", type = "new" },
            { text = "配置系统", type = "new" },
          },
        },
      }) do
        createChangelogEntry(changelogVersion, versionIndex)
      end

      developerInfo = { icon = "rbxassetid://129653946489627", label = "开发者", value = "LJZG" }
      creditsPanel = createPopupPanel("鸣谢")

      creditsScroll = Instance.new("ScrollingFrame")
      creditsScroll.Size = UDim2.new(1, -16, 0, 188)
      creditsScroll.Position = UDim2.new(0, 8, 0, 34)
      creditsScroll.BackgroundTransparency = 1
      creditsScroll.BorderSizePixel = 0
    end

    do
      creditsScroll.ScrollBarThickness = 3
      creditsScroll.ScrollBarImageColor3 = theme.Accent
      creditsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
      creditsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
      creditsScroll.ScrollingDirection = Enum.ScrollingDirection.Y
      creditsScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
      creditsScroll.ZIndex = 51
      creditsScroll.Parent = creditsPanel

      local creditsLayout = Instance.new("UIListLayout")
      creditsLayout.Padding = UDim.new(0, 10)
      creditsLayout.SortOrder = Enum.SortOrder.LayoutOrder
      creditsLayout.Parent = creditsScroll
    end

    do
      local creditsPadding = Instance.new("UIPadding")
      creditsPadding.PaddingTop = UDim.new(0, 4)
      creditsPadding.PaddingBottom = UDim.new(0, 12)
      creditsPadding.PaddingLeft = UDim.new(0, 4)
      creditsPadding.PaddingRight = UDim.new(0, 8)
      creditsPadding.Parent = creditsScroll

      developerCard = Instance.new("Frame")
      developerCard.BackgroundColor3 = lerpColor(theme.Surface, theme.Accent, 0.08)
      developerCard.BackgroundTransparency = 0.25
      developerCard.Size = UDim2.new(1, 0, 0, 84)
    end

    do
      developerCard.LayoutOrder = 1
      developerCard.ZIndex = 52
      developerCard.Parent = creditsScroll

      ;(Instance.new("UICorner", developerCard)).CornerRadius = UDim.new(0, 10)
      addAnimatedStroke(developerCard, 1)

      local developerIconCircle = Instance.new("Frame")
      developerIconCircle.AnchorPoint = Vector2.new(0.5, 0)
      developerIconCircle.Position = UDim2.new(0.5, 0, 0, 12)
      developerIconCircle.Size = UDim2.new(0, 32, 0, 32)
      developerIconCircle.BackgroundColor3 = theme.Accent
      developerIconCircle.BackgroundTransparency = 0.85
      developerIconCircle.ZIndex = 53
      developerIconCircle.Parent = developerCard

      ;(Instance.new("UICorner", developerIconCircle)).CornerRadius = UDim.new(1, 0)
      addAnimatedStroke(developerIconCircle, 1)

      local imageLabel = Instance.new("ImageLabel")
      imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
      imageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
      imageLabel.Size = UDim2.new(0, 17, 0, 17)
      imageLabel.BackgroundTransparency = 1
      imageLabel.Image = developerInfo.icon
      imageLabel.ImageColor3 = theme.Text
      imageLabel.ZIndex = 54
      imageLabel.Parent = developerIconCircle
    end

    do
      local developerNameLabel = Instance.new("TextLabel")
      developerNameLabel.BackgroundTransparency = 1
      developerNameLabel.AnchorPoint = Vector2.new(0.5, 0)
      developerNameLabel.Position = UDim2.new(0.5, 0, 0, 50)
      developerNameLabel.Size = UDim2.new(1, -8, 0, 16)
      developerNameLabel.Text = developerInfo.value
      developerNameLabel.TextColor3 = theme.Text
      developerNameLabel.TextSize = 13
      developerNameLabel.Font = Enum.Font.GothamBold
      developerNameLabel.TextXAlignment = Enum.TextXAlignment.Center
      developerNameLabel.ZIndex = 53
      developerNameLabel.Parent = developerCard

      applyTextStroke(developerNameLabel)
    end

    do
      local developerRoleLabel = Instance.new("TextLabel")
      developerRoleLabel.BackgroundTransparency = 1
      developerRoleLabel.AnchorPoint = Vector2.new(0.5, 0)
      developerRoleLabel.Position = UDim2.new(0.5, 0, 0, 67)
      developerRoleLabel.Size = UDim2.new(1, -8, 0, 14)
      developerRoleLabel.Text = developerInfo.label
      developerRoleLabel.TextColor3 = theme.TextDim
      developerRoleLabel.TextSize = 10
      developerRoleLabel.Font = Enum.Font.Gotham
      developerRoleLabel.TextXAlignment = Enum.TextXAlignment.Center
      developerRoleLabel.ZIndex = 53
      developerRoleLabel.Parent = developerCard

      applyTextStroke(developerRoleLabel)
    end

    do
      local inspirationLabel = Instance.new("TextLabel")
      inspirationLabel.BackgroundTransparency = 1
      inspirationLabel.Size = UDim2.new(1, 0, 0, 16)
      inspirationLabel.Text = "灵感来自 stormzdev"
      inspirationLabel.TextColor3 = theme.TextDim
      inspirationLabel.TextTransparency = 0.25
      inspirationLabel.TextSize = 11
      inspirationLabel.Font = Enum.Font.Gotham
      inspirationLabel.TextXAlignment = Enum.TextXAlignment.Center
      inspirationLabel.LayoutOrder = 2
      inspirationLabel.ZIndex = 52
      inspirationLabel.Parent = creditsScroll

      applyTextStroke(inspirationLabel)
    end

    do
      discordCard = Instance.new("Frame")
      discordCard.BackgroundColor3 = lerpColor(theme.Surface, theme.Purple, 0.12)
      discordCard.BackgroundTransparency = 0.2
      discordCard.Size = UDim2.new(1, 0, 0, 72)
      discordCard.LayoutOrder = 3
      discordCard.ZIndex = 52
      discordCard.Parent = creditsScroll

      ;(Instance.new("UICorner", discordCard)).CornerRadius = UDim.new(0, 12)
      addAnimatedStroke(discordCard, 1.5)

      local discordGradient = Instance.new("UIGradient")

      discordGradient.Color = ColorSequence.new({
        (ColorSequenceKeypoint.new(0, theme.Purple)),
        (ColorSequenceKeypoint.new(0.5, theme.Accent)), ColorSequenceKeypoint.new(1, theme.Cyan),
      })

      discordGradient.Rotation = 90

      discordGradient.Transparency = NumberSequence.new({
        (NumberSequenceKeypoint.new(0, 0.85)), NumberSequenceKeypoint.new(1, 0.95),
      })

      discordGradient.Parent = discordCard
    end

    do
      local discordIconCircle = Instance.new("Frame")
      discordIconCircle.AnchorPoint = Vector2.new(0, 0.5)
      discordIconCircle.Position = UDim2.new(0, 12, 0.5, 0)
      discordIconCircle.Size = UDim2.new(0, 40, 0, 40)
      discordIconCircle.BackgroundColor3 = theme.Purple
      discordIconCircle.BackgroundTransparency = 0.75
      discordIconCircle.ZIndex = 53
      discordIconCircle.Parent = discordCard

      ;(Instance.new("UICorner", discordIconCircle)).CornerRadius = UDim.new(1, 0)
      addAnimatedStroke(discordIconCircle, 1)

      local discordIcon = Instance.new("ImageLabel")
      discordIcon.AnchorPoint = Vector2.new(0.5, 0.5)
      discordIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
      discordIcon.Size = UDim2.new(0, 20, 0, 20)
      discordIcon.BackgroundTransparency = 1
      discordIcon.Image = "rbxassetid://90706166955323"
      discordIcon.ImageColor3 = theme.Text
      discordIcon.ZIndex = 54
      discordIcon.Parent = discordIconCircle
    end

    do
      local discordJoinLabel = Instance.new("TextLabel")
      discordJoinLabel.BackgroundTransparency = 1
      discordJoinLabel.Position = UDim2.new(0, 62, 0, 12)
      discordJoinLabel.Size = UDim2.new(1, -110, 0, 14)
      discordJoinLabel.Text = "加入我们的 Discord"
      discordJoinLabel.TextColor3 = theme.TextDim
      discordJoinLabel.TextSize = 10
      discordJoinLabel.Font = Enum.Font.Gotham
      discordJoinLabel.TextXAlignment = Enum.TextXAlignment.Left
      discordJoinLabel.ZIndex = 53
      discordJoinLabel.Parent = discordCard

      applyTextStroke(discordJoinLabel)
    end

    discordCodeLabel = Instance.new("TextLabel")
    discordCodeLabel.BackgroundTransparency = 1
    discordCodeLabel.Position = UDim2.new(0, 62, 0, 28)
    discordCodeLabel.Size = UDim2.new(1, -90, 0, 10)
    discordCodeLabel.Text = ".gg/rdwCqUp3AW"
    discordCodeLabel.TextColor3 = theme.Text
    discordCodeLabel.TextSize = 15
    discordCodeLabel.Font = Enum.Font.GothamBold
    discordCodeLabel.TextXAlignment = Enum.TextXAlignment.Left
    discordCodeLabel.ZIndex = 53
    discordCodeLabel.Parent = discordCard

    applyTextStroke(discordCodeLabel)

    discordCopyButton = Instance.new("TextButton")
    discordCopyButton.AnchorPoint = Vector2.new(1, 0.5)
    discordCopyButton.Position = UDim2.new(1, -12, 0.5, 0)
    discordCopyButton.Size = UDim2.new(0, 38, 0, 38)
    discordCopyButton.BackgroundColor3 = lerpColor(theme.Surface, theme.Purple, 0.2)
    discordCopyButton.BackgroundTransparency = 0.15
    discordCopyButton.Text = ""
    discordCopyButton.AutoButtonColor = false
    discordCopyButton.ZIndex = 53
    discordCopyButton.Parent = discordCard

    ;(Instance.new("UICorner", discordCopyButton)).CornerRadius = UDim.new(0, 10)
    addAnimatedStroke(discordCopyButton, 1)

    do

      discordCopyButton.MouseEnter:Connect(function()
        playTween(discordCopyButton, TweenInfo.new(0.15), { BackgroundTransparency = 0.05 })
        return
      end)

      discordCopyButton.MouseLeave:Connect(function()
        playTween(discordCopyButton, TweenInfo.new(0.15), { BackgroundTransparency = 0.15 })
        return
      end)

      local copyIcon = Instance.new("ImageLabel")
      copyIcon.AnchorPoint = Vector2.new(0.5, 0.5)
      copyIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
      copyIcon.Size = UDim2.new(0, 17, 0, 17)
      copyIcon.BackgroundTransparency = 1
      copyIcon.Image = "rbxassetid://107485544510830"
      copyIcon.ImageColor3 = theme.Text
      copyIcon.ImageTransparency = 0.3
      copyIcon.ZIndex = 54
      copyIcon.Parent = discordCopyButton
    end

    discordCopyButton.MouseButton1Click:Connect(function()
      local copySucceeded = pcall(function()
        setclipboard(".gg/rdwCqUp3AW")
        return
      end)

      local previousDiscordText = discordCodeLabel.Text
      local previousDiscordColor = discordCodeLabel.TextColor3

      local copyFeedbackText = copySucceeded and "已复制！" or "复制失败"
      discordCodeLabel.Text = copyFeedbackText
      local success = copySucceeded and theme.Success

      discordCodeLabel.TextColor3 = success or Color3.fromRGB(230, 90, 90)
      local tweenInfo = TweenInfo.new(0.1)

      local copyFeedbackBase = copySucceeded
      copyFeedbackBase = copySucceeded and lerpColor(theme.Success, Color3.fromRGB(0, 0, 0), 0.7)

      local copyFeedbackColor = copyFeedbackBase

      copyFeedbackColor = copyFeedbackBase
        or lerpColor(Color3.fromRGB(230, 90, 90), Color3.fromRGB(0, 0, 0), 0.7)

      playTween(discordCopyButton, tweenInfo, { BackgroundColor3 = copyFeedbackColor })

      task.delay(1, function()
        discordCodeLabel.Text = previousDiscordText
        discordCodeLabel.TextColor3 = previousDiscordColor

        playTween(discordCopyButton, TweenInfo.new(0.3), {
          BackgroundColor3 = (lerpColor(theme.Surface, theme.Purple, 0.2)),
        })

        return
      end)

      return
    end)

    settingsPanel = createPopupPanel("设置")

    settingsScroll = Instance.new("ScrollingFrame")
    settingsScroll.Size = UDim2.new(1, -16, 0, 188)
    settingsScroll.Position = UDim2.new(0, 8, 0, 34)
    settingsScroll.BackgroundTransparency = 1
    settingsScroll.BorderSizePixel = 0
    settingsScroll.ScrollBarThickness = 3
    settingsScroll.ScrollBarImageColor3 = theme.Accent
    settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 280)
    settingsScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    settingsScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
    settingsScroll.ZIndex = 51
    settingsScroll.Parent = settingsPanel

    local function createConfigTextBox(yPosition, placeholder, initialText)

      local configTextBox = Instance.new("TextBox")
      configTextBox.Size = UDim2.new(0, 70, 0, 22)
      configTextBox.Position = UDim2.new(1, -78, 0, yPosition - 2)
      configTextBox.BackgroundColor3 = lerpColor(theme.Surface, theme.Accent, 0.08)
      configTextBox.BackgroundTransparency = 0.25
      configTextBox.BorderSizePixel = 0
      configTextBox.Text = initialText
      configTextBox.TextColor3 = theme.Text
      configTextBox.TextSize = 12
      configTextBox.Font = Enum.Font.GothamBold
      configTextBox.PlaceholderText = placeholder
      configTextBox.ClearTextOnFocus = false
      configTextBox.ZIndex = 52
      configTextBox.Parent = settingsScroll

      ;(Instance.new("UICorner", configTextBox)).CornerRadius = UDim.new(0, 6)
      addAnimatedStroke(configTextBox, 1)
      applyTextStroke(configTextBox)
      return configTextBox
    end

    local function createConfigLabel(labelText, yPosition)

      local configLabel = Instance.new("TextLabel")
      configLabel.Size = UDim2.new(0.5, 0, 0, 18)
      configLabel.Position = UDim2.new(0, 8, 0, yPosition)
      configLabel.BackgroundTransparency = 1
      configLabel.Text = labelText
      configLabel.TextColor3 = theme.TextDim
      configLabel.TextSize = 10
      configLabel.Font = Enum.Font.Gotham
      configLabel.TextXAlignment = Enum.TextXAlignment.Left
      configLabel.ZIndex = 52
      configLabel.Parent = settingsScroll

      applyTextStroke(configLabel)
      return configLabel
    end

    local function createKeyButton(yPosition, keyCode)

      local keyButton = Instance.new("TextButton")
      keyButton.Size = UDim2.new(0, 70, 0, 22)
      keyButton.Position = UDim2.new(1, -78, 0, yPosition - 2)
      keyButton.BackgroundColor3 = lerpColor(theme.Surface, theme.Purple, 0.15)
      keyButton.BackgroundTransparency = 0.3
      keyButton.BorderSizePixel = 0
      keyButton.Text = keyCode.Name
      keyButton.TextColor3 = theme.Cyan
      keyButton.TextSize = 11
      keyButton.Font = Enum.Font.GothamBold
      keyButton.ZIndex = 52
      keyButton.Parent = settingsScroll

      ;(Instance.new("UICorner", keyButton)).CornerRadius = UDim.new(0, 6)
      addAnimatedStroke(keyButton, 1)
      applyTextStroke(keyButton)
      return keyButton
    end

    sprintSettingRow = Instance.new("Frame")
    sprintSettingRow.Size = UDim2.new(1, -16, 0, 30)
    sprintSettingRow.Position = UDim2.new(0, 8, 0, 10)
    sprintSettingRow.BackgroundColor3 = lerpColor(theme.Surface, theme.Accent, 0.1)
    sprintSettingRow.BackgroundTransparency = theme.SurfaceTransparency + 0.15
    sprintSettingRow.BorderSizePixel = 0
    sprintSettingRow.ZIndex = 52
    sprintSettingRow.Parent = settingsScroll

    ;(Instance.new("UICorner", sprintSettingRow)).CornerRadius = UDim.new(0, 8)
    addAnimatedStroke(sprintSettingRow, 1)

    sprintSettingLabel = Instance.new("TextLabel")
    sprintSettingLabel.Size = UDim2.new(0.45, 0, 1, 0)
    sprintSettingLabel.Position = UDim2.new(0, 8, 0, 0)
    sprintSettingLabel.BackgroundTransparency = 1
    sprintSettingLabel.Text = "冲刺"
    sprintSettingLabel.TextColor3 = theme.TextDim
    sprintSettingLabel.TextSize = 12
    sprintSettingLabel.Font = Enum.Font.GothamBold
    sprintSettingLabel.TextXAlignment = Enum.TextXAlignment.Left
    sprintSettingLabel.ZIndex = 53
    sprintSettingLabel.Parent = sprintSettingRow

    applyTextStroke(sprintSettingLabel)

    sprintToggleTrack = Instance.new("Frame")
    sprintToggleTrack.Size = UDim2.new(0, 36, 0, 18)
    sprintToggleTrack.Position = UDim2.new(1, -42, 0.5, -9)
    sprintToggleTrack.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
    sprintToggleTrack.BackgroundTransparency = 0.15
    sprintToggleTrack.BorderSizePixel = 0
    sprintToggleTrack.ZIndex = 53
    sprintToggleTrack.Parent = sprintSettingRow

    ;(Instance.new("UICorner", sprintToggleTrack)).CornerRadius = UDim.new(1, 0)

    sprintToggleKnob = Instance.new("Frame")
    sprintToggleKnob.Size = UDim2.new(0, 12, 0, 12)
    sprintToggleKnob.Position = UDim2.new(0, 3, 0.5, -6)
    sprintToggleKnob.BackgroundColor3 = theme.TextDim
    sprintToggleKnob.BorderSizePixel = 0
    sprintToggleKnob.ZIndex = 54
    sprintToggleKnob.Parent = sprintToggleTrack

    ;(Instance.new("UICorner", sprintToggleKnob)).CornerRadius = UDim.new(1, 0)

    sprintSettingButton = Instance.new("TextButton")
    sprintSettingButton.Size = UDim2.new(1, 0, 1, 0)
    sprintSettingButton.BackgroundTransparency = 1
    sprintSettingButton.Text = ""
    sprintSettingButton.ZIndex = 55
    sprintSettingButton.Parent = sprintSettingRow

    function updateSprintToggleVisual(enabled)
      if enabled then
        playTween(sprintToggleKnob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
          Position = (UDim2.new(0, 21, 0.5, -6)),
          BackgroundColor3 = theme.Success,
        })

        playTween(sprintToggleTrack, TweenInfo.new(0.18), {
          BackgroundColor3 = (lerpColor(theme.Success, Color3.fromRGB(0, 0, 0), 0.6)),
        })

        playTween(sprintSettingLabel, TweenInfo.new(0.15), { TextColor3 = theme.Success })
      else
        playTween(sprintToggleKnob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
          Position = (UDim2.new(0, 3, 0.5, -6)),
          BackgroundColor3 = theme.TextDim,
        })

        playTween(sprintToggleTrack, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(35, 35, 55) })
        playTween(sprintSettingLabel, TweenInfo.new(0.15), { TextColor3 = theme.TextDim })
      end

      return
    end

    createConfigLabel("冲刺按键：", 52)
    sprintKeyButton = createKeyButton(52, sprintKey)
    createConfigLabel("速度 (16-120)：", 78)
    sprintSpeedInput = createConfigTextBox(78, "32", tostring(32))
    createConfigLabel("DropKick 按键：", 108)
    kickKeyButton = createKeyButton(108, kickKey)
    createConfigLabel("Fling 力度 (1-100k)：", 138)
    flingForceInput = createConfigTextBox(138, "40", tostring(flingConfig.force))
    createConfigLabel("上升高度 (Y)：", 164)
    flingYUpInput = createConfigTextBox(164, "300", tostring(flingConfig.yUp))

    dragSettingRow = Instance.new("Frame")
    dragSettingRow.Size = UDim2.new(1, -16, 0, 30)
    dragSettingRow.Position = UDim2.new(0, 8, 0, 194)
    dragSettingRow.BackgroundColor3 = lerpColor(theme.Surface, theme.Accent, 0.1)
    dragSettingRow.BackgroundTransparency = theme.SurfaceTransparency + 0.15
    dragSettingRow.BorderSizePixel = 0
    dragSettingRow.ZIndex = 52
    dragSettingRow.Parent = settingsScroll

    ;(Instance.new("UICorner", dragSettingRow)).CornerRadius = UDim.new(0, 8)
    addAnimatedStroke(dragSettingRow, 1)

    dragSettingLabel = Instance.new("TextLabel")
    dragSettingLabel.Size = UDim2.new(0.65, 0, 1, 0)
    dragSettingLabel.Position = UDim2.new(0, 8, 0, 0)
    dragSettingLabel.BackgroundTransparency = 1
    dragSettingLabel.Text = "拖动界面"
    dragSettingLabel.TextColor3 = theme.TextDim
    dragSettingLabel.TextSize = 11
    dragSettingLabel.Font = Enum.Font.GothamBold
    dragSettingLabel.TextXAlignment = Enum.TextXAlignment.Left
    dragSettingLabel.ZIndex = 53
    dragSettingLabel.Parent = dragSettingRow

    applyTextStroke(dragSettingLabel)

    dragToggleTrack = Instance.new("Frame")
    dragToggleTrack.Size = UDim2.new(0, 36, 0, 18)
    dragToggleTrack.Position = UDim2.new(1, -42, 0.5, -9)
    dragToggleTrack.BackgroundColor3 = lerpColor(theme.Success, Color3.fromRGB(0, 0, 0), 0.6)
    dragToggleTrack.BackgroundTransparency = 0.15
    dragToggleTrack.BorderSizePixel = 0
    dragToggleTrack.ZIndex = 53
    dragToggleTrack.Parent = dragSettingRow

    ;(Instance.new("UICorner", dragToggleTrack)).CornerRadius = UDim.new(1, 0)

    dragToggleKnob = Instance.new("Frame")
    dragToggleKnob.Size = UDim2.new(0, 12, 0, 12)
    dragToggleKnob.Position = UDim2.new(0, 21, 0.5, -6)
    dragToggleKnob.BackgroundColor3 = theme.Success
    dragToggleKnob.BorderSizePixel = 0
    dragToggleKnob.ZIndex = 54
    dragToggleKnob.Parent = dragToggleTrack

    ;(Instance.new("UICorner", dragToggleKnob)).CornerRadius = UDim.new(1, 0)

    dragSettingButton = Instance.new("TextButton")
    dragSettingButton.Size = UDim2.new(1, 0, 1, 0)
    dragSettingButton.BackgroundTransparency = 1
    dragSettingButton.Text = ""
    dragSettingButton.ZIndex = 55
    dragSettingButton.Parent = dragSettingRow

    playTween(dragSettingLabel, TweenInfo.new(0), { TextColor3 = theme.Success })

    function updateDragToggleVisual(enabled)
      if enabled then
        playTween(dragToggleKnob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
          Position = (UDim2.new(0, 21, 0.5, -6)),
          BackgroundColor3 = theme.Success,
        })

        playTween(dragToggleTrack, TweenInfo.new(0.18), {
          BackgroundColor3 = (lerpColor(theme.Success, Color3.fromRGB(0, 0, 0), 0.6)),
        })

        playTween(dragSettingLabel, TweenInfo.new(0.15), { TextColor3 = theme.Success })
      else
        playTween(dragToggleKnob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
          Position = (UDim2.new(0, 3, 0.5, -6)),
          BackgroundColor3 = theme.TextDim,
        })

        playTween(dragToggleTrack, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(35, 35, 55) })
        playTween(dragSettingLabel, TweenInfo.new(0.15), { TextColor3 = theme.TextDim })
      end

      return
    end

    function hideAllPanels()
      changelogPanel.Visible = false
      creditsPanel.Visible = false
      settingsPanel.Visible = false
      return
    end

    do

      changelogTabButton.MouseButton1Click:Connect(function()
        hideAllPanels()

        changelogPanel.Visible = true
        changelogPanel.BackgroundTransparency = 1

        playTween(changelogPanel, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
          BackgroundTransparency = theme.BackgroundTransparency,
        })

        return
      end)

      creditsTabButton.MouseButton1Click:Connect(function()
        hideAllPanels()

        creditsPanel.Visible = true
        creditsPanel.BackgroundTransparency = 1

        playTween(creditsPanel, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
          BackgroundTransparency = theme.BackgroundTransparency,
        })

        return
      end)

      settingsTabButton.MouseButton1Click:Connect(function()
        hideAllPanels()

        settingsPanel.Visible = true
        settingsPanel.BackgroundTransparency = 1

        playTween(settingsPanel, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
          BackgroundTransparency = theme.BackgroundTransparency,
        })

        return
      end)

      function saveConfig()
        pcall(function()
          if not (readfile and writefile) then
            return
          end

          local httpService = game:GetService("HttpService")
          local encoded, json = pcall(httpService.JSONEncode, httpService, {
            sprintSpeed = sprintSpeed,
            flingForce = flingConfig.force,
            flingYUp = flingConfig.yUp,
            sprintEnabled = sprintEnabled,
            fovEnabled = fovEnabled,
            dragEnabled = dragEnabled,
            sprintKey = sprintKey.Name,
            kickKey = kickKey.Name,
          })

          if encoded then
            writefile("ljzg_dropkick_cfg_v2.json", json)
          end
        end)
      end
    end

    sprintSpeedInput.FocusLost:Connect(function()

      local parsedSprintSpeed = tonumber(sprintSpeedInput.Text)

      local newSprintSpeed = parsedSprintSpeed and math.clamp((math.floor(parsedSprintSpeed)), 16, 120) or 32
      sprintSpeedInput.Text = tostring(newSprintSpeed)
      sprintSpeed = newSprintSpeed

      if isSprinting then
        local sprintSpeedCharacter = localPlayer.Character

        local sprintSpeedHumanoid = sprintSpeedCharacter
        sprintSpeedHumanoid = sprintSpeedCharacter and sprintSpeedCharacter:FindFirstChildOfClass("Humanoid")

        if sprintSpeedHumanoid then
          sprintSpeedHumanoid.WalkSpeed = sprintSpeed
        end
      end

      saveConfig()
      return
    end)

    flingForceInput.FocusLost:Connect(function()

      local parsedFlingForce = tonumber(flingForceInput.Text)

      local newFlingForce = parsedFlingForce and math.clamp((math.floor(parsedFlingForce)), 1, 100000) or flingConfig.force
      flingForceInput.Text = tostring(newFlingForce)
      flingConfig.force = newFlingForce
      saveConfig()
      return
    end)

    flingYUpInput.FocusLost:Connect(function()

      local parsedFlingYUp = tonumber(flingYUpInput.Text)

      local newFlingYUp = parsedFlingYUp and math.clamp((math.floor(parsedFlingYUp)), 0, 100000) or flingConfig.yUp
      flingYUpInput.Text = tostring(newFlingYUp)
      flingConfig.yUp = newFlingYUp
      saveConfig()
      return
    end)

    dragSettingButton.MouseButton1Click:Connect(function()
      dragEnabled = not dragEnabled
      updateDragToggleVisual(dragEnabled)

      if dragEnabled then
        showToast("🖱️ 界面拖动已开启", theme.Success)
      else
        showToast("界面拖动已关闭", theme.TextDim)
      end

      saveConfig()
      return
    end)

    sprintGui = Instance.new("ScreenGui")
    sprintGui.Name = "SprintFloatGui_LJZG"
    sprintGui.ResetOnSpawn = false
    sprintGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sprintGui.Enabled = false
    sprintGui.Parent = playerGui

    sprintFloatFrame = Instance.new("Frame")
    sprintFloatFrame.Name = "FloatFrame"
    sprintFloatFrame.Size = UDim2.new(0, 100, 0, 38)
    sprintFloatFrame.Position = UDim2.new(0.85, -50, 0.75, -19)
    sprintFloatFrame.BackgroundColor3 = lerpColor(theme.Surface, theme.Accent, 0.12)
    sprintFloatFrame.BackgroundTransparency = 0.2
    sprintFloatFrame.BorderSizePixel = 0
    sprintFloatFrame.ZIndex = 15
    sprintFloatFrame.Parent = sprintGui

    ;(Instance.new("UICorner", sprintFloatFrame)).CornerRadius = UDim.new(0, 10)
    addAnimatedStroke(sprintFloatFrame, 1.5)

    sprintFloatLabel = Instance.new("TextLabel")
    sprintFloatLabel.Size = UDim2.new(0, 62, 1, 0)
    sprintFloatLabel.Position = UDim2.new(0, 4, 0, 0)
    sprintFloatLabel.BackgroundTransparency = 1
    sprintFloatLabel.Text = "冲刺"
    sprintFloatLabel.TextColor3 = theme.Text
    sprintFloatLabel.TextSize = 12
    sprintFloatLabel.Font = Enum.Font.GothamBold
    sprintFloatLabel.TextXAlignment = Enum.TextXAlignment.Left
    sprintFloatLabel.ZIndex = 16
    sprintFloatLabel.Parent = sprintFloatFrame

    applyTextStroke(sprintFloatLabel)

    sprintFloatToggleTrack = Instance.new("Frame")
    sprintFloatToggleTrack.Size = UDim2.new(0, 30, 0, 16)
    sprintFloatToggleTrack.Position = UDim2.new(1, -34, 0.5, -8)
    sprintFloatToggleTrack.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
    sprintFloatToggleTrack.BackgroundTransparency = 0.15
    sprintFloatToggleTrack.BorderSizePixel = 0
    sprintFloatToggleTrack.ZIndex = 16
    sprintFloatToggleTrack.Parent = sprintFloatFrame

    ;(Instance.new("UICorner", sprintFloatToggleTrack)).CornerRadius = UDim.new(1, 0)

    sprintFloatToggleKnob = Instance.new("Frame")
    sprintFloatToggleKnob.Size = UDim2.new(0, 10, 0, 10)
    sprintFloatToggleKnob.Position = UDim2.new(0, 3, 0.5, -5)
    sprintFloatToggleKnob.BackgroundColor3 = theme.TextDim
    sprintFloatToggleKnob.BorderSizePixel = 0
    sprintFloatToggleKnob.ZIndex = 17
    sprintFloatToggleKnob.Parent = sprintFloatToggleTrack

    ;(Instance.new("UICorner", sprintFloatToggleKnob)).CornerRadius = UDim.new(1, 0)

    sprintFloatButton = Instance.new("TextButton")
    sprintFloatButton.Name = "SprintFloatBtn"
    sprintFloatButton.Size = UDim2.new(1, 0, 1, 0)
    sprintFloatButton.BackgroundTransparency = 1
    sprintFloatButton.Text = ""
    sprintFloatButton.ZIndex = 18

    do
      function resetSprintFloatVisual()
        playTween(sprintFloatFrame, TweenInfo.new(0.2), {
          BackgroundColor3 = (lerpColor(theme.Surface, theme.Accent, 0.12)),
          BackgroundTransparency = 0.2,
        })

        playTween(sprintFloatToggleKnob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
          Position = (UDim2.new(0, 3, 0.5, -5)),
          BackgroundColor3 = theme.TextDim,
        })

        playTween(sprintFloatToggleTrack, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(35, 35, 55) })
        playTween(sprintFloatLabel, TweenInfo.new(0.15), { TextColor3 = theme.Text })

        return
      end

      sprintFloatButton.Parent = sprintFloatFrame

      function setSprintFloatActiveVisual()
        playTween(sprintFloatToggleKnob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
          Position = (UDim2.new(0, 17, 0.5, -5)),
          BackgroundColor3 = Color3.fromRGB(80, 200, 140),
        })

        playTween(sprintFloatToggleTrack, TweenInfo.new(0.18), {
          BackgroundColor3 = (lerpColor(theme.Success, Color3.fromRGB(0, 0, 0), 0.78)),
        })

        playTween(sprintFloatLabel, TweenInfo.new(0.15), { TextColor3 = theme.Text })

        return
      end

      sprintFloatFrame.Active = true
      sprintFloatWasDragged = false

      sprintFloatButton.InputBegan:Connect(function(sprintFloatDragInput)
        local sprintFloatDragStartPosition, sprintFloatStartPosition, sprintFloatMoveConnection, sprintFloatEndConnection

        if not dragEnabled then
          return
        else

          if sprintFloatDragInput.UserInputType ~= Enum.UserInputType.MouseButton1
            and sprintFloatDragInput.UserInputType ~= Enum.UserInputType.Touch then
            return
          else
            sprintFloatDragStartPosition = sprintFloatDragInput.Position
            sprintFloatStartPosition = sprintFloatFrame.Position
            sprintFloatWasDragged = false
            sprintFloatMoveConnection = nil

            if sprintFloatDragInput.UserInputType == Enum.UserInputType.Touch then

              sprintFloatMoveConnection = (sprintFloatDragInput.Changed:Connect(function()
                if sprintFloatDragInput.UserInputState == Enum.UserInputState.Change then
                  local touchDeltaX = sprintFloatDragInput.Position.X - sprintFloatDragStartPosition.X

                  local touchDeltaY = sprintFloatDragInput.Position.Y - sprintFloatDragStartPosition.Y

                  local touchMoved = (math.abs(touchDeltaX)) > 5

                  if touchMoved or (math.abs(touchDeltaY)) > 5 then
                    sprintFloatWasDragged = true
                  end

                  sprintFloatFrame.Position = UDim2.new(
                    sprintFloatStartPosition.X.Scale, sprintFloatStartPosition.X.Offset + touchDeltaX, sprintFloatStartPosition.Y.Scale,
                    sprintFloatStartPosition.Y.Offset + touchDeltaY
                  )
                end

                return
              end))
            else

              sprintFloatMoveConnection = (userInputService.InputChanged:Connect(function(sprintFloatMouseInput)

                if sprintFloatMouseInput.UserInputType ~= Enum.UserInputType.MouseMovement then
                  return
                else
                  local mouseDeltaX = sprintFloatMouseInput.Position.X - sprintFloatDragStartPosition.X

                  local mouseDeltaY = sprintFloatMouseInput.Position.Y - sprintFloatDragStartPosition.Y

                  local mouseMoved = (math.abs(mouseDeltaX)) > 5

                  if mouseMoved or (math.abs(mouseDeltaY)) > 5 then
                    sprintFloatWasDragged = true
                  end

                  sprintFloatFrame.Position = UDim2.new(
                    sprintFloatStartPosition.X.Scale, sprintFloatStartPosition.X.Offset + mouseDeltaX, sprintFloatStartPosition.Y.Scale,
                    sprintFloatStartPosition.Y.Offset + mouseDeltaY
                  )

                  return
                end
              end))
            end

            sprintFloatEndConnection = nil

            sprintFloatEndConnection = (sprintFloatDragInput.Changed:Connect(function()

              if sprintFloatDragInput.UserInputState == Enum.UserInputState.End then

                sprintFloatMoveConnection:Disconnect()

                sprintFloatEndConnection:Disconnect()
              end

              return
            end))

            return
          end
        end
      end)

      function tweenFieldOfView(fov)
        local currentCamera = workspace.CurrentCamera

        if not currentCamera then
          return
        else

          (tweenService:Create(currentCamera, (TweenInfo.new(
            0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out
          )), { FieldOfView = fov })):Play()

          return
        end
      end

      function stopSprintIdleAnimation()
        if not isSprintIdle then
          return
        else
          isSprintIdle = false

          if sprintIdleTrack then
            pcall(function()

              sprintIdleTrack:Stop(0.15)
              return
            end)

            sprintIdleTrack = nil
          end

          return
        end
      end

      function startSprintRunAnimation()
        local runAnimator, runAnimation

        if isSprinting then
          return
        else
          if isDropKickPlaying then
            return
          else
            local sprintRunCharacter = localPlayer.Character

            local sprintRunHumanoid = sprintRunCharacter and sprintRunCharacter:FindFirstChildOfClass("Humanoid")

            if not sprintRunHumanoid then
              return
            else
              local runAnimatorCandidate = sprintRunHumanoid:FindFirstChildOfClass("Animator")

              runAnimator = runAnimatorCandidate or sprintRunHumanoid:WaitForChild("Animator", 3)

              if not runAnimator then
                return
              else
                if sprintIdleTrack then
                  pcall(function()

                    sprintIdleTrack:Stop(0.1)
                    return
                  end)

                  sprintIdleTrack = nil
                end

                isSprintIdle = false
                isSprinting = true

                if sprintRunTrack then
                  pcall(function()

                    sprintRunTrack:Stop(0)
                    return
                  end)

                  sprintRunTrack = nil
                end

                runAnimation = Instance.new("Animation")

                runAnimation.AnimationId = "rbxassetid://78510387198062"
                local loadedRunTrack, runAnimationLoaded

                runAnimationLoaded, loadedRunTrack = pcall(function()
                  return runAnimator:LoadAnimation(runAnimation)
                end)

                if runAnimationLoaded and loadedRunTrack then
                  sprintRunTrack = loadedRunTrack
                  sprintRunTrack.Priority = Enum.AnimationPriority.Action
                  sprintRunTrack.Looped = true

                  sprintRunTrack:Play(0.15)

                  pcall(function()

                    sprintRunTrack:AdjustSpeed(5)
                    return
                  end)
                end

                if not originalWalkSpeed then
                  originalWalkSpeed = sprintRunHumanoid.WalkSpeed
                end

                sprintRunHumanoid.WalkSpeed = sprintSpeed

                if fovEnabled then
                  tweenFieldOfView(85)
                end

                return
              end
            end
          end
        end
      end
    end

    do
      function stopSprintRunAnimation(restoreWalkSpeed)

        if not isSprinting then
          return
        else
          isSprinting = false

          if sprintRunTrack then
            pcall(function()

              sprintRunTrack:Stop(0.15)
              return
            end)

            sprintRunTrack = nil
          end

          local stopSprintCharacter = localPlayer.Character

          local stopSprintHumanoid = stopSprintCharacter
          stopSprintHumanoid = stopSprintCharacter and stopSprintCharacter:FindFirstChildOfClass("Humanoid")

          if stopSprintHumanoid and restoreWalkSpeed then
            stopSprintHumanoid.WalkSpeed = originalWalkSpeed or 16
            originalWalkSpeed = nil
          end

          if fovEnabled then
            tweenFieldOfView(70)
          end

          return
        end
      end

      function startSprintIdleAnimation()
        local idleAnimator, idleAnimation

        if isSprintIdle then
          return
        else
          if isDropKickPlaying then
            return
          else
            local sprintIdleCharacter = localPlayer.Character

            local sprintIdleHumanoid = sprintIdleCharacter and sprintIdleCharacter:FindFirstChildOfClass("Humanoid")

            if not sprintIdleHumanoid then
              return
            else
              local idleAnimatorCandidate = sprintIdleHumanoid:FindFirstChildOfClass("Animator")

              idleAnimator = idleAnimatorCandidate or sprintIdleHumanoid:WaitForChild("Animator", 3)

              if not idleAnimator then
                return
              else
                isSprintIdle = true

                if sprintIdleTrack then
                  pcall(function()

                    sprintIdleTrack:Stop(0)
                    return
                  end)

                  sprintIdleTrack = nil
                end

                idleAnimation = Instance.new("Animation")

                idleAnimation.AnimationId = "rbxassetid://119545916455209"

                local idleAnimationLoaded, loadedIdleTrack

                idleAnimationLoaded, loadedIdleTrack = pcall(function()
                  return idleAnimator:LoadAnimation(idleAnimation)
                end)

                if idleAnimationLoaded and loadedIdleTrack then
                  sprintIdleTrack = loadedIdleTrack
                  sprintIdleTrack.Priority = Enum.AnimationPriority.Action
                  sprintIdleTrack.Looped = true

                  sprintIdleTrack:Play(0.2, 1, 1)
                end

                return
              end
            end
          end
        end
      end

      protectedAnimationIds = {
        ["rbxassetid://125750702"] = true,
        ["rbxassetid://125750759"] = true,
        ["rbxassetid://125750784"] = true,
        ["rbxassetid://616541015"] = true,
        ["rbxassetid://616548570"] = true,
        ["rbxassetid://616588295"] = true,
        ["rbxassetid://616581300"] = true,
        ["rbxassetid://507765644"] = true,
        ["rbxassetid://507767714"] = true,
      }

      sprintMonitorConnection = nil

      function startSprintMonitor()

        if sprintMonitorConnection then

          sprintMonitorConnection:Disconnect()
        end

        lastSprintState = nil

        sprintMonitorConnection = (runService.Heartbeat:Connect(function()
          local movementState

          if not sprintActive then
            return
          else
            if isDropKickPlaying then
              if isSprinting then
                stopSprintRunAnimation(false)
              end

              if isSprintIdle then
                stopSprintIdleAnimation()
              end

              lastSprintState = nil
              return
            else
              local monitoredCharacter = localPlayer.Character

              if not monitoredCharacter then
                return
              else
                local monitoredHumanoid = monitoredCharacter:FindFirstChildOfClass("Humanoid")

                if not monitoredHumanoid then
                  return
                else
                  local humanoidState = monitoredHumanoid:GetState()

                  local isJumping = humanoidState == Enum.HumanoidStateType.Jumping

                  local isAirborne = isJumping

                  if not isJumping then
                    local isFreefall = humanoidState == Enum.HumanoidStateType.Freefall

                    local airborneByState = isFreefall

                    if not isFreefall then

                      airborneByState = humanoidState == Enum.HumanoidStateType.Climbing
                        or humanoidState == Enum.HumanoidStateType.FallingDown
                    end

                    isAirborne = airborneByState
                  end

                  if isAirborne then
                    if isSprinting then
                      stopSprintRunAnimation(false)
                    end

                    if isSprintIdle then
                      stopSprintIdleAnimation()
                    end

                    lastSprintState = "air"
                    return
                  else
                    local humanoidRootPart = monitoredCharacter:FindFirstChild("HumanoidRootPart")

                    local horizontalSpeed

                    horizontalSpeed = humanoidRootPart and (Vector3.new(
                      humanoidRootPart.AssemblyLinearVelocity.X, 0,
                      humanoidRootPart.AssemblyLinearVelocity.Z
                    )).Magnitude or 0

                    if horizontalSpeed < 1 then
                      movementState = "still"
                    else
                      if horizontalSpeed < 16 then
                        movementState = "idle"
                      else
                        movementState = "run"
                      end
                    end

                    if movementState == lastSprintState then
                      local isRunState = movementState == "run"

                      local needsSprintSpeedRefresh = isRunState

                      if isRunState then

                        needsSprintSpeedRefresh = isSprinting and monitoredHumanoid.WalkSpeed ~= sprintSpeed
                      end

                      if needsSprintSpeedRefresh then
                        monitoredHumanoid.WalkSpeed = sprintSpeed
                      end

                      if movementState ~= "still" then
                        local monitoredAnimator = monitoredHumanoid:FindFirstChildOfClass("Animator")

                        if monitoredAnimator then
                          for key, animationTrack in pairs(monitoredAnimator:GetPlayingAnimationTracks()) do
                            local isRunTrack = animationTrack == sprintRunTrack

                            local isManagedTrack = isRunTrack

                            if not isRunTrack then

                              isManagedTrack = animationTrack == sprintIdleTrack or animationTrack == dropKickAnimationTrack
                            end

                            if isManagedTrack then
                            else

                              if protectedAnimationIds[animationTrack.Animation and animationTrack.Animation.AnimationId] then
                              else
                                animationTrack:Stop(0)
                              end
                            end
                          end
                        end
                      end

                      return
                    else
                      lastSprintState = movementState

                      if movementState == "still" then
                        if isSprinting then
                          stopSprintRunAnimation(true)
                        end

                        if isSprintIdle then
                          stopSprintIdleAnimation()
                        end
                      else
                        if movementState == "idle" then
                          if isSprinting then
                            stopSprintRunAnimation(false)
                          end

                          if not isSprintIdle then
                            startSprintIdleAnimation()
                          end
                        else
                          if isSprintIdle then
                            stopSprintIdleAnimation()
                          end

                          if not isSprinting then
                            startSprintRunAnimation()
                          end
                        end
                      end

                      return
                    end
                  end
                end
              end
            end
          end
        end))

        return
      end

      lastSprintState = nil
    end

    do

      function disableSprint()
        if not sprintActive then
          return
        else
          sprintActive = false
          lastSprintState = nil
          stopSprintIdleAnimation()
          stopSprintRunAnimation(false)
          disconnectSprintMonitor()
          resetSprintFloatVisual()

          local disableSprintCharacter = localPlayer.Character

          local disableSprintHumanoid = disableSprintCharacter
          disableSprintHumanoid = disableSprintCharacter and disableSprintCharacter:FindFirstChildOfClass("Humanoid")

          if disableSprintHumanoid then
            disableSprintHumanoid.WalkSpeed = originalWalkSpeed or 16
          end

          originalWalkSpeed = nil

          task.spawn(function()
            task.wait(0.05)
            local animationResetCharacter = localPlayer.Character

            if not animationResetCharacter then
              return
            else
              local animate = animationResetCharacter:FindFirstChild("Animate")

              if animate and animate:IsA("LocalScript") then
                animate.Disabled = true
                task.wait()
                animate.Disabled = false
              end

              return
            end
          end)

          return
        end
      end

      disconnectSprintMonitor = function()

        if sprintMonitorConnection then

          sprintMonitorConnection:Disconnect()
          sprintMonitorConnection = nil
        end

        lastSprintState = nil
        return
      end

      function enableSprint()
        if sprintActive then
          return
        else
          sprintActive = true
          lastSprintState = nil
          startSprintMonitor()
          setSprintFloatActiveVisual()
          return
        end
      end

      function toggleSprint()
        if sprintActive then
          disableSprint()
          showToast("冲刺已关闭", theme.TextDim)
        else
          enableSprint()
          showToast("🏃 冲刺已开启 · 移动时激活", theme.Success)
        end

        return
      end
    end

    sprintFloatButton.MouseButton1Click:Connect(function()
      if sprintFloatWasDragged then
        sprintFloatWasDragged = false
        return
      else
        toggleSprint()
        return
      end
    end)

    function setupCharacterDeathListener(character)
      local deathHumanoid = character:FindFirstChildOfClass("Humanoid")

      local resolvedHumanoid = deathHumanoid or character:WaitForChild("Humanoid", 5)

      if not resolvedHumanoid then
        return
      else

        resolvedHumanoid.Died:Connect(function()
          isDropKickPlaying = false
          return
        end)

        return
      end
    end

    if localPlayer.Character then
      setupCharacterDeathListener(localPlayer.Character)
    end

    localPlayer.CharacterAdded:Connect(function(respawnedCharacter)
      task.wait(0.1)
      setupCharacterDeathListener(respawnedCharacter)
      isDropKickPlaying = false
      isSprinting = false
      sprintRunTrack = nil
      isSprintIdle = false
      sprintIdleTrack = nil
      originalWalkSpeed = nil
      lastSprintState = nil

      if sprintActive then
        task.wait(0.4)
        startSprintMonitor()
      end

      return
    end)

    function setSprintFeatureEnabled(enabled)
      sprintEnabled = enabled
      sprintGui.Enabled = enabled
      updateSprintToggleVisual(enabled)
      fovEnabled = enabled

      if enabled then
        showToast("🏃 冲刺功能已启用", theme.Success)
      else
        if sprintActive then
          disableSprint()
        end

        showToast("冲刺功能已禁用", theme.TextDim)
      end

      saveConfig()
      return
    end

    sprintSettingButton.MouseButton1Click:Connect(function()
      setSprintFeatureEnabled(not sprintEnabled)
      return
    end)

    isBindingSprintKey = false

    sprintKeyButton.MouseButton1Click:Connect(function()
      local sprintKeyBindConnection

      if isBindingSprintKey then
        return
      else
        isBindingSprintKey = true
        sprintKeyButton.Text = "..."
        playTween(sprintKeyButton, TweenInfo.new(0.15), { TextColor3 = theme.Warning })
        sprintKeyBindConnection = nil

        sprintKeyBindConnection = (userInputService.InputBegan:Connect(function(sprintKeyInput, gameProcessed)

          if gameProcessed then
            return
          else
            if sprintKeyInput.UserInputType == Enum.UserInputType.Keyboard then
              sprintKey = sprintKeyInput.KeyCode
              sprintKeyButton.Text = sprintKeyInput.KeyCode.Name
              playTween(sprintKeyButton, TweenInfo.new(0.15), { TextColor3 = theme.Cyan })
              isBindingSprintKey = false

              sprintKeyBindConnection:Disconnect()
              saveConfig()
            end

            return
          end
        end))

        return
      end
    end)

    do
      isBindingKickKey = false

      kickKeyButton.MouseButton1Click:Connect(function()
        local kickKeyBindConnection

        if isBindingKickKey then
          return
        else
          isBindingKickKey = true
          kickKeyButton.Text = "..."
          playTween(kickKeyButton, TweenInfo.new(0.15), { TextColor3 = theme.Warning })
          kickKeyBindConnection = nil

          kickKeyBindConnection = (userInputService.InputBegan:Connect(function(kickKeyInput, gameProcessed)

            if gameProcessed then
              return
            else
              if kickKeyInput.UserInputType == Enum.UserInputType.Keyboard then
                kickKey = kickKeyInput.KeyCode
                kickKeyButton.Text = kickKeyInput.KeyCode.Name
                playTween(kickKeyButton, TweenInfo.new(0.15), { TextColor3 = theme.Cyan })
                isBindingKickKey = false

                kickKeyBindConnection:Disconnect()
                saveConfig()
              end

              return
            end
          end))

          return
        end
      end)

      userInputService.InputBegan:Connect(function(hotkeyInput, gameProcessed)

        if gameProcessed then
          return
        else
          if hotkeyInput.UserInputType ~= Enum.UserInputType.Keyboard then
            return
          else

            if isBindingSprintKey or isBindingKickKey then
              return
            else

              if hotkeyInput.KeyCode == sprintKey and sprintEnabled then
                toggleSprint()
              end

              local isKickKeyPressed = hotkeyInput.KeyCode == kickKey

              local canTriggerKick = isKickKeyPressed

              if isKickKeyPressed then

                canTriggerKick = not (getgenv()).KICKFLING_COOLDOWN and not kickHotkeyBusy
              end

              if canTriggerKick then
                kickHotkeyBusy = true
                ;(getgenv()).KICKFLING_COOLDOWN = true

                task.spawn(function()
                  performDropKick(dropKickButton)
                  local hotkeyCooldownSteps = math.max(1, math.ceil(2))
                  local hotkeyCooldownStepDuration = 2 / hotkeyCooldownSteps

                  for k = hotkeyCooldownSteps, 1, -1 do
                    (getgenv()).KICKFLING_COOLDOWN_SEC = k
                    dropKickButton.Text = "DropKick (" .. k .. "s)"
                    playTween(dropKickButton, TweenInfo.new(0.1), { TextColor3 = theme.TextDim })
                    task.wait(hotkeyCooldownStepDuration)
                  end

                  ;(getgenv()).KICKFLING_COOLDOWN = false
                  ;(getgenv()).KICKFLING_COOLDOWN_SEC = 0

                  dropKickButton.Text = "DropKick"
                  playTween(dropKickButton, TweenInfo.new(0.2), { TextColor3 = theme.Text })
                  kickHotkeyBusy = false
                  return
                end)
              end

              return
            end
          end
        end
      end)

      function updateConfigPanelPosition()
        local absolutePosition = configToggleButton.AbsolutePosition

        configTabPanel.Position = UDim2.new(
          0, absolutePosition.X + configToggleButton.AbsoluteSize.X + 8, 0, absolutePosition.Y
        )

        configTabPanel.Size = UDim2.new(0, 170, 0, 200)

        return
      end

      isConfigPanelOpen = false

      function setConfigPanelOpen(open)
        isConfigPanelOpen = open
        updateConfigButtonIcon(open)

        if not open then
          hideAllPanels()
        end

        if open then
          updateConfigPanelPosition()

          configTabPanel.Visible = true
          configTabPanel.BackgroundTransparency = 1

          playTween(configTabPanel, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
            BackgroundTransparency = theme.BackgroundTransparency,
          })

          playTween(configToggleButton, TweenInfo.new(0.15), {
            BackgroundColor3 = (lerpColor(theme.Surface, theme.Purple, 0.25)),
            BackgroundTransparency = 0.25,
            ImageTransparency = 0.15,
          })
        else
          playTween(configTabPanel, TweenInfo.new(0.22, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
          })

          playTween(configToggleButton, TweenInfo.new(0.15), {
            BackgroundColor3 = (lerpColor(theme.Surface, theme.Purple, 0.12)),
            BackgroundTransparency = 0.45,
            ImageTransparency = 0.4,
          })

          task.delay(0.23, function()
            configTabPanel.Visible = false
            return
          end)
        end

        return
      end
    end

    do
      updateConfigButtonIcon = function(open)

        configToggleButton.Image = open and icons.arrowRight or icons.arrowLeft
        return
      end

      configToggleButton.MouseButton1Click:Connect(function()
        if isConfigButtonDragging then
          isConfigButtonDragging = false
          return
        else
          setConfigPanelOpen(not isConfigPanelOpen)
          return
        end
      end)

      runService.RenderStepped:Connect(function()

        if isConfigPanelOpen and configTabPanel.Visible then
          updateConfigPanelPosition()
        end

        return
      end)

      return
    end
  end
end
