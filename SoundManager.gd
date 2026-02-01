extends Node

# 声音管理器
# 这是一个单例（Autoload），可以在任何地方通过 SoundManager.play_bounce() 调用

var bounce_sound

func _ready():
	# 尝试加载音效文件
	# 注意：你需要将 bounce.ogg 文件放入 res://sounds/ 目录下
	if FileAccess.file_exists("res://sounds/bounce.ogg"):
		bounce_sound = load("res://sounds/bounce.ogg")
	else:
		print("注意：未找到 res://sounds/bounce.ogg，请添加音效文件")
	
	# 初始化音频播放器池
	# 创建多个播放器是为了支持同时播放多个声音
	for i in range(8):
		var player = AudioStreamPlayer.new()
		add_child(player)

func play_sound(stream):
	if not stream:
		return
		
	# 寻找一个空闲的播放器
	for child in get_children():
		if child is AudioStreamPlayer and not child.playing:
			child.stream = stream
			child.play()
			return
	
	# 如果没有空闲的，就强制使用第一个（覆盖）
	var first = get_child(0)
	if first:
		first.stream = stream
		first.play()

func play_bounce():
	play_sound(bounce_sound)
