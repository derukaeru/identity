class_name SymptomData extends Resource

enum SymptomType {
	COMMON,
	SUSPICIOUS,
	SEVERE
}

enum BodyParts {
	eyes,
	mouth,
	neck,
	arm,
	chest,
	stomach,
	legs
}

@export var symptom_name: String = ""
@export_multiline() var description: String = ""
@export var type: SymptomType = SymptomType.COMMON
@export var body_part: BodyParts = BodyParts.eyes
