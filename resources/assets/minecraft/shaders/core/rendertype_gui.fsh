#version 150

uniform vec4 ColorModulator;
uniform mat4 ProjMat;

in vec4 vertexColor;

flat in vec2 flatCorner;
in vec4 cornerPos;
in vec2 pos1;
in vec2 pos2;
in vec4 coords;
in vec2 position;

out vec4 fragColor;

// Tooltip colors
const vec4 COLORS[9] = vec4[](
  vec4(0.0),
  vec4(50.0, 50.0, 50.0, 255.0) / 255.0,
  vec4(235.0, 235.0, 235.0, 235.0) / 255.0,
  vec4(41.0, 56.0, 64.0, 222.0) / 255.0,
  vec4(37.0, 49.0, 58.0, 210.0) / 255.0,
  vec4(35.0, 49.0, 55.0, 234.0) / 255.0,
  vec4(37.0, 51.0, 58.0, 230.0) / 255.0,
  vec4(43.0, 57.0, 66.0, 217.0) / 255.0,
  vec4(46.0, 63.0, 71.0, 210.0) / 255.0
);
// Tooltip corner shape
const int BITMAP[36] = int[](
  0, 0, 2, 2, 2, 2,
  0, 2, 2, 2, 2, 2,
  2, 2, 2, 1, 1, 1,
  2, 2, 1, 5, 4, 7,
  2, 2, 1, 4, 3, 8,
  2, 2, 1, 7, 8, 8
);

void main() {
  vec4 color = vertexColor;

  // Discards a specific dark grey color
  if (ProjMat[3][0] == -1.0 && ivec3(floor(color.rgb * 255.0 + 0.5)) == ivec3(16)) discard;

  // Custom tooltip frame
  if (flatCorner != vec2(-1.0)) {
    //Actual Pos
    vec2 aPos1 = round(cornerPos.xy / (flatCorner.x == 0 ? 1 - coords.z : 1 - coords.w)); // < Top-right corner
    vec2 aPos2 = round(cornerPos.zw / (flatCorner.x == 0 ? coords.w : coords.z));         // < Bottom-left corner

    ivec2 res = ivec2(abs(aPos1 - aPos2)) - 1; // < Resolution of frame
    ivec2 stp = ivec2(min(aPos1, aPos2));      // < Top-left corner
    ivec2 pos = ivec2(floor(position)) - stp;  // < Position in frame

    ivec2 corner = min(min(pos, res - pos), ivec2(5)); // < Distance to corner of tooltip, clamped

    // Discard very large tooltips (the legacy tooltip hiding technique?
    //  Should be obsolete alongside most of this shader in newer versions)
    if (res.x > 1000) discard;
    else color = COLORS[BITMAP[corner.y * 6 + corner.x]];
  }

  if (color.a <= 0.0) discard;
  fragColor = color * ColorModulator;
}
