extends Area2D

# 接球板移动速度
@export var speed = 400.0
# 屏幕边界，防止移出屏幕
var screen_width = 0.0
var half_width = 0.0

func _ready():
	# 初始化尺寸信息
	var rect = $CollisionShape2D.shape.get_rect()
	half_width = rect.size.x / 2.0
	screen_width = get_viewport_rect().size.x
	
	# 设置颜色方块的大小，使其与碰撞体一致
	if has_node("ColorRect"):
		$ColorRect.size = rect.size
		$ColorRect.position = rect.position

func _process(delta):
	var input = 0.0
	if Input.is_action_pressed("ui_left"):
		input -= 1.0
	if Input.is_action_pressed("ui_right"):
		input += 1.0
	
	position.x += input * speed * delta
	
	# 限制在屏幕范围内
	position.x = clamp(position.x, half_width, screen_width - half_width)
