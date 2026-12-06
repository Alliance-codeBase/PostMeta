/// Chat Sounds with configurable inputs.
/datum/blooper
	var/name // The string name of the blooper.
	var/sound // The path to the sound file to play.
	/// through a gas mask and co
	var/muffled_sound
	/// band-limited and crunchy
	var/radio_sound
	/// gas mask over the radio, the worst of both
	var/radio_muffled_sound

/// one voice of several bloopers, every message picks one of them
/datum/blooper_collection
	/// what the picker calls it
	var/name
	/// blooper types to pick from
	var/list/bloopers

// Code for bloopers

/// the picker's voices by name, each a list of bloopers, every message picks one
GLOBAL_LIST_INIT(blooper_voices, init_blooper_voices())

/// a voice for each blooper and each collection, keyed by name
/proc/init_blooper_voices()
	var/list/voices = list()
	for(var/blooper_type in subtypesof(/datum/blooper))
		var/datum/blooper/blooper = new blooper_type
		// a lone blooper is a voice of one
		voices[blooper.name] = list(blooper)
	for(var/collection_type in subtypesof(/datum/blooper_collection))
		var/datum/blooper_collection/collection = new collection_type
		var/list/members = list()
		for(var/datum/blooper/member_type as anything in collection.bloopers)
			members += voices[initial(member_type.name)]
		voices[collection.name] = members
	return voices

/// keys of one bloop in a line, play_blooper writes them, bloop reads them
#define BLOOP_PITCH "pitch"
#define BLOOP_LOUDNESS "loudness"
#define BLOOP_GAP "gap"

/// gap between bloops
#define BLOOPER_INTERVAL (0.15 SECONDS)
/// extra breath after a comma, dash, colon or semicolon
#define BLOOPER_COMMA_PAUSE (0.15 SECONDS)
/// extra breath after a sentence
#define BLOOPER_SENTENCE_PAUSE (0.3 SECONDS)
/// The +/- modifier for the pitch.
#define BLOOPER_PITCH_VARIANCE 0.2
/// ! stacks up to this many
#define BLOOPER_MAX_EXCLAMATIONS 3
/// loudness each ! adds, up close !!! hits the volume ceiling of 100
#define BLOOPER_EXCLAMATION_LOUDNESS 0.3
/// pitch each ! adds to the whole phrase, has to beat the wobble to be heard
#define BLOOPER_EXCLAMATION_LIFT 0.1
/// loudness a whisper keeps, !!! the other way round
#define BLOOPER_WHISPER_LOUDNESS 0.5
/// pitch a whisper keeps, the whole line sinks
#define BLOOPER_WHISPER_PITCH 0.85
/// a line bloops this many times at most, a wall of text loses its middle
#define BLOOPER_MAX_BLOOPS 40
/// bloops a cut line keeps from its end, the tune lives there
#define BLOOPER_KEPT_TAIL 4

/**
 * bloops a message at hearers, one bloop per vowel, punctuation sets pauses and intonation
 *
 * arguments:
 * * hearers - mobs that get the sound
 * * speaker - who bloops, null for a plain sound
 * * sound_file - one bloop
 * * pitch - frequency multiplier
 * * message - its vowels set the bloop count, its punctuation the tune
 * * radio - over the radio, straight into the ear
 * * whisper - hushed, the whole line quieter and lower
 * * volume_preference - the hearer's slider for this kind of bloop
 * * on_said - called once the line and the breath after it are over
 */
