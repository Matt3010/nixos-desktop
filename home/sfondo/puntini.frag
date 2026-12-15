// Sfondo animato a puntini, disegnato da glpaper (home/sfondo/default.nix).
// Il comando "sfondo" mette prima di questo file le scelte (#define):
//   TEMA  0 onde, 1 nuvole, 2 cerchi, 3 mappa, 4 plasma, 5 dune, 6 vortice,
//         7 aurora, 8 celle, 9 gocce; -1 casuale (passa da uno all'altro)
//   STILE 0 ordinato (griglia), 1 grana (puntini sparsi)
//   PX puntini in pixel, VEL velocità, CON contrasto, DURATA e TRANS secondi
//   di ogni tema e del passaggio in casuale, T0 secondi già trascorsi,
//   INIZIO primo tema del casuale, INK e BG colori dei puntini e del fondo.
// glpaper passa solo "time" (secondi dall'avvio) e "resolution".
uniform float time;
uniform vec2 resolution;

#define R resolution
#define T ((time + T0) * VEL)

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec2 h2(vec2 p) { return vec2(h(p), h(p + 17.31)); }
float n(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  f = f * f * (3. - 2. * f);
  return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + 1.), f.x), f.y);
}
float fbm(vec2 p) {
  float v = 0., a = .5;
  for (int i = 0; i < 5; i++) { v += a * n(p); p = p * 2.03 + vec2(1.7, 9.2); a *= .5; }
  return v;
}
float b2(vec2 a) { a = floor(a); return fract(a.x / 2. + a.y * a.y * .75); }
float bayer(vec2 a) { return b2(.25 * a) * .0625 + b2(.5 * a) * .25 + b2(a); }
vec2 asp(vec2 uv) { return vec2(uv.x * R.x / R.y, uv.y); }

float onde(vec2 uv) {
  float x = uv.x * R.x / R.y, t = T * .35, l = 0.;
  for (int i = 0; i < 6; i++) {
    float f = float(i);
    float y0 = .62 - f * .09 + .045 * sin(x * (1.6 + f * .5) + t * (.8 + f * .25) + f * 1.7)
             + .02 * sin(x * (4.1 + f) - t * 1.3 + f * 2.3);
    float d = y0 - uv.y;
    l = mix(l, (exp(-d * 11.) * .95 + .03) * (.5 + f * .1), smoothstep(-.004, .01, d));
  }
  return l;
}
float nuvole(vec2 uv) {
  vec2 p = asp(uv) * 2.;
  float t = T * .04;
  vec2 q = vec2(fbm(p + vec2(t, 0.)), fbm(p + vec2(5.2, 1.3) - vec2(t * .5, 0.)));
  float c = fbm(p * 1.4 + 2.2 * q + vec2(t * .7, 0.));
  float oriz = .5 + .18 * fbm(vec2(p.x * .5 + t * .3, 3.));
  return pow(c, 2.4) * smoothstep(oriz + .05, oriz - .4, uv.y) * 2.;
}
float cerchi(vec2 uv) {
  vec2 p = asp(uv);
  float t = T * .5, l = 0.;
  for (int i = 0; i < 3; i++) {
    float f = float(i);
    vec2 c = vec2(.5 + .7 * sin(t * .13 + f * 2.1) * R.x / R.y * .5 + f * .25, .5 + .3 * cos(t * .17 + f * 1.3));
    float d = length(p - c);
    l += (.5 + .5 * sin(d * 38. - t * 2.5 - f)) * exp(-d * 2.2);
  }
  return l * .8;
}
float mappa(vec2 uv) {
  vec2 p = asp(uv) * 1.6;
  float t = T * .05;
  float v = fbm(p + vec2(t, t * .6)) + .5 * fbm(p * 2. - vec2(t * .8, 0.));
  return smoothstep(.38, .47, abs(fract(v * 9.) - .5)) * .95;
}
float plasma(vec2 uv) {
  vec2 p = asp(uv) * 6.;
  float t = T * .3;
  float v = sin(p.x + t) + sin(p.y * 1.3 - t * .7) + sin((p.x + p.y) * .7 + t * .5)
          + sin(length(p - vec2(2.5 + sin(t * .4), 1.5)) * 2.2 - t);
  return .45 + .16 * v;
}
float dune(vec2 uv) {
  vec2 p = asp(uv);
  float t = T * .3, v = fbm(p * 1.2 + vec2(t * .15, 0.));
  return pow(.5 + .5 * sin(p.y * 40. + v * 16. + p.x * 3. - t), 4.) * (.3 + .9 * v) + .05 * v;
}
float vortice(vec2 uv) {
  vec2 c = asp(uv) - vec2(.5 * R.x / R.y, .5);
  float a = atan(c.y, c.x), r = length(c), t = T * .25;
  float br = pow(.5 + .5 * sin(a * 3. + log(r + .002) * 5. - t), 3.) * (.7 + .6 * fbm(c * 6. + t * .2));
  return br * smoothstep(.8, .04, r) + exp(-r * 14.) * .8;
}
float aurora(vec2 uv) {
  vec2 p = asp(uv);
  float t = T * .2, w = fbm(vec2(p.x * 1.2 + t * .3, t * .2));
  float y0 = .42 + .14 * sin(p.x * 1.4 + t * .8) + .12 * (w - .5);
  float raggi = .35 + .65 * pow(.5 + .5 * sin(p.x * 34. + w * 12. + t), 2.);
  float su = uv.y - y0;
  return raggi * smoothstep(-.025, 0., su) * exp(-max(su, 0.) * 3.5) * (.7 + .8 * w);
}
float celle(vec2 uv) {
  vec2 p = asp(uv) * 5., i = floor(p), f = fract(p);
  float d1 = 9., d2 = 9., t = T * .3;
  for (int y = -1; y <= 1; y++)
    for (int x = -1; x <= 1; x++) {
      vec2 nn = vec2(x, y), o = .5 + .4 * sin(t + 6.2831 * h2(i + nn));
      float d = length(nn + o - f);
      if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) d2 = d;
    }
  return smoothstep(.1, 0., d2 - d1) * .95 + .12 * (1. - d1);
}
float gocce(vec2 uv) {
  vec2 p = asp(uv) * 4., i = floor(p);
  float l = 0., t = T * .2;
  for (int y = -1; y <= 1; y++)
    for (int x = -1; x <= 1; x++) {
      vec2 nn = i + vec2(x, y);
      float ph = fract(t + h(nn));
      float d = length(p - nn - h2(nn));
      l += exp(-pow((d - ph * 1.3) * 12., 2.)) * (1. - ph);
    }
  return l * 1.1;
}

