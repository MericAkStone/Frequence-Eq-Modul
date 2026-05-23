#!/sbin/sh
# KernelSU & KSUNext Çift Atlama Önleyicili Tuş Seçici

TMPDIR="/dev/tmp"
mkdir -p "$TMPDIR"

keycheck() {
  local count=0
  while true; do
    timeout 1 /system/bin/getevent -lqc 1 2>&1 >$TMPDIR/events &
    sleep 0.3
    if grep -qE 'VOLUMEUP|VUP|0073' $TMPDIR/events; then
      # Tuş sekmesini önlemek için parmağın çekilmesini bekle (Gecikme tamponu)
      sleep 0.4
      return 0 # Ses Açma (+)
    elif grep -qE 'VOLUMEDOWN|VDOWN|0072' $TMPDIR/events; then
      # Tuş sekmesini önlemek için parmağın çekilmesini bekle (Gecikme tamponu)
      sleep 0.4
      return 1 # Ses Kısma (-)
    fi
    count=$((count + 1))
    [ $count -gt 40 ] && return 0 
  done
}

ui_print "****************************************"
ui_print "    S21 GELİŞMİŞ FREKANS SEÇİM SİHİRBAZI "
ui_print "****************************************"
ui_print "Kullanım: [Ses Kısma -] ile sonraki değere geçin."
ui_print "          [Ses Açma +] ile değeri onaylayın."
ui_print "****************************************"
ui_print " "

# Bu Frekans değerlerini cihazınızın desteklediği resmi frekansları yazarak port edebilirsiniz
P0_LIST="2210000 2106000 1950000 1820000 1690000 1560000 1430000 1300000"
P4_LIST="2808000 2678000 2548000 2418000 2288000 2158000 2028000 1898000"
P7_LIST="2912000 2756000 2600000 2444000 2288000 2132000 1976000 1820000"

# --- 1. KÜÇÜK ÇEKİRDEKLER ---
ui_print "[1/3] KÜÇÜK ÇEKİRDEK HIZINI SEÇİN:"
while true; do
  for val in $P0_LIST; do
    ui_print "-> Değer: $((val / 1000)) MHz"
    ui_print "[+] Onayla | [-] Sonraki"
    if keycheck; then
      P0_VAL=$val
      ui_print ">> SEÇİLDİ: $((P0_VAL / 1000)) MHz <<"
      break 2
    fi
  done
done
ui_print " "

# --- 2. ORTA ÇEKİRDEKLER ---
ui_print "[2/3] ORTA ÇEKİRDEK HIZINI SEÇİN:"
while true; do
  for val in $P4_LIST; do
    ui_print "-> Değer: $((val / 1000)) MHz"
    ui_print "[+] Onayla | [-] Sonraki"
    if keycheck; then
      P4_VAL=$val
      ui_print ">> SEÇİLDİ: $((P4_VAL / 1000)) MHz <<"
      break 2
    fi
  done
done
ui_print " "

# --- 3. Böyük ÇEKİRDEK ---
ui_print "[3/3] BÜYÜK ÇEKİRDEK HIZINI SEÇİN:"
while true; do
  for val in $P7_LIST; do
    ui_print "-> Değer: $((val / 1000)) MHz"
    ui_print "[+] Onayla | [-] Sonraki"
    if keycheck; then
      P7_VAL=$val
      ui_print ">> SEÇİLDİ: $((P7_VAL / 1000)) MHz <<"
      break 2
    fi
  done
done
ui_print " "

ui_print "Seçimleriniz altyapıya enjekte ediliyor..."

sed -i "s/VAL_P0/$P0_VAL/g" "$MODPATH/service.sh"
sed -i "s/VAL_P4/$P4_VAL/g" "$MODPATH/service.sh"
sed -i "s/VAL_P7/$P7_VAL/g" "$MODPATH/service.sh"

chmod 755 "$MODPATH/service.sh"
rm -rf "$TMPDIR"

ui_print "****************************************"
ui_print "   ÖZGÜN PROFiLiNiZ BAŞARIYLA OLUŞTU!   "
ui_print "           by MericAKStone              "
ui_print "****************************************"
