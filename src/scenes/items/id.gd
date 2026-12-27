class_name ID extends Item

@onready var data: VisitorData

@onready var first_name_label: Label3D = $first_name
@onready var last_name_label: Label3D = $last_name
@onready var sex_label: Label3D = $sex
@onready var place_of_origin_label: Label3D = $place_of_origin
@onready var occupation: Label3D = $occupation

func _ready() -> void:
	if not data: return
	
	first_name_label.text = data.first_name
	last_name_label.text = data.last_name
	
	sex_label.text = "Sex: " + VisitorData.Sex.find_key(data.sex)
	place_of_origin_label.text = "Iss: " + VisitorData.Places_Of_Origin.find_key(data.place_of_origin)
	occupation.text = "Occ: " + data.occupation
	
	# date_of_birth_label.text = "DOB: " + str(data.month) + "/" + str(data.day) + "/" + str(data.year)
