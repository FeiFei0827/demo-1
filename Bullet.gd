extends CharacterBody2D

# 子弹速度
@export var speed = 600.0
@export var current_bounces = 0
@export var max_bounces = 5

# 子弹当前面值
var value = 1

var floating_text_scene = preload("res://FloatingText.tscn")
var particles_scene = preload("res://BounceParticles.tscn")

func _ready():
	# 确保子弹被创建时就是启用状态
	add_to_group("bullet")
	update_value_display()

func update_value_display():
	if has_node("Label"):
		$Label.text = str(value)

func _draw():
	# 使用代码直接画一个白色的圆，半径为10像素
	# 这样你就不需要找圆形的图片素材了
	draw_circle(Vector2.ZERO, 15, Color.WHITE)

func _physics_process(delta):
	# 计算这一帧的移动量
	var motion = velocity * delta
	
	# move_and_collide 会移动物体，并在撞击时返回碰撞信息
	var collision = move_and_collide(motion)
	
	if collision:
		# 如果发生碰撞，获取碰撞点的法线（即墙面的朝向）
		var normal = collision.get_normal()
		var collider = collision.get_collider()
		
		if collider.is_in_group("top_wall"):
			queue_free()
			return

		if collider.is_in_group("enemies"):
			if collider.has_method("hit"):
				collider.hit()
		
		# 反弹逻辑
		velocity = velocity.bounce(normal)
		
		# 检查是否达到最大翻倍次数
		var is_doubling = false
		if current_bounces < max_bounces:
			current_bounces += 1
			value *= 2
			update_value_display()
			is_doubling = true
		
		# 播放音效和特效
		spawn_effects(collision.get_position(), is_doubling)
		
		# 可选：让子弹稍微反弹出来一点，避免卡在墙里
		# move_and_collide(collision.get_remainder().bounce(normal))

func spawn_effects(pos, show_text=true):
	# 播放音效 (通过 Autoload 的 SoundManager)
	# 为了防止编辑器报错，我们用 get_node 安全获取
	if has_node("/root/SoundManager"):
		get_node("/root/SoundManager").play_bounce()
	
	# 生成 "x2" 漂浮文字 (仅在翻倍时显示)
	if show_text and floating_text_scene:
		var txt = floating_text_scene.instantiate()
		txt.global_position = pos
		txt.set_text_value("x2")
		get_tree().current_scene.add_child(txt)
	
	# 生成粒子特效
	if particles_scene:
		var p = particles_scene.instantiate()
		p.global_position = pos
		get_tree().current_scene.add_child(p)
