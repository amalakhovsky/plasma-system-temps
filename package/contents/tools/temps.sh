#!/bin/sh
# Print "cpu=<n> gpu=<n>" in whole degrees Celsius; a value is left empty when not found.
# CPU: the first hwmon sensor from a known CPU driver (Intel coretemp, AMD k10temp/zenpower,
#      Raspberry Pi/ARM cpu_thermal). Its temp1 is the package / Tctl temperature.
# GPU: nvidia-smi if an NVIDIA card is present, otherwise the amdgpu hwmon sensor.

hwmon_temp() {  # $1 = hwmon driver name; prints temp1 in degrees, or nothing
    for d in /sys/class/hwmon/hwmon*; do
        [ "$(cat "$d/name" 2>/dev/null)" = "$1" ] || continue
        [ -r "$d/temp1_input" ] || continue
        awk '{ printf "%.0f", $1 / 1000 }' "$d/temp1_input" 2>/dev/null
        return 0
    done
    return 1
}

cpu=""
for drv in coretemp k10temp zenpower cpu_thermal; do
    cpu=$(hwmon_temp "$drv") && [ -n "$cpu" ] && break
done

gpu=""
if command -v nvidia-smi >/dev/null 2>&1; then
    gpu=$(timeout 3 nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1 | tr -d '[:space:]')
    case "$gpu" in ''|*[!0-9]*) gpu="" ;; esac   # only a plain number (card present, driver loaded)
fi
[ -n "$gpu" ] || gpu=$(hwmon_temp amdgpu)

echo "cpu=${cpu} gpu=${gpu}"
