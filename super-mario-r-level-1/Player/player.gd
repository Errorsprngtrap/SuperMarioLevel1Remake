class_name Player extends CharacterBody2D

enum State{IDLE,WALK,JUMP,CROUCH,FALL}
enum PowerState{Small,Super,FireMan,Mini,StarMan,Giant}

@export var JUMP_VELOCITY : float = - 300.0 
@export var SPEEDMin : float = 250.0
@export var SPEEDMax : float = 400.0
@export var SPEED : float = 250.0
@export var SpeedAcceleration : float = 2.0
 
@export var Dead : bool = false

@export var currentState :State = State.IDLE
@export var currentPowerState:PowerState = PowerState.Small

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var big_sprite: AnimatedSprite2D = $BigSprite

func _physics_process(delta: float) -> void:
	if !Dead:
		gravity(delta)
		
		match currentState:
			State.IDLE:idle_State()
			State.WALK:walk_State()
			State.JUMP:jump_State()
			State.CROUCH:crouch_State()
			State.FALL:fall_State()
		
		move_and_slide()

func idle_State() -> void:
	print("Entering Idle")
	currentState = State.IDLE
	animated_sprite_2d.play("Idle")
	big_sprite.play("idle")
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		get_jump()
	if get_input() != 0 :
		walk_State()
	
func crouch_State() -> void:
	pass
	
func walk_State() -> void:
	print("Entering Walk")
	currentState = State.WALK
	var dir : float = get_input()
	
	if dir == 0 :
		idle_State()
	
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		get_jump()
		 
	if Input.is_action_just_pressed("sprint"):
		SPEED += SpeedAcceleration
	else:
		SPEED -= SpeedAcceleration
		
		
	SPEED = clampf(SPEED,SPEEDMin,SPEEDMax)
	
	velocity.x = dir * SPEED
	
	
	animated_sprite_2d.play("Walk_Run")
	big_sprite.play("WalkRun")
	
	
func jump_State() -> void:
	velocity.x = get_input() * SPEED
	if velocity.y >= 0 :
		fall_State()
	
func fall_State() -> void:
	print("Entering Fall")
	velocity.x = get_input() * SPEED
	currentState = State.FALL
	
	if is_on_floor():
		if get_input() == 0 :
			idle_State()
		else:
			walk_State()

func gravity(delta:float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func get_input() -> float:
	return Input.get_axis("left", "right")

func get_jump() -> void:
	print("Entering Jump")
	animated_sprite_2d.play("Jump")
	big_sprite.play("Jump")
	velocity.y = JUMP_VELOCITY
	currentState = State.JUMP

func Damage()-> void:
	if (currentPowerState == PowerState.Small or currentPowerState == PowerState.Mini) \
	and !Dead:
		print("hey")
		Dead = true
		Death()
	else:
		normalSize()
	
func Death()-> void:
	animated_sprite_2d.play("Death")
	var tween : Tween = create_tween()
	tween.tween_property(self, "position:y", position.y - 40, 0.4)
	tween.tween_property(self, "position:y", position.y + 300, 1.0)
	await tween.finished
	get_tree().quit()
	

func _on_stompzone_area_entered(area: Area2D) -> void:
	if Dead :
		print("ded")
		return
		
	if !area.is_in_group("Hurtbox"):
		return
	
	if area.get_parent() and area.get_parent() is Base_Ennemy:
		var ennemy : Base_Ennemy = area.get_parent()
		velocity.y = JUMP_VELOCITY
		currentState = State.JUMP
		ennemy.damage()

func Powering(newPowerState:PowerState)->void:
	if currentPowerState == PowerState.Giant:
		return
	
	currentPowerState = newPowerState
	print(currentPowerState)
	if currentPowerState == PowerState.Mini:
		scale = scale/2
		
	if currentPowerState == PowerState.Super:
		superShroom()
		
func superShroom() -> void:
	for node in find_children("*", "", true, false):
		if node.is_in_group("Big"):
			_set_active(node, true)
		elif node.is_in_group("Small"):
			_set_active(node, false)

func normalSize() -> void:
	for node in find_children("*", "", true, false):
		if node.is_in_group("Big"):
			_set_active(node, false)
		elif node.is_in_group("Small"):
			_set_active(node, true)

func _set_active(node: Node, active: bool) -> void:
	if node is CollisionShape2D:
		node.set_deferred("disabled", not active)
	node.visible = active
