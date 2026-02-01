extends CharacterBody2D

func _ready():
	# 将敌人添加到 "enemies" 组，方便子弹识别
	add_to_group("enemies")
	
	# 关键修复：设置碰撞掩码为0，这样敌人就不会被顶部的墙壁卡住
	# 它们会穿过墙壁直接向下飞，但仍然会被子弹击中（因为子弹会主动检测碰撞）
	collision_mask = 0

func _draw():
	# 绘制一个红色方块
	# 居中绘制：从 -20,-20 到 20,20 (大小 40)
	var size = 40
	var rect = Rect2(-size/2.0, -size/2.0, size, size)
	draw_rect(rect, Color.RED)

func _physics_process(_delta):
	# 每秒向下移动 100 像素
	velocity = Vector2(0, 100)
	move_and_slide()
	
	# 如果超出屏幕太远，销毁自身，防止内存泄漏
	if position.y > 2000:
		queue_free()

func hit():
	# 被子弹击中时调用
	queue_free()
