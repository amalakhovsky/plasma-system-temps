# CPU & GPU Temperature — KDE Plasma widget

A minimal Plasma 6 panel widget: CPU and GPU temperature stacked on two lines,
taking up about as much room as a clock.

![panel](screenshots/panel.png)

- **CPU**: Intel (`coretemp`), AMD (`k10temp` / `zenpower`) and Raspberry Pi/ARM
  (`cpu_thermal`), read straight from the kernel's hwmon sensors — no `lm-sensors`
  setup needed.
- **GPU**: NVIDIA via `nvidia-smi` (proprietary driver), otherwise AMD via the
  `amdgpu` driver. The GPU line disappears when there is no supported GPU, e.g. on
  Intel integrated graphics.
- °C or °F (automatic from your locale, or set it), configurable update interval.
- A reading turns yellow above 80 °C and red above 90 °C (your colour scheme's warning
  and error colours; both thresholds are adjustable in the widget settings).

## Install

```sh
git clone https://github.com/amalakhovsky/plasma-system-temps
cd plasma-system-temps
./install.sh
```

Then right-click your panel → **Add Widgets…** → **CPU & GPU Temperature**.

To check what it will show on your machine, run
`sh package/contents/tools/temps.sh` — it prints e.g. `cpu=52 gpu=47`.

## License

GPL-3.0-or-later.
