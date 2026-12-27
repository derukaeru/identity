extends Node

signal show_tooltip(interactable: InteractableComponent)
signal hide_tooltip

signal open_inspection_window
signal close_inspection_window

signal stop_player_movement
signal continue_player_movement

signal open_pause
signal close_pause

signal move_visitor(visitor: Visitor)
signal add_object(object: Item)
signal add_item(item: Item)

signal inspect_item(item: Item)
signal ask_question(index: int)

signal deny_visitor
signal approve_visitor

signal dialogue(texts: Array)
signal dialogue_finished
signal close_dialogue
signal open_dialogue

signal inspect_visitor(marker: Marker3D)

signal visitor_entered(infected: bool)
signal visitor_left(infected: bool)
signal visitor_waiting
signal spawn_visitor

signal to_end_day
signal start_day

signal hidden_tooltip
signal shown_tooltip

signal inspect_part(part: SymptomData.BodyParts)
signal part_info(description: String)
