extends Control

@export var select_button1: Button
@export var select_button2: Button
@export var select_button3: Button
@export var select_button4: Button
@export var question_label: Label
@export var kuis_timer: Button  
@export var images: TextureRect
#@export var main_menu:PackedScene

var go_to_main_menu
var choice_buttons: Array[Button] = []
var timer_to_zero: float = 10.0
var questions: Array = []
var current_question_index: int = 0
var score: int = 0
var is_end_up: bool = false

# Untuk menyimpan index jawaban benar setelah diacak
var current_correct_index: int = -1

func _ready() -> void:
	choice_buttons = [select_button1, select_button2, select_button3, select_button4]
	
	for i in range(choice_buttons.size()):
		if not choice_buttons[i].pressed.is_connected(_on_choice_pressed.bind(i)):
			choice_buttons[i].pressed.connect(_on_choice_pressed.bind(i))

	# Load soal dari file
	var file := FileAccess.open("res://config/questions.json", FileAccess.READ)
	if file:
		var data = JSON.parse_string(file.get_as_text())
		if typeof(data) == TYPE_ARRAY:
			questions = data
		else:
			push_error("questions.json harus berisi Array of Dictionary.")
	else:
		push_error("Gagal membaca questions.json")

	if questions.size() > 0:
		show_question(0)
	
	go_to_main_menu="res://scenes/ui/hud_kuis.tscn"	

func show_question(index: int) -> void:
	var q = questions[index]
	question_label.text = q["question"]
	images.texture = load(q["image"])

	# Ambil daftar pilihan & acak urutannya
	var shuffled_choices = q["choices"].duplicate()
	shuffled_choices.shuffle()

	# Cari index baru dari jawaban benar
	var correct_answer_text = q["choices"][q["correct_index"]]
	current_correct_index = shuffled_choices.find(correct_answer_text)

	# Tampilkan pilihan ke tombol
	for i in range(choice_buttons.size()):
		if i < shuffled_choices.size():
			choice_buttons[i].visible = true
			choice_buttons[i].text = str(shuffled_choices[i])
			choice_buttons[i].disabled = false
		else:
			choice_buttons[i].visible = false

func _on_choice_pressed(choice_index: int) -> void:
	for b in choice_buttons:
		b.disabled = true
	
	$Click.play()
	
	timer_to_zero = 10.0
	print("Index soal:", current_question_index)

	if choice_index == current_correct_index:
		score += 1
		print("Benar!")
	else:
		print("Salah!")

	current_question_index += 1

	if current_question_index >= questions.size():
		is_end_up = true
		kuis_timer.text = ""
		question_label.text = "Kuis selesai! Skor: \n %d dari %d" % [score, questions.size()]
		return

	show_question(current_question_index)

func _process(delta: float) -> void:
	if is_end_up:
		return  

	if timer_to_zero > 0:
		timer_to_zero -= delta
		kuis_timer.text = "0:" + str(int(ceil(timer_to_zero)))
	else:
		kuis_timer.text = "0:0"
		timer_to_zero = 10.0
		_on_choice_pressed(-1)


func _on_reset_pressed() -> void:
	$Click.play()
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()
	pass 


func _on_back_pressed() -> void:
	$Click.play()
	await get_tree().create_timer(1.0).timeout
	#get_tree().change_scene_to_packed(main_menu)
	get_tree().change_scene_to_file(go_to_main_menu)
	pass 
