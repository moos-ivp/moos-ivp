#!/bin/bash -e
#----------------------------------------------------------
#   Script: Genlaunch.sh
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
VERBOSE=""
MISSION="generic_mission"
AUTHOR="Marvin T. Moose"
DATE=`date "+%b %d %Y"`
OUTPUT="launch_new.sh"
MTASC="no"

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
	echo "  --replace, -r      Same: --output=launch.sh  "
	exit 0
    elif [ "${ARGI}" = "--verbose" -o "${ARGI}" = "-v" ]; then
        VERBOSE=$ARGI 
    elif [ "${ARGI}" = "--replace" -o "${ARGI}" = "-r" ]; then
        OUTPUT="launch.sh"
    elif [ "${ARGI}" = "--mtasc" -o "${ARGI}" = "-m" ]; then
        MTASC="yes" 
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
#   Script: launch.sh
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
VAMT="1"
MAX_VAMT="20"

# Monte
XLAUNCHED="no"
NOGUI=""

# PATCH
PATCH=""

EOF


if [ "${MTASC}" = "yes" ]; then
cat >> $OUTPUT <<EOF
# MTASC
SHORE_IP="localhost"
MTASC_USE="no"
MTASC_SUBNET="192.168.7"
MTASC_USE_CACHE=""
MTASC_MISSION="ufld_encircle"

EOF
fi

cat >> $OUTPUT <<EOF
# Custom

#------------------------------------------------------------
#  Part 3: Check for and handle command-line arguments
#------------------------------------------------------------
for ARGI; do
    CMD_ARGS+=" \${ARGI}"
    if [ "\${ARGI}" = "--help" -o "\${ARGI}" = "-h" ]; then
	echo "\$ME [OPTIONS] [patchSTR.org] [time_warp]      "
	echo "                                               "
	echo "Options:                                       "
	echo "  --help, -h         Show this help message    " 
	echo "  --verbose, -v      Verbose, confirm launch   "
	echo "  --just_make, -j    Only create targ files    " 
	echo "  --amt=N            Num vehicles to launch    "
	echo "                                               "
	echo "Options (monte):                               "
	echo "  --xlaunched, -x    Launched by xlaunch       "
	echo "  --nogui, -ng       Headless launch, no gui   "
	echo "                                               "
EOF

if [ "${MTASC}" = "yes" ]; then
cat >> $OUTPUT <<EOF
	echo "Options (MTASC):                               "
	echo "  --mtasc, -m        Launch over MTASC cluster " 
	echo "  --shore=<ipaddr>   Declare Shore IP addr     " 
	echo "  --cache, -c        Use ~/.pablos_ipfs cache  " 
	echo "                                               "
EOF
fi

cat >> $OUTPUT <<EOF
	echo "Options (custom):                              "
	exit 0
    elif [ "\${ARGI//[^0-9]/}" = "\$ARGI" -a "\$TIME_WARP" = 1 ]; then 
        TIME_WARP=\$ARGI
    elif [ "\${ARGI}" = "--verbose" -o "\${ARGI}" = "-v" ]; then
	VERBOSE=\$ARGI
    elif [ "\${ARGI}" = "--just_make" -o "\${ARGI}" = "-j" ]; then
	JUST_MAKE=\$ARGI
    elif [ "\${ARGI:0:6}" = "--amt=" ]; then
        VAMT="\${ARGI#--amt=*}"
	if [ \$VAMT -lt 1 -o \$VAMT -gt \$MAX_VAMT ]; then
	    echo "\$ME: Veh amt range: [1, \$MAX_VAMT]. Exit Code 2."
	    exit 2
	fi
    elif [ "\${ARGI}" = "--xlaunched" -o "\${ARGI}" = "-x" ]; then
	XLAUNCHED="yes"
    elif [ "\${ARGI}" = "--nogui" -o "\${ARGI}" = "-ng" ]; then
	NOGUI="--nogui"

    elif [[ "\${ARGI}" == patch*".org" ]]; then
	PATCH=\$ARGI

EOF

if [ "${MTASC}" = "yes" ]; then
cat >> $OUTPUT <<EOF
    elif [ "\${ARGI}" = "--mtasc" -o "\${ARGI}" = "-m" ]; then
	MTASC="yes"
    elif [ "\${ARGI:0:8}" = "--shore=" ]; then
        SHORE_IP="\${ARGI#--shore=*}"
    elif [ "\${ARGI}" = "--cache" -o "\${ARGI}" = "-c" ]; then
        USE_CACHE="--cache"

EOF
fi

cat >> $OUTPUT <<EOF
    else
        echo "\$ME: Bad arg:" \$ARGI "Exit Code 1."
        exit 1
    fi
done

# If patch provided, check it exists, check gopatch.sh exists.
if [ "\${PATCH}" != "" ]; then 
    if [ ! -f "\${PATCH}" ]; then
	echo "File \$PATCH not found."
	exit 3
    elif [ ! command -v gopatch.sh "\$VERBOSE" >/dev/null 2>&1 ]; then
	echo "gopatch.sh not found. Check moos-ivp/scripts."
	exit 4
    fi
fi

#------------------------------------------------------------
#  Part 4: Set starting parameters (start pos, vnames etc)
#------------------------------------------------------------
INIT_VARS=" --amt=\$VAMT \$VERBOSE "
./init_field.sh \$INIT_VARS

# First of two applications of gopatch.sh. Applied to meta_ files
# and init_ files. No patch file is ok. Exit if it fails.
gopatch.sh \$VERBOSE \$PATCH >& /dev/null || exit 5

