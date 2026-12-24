extends RefCounted
## Gives a silent stand-in for every sound file the bank could not load, so the
## audio tests run in a fresh clone or worktree with no rendered audio (no
## ./install.sh). These tests judge what plays and when, never the sound.
## Each file key gets its own stream: a test that checks which file a player
## has still tells the files apart. Files that did load are left alone.
## test_audio_bank.gd is the one that needs the real files, and never uses this.

const RATE := 44100
## One second: a stand-in voice keeps playing as a rendered one would.
const FRAMES := RATE


## The bank and the music. The music players take their streams once, at boot,
## so a deck that booted without them gives way to one set up on the full bank;
## it goes on with the hub only if boot had asked for it.
static func fill(director: AudioDirector) -> void:
	fill_bank(director.bank)
	var booted := director.music
	if booted.hub.stream != null and booted.battle.stream != null:
		return
	director.music = MusicDeck.new()
	director.add_child(director.music)
	director.music.setup(director.bank)
	if booted.scene == &"hub":
		director.music.show_hub()
	booted.queue_free()


static func fill_bank(bank: AudioBank) -> void:
	var loops := AudioCues.loops()
	for file in AudioCues.files():
		if bank.stream(file) == null:
			bank.streams[file] = _silence(file in loops)


static func _silence(loop: bool) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	var data := PackedByteArray()
	data.resize(FRAMES * 2)
	data.fill(0)
	wav.data = data
	if loop:
		AudioBank._loop(wav)
	return wav
