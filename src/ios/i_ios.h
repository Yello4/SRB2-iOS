// SONIC ROBO BLAST 2 - unofficial iOS port
//-----------------------------------------------------------------------------
// This program is free software distributed under the
// terms of the GNU General Public License, version 2.
// See the 'LICENSE' file for more details.
//-----------------------------------------------------------------------------
/// \file  i_ios.h
/// \brief iOS helpers: bundle / Documents paths and user folder setup.

#ifndef __I_IOS_H__
#define __I_IOS_H__

#if defined(__IPHONEOS__)

/// Absolute path of the .app bundle (where bundled game data lives),
/// without a trailing separator. NULL if unknown.
const char *I_iOSBundlePath(void);

/// Absolute path of the app's Documents folder (shown in the Files app as
/// "On My iPhone > SRB2"), without a trailing separator. NULL if unknown.
const char *I_iOSDocumentsPath(void);

/// Creates the user-facing folders inside Documents:
/// addons, logs, DOWNLOAD, luafiles, screenshots, movies, touchlayouts.
void I_iOSCreateUserFolders(const char *home);

#endif

#endif
