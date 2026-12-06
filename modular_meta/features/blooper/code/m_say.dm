//ORIGINAL FILE: code/game/atoms_movable.dm
/atom/movable
	// Bloopers
	/// voice name from the picker, a key of [GLOB.blooper_voices]
	var/blooper
	/// The pitch pre-variation.
	var/blooper_pitch = 1
	/// lines on each channel, a frequency or "out loud", the first one bloops and the rest wait their turn
	var/list/unsaid_bloops

/// squeaks like source from now on, for clones, holograms and other borrowed bodies
/atom/movable/proc/copy_blooper_from(atom/movable/source)
	blooper = source.blooper
	blooper_pitch = source.blooper_pitch

//ORIGINAL FILE: code/game/say.dm
/atom/movable/do_tts_message(message, language, message_mods, list/tts_filter, list/hearers)
	. = ..()
	// voice gets first dibs, bloops take the rest
	say_blooper(message, message_mods, hearers, frequency = null)

/**
 * bloops a message, unless a voice already speaks it
 *
 * arguments:
 * * message - what was said
 * * message_mods - its modifiers
 * * hearers - who heard it, bloops go to the mobs behind them
 * * frequency - the radio frequency it came over, null when said out loud
 */
/atom/movable/proc/say_blooper(message, list/message_mods, list/hearers, frequency)
	// a live voice has the mic, hands talk, or a mystery speaker
	if((SStts.is_working() && voice) || isnull(blooper) || HAS_TRAIT(src, TRAIT_SIGN_LANG) || HAS_TRAIT(src, TRAIT_UNKNOWN_VOICE) || LAZYACCESS(message_mods, MODE_CUSTOM_SAY_ERASE_INPUT))
		return
	var/radio = !isnull(frequency)
	// an open intercom on another frequency won't hold up the headset
	var/channel = radio ? "[frequency]" : "out loud"
	var/turf/source = get_turf(src)
	var/list/bloop_hearers = list()
	for(var/atom/movable/hearing_movable as anything in hearers)
		// dullahan heads and holopads hear on someone's behalf
		var/mob/hearer = hearing_movable.get_listening_mob()
		if(isnull(hearer))
			continue
		// asleep, or talking into your own headset
		if(radio && (hearer == src || IS_UNCONSCIOUS(hearer)))
			continue
		// ghost ears catch the whole station, bloops stay local
		if(!radio && get_dist(hearing_movable, source) > MESSAGE_RANGE)
			continue
		bloop_hearers |= hearer
	// silicon radio chatter passes nobody in
	if(!length(bloop_hearers))
		return
	// gas mask on? bloop through a sock
	var/list/voice_filters = list()
	get_tts_voice(voice_filters, list())
	var/muffled = length(voice_filters) > 0
	var/list/voice_and_pitch = get_speaking_blooper()
	var/datum/blooper/blooper_sounds = pick(GLOB.blooper_voices[voice_and_pitch[1]])
	var/sound_file
	var/volume_preference
	if(radio)
		sound_file = muffled ? blooper_sounds.radio_muffled_sound : blooper_sounds.radio_sound
		volume_preference = /datum/preference/numeric/volume/sound_blooper_radio_volume
	else
		sound_file = muffled ? blooper_sounds.muffled_sound : blooper_sounds.sound
		volume_preference = /datum/preference/numeric/volume/sound_blooper_volume
	var/datum/callback/line = CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(play_blooper),
		bloop_hearers,
		src,
		sound_file,
		voice_and_pitch[2],
		message,
		radio,
		!!LAZYACCESS(message_mods, WHISPER_MODE),
		volume_preference,
		CALLBACK(src, PROC_REF(finish_bloop_line), channel),
	)
	LAZYADDASSOCLIST(unsaid_bloops, channel, line)
	// nobody mid-line, no reason to wait
	if(length(unsaid_bloops[channel]) == 1)
		line.Invoke()

/// a line on channel is said, the one waiting behind it gets the mouth
/atom/movable/proc/finish_bloop_line(channel)
	var/list/channel_lines = unsaid_bloops[channel]
	popleft(channel_lines)
	if(!length(channel_lines))
		LAZYREMOVE(unsaid_bloops, channel)
		return
	var/datum/callback/next_line = channel_lines[1]
	next_line.Invoke()

/// the voice and pitch a line bloops with, as list(voice, pitch)
/atom/movable/proc/get_speaking_blooper()
	return list(blooper, blooper_pitch)

//ORIGINAL FILE: code/modules/mob/living/carbon/human/human_say.dm
/mob/living/carbon/human/get_speaking_blooper()
	var/voice_name = get_voice()
	if(voice_name == real_name)
		return ..()
	// a borrowed name borrows its owner's squeak, npcs nobody played never got one
	for(var/mob/living/carbon/human/voice_owner as anything in GLOB.human_list)
		if(voice_owner.real_name == voice_name && !isnull(voice_owner.blooper))
			return list(voice_owner.blooper, voice_owner.blooper_pitch)
	// nobody goes by that name, so the name rolls a squeak of its own, the same one every line
	var/name_hash = md5(voice_name)
	return list(
		GLOB.blooper_voices[hex2num(copytext(name_hash, 1, 5)) % length(GLOB.blooper_voices) + 1],
		BLOOPER_PITCH_AT_STEP(hex2num(copytext(name_hash, 5, 9)) % BLOOPER_PITCH_STEPS + 1),
	)

//ORIGINAL FILE: code/controllers/subsystem/tts.dm
/datum/controller/subsystem/tts
	/// the last finished request failed, the voice server is down and bloops talk for everyone
	var/tts_failing = FALSE

/datum/tts_request/requests_errored()
	. = ..()
	var/datum/http_response/primary_response = get_primary_response()
	// speech only checks the transport, a server answering 500 is just as dead
	SStts.tts_failing = . || primary_response.status_code != 200

/// the voice server is up and reads every line, bloops keep quiet
/datum/controller/subsystem/tts/proc/is_working()
	return tts_enabled && !tts_failing

//ORIGINAL FILE: code/game/machinery/announcement_system.dm
/obj/machinery/announcement_system
	blooper = /datum/blooper/pop::name

/obj/machinery/announcement_system/say_blooper(message, list/message_mods, list/hearers, frequency)
	// the voice server reads every line of ours in the computer voice, even when it came up after us
	if(SStts.is_working())
		return
	return ..()
