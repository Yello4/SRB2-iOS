// SONIC ROBO BLAST 2 - unofficial iOS port
//-----------------------------------------------------------------------------
// This program is free software distributed under the
// terms of the GNU General Public License, version 2.
// See the 'LICENSE' file for more details.
//-----------------------------------------------------------------------------
/// \file  i_ios.c
/// \brief iOS helpers: bundle / Documents paths and user folder setup.

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/types.h>

#include "SDL.h"

#include "../doomdef.h"
#include "../i_system.h"
#include "i_ios.h"

#if defined(__IPHONEOS__)

static void StripTrailingSep(char *s)
{
	size_t len = strlen(s);
	while (len > 1 && s[len - 1] == '/')
		s[--len] = '\0';
}

const char *I_iOSBundlePath(void)
{
	static char bundle[1024] = "";

	if (!bundle[0])
	{
		// On iOS SDL_GetBasePath() returns the bundle's resource path,
		// which for an iOS .app is the bundle root itself.
		char *base = SDL_GetBasePath();
		if (!base)
			return NULL;
		strlcpy(bundle, base, sizeof bundle);
		SDL_free(base);
		StripTrailingSep(bundle);
	}

	return bundle;
}

const char *I_iOSDocumentsPath(void)
{
	static char docs[1024] = "";

	if (!docs[0])
	{
		// $HOME is the app's sandbox container on iOS.
		const char *home = getenv("HOME");
		if (!home || !home[0])
			return NULL;
		snprintf(docs, sizeof docs, "%s/" DEFAULTDIR, home);
		StripTrailingSep(docs);
	}

	return docs;
}

void I_iOSCreateUserFolders(const char *home)
{
	static const char *folders[] = {
		"addons",
		"logs",
		"DOWNLOAD",
		"luafiles",
		"screenshots",
		"movies",
		"touchlayouts",
		NULL
	};
	char path[1024];
	int i;

	if (!home || !home[0])
		return;

	mkdir(home, 0755); // Documents normally already exists

	for (i = 0; folders[i]; i++)
	{
		snprintf(path, sizeof path, "%s/%s", home, folders[i]);
		mkdir(path, 0755);
	}
}

#endif
