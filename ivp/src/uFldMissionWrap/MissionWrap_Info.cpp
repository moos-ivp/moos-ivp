/****************************************************************/
/*   NAME: Mike Benjamin                                        */
/*   ORGN: MIT, Cambridge MA                                    */
/*   FILE: MissionWrap_Info.cpp                                 */
/*   DATE: November 12th, 2026                                  */
/****************************************************************/

#include <cstdlib>
#include <iostream>
#include "MissionWrap_Info.h"
#include "ColorParse.h"
#include "ReleaseInfo.h"

using namespace std;

//----------------------------------------------------------------
// Procedure: showSynopsis

void showSynopsis()
{
  blk("SYNOPSIS:                                                       ");
  blk("------------------------------------                            ");
  blk("  The uFldMissionWrap app typically runs on the shoreside, and  ");
  blk("  waits until N MISSION_WRAP messages have been received by N   ");
  blk("  vehicles. N is set with the required_nodes parameter. After   ");
  blk("  all MISSION_WRAP messages have been received, it will write   ");
  blk("  user configured results to a file, and user configure flags   ");
  blk("  to the MOOSDB. Typically one flag is an end-of-mission flag   ");
  blk("  such as MISION_EVALUATED=true, which may be just the thing    ");
  blk("  to trigger a mission supervisor app to bring down the mission.");
}

//----------------------------------------------------------------
// Procedure: showHelpAndExit

void showHelpAndExit()
{
  blk("                                                                ");
  blu("=============================================================== ");
  blu("Usage: uFldMissionWrap file.moos [OPTIONS]                      ");
  blu("=============================================================== ");
  blk("                                                                ");
  showSynopsis();
  blk("                                                                ");
  blk("Options:                                                        ");
  mag("  --alias","=<ProcessName>                                      ");
  blk("      Launch uFldMissionWrap with the given process name        ");
  blk("      rather than uFldMissionWrap.                              ");
  mag("  --example, -e                                                 ");
  blk("      Display example MOOS configuration block.                 ");
  mag("  --help, -h                                                    ");
  blk("      Display this help message.                                ");
  mag("  --interface, -i                                               ");
  blk("      Display MOOS publications and subscriptions.              ");
  mag("  --version,-v                                                  ");
  blk("      Display the release version of uFldMissionWrap.           ");
  blk("                                                                ");
  blk("Note: If argv[2] does not otherwise match a known option,       ");
  blk("      then it will be interpreted as a run alias. This is       ");
  blk("      to support pAntler launching conventions.                 ");
  blk("                                                                ");
  exit(0);
}

//----------------------------------------------------------------
// Procedure: showExampleConfigAndExit

void showExampleConfigAndExit()
{
  blu("=============================================================== ");
  blu("uFldMissionWrap Example MOOS Configuration                      ");
  blu("=============================================================== ");
  blk("                                                                ");
  blk("ProcessConfig = uFldMissionWrap                                 ");
  blk("{                                                               ");
  blk("  AppTick   = 4                                                 ");
  blk("  CommsTick = 4                                                 ");
  blk("                                                                ");
  blk("  report_file = results.txt                                     ");
  blk("  required_nodes = $(VAMT)                                      ");
  blk("                                                                ");
  blk("  flag = MISSION_EVALUATED = true                               ");
  blk("  flag = MISSION_PASS_ALL  = $[ALL_PASS]                        ");
  blk("  flag = MISSION_PASS_PCT  = $[PCT_PASS]                        ");
  blk("  flag = MISSION_AVG_SCORE = $[AVG_SCORE]                       ");
  blk("  flag = MISSION_MIN_SCORE = $[MIN_SCORE]                       ");
  blk("  flag = MISSION_MAX_SCORE = $[MAX_SCORE]                       ");
  blk("                                                                ");
  blk("  prereport_column = date=$[DATE]                               ");
  blk("  report_column = mhash=$[MHASH]                                ");
  blk("  report_column = all_pass=$[ALL_PASS]                          ");
  blk("  report_column = pct_pass=$[PCT_PASS]                          ");
  blk("}                                                               ");
  blk("                                                                ");
  exit(0);
}


//----------------------------------------------------------------
// Procedure: showInterfaceAndExit

void showInterfaceAndExit()
{
  blk("                                                                ");
  blu("=============================================================== ");
  blu("uFldMissionWrap INTERFACE                                       ");
  blu("=============================================================== ");
  blk("                                                                ");
  showSynopsis();
  blk("                                                                ");
  blk("SUBSCRIPTIONS:                                                  ");
  blk("------------------------------------                            ");
  blk("  MISSION_WRAP = vname=ben,pass=true,score=83                   ");
  blk("  MISSION_HASH = mhash=261222-1636V-BASS-GLEE,utc=1797975404.81 ");
  blk("                                                                ");
  blk("PUBLICATIONS:                                                   ");
  blk("------------------------------------                            ");
  blk("  MISSION_COMPLETE  = true                                      ");
  blk("  MISSION_PASS_ALL  = false                                     ");
  blk("  MISSION_PASS_PCT  = 0.841                                     ");
  blk("  MISSION_SCORE_AVG = 25.22                                     ");
  blk("  MISSION_SCORE_MIN = 11.245                                    ");
  blk("  MISSION_SCORE_MAX = 41.82                                     ");
  blk("                                                                ");
  exit(0);
}

//----------------------------------------------------------------
// Procedure: showReleaseInfoAndExit

void showReleaseInfoAndExit()
{
  showReleaseInfo("uFldMissionWrap", "gpl");
  exit(0);
}

