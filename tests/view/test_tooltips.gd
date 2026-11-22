extends GutTest
## Icon-only controls name themselves in one hover word (textgate allows one).


func _one_word(text: String) -> bool:
	return text != "" and not text.contains(" ") and text.length() <= 20


func test_hub_buttons_have_one_word_tips() -> void:
	var hub: Control = autofree(HubScreen.new())
	for mode: StringName in hub.buttons:
		assert_true(_one_word((hub.buttons[mode] as Button).tooltip_text), "hub %s" % mode)
