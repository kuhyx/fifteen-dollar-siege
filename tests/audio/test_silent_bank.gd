extends GutTest
## A checkout with no rendered audio still gives the audio tests a director
## whose music plays: `silent_bank.gd` stands in for the files. The empty
## folder is made up here, so this holds with the real files present too.

const SilentBank := preload("res://tests/audio/silent_bank.gd")

var lone: AudioDirector


func before_each() -> void:
	lone = AudioDirector.new()
	lone.bank.root = "res://assets/no_such_folder/"
	add_child_autofree(lone)


func test_the_stand_ins_play_the_hub_the_bed_and_both_stingers() -> void:
	lone.music.show_hub()
	assert_false(lone.music.hub.playing, "nothing loaded, nothing plays")
	SilentBank.fill(lone)
	assert_eq(lone.music.scene, &"hub", "what boot asked for goes on")
	assert_true(lone.music.hub.playing)
	assert_eq(lone.music.hub.stream, lone.bank.stream(AudioCues.HUB))
	lone.music.show_battle()
	assert_true(lone.music.battle.playing)
	for win: bool in [true, false]:
		lone.music.ending(win)
		assert_true(lone.music.stinger.playing)
		var file := AudioCues.WIN if win else AudioCues.LOSE
		assert_eq(lone.music.stinger.stream, lone.bank.stream(file))


func test_a_boot_that_never_asked_for_the_hub_stays_silent() -> void:
	SilentBank.fill(lone)
	assert_eq(lone.music.scene, &"off", "a boot bug is not hidden")
	assert_false(lone.music.hub.playing)


func test_a_deck_that_has_its_music_is_left_alone() -> void:
	SilentBank.fill(lone)
	var deck := lone.music
	SilentBank.fill(lone)
	assert_same(lone.music, deck)
