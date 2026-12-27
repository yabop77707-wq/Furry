extends CharacterBody3D

const SPEED := 7.0
const JUMP_VELOCITY := 8.5
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var attack_cooldown := 0.0
var camera_pivot: Node3D

func _ready() -> void:
    _build_character()
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 2.8, 6.5)
    add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.current = true
    camera.fov = 72
    camera.position = Vector3(0, 1.2, 8.5)
    camera.look_at(Vector3(0, 1.3, 0))
    camera_pivot.add_child(camera)

func _build_character() -> void:
    var body_mesh := MeshInstance3D.new()
    var body := CapsuleMesh.new()
    body.radius = 0.55
    body.height = 1.8
    body_mesh.mesh = body
    body_mesh.position.y = 0.95
    body_mesh.material_override = _mat(Color("#d98a54"))
    add_child(body_mesh)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.58
    head_mesh.height = 1.16
    head.mesh = head_mesh
    head.position = Vector3(0, 2.05, -0.12)
    head.material_override = _mat(Color("#efb27b"))
    add_child(head)

    for side in [-1.0, 1.0]:
        var ear := MeshInstance3D.new()
        var ear_mesh := CapsuleMesh.new()
        ear_mesh.radius = 0.19
        ear_mesh.height = 0.82
        ear.mesh = ear_mesh
        ear.position = Vector3(side * 0.38, 2.72, -0.1)
        ear.rotation.z = side * -0.28
        ear.material_override = _mat(Color("#d98a54"))
        add_child(ear)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 1.9
    collision.shape = shape
    collision.position.y = 0.95
    add_child(collision)

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_VELOCITY

    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_dir.x, 0, input_dir.y)
    if direction.length() > 0.1:
        direction = direction.normalized()
        velocity.x = direction.x * SPEED
        velocity.z = direction.z * SPEED
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0, SPEED * 5 * delta)
        velocity.z = move_toward(velocity.z, 0, SPEED * 5 * delta)

    if Input.is_action_just_pressed("attack"):
        _attack()
    move_and_slide()

func _attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = 0.55
    for target in get_tree().get_nodes_in_group("buildings"):
        if target is Node3D and global_position.distance_to(target.global_position) < 4.8:
            target.call("take_damage", 1)

func _mat(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    return material
