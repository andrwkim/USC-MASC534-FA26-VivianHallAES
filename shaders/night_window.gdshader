shader_type spatial;
render_mode unshaded;
uniform float floor_index = 7.0;
float hash(float n) { return fract(sin(n*127.1+floor_index*9.2)*43758.5453); }
void fragment() {
 vec2 p=UV;
 vec3 sky=mix(vec3(0.011,0.019,0.045),vec3(0.045,0.065,0.095),p.y);
 float column=floor(p.x*16.0);
 float roof=0.44+hash(column)*0.30;
 float building=step(roof,p.y);
 vec3 city=vec3(0.009,0.016,0.023);
 vec2 cell=fract(vec2(p.x*64.0,p.y*34.0));
 float room=floor(p.x*64.0)+101.0*floor(p.y*34.0);
 float lit=step(0.86,hash(room))*step(0.24,cell.x)*step(cell.x,0.63)*step(0.25,cell.y)*step(cell.y,0.56);
 city+=lit*vec3(0.30,0.21,0.09);
 vec3 color=mix(sky,city,building);
 // Faint reflections/vertical streaks keep the pane readable as glass.
 color+=0.008*pow(max(0.0,sin(p.x*73.0)),18.0);
 ALBEDO=color;
 EMISSION=color*0.18;
}
