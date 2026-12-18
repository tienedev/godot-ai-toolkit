# The fixture's main scene loads and has its camera.
extends GdUnitTestSuite


func test_main_scene_loads() -> void:
	var scene: PackedScene = load("res://src/main.tscn")
	assert_object(scene).is_not_null()
	var root: Node = auto_free(scene.instantiate())
	assert_object(root.get_node_or_null("Camera")).is_not_null()
