// PIR (HC-SR501) kutusu v2 — duvara eğimli, yuvarlak tasarım, lens tamamen dışarıda
include <ortak.scad>
parca = "hepsi";

pcb_x = 32.6;  pcb_y = 24.4;  pcb_t = 1.2;
delik_ara = 28;        // M2 delik aralığı — teyit edildi
lens_kare = 22.0;      // lens tabanı (beyaz kare) — kumpasla ölçüldü 2026-11-23
duvar = 2.2;
ic_x = 48;  ic_y = 28;
R = 6;
arka = 3;
derinlik = 24;
kapak_t = 2.6;
ayak = 1.0;
egim = 15;
kablo_cap = 5.5;
bosluk = 0.3;
$fn = 48;

dis_x = ic_x + 2*duvar;  dis_y = ic_y + 2*duvar;
kapak_kot = arka + ayak + pcb_t + derinlik;
vida_x = ic_x/2 - 3;
pencere = lens_kare + 0.8;

module yerel_dis() {
  hull() {
    linear_extrude(kapak_kot-0.6) yuv_dikdortgen(dis_x, dis_y, R);
    linear_extrude(kapak_kot) yuv_dikdortgen(dis_x-1.2, dis_y-1.2, R-0.6);
  }
}
module egik() { translate([0,0,dis_y/2*sin(egim)]) rotate([egim,0,0]) children(); }

module govde() {
  difference() {
    hull() {
      egik() yerel_dis();
      linear_extrude(0.01) projection() egik() yerel_dis();
    }
    egik() difference() {
      translate([0,0,arka]) linear_extrude(kapak_kot) yuv_dikdortgen(ic_x, ic_y, R-duvar);
      for (sx=[-1,1]) translate([sx*vida_x,0,0]) cylinder(d=6.5,h=kapak_kot);
    }
    egik() for (sx=[-1,1]) translate([sx*vida_x,0,kapak_kot-12]) cylinder(d=2.5,h=13);
    for (sx=[-1,1]) translate([sx*11,0,-1]) { cylinder(d=4,h=60); translate([0,0,1+2.5]) cylinder(d=8.5,h=60); }
    egik() translate([0,-dis_y/2-1,arka+kablo_cap/2+2]) rotate([-90,0,0]) cylinder(d=kablo_cap,h=duvar+2);
    egik() translate([14,-dis_y/2-1,arka+1.5]) rotate([-90,0,0]) cylinder(d=2,h=duvar+2);
  }
}

module kapak_ham() {   // montaj koordinatı: dış yüz z=0, içe doğru +z (montajda z aynalanır)
  difference() {
    union() {
      mirror([0,0,1]) translate([0,0,-kapak_t]) yuv_kutu(dis_x, dis_y, kapak_t, R, ust=1.6);
      difference() {
        translate([0,0,kapak_t]) linear_extrude(2) yuv_dikdortgen(ic_x-2*bosluk, ic_y-2*bosluk, R-duvar);
        translate([0,0,kapak_t-1]) linear_extrude(5) yuv_dikdortgen(ic_x-2*bosluk-2.4, ic_y-2*bosluk-2.4, R-duvar-1);
        for (sx=[-1,1]) translate([sx*vida_x,0,0]) cylinder(d=7.2,h=10);
      }
      for (sx=[-1,1]) translate([sx*delik_ara/2,0,kapak_t]) cylinder(d=4.5,h=ayak);
    }
    // lens penceresi: köşeleri yuvarlak, dışa doğru pahlı çerçeve
    translate([0,0,-1]) linear_extrude(10) yuv_dikdortgen(pencere, pencere, 1.2);
    hull() {
      translate([0,0,-0.01]) linear_extrude(0.01) yuv_dikdortgen(pencere+3, pencere+3, 2.7);
      translate([0,0,1.5]) linear_extrude(0.01) yuv_dikdortgen(pencere, pencere, 1.2);
    }
    for (sx=[-1,1]) translate([sx*delik_ara/2,0,-0.01]) { cylinder(d1=4.4,d2=2.2,h=1.1); cylinder(d=2.3,h=10); }
    for (sx=[-1,1]) translate([sx*vida_x,0,-0.01]) { cylinder(d1=6.4,d2=3.4,h=1.6); cylinder(d=3.4,h=10); }
  }
}

if (parca=="govde") govde();
// BASKI: tablada dış yüz. Fiziksel ters çevirme (y etrafında 180°) = ayna_x ∘ ayna_z,
// bu yüzden basılan parça ham parçanın x-aynası olmalı.
else if (parca=="kapak") mirror([1,0,0]) kapak_ham();
else {
  color("gainsboro") govde();
  egik() translate([0,0,kapak_kot+kapak_t]) mirror([0,0,1]) color("white") kapak_ham();
  egik() translate([0,0,kapak_kot-ayak]) {
    color("green") translate([-pcb_x/2,-pcb_y/2,-pcb_t]) cube([pcb_x,pcb_y,pcb_t]);
    color("aliceblue") { translate([-11,-11,0]) cube([22,22,3.5]); translate([0,0,3.5]) scale([1,1,0.75]) sphere(d=22); }
  }
}
