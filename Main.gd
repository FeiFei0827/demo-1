extends Node2D

func _ready():
	# 1. 获取屏幕可见区域的大小
	var viewport_rect = get_viewport_rect()
	var screen_size = viewport_rect.size
	
	# 2. 自动设置玩家位置到屏幕底部中间
	var player = $Player
	if player:
		player.position = Vector2(screen_size.x / 2, screen_size.y - 100)
		player.shot_fired.connect(_on_player_shot_fired)
		player.bullet_created.connect(_on_bullet_created)
		_update_ammo_ui(player.ammo)

	# 3. 动态创建四周的墙壁
	create_walls(viewport_rect)
	
	# 4. 创建UI
	create_ui(screen_size)
	create_game_over_ui(screen_size)
	
	# 5. 创建回收区（接球板）和死亡区
	create_paddle_and_death_zone(screen_size)
	
	# 6. 启动敌人生成
	start_enemy_spawner()

func create_paddle_and_death_zone(screen_size):
	# 1. 创建接球板 (Paddle)
	var paddle_scene = load("res://Paddle.tscn")
	if paddle_scene:
		var paddle = paddle_scene.instantiate()
		paddle.position = Vector2(screen_size.x / 2, screen_size.y - 40)
		paddle.body_entered.connect(_on_paddle_body_entered)
		add_child(paddle)
	
	# 2. 创建死亡区 (DeathZone) - 位于屏幕下方，用于销毁掉落的物体
	var death_zone = Area2D.new()
	var shape = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	# 宽度覆盖全屏，厚度50
	rect.size = Vector2(screen_size.x, 50)
	shape.shape = rect
	death_zone.add_child(shape)
	# 放在屏幕下方 100 像素处
	death_zone.position = Vector2(screen_size.x / 2, screen_size.y + 100)
	death_zone.body_entered.connect(_on_death_zone_body_entered)
	add_child(death_zone)

func _on_paddle_body_entered(body):
	# 接球板接到物体
	if body.is_in_group("bullet"):
		# 获取子弹的面值并回收
		var value = 1
		if "value" in body:
			value = body.value
		
		body.queue_free()
		if $Player:
			$Player.ammo += value
			_update_ammo_ui($Player.ammo)
			
	# 如果是敌人碰到接球板，也可以设定为扣血或者直接弹开（目前暂定为销毁敌人并扣血）
	elif body.is_in_group("enemies"):
		body.queue_free()
		if $Player:
			$Player.ammo -= 1
			_update_ammo_ui($Player.ammo)
			_check_game_over()

func _on_death_zone_body_entered(body):
	# 物体掉出屏幕，未能接住
	if body.is_in_group("bullet"):
		# 子弹掉落，直接销毁，不回血
		body.queue_free()
		# 检查是否游戏结束（因为子弹少了）
		_check_game_over()
		
	elif body.is_in_group("enemies"):
		# 敌人掉落，扣除子弹（血量），销毁敌人
		body.queue_free()
		if $Player:
			$Player.ammo -= 1
			_update_ammo_ui($Player.ammo)
			_check_game_over()
func create_ui(screen_size):
	var label = Label.new()
	label.name = "AmmoLabel"
	label.position = Vector2(20, screen_size.y - 60)
	label.text = "Ammo: 10"
	add_child(label)

func create_game_over_ui(screen_size):
	# 游戏结束标签
	var go_label = Label.new()
	go_label.name = "GameOverLabel"
	go_label.text = "GAME OVER"
	go_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# 居中显示
	go_label.position = Vector2(screen_size.x / 2 - 40, screen_size.y / 2 - 20)
	go_label.visible = false
	add_child(go_label)
	
	# 重置按钮
	var btn = Button.new()
	btn.name = "RestartButton"
	btn.text = "Restart"
	btn.position = Vector2(screen_size.x / 2 - 30, screen_size.y / 2 + 20)
	btn.visible = false
	# 即使游戏暂停也要能点击
	btn.process_mode = Node.PROCESS_MODE_ALWAYS
	btn.pressed.connect(_on_restart_pressed)
	add_child(btn)

