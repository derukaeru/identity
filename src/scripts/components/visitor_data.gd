class_name VisitorData extends Resource

enum Sex {
	MALE,
	FEMALE
}

enum Personalities {
	NEUTRAL,
	CALM,
	AGGRESSIVE,
	NERVOUS,
	CONFUSED,
	EVASIVE
}

enum Places_Of_Origin {
	Kantric,
	Malaise,
	Termina,
	Saint_Oran,
	Broken_Metro,
	Gated_Mesa,
	Eastmoor,
	Velen,
	Mudridge,
}

enum Blood_Types {
	O,
	A,
	B,
	AB
}

@export var first_name: String = "John"
@export var last_name: String = "Doe"

@export var sex: Sex = Sex.MALE
@export var blood_type: Blood_Types = Blood_Types.O
@export var place_of_origin: Places_Of_Origin = Places_Of_Origin.Saint_Oran
@export var occupation: String = ""

@export var model_id: String = "character_1"

@export_category("Items")
@export var id: bool = true
@export var medical_certificate: bool = false
@export var travel_permit: bool = false
@export var employment_certificate: bool = false
@export var proof_of_residency: bool = false

@export_category("Infection Data")
@export var infected: bool = false
@export var dialogue: Array[String] = ["Hello."]
@export var answers: Array[Array] = [[""], [""], [""]]
@export var symptoms: Array[SymptomData]

@export_category("Date of Birth")
@export_range(1985, 2020) var year: int = 1985
@export_range(1, 12) var month: int = 5
@export_range(1, 31) var day: int = 31
