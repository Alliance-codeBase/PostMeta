/atom/movable/screen/judo_tier_hud
	screen_loc = "WEST,CENTER"
	layer = SCREENTIP_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	maptext_width = 128
	maptext_height = 32
	maptext_x = 0
	maptext_y = 0

/atom/movable/screen/judo_tier_hud/proc/update_tier(new_tier)
	maptext = "<span style='font-family: \"Grand9K Pixel\"; font-size: 12px; color: yellow; -dm-text-outline: 1px black;'>TIER: [new_tier]</span>"
