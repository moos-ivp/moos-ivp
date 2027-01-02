#!/bin/bash
#----------------------------------------------------------
#  Script: launch.sh
#  Author: Michael Benjamin
#  LastEd: Dec 20th 2026
#----------------------------------------------------------         
#  Part 1: Set convenience functions for producing terminal
#          debugging output, and catching SIGINT (ctrl-c).
#----------------------------------------------------------
vecho() { if [ "$VERBOSE" != "" ]; then echo "$ME: $1"; fi }
on_exit() { echo; echo "$ME: Halting all apps"; kill -- -$$; }
trap on_exit SIGINT
trap '' TERM

#----------------------------------------------------------
#  Part 2: Set global variable default values  
#----------------------------------------------------------
ME=`basename "$0"`
TIME_WARP=1
VERBOSE=""

# Monte
XLAUNCHED="no"
LAUNCH_GUI="yes"

# PATCH
PATCH=""

# Custom
SPEED=3

#----------------------------------------------------------
#  Part 3: Check for and handle command-line arguments
#----------------------------------------------------------
for ARGI; do
    CMD_ARGS+="${ARGI} "
    if [ "${ARGI}" = "--help" -o "${ARGI}" = "-h" ] ; then
	echo "$ME: [OPTIONS] [patchSTR.org] [time_warp]     "
	echo "                                              "
	echo "Options:                                      "
	echo "  --help, -h         Show this help message   "
	echo "  --verbose, -v      Verbose, confirm launch  "
	echo "                                              "
	echo "Options (monte):                              "
	echo "  --xlaunched, -x    Launched by xlaunch      "
	echo "  --nogui, -ng       Headless launch, no gui  "
	echo "                                              "
	echo "Options (custom):                             "
	echo "  --spd=<val>        Waypoint travesal speed  "
	exit 0;
    elif [ "${ARGI//[^0-9]/}" = "$ARGI" -a "$TIME_WARP" = 1 ]; then 
        TIME_WARP=$ARGI
    elif [ "${ARGI}" = "--verbose" -o "${ARGI}" = "-v" ]; then
        VERBOSE=$ARGI

    elif [ "${ARGI}" = "--xlaunched" -o "${ARGI}" = "-x" ]; then
	XLAUNCHED="yes"
    elif [ "${ARGI}" = "--nogui" -o "${ARGI}" = "-ng" ]; then
	LAUNCH_GUI="no"

    elif [[ "${ARGI}" == patch*".org" ]]; then
        PATCH=$ARGI

    elif [ "${ARGI:0:6}" = "--spd=" ]; then
	SPEED="${ARGI#--spd=*}"
    else 
        echo "$ME Bad arg:" $ARGI " Exiting with code: 1"
        exit 1
    fi
done


#----------------------------------------------------------
#  Part 5: Confirm if in Verbose Mode
#----------------------------------------------------------
if [ "${VERBOSE}" != "" ]; then
    echo "============================================"
    echo "  launch.sh SUMMARY                         "
    echo "============================================"
    echo "$ME                                         "
    echo "CMD_ARGS =      [${CMD_ARGS}]               "
    echo "TIME_WARP =     [${TIME_WARP}]              "
    echo "--------------------------------(Monte)-----"
    echo "XLAUNCHED =     [${XLAUNCHED}]              "
    echo "LAUNCH_GUI =    [${LAUNCH_GUI}]             "
    echo "--------------------------------(Patch)-----"
    echo "PATCH =         [${PATCH}]                  "
    echo "--------------------------------(Custom)----"
    echo "SPEED =         [${SPEED}]                  "
    echo "--------------------------------------------"
    echo -n "Hit any key to continue launch           "
    read ANSWER
fi


#----------------------------------------------------------
#  Part 6: Apply modifications to mission files
#----------------------------------------------------------
# Apply plug(s)s and create targ files
nsplug meta_alpha.moos targ_alpha.moos LAUNCH_GUI=$LAUNCH_GUI 
nsplug meta_alpha.bhv  targ_alpha.bhv  SPEED=$SPEED 

# Apply patch file if provided
if [ "${PATCH}" != "" ]; then
    if [ ! -f "${PATCH}" ]; then
        echo "File $PATCH not found."
        exit 3
    elif [ ! command -v gopatch.sh "$VERBOSE" >/dev/null 2>&1 ]; then
        echo "gopatch.sh not found. Check moos-ivp/scripts."
        exit 4
    fi
fi


#----------------------------------------------------------
#  Part 7: Launch the MOOS Community
#----------------------------------------------------------
echo "Launching alpha MOOS Community with WARP:" $TIME_WARP
pAntler targ_alpha.moos --MOOSTimeWarp=$TIME_WARP >& /dev/null &

#------------------------------------------------------------
#  Part 8: Post Launch: Launch uMAC, unless xlaunched
#------------------------------------------------------------
if [ "${XLAUNCHED}" != "yes" ]; then
    uMAC --paused targ_alpha.moos
    trap "" SIGINT
    echo; echo "$ME: Halting all apps"
    kill -- -$$
fi

exit 0
