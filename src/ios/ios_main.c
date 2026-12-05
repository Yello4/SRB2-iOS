// SONIC ROBO BLAST 2 - unofficial iOS port
//-----------------------------------------------------------------------------
// This program is free software distributed under the
// terms of the GNU General Public License, version 2.
// See the 'LICENSE' file for more details.
//-----------------------------------------------------------------------------
/// \file  ios_main.c
/// \brief iOS entry point.
///
/// SRB2's real main lives in sdl/i_main.c and is compiled as SDL_main
/// (FORCESDLMAIN) on iOS. UIKit has to own the process entry point, so this
/// file provides main() and hands control to SDL, exactly like SDL2main's
/// src/main/uikit/SDL_uikit_main.c does. Shipping it here means we do not
/// depend on SDL2main being built/installed for iOS.

#define SDL_MAIN_HANDLED
#include "SDL.h"
#include "SDL_main.h"
#include "SDL_system.h"

#if defined(__IPHONEOS__) || defined(__TVOS__)

extern int SDL_main(int argc, char *argv[]);

int main(int argc, char *argv[]);
int main(int argc, char *argv[])
{
	return SDL_UIKitRunApp(argc, argv, SDL_main);
}

#endif
