/*
   Author: Gigaherz
   License: Public domain
*/

// Parameter lines go here:
#pragma parameter screen_left_gap "screen_left_gap" 90.0 0.0 5000.0 1.0
#pragma parameter screen_middle_gap "screen_middle_gap" 8.0 0.0 5000.0 1.0
#pragma parameter top_screen_scale "top_screen_scale" 5.0 1.0 50.0 1.0
#pragma parameter bottom_screen_scale "bottom_screen_scale" 4.0 1.0 50.0 1.0

#if defined(VERTEX)

#if __VERSION__ >= 130
#define COMPAT_VARYING out
#define COMPAT_ATTRIBUTE in
#define COMPAT_TEXTURE texture
#else
#define COMPAT_VARYING varying 
#define COMPAT_ATTRIBUTE attribute 
#define COMPAT_TEXTURE texture2D
#endif

#ifdef GL_ES
#define COMPAT_PRECISION mediump
#else
#define COMPAT_PRECISION
#endif

COMPAT_ATTRIBUTE vec4 VertexCoord;
COMPAT_ATTRIBUTE vec4 COLOR;
COMPAT_ATTRIBUTE vec4 TexCoord;
COMPAT_VARYING vec4 COL0;
COMPAT_VARYING vec4 TEX0;

uniform mat4 MVPMatrix;

void main()
{
    gl_Position = MVPMatrix * VertexCoord;
    COL0 = COLOR;
    TEX0.xy = TexCoord.xy;
}

#elif defined(FRAGMENT)

#if __VERSION__ >= 130
#define COMPAT_VARYING in
#define COMPAT_TEXTURE texture
out vec4 FragColor;
#else
#define COMPAT_VARYING varying
#define FragColor gl_FragColor
#define COMPAT_TEXTURE texture2D
#endif

#ifdef GL_ES
#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;
#else
precision mediump float;
#endif
#define COMPAT_PRECISION mediump
#else
#define COMPAT_PRECISION
#endif

uniform COMPAT_PRECISION int FrameDirection;
uniform COMPAT_PRECISION int FrameCount;
uniform COMPAT_PRECISION vec2 OrigInputSize;
uniform COMPAT_PRECISION vec2 TextureSize;
uniform COMPAT_PRECISION vec2 InputSize;
uniform COMPAT_PRECISION vec2 OutputSize;
uniform sampler2D Texture;
COMPAT_VARYING vec4 TEX0;

// compatibility #defines
#define Source Texture
#define vTexCoord TEX0.xy

#define outsize vec4(OutputSize, 1.0 / OutputSize)

#ifdef PARAMETER_UNIFORM
// All parameter floats need to have COMPAT_PRECISION in front of them
uniform COMPAT_PRECISION float screen_left_gap;
uniform COMPAT_PRECISION float screen_middle_gap;
uniform COMPAT_PRECISION float top_screen_scale;
uniform COMPAT_PRECISION float bottom_screen_scale;
#else
#define screen_left_gap 90.0
#define screen_middle_gap 8.0
#define top_screen_scale 5.0
#define bottom_screen_scale 4.0
#endif

//nds scale
//256*192(1x) 1280*960(5x) 1024*768(4x)
const vec2 max_size_norm = vec2(0.25,0.25/512.0*192.0);
const vec2 original_screen_size = vec2(256.0,192.0);

#define max_size_in_pixel OutputSize
#define actual_screen_size_in_pixel vec2(OutputSize.x*0.5,OutputSize.y)
#define pixel_to_norm_ratio (max_size_norm / max_size_in_pixel)
#define norm_to_pixel_ratio (max_size_in_pixel / max_size_norm)
#define actual_topscreen_lb_position_in_pixel vec2(0.0,0.0)
#define actual_bottomscreen_lb_position_in_pixel vec2(OutputSize.x*0.5,0.0)

//lcd3x
#define brighten_scanlines 16.0
#define brighten_lcd 4.0

const vec3 offsets = vec3(3.141592654) * vec3(1.0/2.0,1.0/2.0 - 2.0/3.0,1.0/2.0-4.0/3.0);



// top screen 1280*960
// bottom screen 1024*768
void main()
{

    vec2 topscreen_size_in_pixel = original_screen_size*top_screen_scale;
    vec2 bottomscreen_size_in_pixel = original_screen_size*bottom_screen_scale;
    vec2 topscreen_lb_position_in_pixel=vec2(screen_left_gap,0.5*(max_size_in_pixel.y-topscreen_size_in_pixel.y));
    vec2 bottomscreen_lb_position_in_pixel=vec2(screen_left_gap+topscreen_size_in_pixel.x+screen_middle_gap,0.5*(max_size_in_pixel.y-bottomscreen_size_in_pixel.y));

    vec2 coord=vTexCoord * norm_to_pixel_ratio;
    if (all(greaterThanEqual(coord,topscreen_lb_position_in_pixel)) && all(lessThan(coord,topscreen_lb_position_in_pixel+topscreen_size_in_pixel)))
    {
        vec3 res = COMPAT_TEXTURE(Source, ((coord-topscreen_lb_position_in_pixel)*(actual_screen_size_in_pixel / topscreen_size_in_pixel) + actual_topscreen_lb_position_in_pixel)*pixel_to_norm_ratio).xyz;

        vec2 angle=vec2(2.0*3.141592654)*(coord-topscreen_lb_position_in_pixel)*(1.0 / top_screen_scale);
        float yfactor = (brighten_scanlines + sin(angle.y)) * (1.0 / (brighten_scanlines + 1.0));
        vec3 xfactors = (brighten_lcd + sin(angle.x + offsets)) * (1.0 / (brighten_lcd + 1.0));
        vec3 color = yfactor * xfactors * res;

        FragColor = vec4(color.x, color.y, color.z, 1.0);
    }
    else if (all(greaterThanEqual(coord,bottomscreen_lb_position_in_pixel)) && all(lessThan(coord,bottomscreen_lb_position_in_pixel+bottomscreen_size_in_pixel)))
    {
        vec3 res = COMPAT_TEXTURE(Source, ((coord-bottomscreen_lb_position_in_pixel)*(actual_screen_size_in_pixel / bottomscreen_size_in_pixel) + actual_bottomscreen_lb_position_in_pixel)*pixel_to_norm_ratio).xyz;

        vec2 angle=vec2(2.0*3.141592654)*(coord-bottomscreen_lb_position_in_pixel)*(1.0 / bottom_screen_scale);
        float yfactor = (brighten_scanlines + sin(angle.y)) * (1.0 /(brighten_scanlines + 1.0));
        vec3 xfactors = (brighten_lcd + sin(angle.x + offsets)) * (1.0 / (brighten_lcd + 1.0));
        vec3 color = yfactor * xfactors * res;

        FragColor = vec4(color.x, color.y, color.z, 1.0);
    }
    else
    {
        FragColor = vec4(57.0/255.0, 51.0/255.0, 63.0/255.0, 1.0);
    }
} 
#endif
