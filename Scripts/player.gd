extends CharacterBody2D

# --- 1. 定义状态枚举 (扩展性更强) ---
enum State { IDLE, RUN, ATTACK }
var current_state: State = State.IDLE

# --- 2. 配置变量 ---
@export var move_speed : float = 1000.0
@export var animator : AnimatedSprite2D

# --- 3. 状态专属变量 (攻击时才需要这些数据) ---
var attack_direction: int = 0 
var attack_speed_multiplier: float = 1.0

func _physics_process(delta: float) -> void:
	# 1. 处理输入
	handle_input()
	
	# 2. 根据当前状态应用物理效果
	apply_movement_physics()
	
	# 3. 更新动画和视觉
	update_visuals()
	
	move_and_slide()

# --- 输入处理 ---
func handle_input() -> void:
	# 攻击输入优先级最高
	if Input.is_action_just_pressed("attack_1"):
		change_state(State.ATTACK, "attack_1")
	elif Input.is_action_just_pressed("attack_2"):
		change_state(State.ATTACK, "attack_2")
	elif Input.is_action_just_pressed("attack_arrow"):
		change_state(State.ATTACK, "attack_arrow")
	
	# 如果没有攻击输入，根据速度判断是 IDLE 还是 RUN
	# 注意：这里我们只在非攻击状态下更新这个状态，防止攻击打断自己
	if current_state != State.ATTACK:
		if velocity == Vector2.ZERO:
			change_state(State.IDLE, "")
		else:
			change_state(State.RUN, "")

# --- 物理应用 ---
func apply_movement_physics() -> void:
	# 基础向量
	var input_vector = Input.get_vector("left","right","up","down")
	# 应用速度倍率（攻击时变慢）
	velocity = input_vector * move_speed * attack_speed_multiplier

# --- 视觉更新 (动画与翻转) ---
func update_visuals() -> void:
	# 1. 动画播放
	# 这里的逻辑是：如果动画正在播放，不要打断它（除非状态改变）
	# 但为了简单，我们根据状态强制播放对应动画
	match current_state:
		State.IDLE:
			if animator.animation != "idle": animator.play("idle")
		State.RUN:
			if animator.animation != "run": animator.play("run")
		State.ATTACK:
			# 攻击状态不需要在这里播放动画，因为 change_state 已经播放了
			# 我们只需要确保它不会切回 idle/run
			pass

	# 2. 方向翻转
	if current_state == State.ATTACK:
		# 锁定朝向
		if attack_direction == -1: animator.flip_h = true
		elif attack_direction == 1: animator.flip_h = false
	else:
		# 正常朝向
		if velocity.x < 0: animator.flip_h = true
		elif velocity.x > 0: animator.flip_h = false

# --- 状态切换核心逻辑 ---
func change_state(new_state: State, anim_param: String) -> void:
	# 如果状态没变，就不执行进入逻辑（防止重复触发）
	if current_state == new_state:
		return

	# 退出旧状态
	if current_state == State.ATTACK:
		exit_attack_state()

	# 进入新状态
	current_state = new_state
	if new_state == State.ATTACK:
		enter_attack_state(anim_param)

# --- 攻击状态的具体行为 ---
func enter_attack_state(anim_name: String) -> void:
	if animator.sprite_frames.has_animation(anim_name):
		animator.play(anim_name)
		# 记录数据
		attack_speed_multiplier = 0.5
		attack_direction = -1 if animator.flip_h else 1
	else:
		push_warning("未找到动画: ", anim_name)

func exit_attack_state() -> void:
	# 无论什么原因退出攻击（动画播完或被其他逻辑打断），都恢复默认值
	attack_speed_multiplier = 1.0
	# 注意：这里不需要重置 attack_direction，因为下次进入会重新赋值

# --- 信号处理 ---
func _on_animated_sprite_2d_animation_finished() -> void:
	# 只有当当前状态是攻击，且动画播完时，才切回移动状态
	if current_state == State.ATTACK:
		# 这里不需要手动调用 exit_attack_state，
		# 因为 change_state 会自动处理退出逻辑
		change_state(State.IDLE, "") 
