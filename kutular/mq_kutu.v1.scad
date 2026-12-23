// MQ gaz sensörü kutusu (Flying-Fish modül) — duvara düz, sensör öne bakar
// model="MQ6" | "MQ7"   parca="govde" | "kapak" | "hepsi"
model = "MQ6";
parca = "hepsi";

// ---- Kart (kumpasla ölçüldü 2026-11-23) ----
pcb_x = 32.4;  pcb_y = 20.4;  pcb_t = 1.6;
delik_x = 27.5; delik_y = 15.8;
sensor_cap = 17;
sensor_h = (model=="MQ6") ? 16 : 11.2;   // karttan sensör tepesine
arka_parca = 6.2;                         // pot + açılı pin başlığı
sensor_dx = -4;   // sensör merkezi, kart merkezine göre (pinlerin ters ucuna doğru)
pin_cikinti = 7;  // açılı pinlerin kart kenarından taşması

// ---- Kutu ----
duvar = 2; arka = 3; kapak_t = 2; bosluk = 0.3;
ic_x = 56; ic_y = 34;
kablo_payi = 12;                      // kart arkasında kablo/lehim boşluğu
sensor_bosluk = 1.5;                  // sensör tepesi ile kapak arası (sıcak!)
ayak_h = sensor_h + sensor_bosluk;    // kapaktan karta direk boyu
pcb_cx = -6;                          // kartın kutu içindeki konumu (pinler +x)
kablo_cap = 5.5;
$fn = 40;

dis_x = ic_x+2*duvar; dis_y = ic_y+2*duvar;
govde_h = arka + kablo_payi + arka_parca + pcb_t + ayak_h;   // ağız kotu
kv = [ic_x/2-3, ic_y/2-3];        // köşe vida kuleleri (M3)
on_bolme = [govde_h-ayak_h, govde_h]; // sensörün durduğu ön bölme (z aralığı)
yuva_n = (model=="MQ6") ? 7 : 3;      // alt havalandırma yarığı sayısı

module yariklar(n, y_yuz) {   // yan duvarda dikey yarıklar (ön bölmede)
  for (i=[0:n-1]) translate([pcb_cx-(n-1)*2+i*4-1, y_yuz-1, on_bolme[0]+1.5])
    cube([2, duvar+2, ayak_h-3]);
}

module govde() {
  difference() {
    translate([-dis_x/2,-dis_y/2,0]) cube([dis_x,dis_y,govde_h]);
    difference() {
      translate([-ic_x/2,-ic_y/2,arka]) cube([ic_x,ic_y,govde_h]);
      for (sx=[-1,1], sy=[-1,1]) translate([sx*kv[0],sy*kv[1],0]) cylinder(d=7,h=govde_h);
    }
    for (sx=[-1,1], sy=[-1,1]) translate([sx*kv[0],sy*kv[1],govde_h-12]) cylinder(d=2.5,h=13);
    // duvar vidaları
    for (sx=[-1,1]) translate([sx*12,0,-1]) { cylinder(d=4,h=10); translate([0,0,2.5]) cylinder(d=8.5,h=10); }
    // alt: hava girişi (MQ6'da çok), üst: ısı çıkışı
    yariklar(yuva_n, -dis_y/2);
    yariklar(3, dis_y/2-duvar);
    // kablo girişi: alt duvar, pin tarafı, kart arkası bölgesinde
    translate([ic_x/2-13, -dis_y/2-1, arka+kablo_cap/2+2]) rotate([-90,0,0]) cylinder(d=kablo_cap,h=duvar+2);
  }
}

module kapak() {   // dış yüz tablada (z=0)
  difference() {
    union() {
      translate([-dis_x/2,-dis_y/2,0]) cube([dis_x,dis_y,kapak_t]);
      difference() {   // ağza giren kenar
        translate([-(ic_x-2*bosluk)/2,-(ic_y-2*bosluk)/2,kapak_t]) cube([ic_x-2*bosluk,ic_y-2*bosluk,2]);
        translate([-(ic_x-2*bosluk)/2+1.2,-(ic_y-2*bosluk)/2+1.2,kapak_t-1]) cube([ic_x-2*bosluk-2.4,ic_y-2*bosluk-2.4,5]);
        for (sx=[-1,1], sy=[-1,1]) translate([sx*kv[0],sy*kv[1],0]) cylinder(d=7.8,h=10);
      }
      // kart direkleri
      for (sx=[-1,1], sy=[-1,1]) translate([pcb_cx+sx*delik_x/2, sy*delik_y/2, kapak_t]) cylinder(d=5.5,h=ayak_h);
    }
    // direklere M3 kılavuz deliği (vida kartın arkasından)
    for (sx=[-1,1], sy=[-1,1]) translate([pcb_cx+sx*delik_x/2, sy*delik_y/2, kapak_t+1]) cylinder(d=2.5,h=ayak_h);
    // sensör önü ızgara (Ø2 delikler, altıgen dizi, r≤8.5)
    for (i=[-5:5], j=[-5:5]) {
      px = i*3.2 + ((j%2==0)?0:1.6); py = j*2.8;
      if (px*px+py*py <= 8.5*8.5) translate([pcb_cx+sensor_dx+px, py, -1]) cylinder(d=2,h=kapak_t+2,$fn=12);
    }
    // köşe vidaları havşa + geçiş
    for (sx=[-1,1], sy=[-1,1]) translate([sx*kv[0],sy*kv[1],-0.01]) { cylinder(d1=6.4,d2=3.4,h=1.6); cylinder(d=3.4,h=10); }
    // model yazısı (iç yüz)
    translate([ic_x/2-12, -ic_y/2+6, kapak_t-0.6]) linear_extrude(1) text(model, size=4, halign="center");
  }
}

if (parca=="govde") govde();
else if (parca=="kapak") kapak();
else {
  color("lightgray") govde();
  translate([0,0,govde_h+kapak_t]) mirror([0,0,1]) color("white") kapak();
  // kart + sensör (gösterim)
  translate([pcb_cx,0,govde_h-ayak_h-pcb_t]) {
    color("blue") translate([-pcb_x/2,-pcb_y/2,0]) cube([pcb_x,pcb_y,pcb_t]);
    color("silver") translate([sensor_dx,0,pcb_t]) cylinder(d=sensor_cap,h=sensor_h);
    color("gold") for (k=[0:3]) translate([pcb_x/2-2,-3.81+k*2.54,-2]) rotate([0,90,0]) cylinder(d=0.8,h=pin_cikinti+2);
  }
}
