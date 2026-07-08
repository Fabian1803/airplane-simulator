shader_type spatial;
render_mode unshaded;

uniform float scale = 20.0;

float rand(vec2 co){
    return fract(sin(dot(co.xy ,vec2(12.9898,78.233))) * 43758.5453);
}

void fragment() {
    vec2 uv = UV * scale;

    // Coordenadas del "campo"
    vec2 cell = floor(uv);
    vec2 local_uv = fract(uv);

    // Color aleatorio por celda
    float seed = rand(cell);
    vec3 color = vec3(
        0.3 + 0.5 * rand(cell + vec2(1.0, 0.0)),
        0.4 + 0.4 * rand(cell + vec2(0.0, 1.0)),
        0.2 + 0.6 * rand(cell + vec2(1.0, 1.0))
    );

    // Simular textura rayada (cultivos arados)
    float lines = step(0.05, abs(sin(local_uv.y * 30.0 + seed * 10.0)));

    ALBEDO = mix(color, color * 0.5, lines);
}