// stelle che si accendono e spengono sopra onde e nuvole
float stelle(vec2 uv, vec2 cel, float soglia, float sopra) {
  float s = h(cel + 7.3);
  return (s > soglia && uv.y > sopra) ? .65 + .35 * sin(T * 1.3 + s * 300.) : 0.;
}

float tema(float m, vec2 uv, vec2 cel) {
  if (m > 8.5) return gocce(uv);
  if (m > 7.5) return celle(uv);
  if (m > 6.5) return aurora(uv);
  if (m > 5.5) return vortice(uv);
  if (m > 4.5) return dune(uv);
  if (m > 3.5) return plasma(uv);
  if (m > 2.5) return mappa(uv);
  if (m > 1.5) return cerchi(uv);
  if (m > .5) return max(nuvole(uv), stelle(uv, cel, .99, .2));
  return max(onde(uv), stelle(uv, cel, .993, .68));
}

void main() {
  vec2 fc = gl_FragCoord.xy, cel = floor(fc / PX), uv = (cel + .5) * PX / R;
  float l;
  if (TEMA < -.5) {
    // casuale: i temi si susseguono in un ordine che li tocca tutti;
    // nel passaggio i puntini scorrono su una corrente e le forme del
    // vecchio tema diventano quelle del nuovo
    float tempo = time + T0, giro = DURATA + TRANS;
    float k = floor(tempo / giro), dentro = tempo - k * giro;
    float da = mod((k + INIZIO) * 7., 10.), a = mod((k + 1. + INIZIO) * 7., 10.);
    float mx = clamp((dentro - DURATA) / TRANS, 0., 1.);
    if (mx < .001) l = tema(da, uv, cel);
    else {
      float s = smoothstep(0., 1., mx), w = sin(mx * 3.14159);
      vec2 q = uv * 2.5 + vec2(T * .05, 0.);
      vec2 corr = (vec2(fbm(q), fbm(q + vec2(5.2, 1.3))) - .5) * .5 * w;
      l = mix(tema(da, uv + corr * s, cel), tema(a, uv - corr * (1. - s), cel), s);
    }
  } else l = tema(TEMA, uv, cel);

  l = clamp((l - .45) * CON + .45, 0., 1.);
  float soglia = STILE < .5 ? bayer(cel) : h(cel * 1.37 + 3.1);
  float acceso = step(soglia * .98 + .015, l);
  float punto = 1. - smoothstep(.22, .38, length(fract(fc / PX) - .5));
  gl_FragColor = vec4(mix(BG, INK * (.35 + .65 * l), acceso * punto), 1.);
}
