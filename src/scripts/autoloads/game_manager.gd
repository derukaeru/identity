extends Node

var game_running: bool = true
var current_map: String = "inspection_booth"

var current_day: int = 1
var day_running: bool = false
var has_visitor: bool = false

var max_time: float = 240.0 # seconds
var time: float = 0.0

var visitor_data_list: Array[VisitorData] = [
	preload("res://src/scripts/data/visitors/visitor1.tres"),
	preload("res://src/scripts/data/visitors/visitor2.tres"),
	preload("res://src/scripts/data/visitors/visitor3.tres"),
	preload("res://src/scripts/data/visitors/visitor4.tres"),
	preload("res://src/scripts/data/visitors/visitor5.tres"),
	preload("res://src/scripts/data/visitors/visitor6.tres"),
	preload("res://src/scripts/data/visitors/visitor7.tres"),
]

var total_approved_visitors: Array = []
var total_denied_visitors: Array = []
var day_approved_visitors: Array = []
var day_denied_visitors: Array = []

var correct_inspection: int = 0
var wrong_inspection: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	EventManager.visitor_waiting.connect(visitor_waiting)
	EventManager.visitor_entered.connect(visitor_entered)
	EventManager.visitor_left.connect(visitor_left)

func visitor_waiting() -> void:
	has_visitor = true

func visitor_left() -> void:
	has_visitor = false
	
func visitor_entered() -> void:
	has_visitor = false

func day_start() -> void:
	pass

func day_end() -> void:
	pass
