// MQ gaz sensörü kutusu v2 (Flying-Fish modül) — yuvarlak tasarım
// model="MQ6" | "MQ7"   parca="govde" | "kapak" | "hepsi"
include <ortak.scad>
model = "MQ6";
parca = "hepsi";

// ---- Kart (kumpasla ölçüldü 2026-11-23) ----
pcb_x = 32.4;  pcb_y = 20.4;  pcb_t = 1.6;
delik_x = 27.5; delik_y = 15.8;
sensor_cap = 17;
sensor_h = (model=="MQ6") ? 16 : 11.2;
arka_parca = 6.2;
sensor_dx = -4;
pin_cikinti = 7;
etiket = (model=="MQ6") ? "LPG" : "CO";

// ---- Kutu ----
duvar = 2.2; arka = 3; kapak_t = 2.6; bosluk = 0.3;
ic_x = 56; ic_y = 34;
R = 6;                                // dış köşe yarıçapı
kablo_payi = 12;
sensor_bosluk = 1.5;
ayak_h = sensor_h + sensor_bosluk;
pcb_cx = -6;
kablo_cap = 5.5;
$fn = 48;

dis_x = ic_x+2*duvar; dis_y = ic_y+2*duvar;
govde_h = arka + kablo_payi + arka_parca + pcb_t + ayak_h;
kv = [ic_x/2-3, ic_y/2-3];
on_bolme = [govde_h-ayak_h, govde_h];
yuva_n = (model=="MQ6") ? 6 : 3;
izgara_x = pcb_cx + sensor_dx;

module yariklar(n, y_yuz) {   // yan duvarda dikey oval yarıklar
  for (i=[0:n-1]) translate([pcb_cx-(n-1)*2.5+i*5, y_yuz, (on_bolme[0]+govde_h)/2])
    rotate([-90,0,0]) rotate([0,0,90]) oval_yarik(ayak_h-4, 2.2, duvar+2);
}

module govde() {
  difference() {
    // dış: üst kenarda ince pah (kapakla birleşim çizgisi)
    hull() {
      linear_extrude(govde_h-0.6) yuv_dikdortgen(dis_x, dis_y, R);
      linear_extrude(govde_h) yuv_dikdortgen(dis_x-1.2, dis_y-1.2, R-0.6);
    }
    difference() {
      translate([0,0,arka]) linear_extrude(govde_h) yuv_dikdortgen(ic_x, ic_y, R-duvar);
      for (sx=[-1,1], sy=[-1,1]) translate([sx*kv[0],sy*kv[1],0]) cylinder(d=7,h=govde_h);
    }
    for (sx=[-1,1], sy=[-1,1]) translate([sx*kv[0],sy*kv[1],govde_h-12]) cylinder(d=2.5,h=13);
    for (sx=[-1,1]) translate([sx*12,0,-1]) { cylinder(d=4,h=10); translate([0,0,2.5]) cylinder(d=8.5,h=10); }
    yariklar(yuva_n, -dis_y/2-1);
    yariklar(3, dis_y/2-duvar-1);
    translate([ic_x/2-13, -dis_y/2-1, arka+kablo_cap/2+2]) rotate([-90,0,0]) cylinder(d=kablo_cap,h=duvar+2);
  }
}

module kapak_ham() {   // montaj koordinatı: dış yüz z=0, içe doğru +z (montajda z aynalanır)   // dış yüz tablada (z=0)
  difference() {
    union() {
      // dış yüz: kenarı yuvarlatılmış (tablada olduğu için yuvarlama alt tarafta)
      mirror([0,0,1]) translate([0,0,-kapak_t]) yuv_kutu(dis_x, dis_y, kapak_t, R, ust=1.6);
      difference() {
        translate([0,0,kapak_t]) linear_extrude(2) yuv_dikdortgen(ic_x-2*bosluk, ic_y-2*bosluk, R-duvar);
        translate([0,0,kapak_t-1]) linear_extrude(5) yuv_dikdortgen(ic_x-2*bosluk-2.4, ic_y-2*bosluk-2.4, R-duvar-1);
        for (sx=[-1,1], sy=[-1,1]) translate([sx*kv[0],sy*kv[1],0]) cylinder(d=7.8,h=10);
      }
      for (sx=[-1,1], sy=[-1,1]) translate([pcb_cx+sx*delik_x/2, sy*delik_y/2, kapak_t]) cylinder(d=5.5,h=ayak_h);
    }
    for (sx=[-1,1], sy=[-1,1]) translate([pcb_cx+sx*delik_x/2, sy*delik_y/2, kapak_t+1]) cylinder(d=2.5,h=ayak_h);
    // halka ızgara + çevresinde sığ pahlı çukur (göz alıcı halka)
    translate([izgara_x,0,-1]) halka_izgara(8.3, kapak_t+2);
    translate([izgara_x,0,-0.01]) cylinder(d1=21, d2=19, h=0.8);
    // köşe vidaları
    for (sx=[-1,1], sy=[-1,1]) translate([sx*kv[0],sy*kv[1],-0.01]) { cylinder(d1=6.4,d2=3.4,h=1.6); cylinder(d=3.4,h=10); }
    // ön yüzde kazınmış etiket (ayna: tablada ters basılır)
    translate([(izgara_x+ic_x/2)/2+2, 0, -0.01]) linear_extrude(0.7)
      text(etiket, size=6.5, font="Liberation Sans:style=Bold", halign="center", valign="center");
  }
}

if (parca=="govde") govde();
// BASKI: tablada dış yüz. Fiziksel ters çevirme (y etrafında 180°) = ayna_x ∘ ayna_z,
// bu yüzden basılan parça ham parçanın x-aynası olmalı.
else if (parca=="kapak") mirror([1,0,0]) kapak_ham();
else {
  color("gainsboro") govde();
  translate([0,0,govde_h+kapak_t]) mirror([0,0,1]) color("white") kapak_ham();
}
