extends Node2D

signal shot_fired(remaining_ammo)
signal bullet_created(bullet_node)

var ammo = 10

# 在编辑器中把 Bullet.tscn 拖到这个变量里
@export var bullet_scene: PackedScene

func _process(_delta):
	# 获取鼠标位置和当前位置的向量差
	var mouse_pos = get_global_mouse_position()
	var direction = mouse_pos - global_position
	
	# 计算角度（弧度制）
	var angle = direction.angle()
	
	# 限制角度在上方180度范围 (-PI 到 0)
	# Godot中：0是右，-PI/2是上，-PI是左，PI是左（但在正下方分界），PI/2是下
	# 我们希望角度限制在 -PI (左) 到 0 (右) 之间
	
	if angle > 0:
		# 如果鼠标在下方 (角度为正)
		# 判断是偏左还是偏右，分别限制到 -PI 或 0
		if abs(angle) > PI / 2:
			angle = -PI
		else:
			angle = 0
			
	rotation = angle
	
	# 触发重绘（如果需要动态改变颜色等，这里暂时不需要，只要画一次就行）
	queue_redraw()

func _draw():
	# 绘制一个三角形
	# 尖端指向右侧 (+X)，底边在原点 (0,0)
	# 这样旋转中心就是底边中点
	var size = 20 # 三角形大小
	var points = PackedVector2Array([
		Vector2(0, -size/2.0),  # 底边上点
		Vector2(0, size/2.0),   # 底边下点
		Vector2(size*2, 0)      # 尖端点 (指向右侧)
	])
	var colors = PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE])
	draw_polygon(points, colors)

func _unhandled_input(event):
	# 检测鼠标左键按下
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			shoot()

func shoot():
	if bullet_scene and ammo > 0:
		ammo -= 1
		shot_fired.emit(ammo)
		
		# 实例化子弹
		var bullet = bullet_scene.instantiate()
		
		# 将子弹添加到当前场景的根节点，而不是作为Player的子节点
		# 这样子弹就不会跟着Player移动了
		get_tree().current_scene.add_child(bullet)
		bullet_created.emit(bullet)
		
		# 设置子弹的起始位置为发射器的位置
		bullet.global_position = global_position
		
		# 设置子弹的飞行方向
		# transform.x 是物体当前的“右方/前方”向量（Godot中0度角向右）
		bullet.velocity = transform.x * bullet.speed
