# Unofficial SRB2 iOS port - target configuration.
# include()d (not add_subdirectory) from src/CMakeLists.txt when
# CMAKE_SYSTEM_NAME is iOS, so it runs in the directory that creates SRB2SDL2
# (required for add_custom_command(TARGET ... POST_BUILD)).
set(SRB2_IOS_DIR "${CMAKE_CURRENT_LIST_DIR}")

set(SRB2_IOS_BUNDLE_ID "org.srb2.ios.unofficial" CACHE STRING
	"CFBundleIdentifier of SRB2.app (placeholder; sideloading tools usually rewrite it)")
set(SRB2_IOS_DISPLAY_NAME "SRB2" CACHE STRING "Name shown under the home screen icon")
set(SRB2_IOS_BUILD_NUMBER "1" CACHE STRING "CFBundleVersion")
set(SRB2_IOS_DEPS_DIR "" CACHE PATH
	"Install prefix of the iOS dependencies (SDL2, SDL2_mixer, libpng), as built by the CI workflow")

# Pass -DCMAKE_OSX_DEPLOYMENT_TARGET=14.0 (and -DCMAKE_OSX_ARCHITECTURES=arm64)
# on the command line; see .github/workflows/ios.yml.
if(NOT CMAKE_OSX_DEPLOYMENT_TARGET)
	message(WARNING "CMAKE_OSX_DEPLOYMENT_TARGET not set; the port targets iOS 14.0")
endif()

target_sources(SRB2SDL2 PRIVATE
	"${SRB2_IOS_DIR}/ios_main.c"
	"${SRB2_IOS_DIR}/i_ios.c"
)

target_compile_definitions(SRB2SDL2 PRIVATE
	-D__IPHONEOS__=1      # also defined by SDL_platform.h; needed before SDL.h is included
	-DFORCESDLMAIN        # sdl/i_main.c defines SDL_main, ios_main.c defines main()
	-DGLES_SILENCE_DEPRECATION
	-DNOMUMBLE
)

# <GLES2/gl2.h> -> <OpenGLES/ES2/gl.h> shims
target_include_directories(SRB2SDL2 BEFORE PRIVATE "${SRB2_IOS_DIR}/include")
if(SRB2_IOS_DEPS_DIR)
	target_include_directories(SRB2SDL2 PRIVATE "${SRB2_IOS_DEPS_DIR}/include/SDL2" "${SRB2_IOS_DEPS_DIR}/include")
endif()

# Static SDL2 / SDL2_mixer need these system frameworks.
foreach(fw
		Foundation UIKit CoreFoundation CoreGraphics QuartzCore OpenGLES Metal
		AudioToolbox AVFoundation CoreAudio CoreMotion CoreHaptics CoreBluetooth
		GameController Security ImageIO CoreVideo SystemConfiguration)
	target_link_libraries(SRB2SDL2 PRIVATE "-Wl,-framework,${fw}")
endforeach()
# -ObjC: load SDL2's Objective-C categories from the static library.
target_link_libraries(SRB2SDL2 PRIVATE iconv "-Wl,-ObjC")
if(SRB2_CONFIG_USE_CURL)
	target_compile_definitions(SRB2SDL2 PRIVATE -DCURL_STATICLIB)
endif()

# Info.plist (Files app sharing, landscape, launch screen, ...)
set(SRB2_IOS_VERSION "${SRB2_VERSION}")
configure_file(
	"${SRB2_IOS_DIR}/Info.plist.in"
	"${CMAKE_CURRENT_BINARY_DIR}/ios/Info.plist"
	@ONLY
)

set_target_properties(SRB2SDL2 PROPERTIES
	MACOSX_BUNDLE TRUE
	MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_BINARY_DIR}/ios/Info.plist"
	MACOSX_BUNDLE_GUI_IDENTIFIER "${SRB2_IOS_BUNDLE_ID}"
	XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER "${SRB2_IOS_BUNDLE_ID}"
	XCODE_ATTRIBUTE_IPHONEOS_DEPLOYMENT_TARGET "${CMAKE_OSX_DEPLOYMENT_TARGET}"
	XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "1,2"
	XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED "NO"
	XCODE_ATTRIBUTE_CODE_SIGNING_REQUIRED "NO"
	XCODE_ATTRIBUTE_CODE_SIGN_IDENTITY ""
)

# Files that must always be inside SRB2.app: the Android port's touch
# control graphics and the splash screen. Base game data is copied in by
# the CI workflow (or by hand, see README) - it is not part of this repo.
set(SRB2_IOS_BUNDLED_FILES
	"${CMAKE_SOURCE_DIR}/android/app/src/main/assets/android.pk3"
	"${CMAKE_SOURCE_DIR}/android/app/src/main/assets/splash.png"
)
foreach(f ${SRB2_IOS_BUNDLED_FILES})
	add_custom_command(TARGET SRB2SDL2 POST_BUILD
		COMMAND ${CMAKE_COMMAND} -E copy_if_different "${f}" "$<TARGET_BUNDLE_DIR:SRB2SDL2>/"
	)
endforeach()

# Optional: bundle the official game data at build time.
if(NOT "${SRB2_CONFIG_ASSET_DIRECTORY}" STREQUAL "")
	foreach(f srb2.pk3 zones.pk3 characters.pk3 music.pk3)
		if(EXISTS "${SRB2_CONFIG_ASSET_DIRECTORY}/${f}")
			add_custom_command(TARGET SRB2SDL2 POST_BUILD
				COMMAND ${CMAKE_COMMAND} -E copy_if_different
					"${SRB2_CONFIG_ASSET_DIRECTORY}/${f}" "$<TARGET_BUNDLE_DIR:SRB2SDL2>/"
			)
		endif()
	endforeach()
endif()
