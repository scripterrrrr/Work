local player = game.Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local is_enabled = false
local action_service = game:GetService("ContextActionService")
local run_service = game:GetService("RunService")
local input_service = game:GetService("UserInputService")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "InfiniteJumpToggleGui"
ScreenGui.Parent = PlayerGui

local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleJumpButton"
ToggleButton.Size = UDim2.new(0, 150, 0, 50)
ToggleButton.Position = UDim2.new(0.8, -75, 0.9, -25) 
ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Text = "ПРЫЖОК: ВЫКЛ"
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.TextSize = 20
ToggleButton.Parent = ScreenGui

local JUMP_ACTION_NAME = "InfiniteJumpOverride"
local RENDER_STEP_NAME = "InfiniteJumpStep"
local is_jump_key_held = false

local is_dragging = false
local drag_offset = Vector2.new()
local drag_connection = nil

local function on_button_input_changed(changedInput)
 if is_dragging and (changedInput.UserInputType == Enum.UserInputType.MouseMovement or changedInput.UserInputType == Enum.UserInputType.Touch) then
  local newPos = changedInput.Position - drag_offset
  local screenWidth = ScreenGui.AbsoluteSize.X
  local screenHeight = ScreenGui.AbsoluteSize.Y

  local x_scale = newPos.X / screenWidth
  local y_scale = newPos.Y / screenHeight

  ToggleButton.Position = UDim2.new(x_scale, 0, y_scale, 0)
 end
end

local function on_button_input_began(input)
 if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
  is_dragging = true
  drag_offset = input.Position - ToggleButton.AbsolutePosition
  if not drag_connection then
   drag_connection = input_service.InputChanged:Connect(on_button_input_changed)
  end
 end
end

local function on_button_input_ended(input)
 if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
  if drag_connection then
   drag_connection:Disconnect()
   drag_connection = nil
  end
  is_dragging = false
 end
end

ToggleButton.InputBegan:Connect(on_button_input_began)
input_service.InputEnded:Connect(on_button_input_ended)

local function force_jump_loop()
 if not is_enabled or not is_jump_key_held then return end

 local char = player.Character
 local humanoid = char and char:FindFirstChild("Humanoid")

 if humanoid and humanoid.Health > 0 and humanoid.PlatformStand == false then
  humanoid:ChangeState(Enum.HumanoidStateType.Landed)
  humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
 end
end

local function handle_custom_jump(actionName, inputState, inputObject)
 if actionName == JUMP_ACTION_NAME and is_enabled then
  if inputState == Enum.UserInputState.Begin then
   is_jump_key_held = true
  elseif inputState == Enum.UserInputState.End then
   is_jump_key_held = false
  end
  return Enum.ContextActionResult.Sink 
 end
 return Enum.ContextActionResult.Pass
end

local function toggle_exploit_bindings(enabled)
 action_service:UnbindAction(JUMP_ACTION_NAME)
 action_service:UnbindAction(Enum.PlayerActions.Jump) 

 if enabled then
  action_service:BindAction(
   JUMP_ACTION_NAME,
   handle_custom_jump,
   false, 
   Enum.PlayerActions.Jump
  )
  run_service:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Character.Value - 1, force_jump_loop)
 else
  action_service:BindAction(
   Enum.PlayerActions.Jump,
   function(...) return Enum.ContextActionResult.Pass end,
   false,
   Enum.PlayerActions.Jump
  )
  if run_service:IsBound(RENDER_STEP_NAME) then
   run_service:UnbindFromRenderStep(RENDER_STEP_NAME)
  end
  is_jump_key_held = false
 end
end

local function update_button_state()
 if is_enabled then
  ToggleButton.Text = "ПРЫЖОК: ВКЛ"
  ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
 else
  ToggleButton.Text = "ПРЫЖОК: ВЫКЛ"
  ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
 end
end

ToggleButton.MouseButton1Click:Connect(function()
 if not is_dragging then
  is_enabled = not is_enabled
  update_button_state()
  toggle_exploit_bindings(is_enabled)
 end
end)

toggle_exploit_bindings(false)
update_button_state()
