#!/bin/bash -e
#----------------------------------------------------------
#   Script: GenlaunchShoreside.sh
#   Author: M.Benjamin
#   LastEd: Oct 2024
#------------------------------------------------------------
#  Part 1: Set convenience functions for producing terminal
#          debugging output, and catching SIGINT (ctrl-c).
#------------------------------------------------------------
vecho() { if [ "$VERBOSE" != "" ]; then echo "$ME: $1"; fi }

#---------------------------------------------------------- 
#  Part 2: Set global variable default values
#----------------------------------------------------------
ME=`basename "$0"`
CMD_ARGS=""
VERBOSE="no"
AUTHOR="Marvin T. Moose"
DATE=`date "+%b %d %Y"`
OUTPUT="launch_shoreside_new.sh"

#----------------------------------------------------------
#  Part 3: Check for and handle command-line arguments
#----------------------------------------------------------
for ARGI; do
    CMD_ARGS+="${ARGI} "
    if [ "${ARGI}" = "--help" -o "${ARGI}" = "-h" ]; then
	echo "$ME [OPTIONS] [time_warp]                      " 
	echo "                                               "
	echo "Options:                                       "
	echo "  --help, -h         Show this help message    " 
	echo "  --verbose, -v      Verbose, confirm launch   "
	echo "  --output=<filenam> Direct output to filename "
	echo "  --replace, -r      Same: --output=launch_shoreside.sh "
	exit 0
    elif [ "${ARGI}" = "--verbose" -o "${ARGI}" = "-v" ]; then
        VERBOSE=$ARGI 
    elif [ "${ARGI}" = "--replace" -o "${ARGI}" = "-r" ]; then
        OUTPUT="launch_shoreside.sh"
    elif [ "${ARGI:0:9}" = "--output=" ]; then
        OUTPUT="${ARGI#--output=*}"
    else 
	echo "$ME: Bad Arg: $ARGI. Exit Code 1."
        exit 1
    fi
done


cat > $OUTPUT <<EOF
#!/bin/bash 
#------------------------------------------------------------ 
#   Script: launch_shoreside.sh    
#   Author: $AUTHOR
#   LastEd: $DATE
#------------------------------------------------------------
#  Part 1: Set convenience functions for producing terminal
#          debugging output, and catching SIGINT (ctrl-c).
#------------------------------------------------------------
vecho() { if [ "\$VERBOSE" != "" ]; then echo "\$ME: \$1"; fi }
on_exit() { echo; echo "\$ME: Halting all apps"; kill -- -\$\$; }
trap on_exit SIGINT
trap '' TERM