func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _update_ammo_ui(count):
	var label = get_node_or_null("AmmoLabel")
	if label:
		label.text = "Ammo: " + str(count)
		
		# 数字跳动效果
		# 确保缩放中心在Label中心
		label.pivot_offset = label.size / 2
		var tween = create_tween()
		# 放大到 1.5 倍
		tween.tween_property(label, "scale", Vector2(1.5, 1.5), 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		# 恢复到 1.0 倍
		tween.tween_property(label, "scale", Vector2(1.0, 1.0), 0.1)

func _on_player_shot_fired(ammo):
	_update_ammo_ui(ammo)

func _on_bullet_created(bullet):
	# 监听子弹销毁事件，用于检查游戏结束
	bullet.tree_exited.connect(_check_game_over)

func _check_game_over():
	# 检查条件：弹药 <= 0 且 场上没有子弹
	var bullets = get_tree().get_nodes_in_group("bullet")
	var player = $Player
	
	print("Checking Game Over... Ammo: ", player.ammo, " Bullets: ", bullets.size())
	
	if player and player.ammo <= 0 and bullets.is_empty():
		# 触发游戏结束
		print("GAME OVER TRIGGERED")
		var go_label = get_node_or_null("GameOverLabel")
		var btn = get_node_or_null("RestartButton")
		if go_label: go_label.visible = true
		if btn: btn.visible = true
		get_tree().paused = true
		
		# 确保在游戏结束时停止敌人生成器
		# 简单起见，我们遍历子节点找Timer并停止它
		for child in get_children():
			if child is Timer:
				child.stop()

func create_collection_zone(screen_size):
	var area = Area2D.new()
	var shape = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = Vector2(screen_size.x, 50)
	shape.shape = rect
	area.add_child(shape)
	area.position = Vector2(screen_size.x / 2, screen_size.y - 25)
	area.body_entered.connect(_on_collection_body_entered)
	add_child(area)

func _on_collection_body_entered(body):
	if body.is_in_group("bullet"):
		# 获取子弹的面值
		var value = 1
		if "value" in body:
			value = body.value
		
		body.queue_free()
		if $Player:
			$Player.ammo += value
			_update_ammo_ui($Player.ammo)
	elif body.is_in_group("enemies"):
		# 敌人碰到底部：扣除子弹（血量），销毁敌人
		body.queue_free()
		if $Player:
			$Player.ammo -= 1
			_update_ammo_ui($Player.ammo)
			# 立即检查游戏结束（因为可能扣到0了）
			_check_game_over()

func start_enemy_spawner():
	var timer = Timer.new()
	timer.wait_time = 2.0
	timer.autostart = true
	timer.timeout.connect(_on_spawn_enemy)
	add_child(timer)
	print("Enemy spawner started")

func _on_spawn_enemy():
	# print("Spawning enemy...") # 减少日志刷屏
	var viewport_rect = get_viewport_rect()
	# 使用 load 加载场景
	var enemy_scene = load("res://Enemy.tscn")
	if enemy_scene:
		# 使用 instantiate 实例化场景
		var enemy = enemy_scene.instantiate()
		var x = randf_range(50, viewport_rect.size.x - 50)
		# 让敌人稍微生成在屏幕上方一点点，保证能顺滑进入
		enemy.position = Vector2(x, -50)
		add_child(enemy)
		# print("Enemy spawned at: ", enemy.position)
	else:
		print("Failed to load Enemy.tscn")

func create_walls(rect: Rect2):
	var thickness = 50.0
	var walls = [
		{"pos": Vector2(rect.size.x / 2, -thickness / 2), "size": Vector2(rect.size.x, thickness), "group": "top_wall"},
		{"pos": Vector2(rect.size.x / 2, rect.size.y + thickness / 2), "size": Vector2(rect.size.x, thickness), "group": "wall"},
		{"pos": Vector2(-thickness / 2, rect.size.y / 2), "size": Vector2(thickness, rect.size.y), "group": "wall"},
		{"pos": Vector2(rect.size.x + thickness / 2, rect.size.y / 2), "size": Vector2(thickness, rect.size.y), "group": "wall"}
	]
	
	for w in walls:
		add_wall(w.pos, w.size, w.group)

func add_wall(pos, size, group_name):
	# 创建静态物理体
	var static_body = StaticBody2D.new()
	static_body.position = pos
	static_body.add_to_group(group_name)
	
	# 创建碰撞形状
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	
	# 也就是把碰撞体加上去
	static_body.add_child(collision)
	
	# 为了可视化，加个颜色方块（可选）
	var visual = ColorRect.new()
	visual.size = size
	visual.position = -size / 2 # ColorRect的原点在左上角，需要居中偏移
	visual.color = Color.GRAY
	static_body.add_child(visual)
	
	add_child(static_body)
