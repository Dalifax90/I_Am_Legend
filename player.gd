extends CharacterBody2D

@export var velocidade := 60.0
## Marque se os quadros de "andarHorizontal" mostram o Neville olhando para a direita.
@export var sprite_olha_para_direita := true

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(_delta: float) -> void:
	var direcao := Input.get_vector("esquerda", "direita", "cima", "baixo")
	velocity = direcao * velocidade
	move_and_slide()
	_atualizar_animacao(direcao)


func _atualizar_animacao(direcao: Vector2) -> void:
	if direcao == Vector2.ZERO:
		anim.stop()
		anim.frame = 0
		return

	if abs(direcao.x) > abs(direcao.y):
		anim.play("andarHorizontal")
		anim.flip_h = (direcao.x < 0) == sprite_olha_para_direita
	elif direcao.y < 0:
		anim.play("andarCima")
		anim.flip_h = false
	else:
		anim.play("andarBaixo")
		anim.flip_h = false
