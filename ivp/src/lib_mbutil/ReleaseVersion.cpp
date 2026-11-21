// Keep changing build metadata out of the static mbutil archive so applications
// can report the current version without being relinked after every commit.
#include "ReleaseInfo.h"
#include "IVPVersion.h"

std::string getReleaseVersion()
{
  return IVP_VERSION;
}

std::string getReleasePackager()
{
  return IVP_PACKAGER;
}
