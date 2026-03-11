#import bevy_pbr::forward_io::VertexOutput

@group(#{MATERIAL_BIND_GROUP}) @binding(0) var<uniform> material_color: vec4<f32>;

@fragment
fn fragment(
    mesh: VertexOutput,
) -> @location(0) vec4<f32> {
    let light_dir = normalize(vec3<f32>(0.25, 1.0, 0.5));
    let diffuse = max(dot(normalize(mesh.world_normal), light_dir), 0.0);
    let ambient = 0.15;
    let color = material_color.rgb * (ambient + (1.0 - ambient) * diffuse);
    return vec4<f32>(color, material_color.a);
}
