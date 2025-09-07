@tool
extends Control

@export var text_to_animate : String :
	get:
		return text_to_animate
	set(text):
		text_to_animate = text
		#if Engine.is_editor_hint():
		animate_text(text_to_animate, text_seperation)
		calculate_control_size()
		
@export var text_seperation : float :
	set(seperation):
		text_seperation = seperation
		if Engine.is_editor_hint():
			animate_text(text_to_animate, text_seperation)
@export_range(0, 100) var amplitude : float :
	set(amp):
		amp_value = amp
		amplitude = amp
@export_range(0, 100) var frequency : float
##How much the text should keep moving after it has stopped
@export_range(0, 100) var wiggle : float
@export var one_shot : bool
##How fast the text will stop animating
@export_range(0, 10) var stop_speed : float
@export var play : bool :
	set(value):
		play = value
		if value == true:
			amp_value = amplitude
			time = 0

@export var setting_for_label: LabelSettings

var amp_value : float

var labels = []
var time : float


func _ready():
	#amp_value = amplitude
	if not Engine.is_editor_hint():
		play = true
		animate_text(text_to_animate, text_seperation)
		calculate_control_size()

func animate_text(text:String, hseperation:float):
	for i in get_children():
		i.queue_free()
	labels.clear()
	var array = text.split()
	if array.size() != 0:
		for i in array:
			var label = Label.new()
			label.label_settings = setting_for_label
			labels.append(label)
			label.text = i
			for j in labels.size():
				labels[j].position.x = (labels[j-1].size.x + labels[j-1].position.x) + hseperation
			add_child(label)

func set_sine(amplitude:float, frequency:float, delta):
	time += delta
	for i in labels.size():
		labels[i].position.y = sin(time*frequency+1*i) * amplitude

func _process(delta):
	if one_shot && play:
		if amp_value > wiggle:
			amp_value -= pow(stop_speed, 2)*delta
		else:
			play = false
	set_sine(amp_value, frequency, delta)

#func reset():
	#amplitude = amp_reset

func calculate_control_size():
	var combined_size : Vector2
	for label:Label in labels:
		combined_size.x += label.size.x
	print(combined_size)
	if labels.size() > 0:
		combined_size.y = labels[0].size.y
	self.size = combined_size
	self.custom_minimum_size = combined_size
	#self.set_anchors_preset(Control.PRESET_TOP_LEFT) 
	self.set_offsets_preset(Control.PRESET_CENTER, PRESET_MODE_KEEP_SIZE) 
