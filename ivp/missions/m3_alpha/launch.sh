#!/bin/bash
#------------------------------------------------------------
#  Script: launch.sh
#  Author: Michael Benjamin
#  LastEd: Aug 20th 2026
#------------------------------------------------------------         
#  Part 1: Set convenience functions for producing terminal
#          debugging output, and catching SIGINT (ctrl-c).
#------------------------------------------------------------
vecho() { if [ "$VERBOSE" != "" ]; then echo "$ME: $1"; fi }
on_exit() { echo; echo "$ME: Halting all apps"; kill -- -$$; }
trap on_exit SIGINT
trap '' TERM

#------------------------------------------------------------
#  Part 2: Set global variable default values  
#------------------------------------------------------------
ME=`basename "$0"`
TIME_WARP=1
VERBOSE=""
JUST_MAKE=""
VAMT="2"
MAX_VAMT="25"

# Monte
XLAUNCHED="no"
NOGUI=""
# Custom

#------------------------------------------------------------
#  Part 3: Check for and handle command-line arguments
#------------------------------------------------------------
for ARGI; do
    CMD_ARGS+="${ARGI} "
    if [ "${ARGI}" = "--help" -o "${ARGI}" = "-h" ] ; then
	echo "$ME [OPTIONS] [time_warp]                     "
	echo "                                              "
	echo "Options:                                      "
	echo "  --help, -h         Show this help message   "
	echo "  --verbose, -v      Verbose, confirm launch  "
	echo "  --just_make, -j    Only create targ files   "
	echo "  --amt=N            Num vehicles to launch   "
	echo "                                              "
	echo "Options (monte):                              "
	echo "  --xlaunched, -x    Launched by xlaunch      "
	echo "  --nogui, -ng       Headless launch, no gui  "
	echo "                                              "
	echo "Options (custom):                             "
	exit 0
    elif [ "${ARGI//[^0-9]/}" = "$ARGI" -a "$TIME_WARP" = 1 ]; then 
        TIME_WARP=$ARGI
    elif [ "${ARGI}" = "--verbose" -o "${ARGI}" = "-v" ]; then
        VERBOSE=$ARGI
    elif [ "${ARGI}" = "--just_make" -o "${ARGI}" = "-j" ]; then
	JUST_MAKE=$ARGI
    elif [ "${ARGI:0:6}" = "--amt=" ]; then
        VAMT="${ARGI#--amt=*}"
	if [ $VAMT -lt 1 -o $VAMT -gt $MAX_VAMT ]; then
	    echo "$ME: Veh amt range: [1, $MAX_VAMT]. Exit Code 2."
	    exit 2
	fi
    elif [ "${ARGI}" = "--xlaunched" -o "${ARGI}" = "-x" ]; then
	XLAUNCHED="yes"
    elif [ "${ARGI}" = "--nogui" -o "${ARGI}" = "-ng" ]; then
	NOGUI="--nogui"

    else 
        echo "$ME: Bad arg:" $ARGI " Exit Code 1."
        exit 1
    fi
done

#------------------------------------------------------------
#  Part 4: Set starting parameters (start pos, vnames etc)
#------------------------------------------------------------
INIT_VARS=" --amt=$VAMT $VERBOSE "
./init_field.sh $INIT_VARS

VEHPOS=(`cat vp_startpos.txt`)
VNAMES=(`cat vp_names.txt`)
VCOLOR=(`cat vp_colors.txt`)
ENDPOS=(`cat vp_endpos.txt`)

#------------------------------------------------------------
#  Part 5: Confirm if in Verbose Mode
#------------------------------------------------------------
if [ "${VERBOSE}" != "" ]; then
    echo "============================================"
    echo "  launch.sh SUMMARY             (ALL)       "
    echo "============================================"
    echo "CMD_ARGS =      [${CMD_ARGS}]               "
    echo "TIME_WARP =     [${TIME_WARP}]              "
    echo "JUST_MAKE =     [${JUST_MAKE}]              "
    echo "VAMT =          [${VAMT}]                   "
    echo "MAX_VAMT =      [${MAX_VAMT}]               "
    echo "--------------------------------(VProps)----"
    echo "VNAMES =        [${VNAMES[*]}]              "
    echo "VCOLOR =        [${VCOLOR[*]}]              "
    echo "VEHPOS =        [${VEHPOS[*]}]              "
    echo "--------------------------------(Monte)-----"
    echo "XLAUNCHED =     [${XLAUNCHED}]              "
    echo "NOGUI =         [${NOGUI}]                  "
    echo "--------------------------------(Custom)----"
    echo "ENDPOS =        [${ENDPOS[*]}]              "
    echo "--------------------------------------------"
    echo -n "Hit any key to continue launch "
    read ANSWER
fi

ARGS="--auto $TIME_WARP $VERBOSE $JUST_MAKE"

#------------------------------------------------------------
#  Part 6: Launch the Vehicle(s)
#------------------------------------------------------------
VARGS="$ARGS --sim "
for IX in `seq 1 $VAMT`;
do
    IXX=$(($IX - 1))
    IVARGS="$VARGS --mport=900${IX}  --pshare=920${IX} "
    IVARGS+=" --start_pos=${VEHPOS[$IXX]} "
    IVARGS+=" --vname=${VNAMES[$IXX]} "
    IVARGS+=" --color=${VCOLOR[$IXX]} "
    IVARGS+=" --end_pos=${ENDPOS[$IXX]} "
    echo  "Launching vehicle: ${VNAMES[$IXX]} "
    vecho "  Launch args: $IVARGS"

    ./launch_vehicle.sh $IVARGS && sleep 0.25
done

#------------------------------------------------------------
#  Part 7: Launch the Shoreside
#------------------------------------------------------------
SARGS="$ARGS $NOGUI "
vecho "Launching shoreside: $SARGS"
./launch_shoreside.sh $SARGS

if [ "${JUST_MAKE}" != "" ]; then
    echo "$ME: Targ files made; exiting without launch."
    exit 0
fi

#------------------------------------------------------------
#  Part 8: Post Launch: Launch uMAC, unless xlaunched
#------------------------------------------------------------
if [ "${XLAUNCHED}" != "yes" ]; then
    uMAC --paused targ_shoreside.moos
    trap "" SIGINT
    echo; echo "$ME: Halting all apps"
    kill -- -$$
fi

exit 0