#------------------------------------------------------------ 
#  Part 2: Set global variable default values
#------------------------------------------------------------ 
ME=\`basename "\$0"\`
TIME_WARP=1
VERBOSE=""
JUST_MAKE=""
AUTO_LAUNCHED="no"
LAUNCH_GUI="yes"
VAMT="1"
PATCH=""

#------------------------------------------------------------ 
#  Part 3: Check for and handle command-line arguments
#------------------------------------------------------------ 
for ARGI; do
    CMD_ARGS+="\${ARGI} "
    if [ "\${ARGI}" = "--help" -o "\${ARGI}" = "-h" ]; then
	echo "\$ME: [OPTIONS] [patchSTR.org] [time_warp]      " 
	echo "                                               "
	echo "Options:                                       "
	echo "  --help, -h         Show this help message    " 
	echo "  --verbose, -v      Verbose, confirm launch   "
	echo "  --just_make, -j    Only create targ files    " 
        echo "  --auto, -a         Script launch, no uMAC    "
        echo "  --nogui, -n        Headless mode             "
        echo "  --amt=N            Num vehicles expected     "
	exit 0
    elif [ "\${ARGI//[^0-9]/}" = "\$ARGI" -a "\$TIME_WARP" = 1 ]; then 
        TIME_WARP=\$ARGI
    elif [ "\${ARGI}" = "--verbose" -o "\${ARGI}" = "-v" ]; then
	VERBOSE=\$ARGI
    elif [ "\${ARGI}" = "--just_make" -o "\${ARGI}" = "-j" ]; then
	JUST_MAKE="yes"
    elif [ "\${ARGI}" = "--auto" -o "\${ARGI}" = "-a" ]; then
        AUTO_LAUNCHED="yes"
    elif [ "\${ARGI}" = "--nogui" -o "\${ARGI}" = "-n" ]; then
        LAUNCH_GUI="no"
    elif [ "\${ARGI:0:6}" = "--amt=" ]; then
        VAMT="\${ARGI#--amt=*}"
    elif [[ "\${ARGI}" == patch*".org" ]]; then
	PATCH=\$ARGI

    else
        echo "\$ME: Bad Arg:[\$ARGI]. Exit Code 1."
	exit 1
    fi
done

#------------------------------------------------------------ 
#  Part 4: If not auto_launched (likely running in the field),
#          and the IP_ADDR has not been explicitly set, try 
#          to get it using the ipaddrs.sh script. 
#------------------------------------------------------------ 
if [ "\${AUTO_LAUNCHED}" = "no" -a "\${IP_ADDR}" = "localhost" ]; then
    MAYBE_IP_ADDR=\`ipaddrs.sh --blunt\`
    if [ \$? = 0 ]; then
	IP_ADDR=\$MAYBE_IP_ADDR
    fi
fi

#------------------------------------------------------------ 
#  Part 5: If verbose, show vars and confirm before launching
#------------------------------------------------------------ 
if [ "\${VERBOSE}" != "" ]; then 
    echo "=================================="
    echo "  launch_shoreside.sh SUMMARY     "
    echo "=================================="
    echo "\$ME                               "
    echo "CMD_ARGS =      [\${CMD_ARGS}]     "
    echo "TIME_WARP =     [\${TIME_WARP}]    "
    echo "JUST_MAKE =     [\${JUST_MAKE}]    "
    echo "AUTO_LAUNCHED = [\${AUTO_LAUNCHED}]"
    echo "----------------------------------"
    echo "LAUNCH_GUI =    [\${LAUNCH_GUI}]   "
    echo "VAMT =          [\${VAMT}]         "
    echo "----------------------------------"
    echo -n "Hit any key to continue launch "
    read ANSWER
fi

#------------------------------------------------------------ 
#  Part 6: Create the shoreside mission file
#------------------------------------------------------------ 
# First application of patch file before targ files created 
gopatch.sh \$PATCH

NSFLAGS="--strict --force WARP=\$TIME_WARP VAMT=\$VAMT"
if [ "\${AUTO_LAUNCHED}" = "no" ]; then
    NSFLAGS="--interactive --force"
fi

nsplug meta_shoreside.moos targ_shoreside.moos \$NSFLAGS \\
       LAUNCH_GUI=\$LAUNCH_GUI

# Second application of patch file after targ files created 
gopatch.sh --targ \$PATCH

if [ "\${JUST_MAKE}" = "yes" ]; then
    echo "\$ME: Targ files made; exiting without launch."
    exit 0
fi

#------------------------------------------------------------ 
#  Part 7: Launch the shoreside MOOS community
#------------------------------------------------------------ 
echo "Launching Shoreside MOOS Community. WARP="\$TIME_WARP
pAntler targ_shoreside.moos >& /dev/null &
echo "Done Launching Shoreside Community"

#------------------------------------------------------------ 
#  Part 8: If launched from script, we're done, exit now
#------------------------------------------------------------ 
if [ "\${AUTO_LAUNCHED}" = "yes" ]; then
    exit 0
fi

#------------------------------------------------------------ 
# Part 9: Launch uMAC until the mission is quit
#------------------------------------------------------------ 
uMAC targ_shoreside.moos
trap "" SIGINT
kill -- -\$\$
exit 0

EOF

chmod ugo+x $OUTPUT
echo "$OUTPUT generated"
