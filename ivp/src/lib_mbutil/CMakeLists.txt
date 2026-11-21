#--------------------------------------------------------
# The CMakeLists.txt for:                      lib_mbutil
# Author(s):                                Mike Benjamin
#--------------------------------------------------------

SET(SRC
  ColorParse.cpp
  ColorPack.cpp
  FColorMap.cpp
  FileBuffer.cpp
  MBTimer.cpp
  MBUtils.cpp
  VQuals.cpp
  JsonUtils.cpp
  HashUtils.cpp
  MacroUtils.cpp
  TermUtils.cpp
  StringTree.cpp
  StringNode.cpp
  VarDataPair.cpp
  VarDataPairUtils.cpp
  AckMessage.cpp
  NodeMessage.cpp
  NodeMessageUtils.cpp
  Odometer.cpp
  Figlog.cpp
  TStamp.cpp
  ReleaseInfo.cpp
  MailFlagSet.cpp
  LatLonFormatUtils.cpp
  OpenURL.cpp
  BundleOut.cpp
  ProcessUtils.cpp
  )

SET(HEADERS
  ColorPack.h
  ColorParse.h
  FColorMap.h
  FileBuffer.h
  MBTimer.h
  MBUtils.h
  VQuals.h
  JsonUtils.h
  HashUtils.h
  MacroUtils.h
  StringNode.h
  StringTree.h
  TermUtils.h
  VarDataPair.h
  VarDataPairUtils.h
  NodeMessage.h
  NodeMessageUtils.h
  Odometer.h
  TStamp.h
  ReleaseInfo.h
  ScopeEntry.h
  MailFlagSet.h
  LatLonFormatUtils.h
  OpenURL.h
  BundleOut.h
  ProcessUtils.h
)

# Build Library
IVP_ADD_LIBRARY(ivp_release SHARED ReleaseVersion.cpp)
ADD_DEPENDENCIES(ivp_release ivp_version)
TARGET_INCLUDE_DIRECTORIES(ivp_release PRIVATE "${IVP_BINARY_DIR}/generated")
SET_TARGET_PROPERTIES(ivp_release PROPERTIES
  WINDOWS_EXPORT_ALL_SYMBOLS ON
  RUNTIME_OUTPUT_DIRECTORY "${IVP_BIN_DIRECTORY}")

IVP_ADD_LIBRARY(mbutil ${SRC})
TARGET_LINK_LIBRARIES(mbutil PUBLIC ivp_release)
IF(UNIX)
  TARGET_LINK_LIBRARIES(mbutil PRIVATE m)
ENDIF()
