extends StaticBody3D

@export var building_height := 8.0
@export var building_width := 5.0
@export var building_color := Color("#8e9ba8")
var health := 3
var mesh_instance: MeshInstance3D

func _ready() -> void:
    add_to_group("buildings")
    var box_mesh := BoxMesh.new()
    box_mesh.size = Vector3(building_width, building_height, building_width)
    mesh_instance = MeshInstance3D.new()
    mesh_instance.mesh = box_mesh
    mesh_instance.position.y = building_height * 0.5
    var material := StandardMaterial3D.new()
    material.albedo_color = building_color
    material.roughness = 0.9
    mesh_instance.material_override = material
    add_child(mesh_instance)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = box_mesh.size
    collision.shape = shape
    collision.position.y = building_height * 0.5
    add_child(collision)

    _add_windows()

func _add_windows() -> void:
    var window_mat := StandardMaterial3D.new()
    window_mat.albedo_color = Color("#d9d4a0")
    window_mat.emission_enabled = true
    window_mat.emission = Color("#8c8150")
    for floor_index in range(1, int(building_height / 2.2)):
        for side in [-1.0, 1.0]:
            var window := MeshInstance3D.new()
            var pane := BoxMesh.new()
            pane.size = Vector3(0.75, 0.85, 0.08)
            window.mesh = pane
            window.material_override = window_mat
            window.position = Vector3(side * building_width * 0.24, floor_index * 2.0, -building_width * 0.5 - 0.05)
            add_child(window)

func take_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        _collapse()
    else:
        mesh_instance.scale = Vector3(1.0, 0.88, 1.0)
        await get_tree().create_timer(0.08).timeout
        if is_instance_valid(mesh_instance):
            mesh_instance.scale = Vector3.ONE

func _collapse() -> void:
    for i in range(9):
        var debris := RigidBody3D.new()
        var chunk := MeshInstance3D.new()
        var chunk_mesh := BoxMesh.new()
        chunk_mesh.size = Vector3(building_width / 3.0, building_height / 4.0, building_width / 3.0)
        chunk.mesh = chunk_mesh
        var mat := StandardMaterial3D.new()
        mat.albedo_color = building_color.darkened(randf_range(0.0, 0.22))
        chunk.material_override = mat
        debris.add_child(chunk)
        var shape_node := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = chunk_mesh.size
        shape_node.shape = shape
        debris.add_child(shape_node)
        get_parent().add_child(debris)
        debris.global_position = global_position + Vector3(randf_range(-building_width / 3, building_width / 3), randf_range(1.0, building_height), randf_range(-building_width / 3, building_width / 3))
        debris.apply_central_impulse(Vector3(randf_range(-5, 5), randf_range(2, 8), randf_range(-5, 5)))
        get_tree().create_timer(4.0).timeout.connect(func():
            if is_instance_valid(debris):
                debris.queue_free()
        )
    queue_free()
