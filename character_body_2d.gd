extends CharacterBody2D


var SPEED = 225.0
const FRICTION = 36000
const ACCELERATION = 1200
var Fear: float = 100.0
var candy = 0

const DASH_SPEED = 700.0
const DASH_TIME = 0.15
const DASH_COOLDOWN = 0.6
var dash_timer = 0.0
var dash_cooldown_timer = 0.5
var dash_dir = Vector2.ZERO

const ANIMATION_DICT = {
	[1, -1]: "_up_right",
	[1, 0]: "_right",
	[1, 1]: "_down_right",
	[0, -1]: "_up",
	[0, 1]: "_down",
	[-1, -1]: "_up_left",
	[-1, 0]: "_left",
	[-1, 1]: "_down_left",
	}

@onready var sprite = $PlayerSprite
var prev_x = 0
var prev_y = -1
var facing_x = 0
var facing_y = -1
var state = "idle"


func _physics_process(delta):
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.

	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	dash_timer -= delta
	dash_cooldown_timer -= delta

	if Input.is_action_just_pressed("ui_accept") and dash_cooldown_timer <= 0:
		if direction != Vector2.ZERO:
			dash_dir = direction.normalized()
		else:
			dash_dir = Vector2(facing_x, facing_y).normalized()
		dash_timer = DASH_TIME
		dash_cooldown_timer = DASH_COOLDOWN

	if dash_timer > 0:
		state = "dash"
		velocity = dash_dir * DASH_SPEED
		move_and_slide()
		return

	if direction.x != 0:
		velocity.x = move_toward(velocity.x, direction.x * SPEED, ACCELERATION)
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
	if direction.y != 0:
		velocity.y = move_toward(velocity.y, direction.y * SPEED, ACCELERATION)
	else:
		velocity.y = move_toward(velocity.y, 0, FRICTION * delta)

	if prev_x != direction.x or prev_y != direction.y:
		if direction.x == 0 and direction.y == 0:
			state = "idle"
		else:
			facing_x = int(round(direction.x))
			facing_y = int(round(direction.y))
			state = "walk"
	sprite.play(state + ANIMATION_DICT[[facing_x, facing_y]])
	prev_x = direction.x
	prev_y = direction.y

	move_and_slide()

	if Fear == 100:
		pass
	elif Fear > 80.0:
		SPEED = 250
	elif Fear > 60.0:
		SPEED = 275
	elif Fear > 40.0:
		SPEED = 300
	elif Fear > 20.0:
		SPEED = 325
	elif Fear == 0:
		get_tree().quit()
