#!/bin/bash 
#------------------------------------------------------------
#   Script: testall.sh
#   Author: M.Benjamin
#   LastEd: Dec 2026
#------------------------------------------------------------
#  Part 1: Convenience function: 
#          vecho(): Conditionally echo if in verbose mode
#------------------------------------------------------------
ME=`basename "$0"`
VERBOSE="yes"
TMPTARG="tmp_targ"
vecho() { if [ "$VERBOSE" != "" ]; then echo "$ME: $1"; fi }

#------------------------------------------------------------
#  Part 2: Define all tests to run (want this at top of file)
#------------------------------------------------------------
tests=()
tests+=("moos stem1.moos patch1.moos targ1.moos")
tests+=("moos stem1.moos patch2.moos targ2.moos")
tests+=("moos stem1.moos patch3.moos targ3.moos")
tests+=("bhv  stem1.bhv  patch1.bhv  targ1.bhv ")
tests+=("bhv  stem1.bhv  patch1.bhv  targ2.bhv abe")

#------------------------------------------------------------
#  Part 3: Define a function for Running a particular test
#------------------------------------------------------------

patch_test() {
  local ptype="$1"
  local stem="$2"
  local patch="$3"
  local targ="$4"
  local vkey="$5"
  
  # Sanity check all three args given and files found.
  if [ ! -f $stem ]; then
      vecho "Stem file not found: $stem"; return 1
  elif [ ! -f $patch ]; then
      vecho "Patch file not found: $patch"; return 1
  elif [ ! -f $targ ]; then
      vecho "Targ file not found: $targ"; return 1
  elif [ "$ptype" != "moos" -a "$ptype" != "bhv" ]; then
      vecho "Bad Patch Type:[$ptype] for Stem:$stem"; return 1
  fi

  # Always rm tmp targ file in case residual one exists.
    rm -f $TMPTARG

  # Run nspatch and the return value should be 0
  if [ $ptype = "moos" ]; then
      nspatch -ms=$stem -mp=$patch -mt=$TMPTARG
  else
      nspatch -bs=$stem -bp=$patch -bt=$TMPTARG --vkey=$vkey
  fi      
  if [ $? != 0 ]; then
      vecho "Failed for Stem:$stem"; return 1
  fi

  # Check that the targ was created
  if [ ! -f "tmp_targ" ]; then
      vecho "Failed for Stem:$stem"; return 1
  fi

  diff $targ $TMPTARG
  if [ $? != 0 ]; then
      vecho "Fail Diff Test for Stem:$stem"; return 1
  fi
  return 0
}

#------------------------------------------------------------
#  Part 4: Run all the tests
#------------------------------------------------------------
allpass=""
for test in "${tests[@]}"; do
    ptype=$(printf '%s\n' "$test" | awk '{print $1}')
    stem=$(printf '%s\n' "$test"  | awk '{print $2}')
    patch=$(printf '%s\n' "$test" | awk '{print $3}')
    targ=$(printf '%s\n' "$test"  | awk '{print $4}')
    vkey=$(printf '%s\n' "$test"  | awk '{print $5}')

    patch_test $ptype $stem $patch $targ $vkey
    if [ $? = 0 ]; then
	echo "PASS: $test"
    else
       echo "FAIL: $test"
       allpass="no"
    fi
done

# Always rm tmp targ file to keep the folder clean
rm -f $TMPTARG

if [ "${allpass}" != "" ]; then
    exit 1
fi

exit 0
