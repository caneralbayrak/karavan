// Ortak şekiller — yuvarlak köşeli kutular
module yuv_dikdortgen(x, y, r) {   // 2B, merkezli
  r2 = min(r, x/2-0.01, y/2-0.01);
  hull() for (sx=[-1,1], sy=[-1,1]) translate([sx*(x/2-r2), sy*(y/2-r2)]) circle(r=r2);
}
// dikey kenarları yuvarlak, üst kenarı yumuşak (çeyrek daire, kademeli) kutu
module yuv_kutu(x, y, h, r, ust=0) {
  n = 6;
  if (ust <= 0) linear_extrude(h) yuv_dikdortgen(x, y, r);
  else hull() {
    linear_extrude(h-ust) yuv_dikdortgen(x, y, r);
    for (i=[1:n]) {
      a = 90*i/n; dz = ust*sin(a); di = ust*(1-cos(a));
      translate([0,0,h-ust+dz-0.01]) linear_extrude(0.01) yuv_dikdortgen(x-2*di, y-2*di, max(r-di,0.5));
    }
  }
}
// oval (iki ucu yuvarlak) yarık, x yönünde uzun, z ekseninde h kalınlık
module oval_yarik(boy, en, h) {
  hull() for (s=[-1,1]) translate([s*(boy-en)/2,0,0]) cylinder(d=en, h=h, $fn=20);
}
// halka ızgara: merkez delik + yay yarıklar
module halka_izgara(r_max, h, en=1.6) {
  cylinder(d=2.4, h=h, $fn=20);
  for (r=[3.2:2.9:r_max]) {
    parca = (r < 5) ? 3 : (r < 8) ? 4 : 6;
    kopru = 2.2 / r * 180 / PI;     // ~2.2 mm köprü
    for (k=[0:parca-1]) rotate([0,0,k*360/parca + r*20])
      rotate_extrude(angle = 360/parca - kopru, $fn=72)
        translate([r-en/2,0]) square([en, h]);
  }
}
