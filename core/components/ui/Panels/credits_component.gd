extends PanelContainer

@export_dir var credits_dir_path: String
@export var no_credits_text: String
@export_file var test

var chars_to_remove: Array = ["-", 1, 2, 3, 4, 5, 6, 7, 8, 9, 0]

@onready var no_credits_notice: Node = %NoCreditsNotice
@onready var credits: Node = %Credits
@onready var credits_tabs: Node = %CreditsTabs
@onready var credits_link_info: Node = %NoticeLabel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	no_credits_notice.visible = false
	credits.visible = false
	_fill_credits_tab()


func _fill_credits_tab() -> void:
	if credits_dir_path == "" or credits_dir_path == null:
		_display_no_credits_notice()
		return
	var credits_dir = DirAccess.open(credits_dir_path)
	if credits_dir:
		credits.visible = true
		for file in credits_dir.get_files():
			var tab = MarginContainer.new()
			var tab_name = file.split("/")[-1].split(".")[0].to_upper()
			for character in chars_to_remove:
				tab_name = tab_name.remove_chars(str(character))
			tab.name = tab_name
			var filepath = credits_dir_path + file
			var tab_text = MarkdownLabel.new()
			tab.add_child(tab_text)
			tab_text.display_file(filepath)
			if tab_text.text == "":
				tab_text.text = "Something went wrong with reading this part of the credits. Sorry!"
			credits_tabs.add_child(tab)
	else:
		print("An error occurred when trying to access the path.")
		_display_no_credits_notice()
	#for file in credits_dir:
		#pass


func _display_no_credits_notice() -> void:
	no_credits_notice.visible = true


func _on_back_button_pressed() -> void:
	AudioManager.ui_button_clicked()
	self.queue_free()


func _on_credits_tabs_tab_changed(_tab: int) -> void:
	AudioManager.ui_button_clicked()
