extends AnimatedSprite2D
## Drag-and-drop VFX from this pack. The node position is the ground point the effect stands on.
## One-shot effects free themselves when they finish (turn `free_when_done` off to keep them).
## A child named "Glow" (additive) plays in sync when the effect has one.

@export var free_when_done := true


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var glow := get_node_or_null("Glow") as AnimatedSprite2D
	if glow:
		frame_changed.connect(func(): glow.frame = frame)
	if not sprite_frames.get_animation_loop(animation):
		animation_finished.connect(_on_finished)


## Play again from the first frame (handy when you keep one instance around).
func replay() -> void:
	frame = 0
	play()
	var glow := get_node_or_null("Glow") as AnimatedSprite2D
	if glow:
		glow.frame = 0
		glow.play()


func _on_finished() -> void:
	if free_when_done:
		queue_free()
