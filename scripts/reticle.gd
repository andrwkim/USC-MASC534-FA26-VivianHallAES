extends Control
## Vector-drawn crosshair: independent of font metrics and exactly centered.
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
func _draw() -> void:
	var center=size/2.0
	var white=Color(1,1,0.97,0.9)
	var ink=Color("236b67")
	for direction in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		draw_line(center+direction*5,center+direction*10,white,3.5,true)
		draw_line(center+direction*5,center+direction*10,ink,1.5,true)
	draw_circle(center,3,white)
	draw_circle(center,1.5,ink)
