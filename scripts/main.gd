extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const BUILDING_SCRIPT = preload("res://scripts/building.gd")

var player: CharacterBody3D
var status_label: Label

func _ready() -> void:
    _make_world()
    _make_city()
    _make_player()
    _make_hud()

func _make_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.62, 0.72, 0.9)
    env.ambient_light_energy = 0.75
    world_env.environment = env
    add_child(world_env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.15
    add_child(sun)

    var ground := StaticBody3D.new()
    ground.name = "Ground"
    var ground_mesh := MeshInstance3D.new()
    var plane := BoxMesh.new()
    plane.size = Vector3(100, 1, 100)
    ground_mesh.mesh = plane
    var ground_mat := StandardMaterial3D.new()
    ground_mat.albedo_color = Color(0.22, 0.27, 0.3)
    ground_mesh.material_override = ground_mat
    ground.add_child(ground_mesh)
    var ground_shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = plane.size
    ground_shape.shape = box
    ground.add_child(ground_shape)
    ground.position.y = -0.5
    add_child(ground)

func _make_city() -> void:
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    var palette := [Color("#8e9ba8"), Color("#c18b72"), Color("#7d9c91"), Color("#b5a16e"), Color("#777f9b")]
    for x in range(-4, 5):
        for z in range(-4, 5):
            if abs(x) < 2 and abs(z) < 2:
                continue
            if rng.randf() < 0.12:
                continue
            var building := StaticBody3D.new()
            building.set_script(BUILDING_SCRIPT)
            building.position = Vector3(x * 9.0, 0, z * 9.0)
            building.set("building_height", rng.randf_range(5.0, 13.0))
            building.set("building_width", rng.randf_range(4.0, 6.0))
            building.set("building_color", palette[rng.randi_range(0, palette.size() - 1)])
            add_child(building)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "FurryPlayer"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1.2, 0)
    add_child(player)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.add_theme_stylebox_override("panel", _panel_style(Color(0.04, 0.06, 0.09, 0.78)))
    layer.add_child(panel)
    var info := VBoxContainer.new()
    panel.add_child(info)
    var title := Label.new()
    title.text = "PAWPERTY MAYHEM"
    title.add_theme_font_size_override("font_size", 22)
    info.add_child(title)
    status_label = Label.new()
    status_label.text = "Разнеси город!  WASD — ходьба  •  F — удар"
    info.add_child(status_label)

    var controls := HBoxContainer.new()
    controls.anchor_left = 0.0
    controls.anchor_top = 1.0
    controls.anchor_right = 1.0
    controls.anchor_bottom = 1.0
    controls.offset_left = 22
    controls.offset_top = -112
    controls.offset_right = -22
    controls.offset_bottom = -18
    controls.alignment = BoxContainer.ALIGNMENT_CENTER
    controls.add_theme_constant_override("separation", 14)
    layer.add_child(controls)

    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    controls.add_child(spacer)
    _add_hold_button(controls, "◀", "move_left")
    _add_hold_button(controls, "▲", "move_forward")
    _add_hold_button(controls, "▼", "move_back")
    _add_hold_button(controls, "▶", "move_right")
    var gap := Control.new()
    gap.custom_minimum_size.x = 34
    controls.add_child(gap)
    _add_action_button(controls, "ПРЫЖОК", "jump")
    _add_action_button(controls, "УДАР!", "attack")

func _add_hold_button(parent: HBoxContainer, caption: String, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(64, 64)
    button.add_theme_font_size_override("font_size", 23)
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    parent.add_child(button)

func _add_action_button(parent: HBoxContainer, caption: String, action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(104, 64)
    button.add_theme_font_size_override("font_size", 17)
    button.pressed.connect(func(): Input.action_press(action); Input.action_release(action))
    parent.add_child(button)

func _panel_style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = 12
    style.corner_radius_top_right = 12
    style.corner_radius_bottom_left = 12
    style.corner_radius_bottom_right = 12
    style.content_margin_left = 14
    style.content_margin_right = 14
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    return style
