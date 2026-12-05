/* iOS shim: SRB2 includes the Khronos <GLES2/gl2.h>; Apple ships it as
 * <OpenGLES/ES2/gl.h>. */
#ifndef SRB2_IOS_GLES2_GL2_H
#define SRB2_IOS_GLES2_GL2_H
#ifndef GLES_SILENCE_DEPRECATION
#define GLES_SILENCE_DEPRECATION
#endif
#include <OpenGLES/ES2/gl.h>
#ifndef GL_APIENTRY
#define GL_APIENTRY
#endif
#ifndef GL_APIENTRYP
#define GL_APIENTRYP GL_APIENTRY*
#endif
#endif
