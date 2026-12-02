class_name SymptomData extends Resource

enum SymptomType {
	COMMON,
	SUSPICIOUS,
	SEVERE
}

@export var symptom_name: String = ""
@export_multiline() var description: String = ""
@export var type: SymptomType = SymptomType.COMMON

@export var symptom_sprites: Array[Texture2D]