/proc/play_blooper(list/hearers, atom/movable/speaker, sound_file, pitch, message, radio, whisper, datum/preference/numeric/volume/volume_preference, datum/callback/on_said)
	// marks count only before a space or the end, 3.14 and кто-то don't break a phrase
	var/static/regex/phrase_ends = regex(@"[.,!?;:…—–-]+(?:\s+|$)")
	var/static/regex/vowels = regex(@"[аеёиоуыэюяaeiouy]", "gi")
	var/static/regex/spaces = regex(@"\s+")
	var/static/regex/digits = regex(@"[0-9]")
	// digits read out in russian, один is two bloops and четыре is three
	var/static/list/digit_syllables = list("0" = 1, "1" = 2, "2" = 1, "3" = 1, "4" = 3, "5" = 1, "6" = 1, "7" = 1, "8" = 2, "9" = 2)
	// pitch of the last bloops, from the second to last to the last
	var/static/list/question_tune = list(1.15, 1.3)
	var/static/list/exclamation_tune = list(1.2)
	var/static/list/sentence_tune = list(0.85)
	var/list/bloops = list()
	// phrase, its marks, phrase, its marks... the last phrase has none
	var/list/pieces = splittext(html_decode(message), phrase_ends, 1, 0, TRUE)
	for(var/piece_index in 1 to length(pieces) step 2)
		var/phrase = pieces[piece_index]
		var/marks = piece_index < length(pieces) ? pieces[piece_index + 1] : ""

		var/syllables = 0
		for(var/word in splittext(phrase, spaces))
			var/word_syllables = length_char(word) - length_char(replacetext(word, vowels, ""))
			var/digit_found = digits.Find(word)
			while(digit_found)
				word_syllables += digit_syllables[digits.match]
				digit_found = digits.Find(word, digit_found + 1)
			// "hm" has no vowels and still gets a bloop
			if(length(word))
				syllables += max(word_syllables, 1)

		var/exclamations = min(length(marks) - length(replacetext(marks, "!", "")), BLOOPER_MAX_EXCLAMATIONS)
		var/loudness = 1 + BLOOPER_EXCLAMATION_LOUDNESS * exclamations
		var/lift = 1 + BLOOPER_EXCLAMATION_LIFT * exclamations
		if(whisper)
			loudness *= BLOOPER_WHISPER_LOUDNESS
			lift *= BLOOPER_WHISPER_PITCH
		var/list/tail_tune = list()
		var/pause = 0
		// ?! asks first and shouts second
		if(findtext(marks, "?"))
			tail_tune = question_tune
			pause = BLOOPER_SENTENCE_PAUSE
		else if(exclamations)
			tail_tune = exclamation_tune
			pause = BLOOPER_SENTENCE_PAUSE
		else if(findtext(marks, ".") || findtext(marks, "…"))
			tail_tune = sentence_tune
			pause = BLOOPER_SENTENCE_PAUSE
		// a comma or a dash just takes a breath
		else if(length(marks))
			pause = BLOOPER_COMMA_PAUSE

		for(var/syllable in 1 to syllables)
			var/tune = lift
			var/tail_position = length(tail_tune) - (syllables - syllable)
			if(tail_position > 0)
				tune *= tail_tune[tail_position]
			var/gap = BLOOPER_INTERVAL
			if(syllable == syllables)
				gap += pause
			UNTYPED_LIST_ADD(bloops, list(
				// a little wobble, nobody likes a dial tone
				BLOOP_PITCH = pitch * tune + BLOOPER_PITCH_VARIANCE * (rand() - 0.5),
				BLOOP_LOUDNESS = loudness,
				BLOOP_GAP = gap,
			))
	// аааааа gets the start and the ending, nobody misses the middle
	if(length(bloops) > BLOOPER_MAX_BLOOPS)
		bloops.Cut(BLOOPER_MAX_BLOOPS - BLOOPER_KEPT_TAIL + 1, length(bloops) - BLOOPER_KEPT_TAIL + 1)
	bloop(hearers, speaker, sound_file, radio, volume_preference, bloops, on_said)

#undef BLOOPER_INTERVAL
#undef BLOOPER_COMMA_PAUSE
#undef BLOOPER_SENTENCE_PAUSE
#undef BLOOPER_PITCH_VARIANCE
#undef BLOOPER_MAX_EXCLAMATIONS
#undef BLOOPER_EXCLAMATION_LOUDNESS
#undef BLOOPER_EXCLAMATION_LIFT
#undef BLOOPER_WHISPER_LOUDNESS
#undef BLOOPER_WHISPER_PITCH
#undef BLOOPER_MAX_BLOOPS
#undef BLOOPER_KEPT_TAIL

