extends Node3D
class_name Room

@onready var counter_label: Label3D = $CounterLabel
@onready var anomaly_parent: Node3D = $Anomalies
@onready var normality_parent: Node3D = $Normalities
@onready var check_area: Area3D = $CheckArea

signal entered

func _ready():
	check_area.body_entered.connect(_on_body_entered)

var id: int
var is_flipped: bool
var anomaly_id: int = -1 # -1 = no anomaly

func has_anomaly() -> bool:
	return anomaly_id >= 0

func apply_anomaly(aid: int) -> void:
	anomaly_parent.get_children()[aid].visible = true
	normality_parent.get_children()[aid].visible = false
	anomaly_id = aid

func update_counter(value: int) -> void:
	counter_label.text = str(value)

func _on_body_entered(_body: Node3D) -> void:
	print("[Room] -> entered room")
	entered.emit()
