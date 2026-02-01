extends Label

func _ready():
	# 确保文字居中
	pivot_offset = size / 2
	
	var tween = create_tween()
	tween.set_parallel(true)
	
	# 向上移动
	tween.tween_property(self, "position", position + Vector2(0, -60), 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# 放大一下
	scale = Vector2(0.5, 0.5)
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# 透明度消失
	tween.tween_property(self, "modulate:a", 0.0, 0.4).set_delay(0.3)
	
	tween.chain().tween_callback(queue_free)

func set_text_value(txt):
	text = txt
