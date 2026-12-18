/datum/martial_art/judo/get_style_help()
	. = list()

	. += "<b><i>You try to remember some of the basics of corporate judo.</i></b>"
	. += "Tiers represent your momentum: landing moves raises your Tier, getting hit or waiting resets it. Higher Tiers unlock advanced moves."
	. += " "

	. += "[span_notice("STANCE")]"
	. += "[span_notice("Throw(T1)")]: Grab Punch. Slams opponent into the ground. (<span style='color: #ffd700;'>G</span><span style='color: #5c9cff;'>D</span>)"
	. += "[span_notice("Spin Throw(T2)")]: Grab Grab Punch. Brutally slams opponent down. Requires Tier 1. (<span style='color: #ffd700;'>G</span><span style='color: #ffd700;'>G</span><span style='color: #5c9cff;'>D</span>)"
	. += "[span_notice("Whirl(T3)")]: Grab Help Grab Help. Spins and throws opponent away. Requires Tier 2. (<span style='color: #ffd700;'>G</span><span style='color: #32cd32;'>E</span><span style='color: #ffd700;'>G</span><span style='color: #32cd32;'>E</span>)"

	. += "[span_notice("GROUND")]"
	. += "[span_notice("Hold(T1)")]: Grab Grab. Locks opponent on the ground, exhausting them. (<span style='color: #ffd700;'>G</span><span style='color: #ffd700;'>G</span>)"
	. += "[span_notice("Twist Arm")]: While holding(T1), use Harm. Breaks the arm and ends the hold. (<span style='color: #ff4500;'>H</span>)"
	. += "[span_notice("Knee Strike(T2)")]: Grab Punch while on the ground. Requires Tier 1. Stands up and knees the opponent. (<span style='color: #ffd700;'>G</span><span style='color: #5c9cff;'>D</span>)"
	. += "[span_notice("Kneebar(T2)")]: Grab Harm while on the ground. Requires Tier 1. Breaks the leg. (<span style='color: #ffd700;'>G</span><span style='color: #ff4500;'>H</span>)"
	. += "[span_notice("Fisting(T3)")]: Grab Help Grab Harm. Requires Tier 2. A brutal finisher. (<span style='color: #ffd700;'>G</span><span style='color: #32cd32;'>E</span><span style='color: #ffd700;'>G</span><span style='color: #ff4500;'>H</span>)"

	. += "[span_notice("Golden Blast")]: Unlocked by Tiers."
	. += "<b>Tier 1:</b> Help Disarm Help Grab (<span style='color: #32cd32;'>E</span><span style='color: #5c9cff;'>D</span><span style='color: #32cd32;'>E</span><span style='color: #ffd700;'>G</span>)"
	. += "<b>Tier 2:</b> Disarm Disarm Grab Help (<span style='color: #5c9cff;'>D</span><span style='color: #5c9cff;'>D</span><span style='color: #ffd700;'>G</span><span style='color: #32cd32;'>E</span>)"
	. += "<b>Tier 3:</b> Disarm Disarm Grab Harm (<span style='color: #5c9cff;'>D</span><span style='color: #5c9cff;'>D</span><span style='color: #ffd700;'>G</span><span style='color: #ff4500;'>H</span>)"

	. += "In addition, you can stagger a standing target from the ground by grabbing them, then using Harm or Grab again to take them down."

	return .
