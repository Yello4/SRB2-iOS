target_sources(SRB2SDL2 PRIVATE
	hw_bsp.c
	hw_draw.c
	hw_light.c
	hw_main.c
	hw_clip.c
	hw_md2.c
	hw_cache.c
	hw_md2load.c
	hw_md3load.c
	hw_model.c
	hw_batching.c
	hw_shaders.c
)

# Backend selection mirrors src/xtra/Makefile.d/xtra.mk (the mobile port's
# Makefile build): GLES2 -> r_gles2 + ogl_es_sdl, GLES1 -> r_gles1,
# otherwise the desktop r_opengl backend.
if(SRB2_CONFIG_HAVE_GLES2 OR SRB2_CONFIG_HAVE_GLES)
	target_sources(SRB2SDL2 PRIVATE
		r_glcommon/r_glcommon.c
		shaders/gl_shaders.c
	)
	if(SRB2_CONFIG_HAVE_GLES2)
		target_sources(SRB2SDL2 PRIVATE r_gles/r_gles2.c)
	else()
		target_sources(SRB2SDL2 PRIVATE r_gles/r_gles1.c)
	endif()
else()
	target_sources(SRB2SDL2 PRIVATE r_opengl/r_opengl.c)
endif()
