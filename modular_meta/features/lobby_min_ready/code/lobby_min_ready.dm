/// Ready players needed for the round to start when the lobby countdown ends. 0 disables the check.
/datum/config_entry/number/lobby_min_ready
	default = 9
	min_val = 0

/// Extra wait in seconds granted once when too few players are ready. The round starts early as soon as enough are ready, and anyway when it runs out.
/datum/config_entry/number/lobby_ready_wait
	default = 900
	min_val = 0

/// Whether the extra wait for ready players has already been granted in this lobby
/datum/controller/subsystem/ticker/var/ready_wait_started = FALSE

/// Extends the lobby countdown once when too few players are ready, and cuts the extension short when enough get ready.
/datum/controller/subsystem/ticker/proc/wait_for_ready_players()
	var/required_ready_players = CONFIG_GET(number/lobby_min_ready)
	if(!required_ready_players)
		return
	if(totalPlayersReady >= required_ready_players)
		if(ready_wait_started)
			timeLeft = min(timeLeft, wait)
		return
	if(ready_wait_started || timeLeft > wait)
		return
	ready_wait_started = TRUE
	timeLeft = CONFIG_GET(number/lobby_ready_wait) * (1 SECONDS)
	to_chat(world, span_boldannounce("Not enough players are ready ([totalPlayersReady]/[required_ready_players]). The round will start in [DisplayTimeText(timeLeft)] or as soon as [required_ready_players] players are ready."))
