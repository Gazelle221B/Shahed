// Vertex Shader
struct VertexInput {
    @location(0) position: vec3<f32>,
    @location(1) normal: vec3<f32>,
}

struct VertexOutput {
    @builtin(position) Position: vec4<f32>,
    @location(0) normal: vec3<f32>,
    @location(1) color: vec3<f32>,
}

struct Uniforms {
    projection: mat4x4<f32>,
    view: mat4x4<f32>,
    model: mat4x4<f32>,
}

@group(2) @binding(0) var<uniform> uniforms: Uniforms;
@group(2) @binding(1) var<storage, read_write> color_data: vec3<f32>;

@vertex
fn vertex(input: VertexInput) -> VertexOutput {
    var output: VertexOutput;
    let world_position = uniforms.model * vec4<f32>(input.position, 1.0);
    output.Position = uniforms.projection * uniforms.view * world_position;
    output.normal = input.normal;
    output.color = color_data;
    return output;
}

// Fragment Shader
@fragment
fn fragment(input: VertexOutput) -> @location(0) vec4<f32> {
    let light_dir = normalize(vec3<f32>(0.0, 1.0, 0.5));
    let diffuse = max(dot(normalize(input.normal), light_dir), 0.0);
    let final_color = input.color * (0.3 + 0.7 * diffuse);
    return vec4<f32>(final_color, 1.0);
}
