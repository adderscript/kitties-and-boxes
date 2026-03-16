shader_type canvas_item;

uniform float flashAmount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flashColor : source_color = vec4(0.565, 0.192, 0.133, 1.0);

void fragment() {
    vec4 textureColor = texture(TEXTURE, UV);
    vec4 redFlash = vec4(flashColor.rgb, textureColor.a);

    COLOR = mix(textureColor, redFlash, flashAmount);
}
