extends CharacterBody2D

# --- 状态枚举定义 ---
enum State {
	IDLE,    # 待机状态
	RUN,     # 移动状态  
	ATTACK_1,# 轻击状态
	ATTACK_2,# 重击状态
	HURT,    # 受伤状态
	DEATH    # 死亡状态
}

# --- 基础配置变量 ---
@export var speed: float = 80.0          # 哥布林移动速度（单独变量，方便调整）
@export var patrol_range: float = 100.0 # 巡逻范围（从起点向左右移动的最大距离）
@export var aggro_range: float = 200.0  # 仇恨范围（玩家进入这个距离会触发攻击）

# --- AI状态变量 ---
var start_position: Vector2          # 哥布林的初始位置（用于巡逻计算）
var patrol_direction: Vector2 = Vector2.RIGHT  # 巡逻方向（初始向右）
var patrol_timer: float = 0.0        # 巡逻计时器
var patrol_duration: float = 2.0     # 每个方向巡逻的持续时间（秒）

# --- 当前状态变量 ---
var current_state = State.IDLE

# --- 动画组件引用 ---
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	_enter_state(State.IDLE)
	

func _physics_process(delta):
	# 根据当前状态执行不同的逻辑
	match current_state:
		State.IDLE:
			_process_idle()
		State.RUN:
			_process_run()
		State.ATTACK_1:
			_process_attack_1()
		State.ATTACK_2:
			_process_attack_2()
		State.HURT:
			_process_hurt()
		State.DEATH:
			_process_death()

# --- 状态切换函数 ---
func _enter_state(new_state):
	if new_state == current_state:
		return  # 如果已经是当前状态，不重复切换
	
	print("状态切换: ", current_state, " -> ", new_state)
	
	# 退出当前状态的清理工作（如果有）
	match current_state:
		State.RUN:
			# 退出RUN状态时的清理
			pass
	
	# 进入新状态
	current_state = new_state
	
	# 进入新状态的初始化工作
	match new_state:
		State.IDLE:
			animated_sprite.play("idle")
		State.RUN:
			animated_sprite.play("run")
		State.ATTACK_1:
			animated_sprite.play("attack_1")
		State.ATTACK_2:
			animated_sprite.play("attack_2")
		State.HURT:
			animated_sprite.play("hurt")
		State.DEATH:
			animated_sprite.play("death")

# --- 每个状态的基础处理函数 ---
func _process_idle():
	# 待机状态的逻辑（暂时为空）
	pass

func _process_run():
	# 移动状态的逻辑（暂时为空）
	pass

func _process_attack_1():
	# 轻击状态的逻辑（暂时为空）
	pass

func _process_attack_2():
	# 重击状态的逻辑（暂时为空）
	pass

func _process_hurt():
	# 受伤状态的逻辑（暂时为空）
	pass

func _process_death():
	# 死亡状态的逻辑（暂时为空）
	pass
