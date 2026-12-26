#!/bin/bash 
#----------------------------------------------------------
#  Script: xlaunch.sh
#  Author: Michael Benjamin
#  LastEd: November 2024
#  LastEd: December 2026
#----------------------------------------------------------
#  Part 1: Set convenience functions for producing terminal
#          debugging output, and catching SIGINT (ctrl-c).
#----------------------------------------------------------
vecho() { if [ "$VERBOSE" != "" ]; then echo "$ME: $1"; fi }
# Catch SIGTERM so we dont come down with our own kill below
trap "echo xlaunch.sh has received sigterm" SIGTERM

#  Part 1: Declare global var defaults
ME=`basename "$0"`
CMD_ARGS=""
VERBOSE=""
MAX_TIME="300"
LAUNCH_FLOW_DOWN_ARGS="-x "
POST_PROC_FLOW_DOWN_ARGS=""

#  Part 2: Check for and handle command-line arguments
for ARGI; do
    CMD_ARGS+=" ${ARGI}"
    if [ "${ARGI}" = "--help" -o "${ARGI}" = "-h" ]; then
	echo "xlaunch.sh [OPTIONS] [time_warp]     "
	echo "Synopsis:                                              " 
	echo "  Launch a mission, auto-started with pAutoPoke, run   "
	echo "  uMayFinish, wait for exit, bring the mission down.   " 
	echo "                                                       " 
	echo "  Any option starting with --pp_ is passed to the      " 
	echo "  post_process.sh script. (POST_PROC_FLOW_DOWN_ARGS)   " 
	echo "                                                       " 
	echo "  All others option will be passed to the launch.sh    " 
	echo "  script. (LAUNCH_FLOW_DOWN_ARGS)                      " 
	echo "                                                       " 
	echo "Options:                                               " 
	echo "  --help, -h         Show this help message            " 
	echo "  --verbose, -v      Verbose output                    " 
	echo "  --max_time=<secs>  Max time passed to uMayFinish     "
	echo "                                                       " 
	echo "Option Examples for post_process.sh:                   " 
	echo "  --pp_zbatch=<name> Name of ZBatch                    "
	echo "  --pp_archive       Archive the results               "
	echo "                                                       " 
	echo "Option Examples for post_process.sh:                   " 
	echo "  --just_make, -j    Only create targ files            "
	echo "  --max_time=<secs>  Max time passed to uMayFinish     "
	echo "  --nogui, -n        Do not launch with a GUI          "
	exit 0;
    elif [ "${ARGI}" = "--verbose" -o "${ARGI}" = "-v" ]; then
        VERBOSE=$ARGI
    elif [ "${ARGI//[^0-9]/}" = "$ARGI" -a "$TIME_WARP" = 1 ]; then 
	LAUNCH_FLOW_DOWN_ARGS+="${ARGI} "
    elif [ "${ARGI:0:11}" = "--max_time=" ]; then
        MAX_TIME="${ARGI#--max_time=*}"
    elif [ "${ARGI:0:5}" = "--pp_=" ]; then
        POST_PROC_FLOW_DOWN_ARGS+="${ARGI} "
    else 
	LAUNCH_FLOW_DOWN_ARGS+="${ARGI} "
    fi
done

vecho "XLaunchArgs:$CMD_ARGS"

# Part 3: Launch mission
./launch.sh $LAUNCH_FLOW_DOWN_ARGS $JUST_MAKE
if [ "${JUST_MAKE}" != "" ]; then
    echo "Launch with JUST_MAKE completed. Exiting."
    exit 0
fi

# Part 4: Monitor mission for completion
uMayFinish --max_time=${MAX_TIME} targ_shoreside.moos
# Part 5: Bring down the launched mission
pkill -INT -P $$
# Part 6: sleep 2 secs to let mission processes come down.
sleep 2

# Part 7:  If results file does not end in newline, add one
# Context: If pMissionEval never posts result due to mission
#          timeout, it may post partial line with no newline
if [ ! -z "$(tail -c 1 <"results.txt")" ]; then
    echo "" >> results.txt
fi

# Part 8: If post_process.sh exists, execute it
if [ -f "post_process.sh" ]; then
    vecho "Executing post_process.sh..."
    ./post_process.sh $POST_PROC_FLOW_DOWN_ARGS
    vecho "DONE Executing post_process.sh."
fi