/// bloop loudness before the listener's slider
#define BLOOPER_VOLUME 60
/// your own bloops, 60 of 85 like your own TTS voice
#define BLOOPER_SELF_VOLUME (BLOOPER_VOLUME * 60 / 85)

/**
 * the next bloop of a line for everyone in hearers, then queues the one after
 *
 * arguments:
 * * hearers, speaker, sound_file, radio, volume_preference, on_said - as in [/proc/play_blooper]
 * * bloops - the rest of the line, each with its pitch, loudness and the gap after it
 */
/proc/bloop(list/hearers, atom/movable/speaker, sound_file, radio, datum/preference/numeric/volume/volume_preference, list/bloops, datum/callback/on_said)
	var/turf/source = get_turf(speaker)
	// said it all, or gibbed mid-sentence and the rest goes unsaid
	if(!length(bloops) || (!isnull(speaker) && isnull(source)))
		if(!isnull(on_said))
			on_said.Invoke()
		return
	var/list/next_bloop = popleft(bloops)
	for(var/mob/listener as anything in hearers)
		var/volume = BLOOPER_VOLUME
		// your own voice is quieter from the inside
		if(listener == speaker)
			volume = BLOOPER_SELF_VOLUME
		listener.playsound_local(
			(radio ? null : source), // radio goes straight into the ear
			soundin = sound_file,
			vol = volume * next_bloop[BLOOP_LOUDNESS],
			vary = TRUE,
			frequency = next_bloop[BLOOP_PITCH],
			max_distance = SOUND_RANGE,
			volume_preference = volume_preference,
		)
	// the next bloop, or the breath before the next line
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(bloop), hearers, speaker, sound_file, radio, volume_preference, bloops, on_said), next_bloop[BLOOP_GAP])

#undef BLOOPER_VOLUME
#undef BLOOPER_SELF_VOLUME

#undef BLOOP_PITCH
#undef BLOOP_LOUDNESS
#undef BLOOP_GAP

/// a breath between the chime and the words
#define BLOOPER_ANNOUNCEMENT_PAUSE (0.5 SECONDS)

/**
 * bloops an announcement over the station speakers once its chime is over, unless a voice or the announcer's own recording reads it
 *
 * arguments:
 * * message - the announcement as the voice server would read it
 * * players - who gets the announcement, null for everyone
 * * source - who made it, null when the station speaks for itself
 * * announcement_sound - its chime, a recorded announcer line reads the message out on its own
 * * should_play_sound - as in [/proc/minor_announce]
 */
/proc/announce_blooper(message, list/players, atom/movable/source, announcement_sound, should_play_sound)
	if(SStts.is_working())
		return
	// an admin's uploaded sound has no length to wait out, and it may well be their own voice
	if(!length("[announcement_sound]"))
		return
	if((announcement_sound in SSstation.announcer.command_report_sounds) || (announcement_sound in assoc_to_values(SSstation.announcer.event_sounds)))
		return
	var/list/listeners = SStts.announcement_listeners(players, should_play_sound)
	if(!length(listeners))
		return
	// the announcement computer speaks for the station
	var/list/voice_and_pitch = list(/obj/machinery/announcement_system::blooper, /obj/machinery/announcement_system::blooper_pitch)
	// a captain at the console speaks for themselves, an admin ghost has no squeak to lend
	if(!isnull(source) && !isnull(source.blooper))
		voice_and_pitch = source.get_speaking_blooper()
	var/datum/blooper/blooper_sounds = pick(GLOB.blooper_voices[voice_and_pitch[1]])
	var/datum/callback/announcement_line = CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(play_blooper),
		listeners,
		null,
		blooper_sounds.radio_sound,
		voice_and_pitch[2],
		message,
		TRUE,
		FALSE,
		/datum/preference/numeric/volume/sound_blooper_announcement_volume,
	)
	addtimer(announcement_line, SSsounds.get_sound_length(announcement_sound) + BLOOPER_ANNOUNCEMENT_PAUSE)

#undef BLOOPER_ANNOUNCEMENT_PAUSE
