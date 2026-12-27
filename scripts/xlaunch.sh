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
trap 'pkill -g 0 -x pAntler' SIGTERM

#  Part 1: Declare global var defaults
ME=`basename "$0"`
CMD_ARGS=""
VERBOSE=""
JUST_MAKE=""
MAX_TIME="300"
LAUNCH_FLOW_DOWN_ARGS="-x "
POST_PROC_FLOW_DOWN_ARGS=""
POST_PROC=""

#  Part 2: Check for and handle command-line arguments
for ARGI; do
    CMD_ARGS+=" ${ARGI}"
    if [ "${ARGI}" = "--help" -o "${ARGI}" = "-h" ]; then
	echo "xlaunch.sh [OPTIONS]                                   "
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
	echo "  --just_make, -j    Only create targ files            "
	echo "  --verbose, -v      Verbose output                    " 
	echo "  --max_time=<secs>  Max time passed to uMayFinish     "
	echo "  --pp               Invoke post_process.sh if exists  "
	echo "                                                       " 
	echo "Option Examples for post_process.sh:                   " 
	echo "  --pp_zbatch=<name> Name of ZBatch                    "
	echo "  --pp_archive       Archive the results               "
	echo "                                                       " 
	echo "Option Examples for launch.sh:                         " 
	echo "  12                 Run with time warp 12             "
	echo "  --just_make, -j    Only create targ files            "
	echo "  --max_time=<secs>  Max time passed to uMayFinish     "
	echo "  --nogui, -n        Do not launch with a GUI          "
	exit 0;
    elif [ "${ARGI}" = "--verbose" -o "${ARGI}" = "-v" ]; then
        VERBOSE=$ARGI
    elif [ "${ARGI}" = "--just_make" -o "${ARGI}" = "-j" ]; then
	JUST_MAKE=$ARGI
    elif [ "${ARGI:0:11}" = "--max_time=" ]; then
        MAX_TIME="${ARGI#--max_time=*}"
    elif [ "${ARGI}" = "--pp" ]; then
        POST_PROC="yes"
    elif [ "${ARGI:0:6}" = "--pp_=" ]; then
        POST_PROC_FLOW_DOWN_ARGS+="${ARGI} "
    else 
	LAUNCH_FLOW_DOWN_ARGS+="${ARGI} "
    fi
done

vecho "XLaunchArgs:$CMD_ARGS"

# Part 3: Launch mission
./launch.sh $LAUNCH_FLOW_DOWN_ARGS $JUST_MAKE
if [ $? != 0 ]; then
    echo "Error launching the mission. Exiting"
    exit 1
fi

if [ "${JUST_MAKE}" != "" ]; then
    echo "Launch with JUST_MAKE completed. Exiting."
    exit 0
fi

# Part 4: Monitor mission for completion
uMayFinish --max_time=${MAX_TIME} targ_shoreside.moos

# Part 5: Bring down the launched mission. The tricky part!
# Note 1: Ensure we do not bring doesn the parent process since
#         this script is likely invoked in a zlaunch wrapper.
# Note 2: Only bring down MOOS communities related to this launch
#         Some users like to launch multiple sims on the same
#         computer. They still have to ensure non-interfering
#         MOOSDB and pShare ports, but this pkill should
#         otherwise leave them untouched.
# Note:   pkill -x pAntler finds all PIDS of pAntler processes.
#         Using -g 0 filters in only PIDS of process group of
#         pgrep # which is the same as this script. 
pkill -g 0 -x pAntler

# Part 6: sleep 2 secs to let mission processes come down.
sleep 2

# Part 7:  If results file does not end in newline, add one
# Context: If pMissionEval never posts result due to mission
#          timeout, it may post partial line with no newline
if [[ -n $(tail -c 1 "results.txt") ]]; then
    echo "" >> results.txt
fi

# Part 8: If post_proc enabled, post_process.sh exists, invoke
if [ "${POST_PROC}" != "" ]; then
    if [ -f "post_process.sh" ]; then
	vecho "Executing post_process.sh..."
	./post_process.sh $POST_PROC_FLOW_DOWN_ARGS
	vecho "DONE Executing post_process.sh."
    else
	vecho "WARNING: post_process.sh not found."
    fi
    
fi
exit 0
