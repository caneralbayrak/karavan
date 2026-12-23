// PIR (HC-SR501) kutusu — duvara eğimli, lens tamamen dışarıda
// Parçalar: parca="govde" | "kapak" | "hepsi"
parca = "hepsi";

// ---- Kart (HC-SR501, fotoğraftan + standart ölçü) ----
pcb_x = 32.6;  pcb_y = 24.4;  pcb_t = 1.2;
delik_ara = 28;        // M2 delik aralığı — teyit edildi
lens_kare = 22.0;      // lens tabanı (beyaz kare) — kumpasla ölçüldü 2026-11-23
// ---- Kutu ----
duvar = 2.0;
ic_x = 48;  ic_y = 28;          // iç ölçü
arka = 3;                        // arka duvar (kamanın en ince yeri)
derinlik = 24;                   // kart arkasındaki boşluk (kablo/Dupont)
kapak_t = 2.0;
ayak = 1.0;                      // kartı kapaktan uzak tutan halka
egim = 15;                       // duvardan aşağı bakış açısı (derece)
kablo_cap = 5.5;                 // LiYCY ~5 mm
bosluk = 0.3;
$fn = 48;

dis_x = ic_x + 2*duvar;  dis_y = ic_y + 2*duvar;
kapak_kot = arka + ayak + pcb_t + derinlik;   // gövde ağzı (yerel z)
vida_x = ic_x/2 - 3;                           // kapak vidaları (M3)

module yerel_kutu() { translate([-dis_x/2,-dis_y/2,0]) cube([dis_x,dis_y,kapak_kot]); }
module yerel_bosluk(){ translate([-ic_x/2,-ic_y/2,arka]) cube([ic_x,ic_y,kapak_kot]); }

module egik() {   // yerel → dünya: aşağı bakacak şekilde döndür, duvar z=0
  translate([0,0,dis_y/2*sin(egim)]) rotate([egim,0,0]) children();
}

module govde() {
  difference() {
    union() {
      hull() {
        egik() yerel_kutu();
        linear_extrude(0.01) projection() egik() yerel_kutu();
      }
    }
    egik() difference() {
      yerel_bosluk();
      // kapak vida kuleleri (boşluktan çıkarılmaz → dolu kalır)
      for (sx=[-1,1]) translate([sx*vida_x,0,0]) cylinder(d=6.5,h=kapak_kot);
    }
    // M3 kılavuz delikleri (kendinden kılavuzlu vida)
    egik() for (sx=[-1,1]) translate([sx*vida_x,0,kapak_kot-12]) cylinder(d=2.5,h=13);
    // duvar vidaları: Ø4 geçiş, içeriden Ø8 havşa yuvası
    for (sx=[-1,1]) translate([sx*11,0,-1]) {
      cylinder(d=4,h=60);
      translate([0,0,1+2.5]) cylinder(d=8.5,h=60);
    }
    // kablo girişi: alt duvar, arkaya yakın
    egik() translate([0,-dis_y/2-1,arka+kablo_cap/2+2]) rotate([-90,0,0]) cylinder(d=kablo_cap,h=duvar+2);
    // alt tarafta yoğuşma tahliye deliği
    egik() translate([14,-dis_y/2-1,arka+1.5]) rotate([-90,0,0]) cylinder(d=2,h=duvar+2);
  }
}

module kapak() {   // dış yüzü yatakta basılır (z=0 dış yüz)
  difference() {
    union() {
      translate([-dis_x/2,-dis_y/2,0]) cube([dis_x,dis_y,kapak_t]);
      // gövde ağzına giren kenar
      difference() {
        translate([-(ic_x-2*bosluk)/2,-(ic_y-2*bosluk)/2,kapak_t]) cube([ic_x-2*bosluk,ic_y-2*bosluk,2]);
        translate([-(ic_x-2*bosluk)/2+1.2,-(ic_y-2*bosluk)/2+1.2,kapak_t-1]) cube([ic_x-2*bosluk-2.4,ic_y-2*bosluk-2.4,5]);
        for (sx=[-1,1]) translate([sx*vida_x,0,0]) cylinder(d=7.2,h=10);
      }
      // kart ayakları
      for (sx=[-1,1]) translate([sx*delik_ara/2,0,kapak_t]) cylinder(d=4.5,h=ayak);
    }
    // lens penceresi
    translate([-(lens_kare+0.8)/2,-(lens_kare+0.8)/2,-1]) cube([lens_kare+0.8,lens_kare+0.8,10]);
    // M2 havşa (önden) + geçiş
    for (sx=[-1,1]) translate([sx*delik_ara/2,0,-0.01]) { cylinder(d1=4.4,d2=2.2,h=1.1); cylinder(d=2.3,h=10); }
    // M3 kapak vidası havşa + geçiş
    for (sx=[-1,1]) translate([sx*vida_x,0,-0.01]) { cylinder(d1=6.4,d2=3.4,h=1.6); cylinder(d=3.4,h=10); }
  }
}

if (parca=="govde") govde();
else if (parca=="kapak") kapak();
else {
  color("lightgray") govde();
  // kapağı yerine oturmuş göster
  egik() translate([0,0,kapak_kot+kapak_t]) mirror([0,0,1]) color("white") kapak();
  // kart + lens (gösterim)
  egik() translate([0,0,kapak_kot-ayak]) {
    color("green") translate([-pcb_x/2,-pcb_y/2,-pcb_t]) cube([pcb_x,pcb_y,pcb_t]);
    color("aliceblue") { translate([-11,-11,0]) cube([22,22,3.5]); translate([0,0,3.5]) scale([1,1,0.75]) sphere(d=22); }
  }
}
