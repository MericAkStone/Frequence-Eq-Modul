#!/system/bin/sh
# S21 Donanımsal Ekran Uyanma Bekçisi (Logcat İçermez)

until [ "$(getprop sys.boot_completed)" -eq 1 ]; do
    sleep 5
done

# Samsung'un arka plan servislerini dondur
pm disable-user --user 0 com.samsung.android.dvfs
pm disable-user --user 0 com.samsung.android.game.gos
pm disable-user --user 0 com.sec.android.sdhms

# FREKANS KİLİTLEME FONKSİYONU
apply_cpu_lock() {
    chmod 777 /sys/devices/system/cpu/cpufreq/policy*/scaling_max_freq
    chmod 777 /sys/devices/system/cpu/cpufreq/policy*/cpuinfo_max_freq

    echo VAL_P0 > /sys/devices/system/cpu/cpufreq/policy0/scaling_max_freq
    echo VAL_P4 > /sys/devices/system/cpu/cpufreq/policy4/scaling_max_freq
    echo VAL_P7 > /sys/devices/system/cpu/cpufreq/policy7/scaling_max_freq

    echo VAL_P0 > /sys/devices/system/cpu/cpufreq/policy0/cpuinfo_max_freq
    echo VAL_P4 > /sys/devices/system/cpu/cpufreq/policy4/cpuinfo_max_freq
    echo VAL_P7 > /sys/devices/system/cpu/cpufreq/policy7/cpuinfo_max_freq

    chmod 444 /sys/devices/system/cpu/cpufreq/policy*/scaling_max_freq
    chmod 444 /sys/devices/system/cpu/cpufreq/policy*/cpuinfo_max_freq
}

# İlk açılışta kilidi uygula
apply_cpu_lock

# KESİNTİSİZ BAŞ BELASI
while true; do
    # Eğer ekran uyanıksa (awake/interactive durumundaysa)
    if dumpsys power | grep -q "mWakefulness=Awake" || dumpsys window | grep -q "mAwake=true"; then
        # Samsung'un ekran açılışındaki gizli sıfırlamasını ez ve kilidi tazele
        apply_cpu_lock
    fi
    # Ekran açık olduğu sürece her 3 saniyede bir kontrolü tazele
    # (Oyundayken fırlamaları ve arka plan hilelerini engellemek için ideal süre)
    sleep 3
done
