#version 150

uniform mat4 ModelViewMat;
uniform mat4 ProjMat;

in vec3 Position;
in vec4 Color;

out vec4 vertexColor;

flat out vec2 flatCorner;
out vec4 cornerPos;
out vec4 coords;
out vec2 position;

const vec2[4] CORNERS = vec2[4](
  vec2(0, 0), vec2(0, 1),
  vec2(1, 1), vec2(1, 0)
);

void main() {
  vec3 vPos = Position;
  vertexColor = Color;

  flatCorner = vec2(-1.0);
  cornerPos = vec4(-1.0);
  coords = vec4(-1.0);
  position = vec2(-1.0);

  //Tooltip frame
  ivec3 color = ivec3(floor(Color.rgb * 255.0 + 0.5));
  if (color.rb != ivec2(0) && color.g == 0 && ProjMat[3][0] == -1.0) {
    if (gl_VertexID / 4 == 2) {
      int vertex = gl_VertexID % 4;

      vec2 ScrSize = 2.0 / vec2(ProjMat[0][0], -ProjMat[1][1]);
      vec2 corner = CORNERS[vertex];

      vPos -= vec3(corner * 10.0 - 5.0, 0.0);
      cornerPos = vec4(0.0);
      if (vertex == 0) cornerPos.xy = vPos.xy;
      else if (vertex == 2) cornerPos.zw = vPos.xy;

      coords = vec4(ScrSize, corner);
      flatCorner = corner;
      position = vPos.xy;
    } else vPos.xy = vec2(0.0);
  }

  gl_Position = ProjMat * ModelViewMat * vec4(vPos, 1.0);
}
