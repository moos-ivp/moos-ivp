#!/bin/bash
#----------------------------------------------------------
#  Script: launch.sh
#  Author: Michael Benjamin
#  LastEd: May 20th 2024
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

#----------------------------------------------------------
#  Part 3: Check for and handle command-line arguments
#----------------------------------------------------------
for ARGI; do
    CMD_ARGS+="${ARGI} "
    if [ "${ARGI}" = "--help" -o "${ARGI}" = "-h" ] ; then
	echo "$ME: [OPTIONS] [time_warp]                    "
	echo "                                              "
	echo "Options:                                      "
	echo "  --help, -h         Show this help message   "
	echo "  --verbose, -v      Verbose, confirm launch  "
	exit 0;
    elif [ "${ARGI//[^0-9]/}" = "$ARGI" -a "$TIME_WARP" = 1 ]; then 
        TIME_WARP=$ARGI
    elif [ "${ARGI}" = "--verbose" -o "${ARGI}" = "-v" ]; then
        VERBOSE=$ARGI
    else 
        echo "$ME Bad arg:" $ARGI " Exiting with code: 1"
        exit 1
    fi
done

#------------------------------------------------------------
#  Part 4: Set starting parameters (Not used in this mission)
#------------------------------------------------------------

#----------------------------------------------------------
#  Part 5: Confirm if in Verbose Mode
#----------------------------------------------------------
if [ "${VERBOSE}" != "" ]; then
    echo "=================================="
    echo "  launch.sh SUMMARY               "
    echo "=================================="
    echo "$ME                               "
    echo "CMD_ARGS =      [${CMD_ARGS}]     "
    echo "TIME_WARP =     [${TIME_WARP}]    "
    echo "----------------------------------"
    echo -n "Hit any key to continue launch "
    read ANSWER
fi

ARGS="--auto $TIME_WARP $VERBOSE"

#------------------------------------------------------------
#  Part 6: Launch the Vehicle(s)
#------------------------------------------------------------
VARGS="$ARGS "

echo  "Launching vehicle: alpha"
./launch_vehicle.sh $VARGS --vname=alpha

echo  "Launching vehicle: alpha"
./launch_vehicle.sh $VARGS --vname=bravo

#------------------------------------------------------------
#  Part 7: Launch the Shoreside
#------------------------------------------------------------
SARGS="$VARGS "
vecho "Launching shoreside: $SARGS"

./launch_shoreside.sh $SARGS

#----------------------------------------------------------
#  Part 8: Post Launch: Launch uMAC
#----------------------------------------------------------
uMAC -t shoreside.moos
kill -- -$$
exit 0