VEHPOS=(\`cat vp_startpos.txt\`)
VNAMES=(\`cat vp_names.txt\`)
VCOLOR=(\`cat vp_colors.txt\`)

EOF

#******************** BEGIN MTASC MODE ***********************
if [ "${MTASC}" = "yes" ]; then
cat >> $OUTPUT <<EOF
#-------------------------------------------------------------
#  Part 4B: In MTASC mode, the shore IP address must be: 
#          (1) a non-localhost IP address. 
#          (2) a currently active IP interface for this machine
#          (3) an IP address on the local MTASC network
#-------------------------------------------------------------
if [ "\$MTASC" = "yes" ]; then
    vecho "Verifying Shoreside IP Address for MTASC mode"

    ADDR=""
    if [ "\$SHORE_IP" = "localhost" ]; then
        ADDR=\`ipmatch.sh --match=\$MTASC_SUBNET\`
    else
	ADDR=\`ipmatch.sh --match=\$SHORE_IP\`
    fi
    
    if [ "\$ADDR" != "" ]; then
	SHORE_IP="\$ADDR"
    else
	echo "Provide active Shore IP addr on MTASC network. Exit Code 4."
	exit 4
    fi
    verify_ssh_key.sh --pablo
fi

EOF
fi
#******************** BEGIN MTASC MODE ***********************

cat >> $OUTPUT <<EOF
#------------------------------------------------------------
#  Part 5: Confirm if in Verbose Mode
#------------------------------------------------------------
if [ "\${VERBOSE}" != "" ]; then
    echo "============================================"
    echo "  launch.sh SUMMARY             (ALL)       "
    echo "============================================"
    echo "CMD_ARGS =      [\${CMD_ARGS}]               "
    echo "TIME_WARP =     [\${TIME_WARP}]              "
    echo "JUST_MAKE =     [\${JUST_MAKE}]              "
    echo "VAMT =          [\${VAMT}]                   "
    echo "MAX_VAMT =      [\${MAX_VAMT}]               "
    echo "--------------------------------(VProps)----"
    echo "VNAMES =        [\${VNAMES[*]}]              "
    echo "VCOLOR =        [\${VCOLOR[*]}]              "
    echo "VEHPOS =        [\${VEHPOS[*]}]              "
    echo "--------------------------------(Monte)-----"
    echo "XLAUNCHED =     [\${XLAUNCHED}]              "
    echo "NOGUI =         [\${NOGUI}]                  "
    echo "--------------------------------(Patch)-----"
    echo "PATCH =         [\${PATCH}]                  "
    echo "--------------------------------(Custom)----"
    echo -n "Hit any key to continue launch           "
    read ANSWER
fi

ARGS="--auto \$TIME_WARP \$VERBOSE \$JUST_MAKE \$PATCH"

#------------------------------------------------------------
#  Part 6: Launch the Vehicle(s)
#------------------------------------------------------------
VARGS="\$ARGS --sim "
for IX in \`seq 1 \$VAMT\`;
do
    IXX=\$((\$IX - 1))
    IVARGS="\$VARGS --mport=900\${IX}  --pshare=920\${IX} "
    IVARGS+=" --start_pos=\${VEHPOS[\$IXX]} "
    IVARGS+=" --vname=\${VNAMES[\$IXX]} "
    IVARGS+=" --color=\${VCOLOR[\$IXX]} "
    echo  "Launching vehicle: \${VNAMES[\$IXX]} "
    vecho "  Launch args: \$IVARGS"

    ./launch_vehicle.sh \$IVARGS && sleep 0.25
done
EOF

if [ "${MTASC}" = "yes" ]; then
cat >> $OUTPUT <<EOF
    if [ "\${MTASC}" = "yes" ]; then
	SSH_OPTIONS="-o StrictHostKeyChecking=no -o LogLevel=QUIET "
	SSH_OPTIONS+="-o ConnectTimeout=1 -o ConnectionAttempts=1 "
	SSH_OPTIONS+="-o BatchMode=yes "

	if [ ! -f "\$HOME/.pablo_names" ]; then
	    echo "\$ME: Could not find ~/.pablo_names. Exit Code 3."
	    exit 3
	fi
	
	PNAME=\${PABLOS[\$ARRAY_INDEX]}
	IP=\`find_pablo_ip_by_name.sh \$USE_CACHE \$PNAME | tr -d '\r' \`
	
	vecho "pablo[\$PNAME] IP is: \$IP"
	VARGS+=" \$CLOCK " #custom
	IVARGS+=" \$LOG_CLEAN" # only sent to vehicles in mtasc mode
	IVARGS+=" --mission=\$MISSION --shore=\$SHORE_IP "
	CMD="ssh student2680@\$IP \$SSH_OPTIONS mlaunch.sh \$IVARGS &"
	eval \$CMD
        sleep 0.5
    fi
EOF
fi

cat >> $OUTPUT <<EOF

#------------------------------------------------------------
#  Part 7: Launch the Shoreside
#------------------------------------------------------------
SARGS="\$ARGS \$NOGUI "
vecho "Launching shoreside: \$SARGS"
./launch_shoreside.sh \$SARGS 

if [ "\${JUST_MAKE}" != "" ]; then
    echo "\$ME: Targ files made; exiting without launch."
    exit 0
fi

#------------------------------------------------------------
#  Part 8: Post Launch: Launch uMAC, unless xlaunched
#------------------------------------------------------------
if [ "\${XLAUNCHED}" != "yes" ]; then
    uMAC --paused targ_shoreside.moos
    trap "" SIGINT
    echo; echo "\$ME: Halting all apps"
    kill -- -\$\$
fi

exit 0
EOF

chmod ugo+x $OUTPUT
echo "$OUTPUT generated"
