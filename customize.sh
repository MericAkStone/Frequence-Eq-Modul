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
