#!/usr/bin/env python3
"""Generate the README diagrams for this flake.

    python3 docs/diagrams/generate.py

Writes flake-structure.svg and hosts.svg next to this file.
Hand-maintained: when the flake changes, update the data below and re-run.
"""
from pathlib import Path
from html import escape

OUT = Path(__file__).resolve().parent

# gruvbox dark, to match the GTK theme the desktops use
BG = "#1d2021"
PANEL = "#282828"
FG = "#ebdbb2"
DIM = "#a89984"
GRAY = "#665c54"
RED = "#fb4934"
GREEN = "#b8bb26"
YELLOW = "#fabd2f"
BLUE = "#83a598"
PURPLE = "#d3869b"
AQUA = "#8ec07c"
ORANGE = "#fe8019"

FONT = "'JetBrainsMono Nerd Font','JetBrains Mono','Fira Code','DejaVu Sans Mono',monospace"
CW = 0.6  # approx monospace glyph width / font-size


class SVG:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.parts = []

    def add(self, s):
        self.parts.append(s)

    def rect(self, x, y, w, h, stroke=GRAY, fill="none", rx=8, dash=None, sw=1.5, fill_op=1):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" '
                 f'fill="{fill}" fill-opacity="{fill_op}" stroke="{stroke}" stroke-width="{sw}"{d}/>')

    def text(self, x, y, s, color=FG, size=14, anchor="start", weight="normal", italic=False):
        st = ' font-style="italic"' if italic else ""
        self.add(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}" '
                 f'text-anchor="{anchor}" font-weight="{weight}"{st}>{escape(s)}</text>')

    def chip(self, x, y, w, label, color, h=28, size=13, dash=None, label_color=None):
        self.rect(x, y, w, h, stroke=color, fill=color, rx=6, dash=dash, fill_op=0.13)
        self.text(x + w / 2, y + h / 2 + size * 0.36, label, label_color or FG, size, "middle")

    def line(self, pts, color, dash=None, sw=2, arrow=True):
        d = " ".join(f"{'M' if i == 0 else 'L'}{x},{y}" for i, (x, y) in enumerate(pts))
        da = f' stroke-dasharray="{dash}"' if dash else ""
        m = f' marker-end="url(#a{color[1:]})"' if arrow else ""
        self.add(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{sw}" '
                 f'stroke-linejoin="round"{da}{m}/>')

    def dot(self, x, y, color, r=4):
        self.add(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{BG}" stroke="{color}" stroke-width="2"/>')

    def save(self, name):
        markers = "".join(
            f'<marker id="a{c[1:]}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" '
            f'markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="{c}"/></marker>'
            for c in (RED, GREEN, YELLOW, BLUE, PURPLE, AQUA, ORANGE, DIM))
        body = "\n".join(self.parts)
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" '
               f'viewBox="0 0 {self.w} {self.h}" font-family="{FONT}">\n'
               f'<defs>{markers}</defs>\n'
               f'<rect width="100%" height="100%" rx="18" fill="{BG}"/>\n'
               f'<rect x="8" y="8" width="{self.w - 16}" height="{self.h - 16}" rx="14" '
               f'fill="none" stroke="{BLUE}" stroke-width="2"/>\n{body}\n</svg>\n')
        (OUT / name).write_text(svg)
        print("wrote", OUT / name)


def tw(s, size):
    """Approximate rendered width of monospace text."""
    return len(s) * size * CW


def panel(s, x, y, w, h, title, color, dash=None, note=None):
    s.rect(x, y, w, h, stroke=color, fill=PANEL, rx=10, dash=dash)
    tag_w = tw(title, 15) + 24
    s.rect(x, y, tag_w, 32, stroke=color, fill=color, rx=10, fill_op=0.25)
    s.text(x + 12, y + 22, title, FG, 15, weight="bold")
    if note:
        s.text(x + tag_w + 12, y + 21, note, DIM, 12)


def tree(s, x, y, items, color, w, step=34, h=28, size=13, trunk=None):
    """Vertical list of chips hanging off a trunk line at x-14."""
    tx = x - 14
    last = y + (len(items) - 1) * step + h / 2
    s.line([(tx, trunk if trunk is not None else y - 6), (tx, last)], color, arrow=False, sw=1.5)
    for i, it in enumerate(items):
        label, c, dash = (it, color, None) if isinstance(it, str) else (it + (None,))[:3]
        cy = y + i * step
        s.line([(tx, cy + h / 2), (x, cy + h / 2)], c, arrow=False, sw=1.5)
        s.chip(x, cy, w, label, c, h=h, size=size, dash=dash)
    return y + len(items) * step


# ---------------------------------------------------------------------------
# Diagram 1: flake structure
# ---------------------------------------------------------------------------
def flake_structure():
    W, H = 1820, 1330
    s = SVG(W, H)

    # --- inputs --------------------------------------------------------------
    panel(s, 30, 30, 1430, 214, "flake inputs", BLUE, note="passed to every module as specialArgs (// attrs)")
    inputs = [
        ("nixpkgs", "nixos/nixpkgs/release-26.11", BLUE),
        ("nixpkgs-unstable", "nixos/nixpkgs/nixpkgs-unstable", BLUE),
        ("home-manager", "nix-community/home-manager", BLUE),
        ("nur", "nix-community/NUR", BLUE),
        ("nix-index-database", "Mic92/nix-index-database", BLUE),
        ("hyprland", "hyprwm/Hyprland", AQUA),
        ("hy3", "outfoxxed/hy3", AQUA),
        ("claude-desktop", "poeck/claude-desktop-nix-flake", AQUA),
        ("agenix", "ryantm/agenix", ORANGE),
        ("deploy-rs", "serokell/deploy-rs", ORANGE),
        ("recyclarr-configs", "recyclarr/config-templates", ORANGE),
        ("jovian-nixos", "Jovian-Experiments/Jovian-NixOS", PURPLE),
        ("NixOS-WSL", "nix-community/NixOS-WSL", PURPLE),
    ]
    cw, ch, gx, gy = 270, 46, 10, 8
    for i, (name, url, c) in enumerate(inputs):
        col, row = i % 5, i // 5
        x, y = 48 + col * (cw + gx), 76 + row * (ch + gy)
        s.rect(x, y, cw, ch, stroke=c, fill=c, rx=7, fill_op=0.13)
        s.text(x + cw / 2, y + 19, name, FG, 13, "middle", "bold")
        s.text(x + cw / 2, y + 37, "github:" + url, DIM, 10.5, "middle")
    # input colour key
    kx = 48 + 3 * (cw + gx)
    for j, (lbl, c) in enumerate([("base", BLUE), ("desktop", AQUA), ("server", ORANGE), ("console / wsl", PURPLE)]):
        pass
    key = [("base", BLUE), ("desktop", AQUA), ("server", ORANGE), ("console/wsl", PURPLE)]
    xx = kx + 10
    for lbl, c in key:
        s.rect(xx, 76 + 2 * (ch + gy) + 16, 14, 14, stroke=c, fill=c, rx=3, fill_op=0.35)
        s.text(xx + 20, 76 + 2 * (ch + gy) + 28, lbl, DIM, 12)
        xx += tw(lbl, 12) + 44

    # title
    s.rect(1490, 30, 300, 214, stroke=FG, fill=PANEL, rx=10)
    s.text(1515, 82, "Flake", FG, 30, weight="bold")
    s.text(1515, 120, "Structure", FG, 30, weight="bold")
    s.text(1515, 160, "nix-config", YELLOW, 18)
    s.text(1515, 190, "nixpkgs 26.11", DIM, 14)
    s.text(1515, 212, "5 hosts · home-manager", DIM, 14)

    # --- flake.nix (centre) ----------------------------------------------------
    fx, fy, fw, fh = 690, 300, 440, 500
    s.line([(910, 244), (910, fy)], BLUE, sw=2.5)
    s.rect(fx, fy, fw, fh, stroke=FG, fill=PANEL, rx=18)
    s.text(fx + fw / 2, fy + 30, "flake.nix", FG, 17, "middle", "bold")
    s.line([(fx + 140, fy + 40), (fx + fw - 140, fy + 40)], BLUE, arrow=False, sw=1)
    y = fy + 70
    s.text(fx + 24, y, "nixosConfigurations = {", BLUE, 14)
    hosts = [("nixos-desktop", "awesome hyprland", GREEN), ("nixos-laptop", "sway", GREEN),
             ("nixos-console", "null  +jovian", ORANGE), ("nixos-server", "null  +homelab", ORANGE),
             ("winix", "null  +wsl  user cwiegand", ORANGE)]
    for i, (h, de, c) in enumerate(hosts):
        yy = y + 26 + i * 24
        s.text(fx + 44, yy, h, YELLOW, 13.5)
        s.text(fx + 200, yy, de, c, 13)
    y += 26 + 5 * 24 + 4
    s.text(fx + 24, y, "};", BLUE, 14)
    y += 34
    s.text(fx + 24, y, "specialArgs = {", BLUE, 14)
    for i, a in enumerate(["username   hostName   DE", "inputs     vars (server)"]):
        s.text(fx + 44, y + 24 + i * 22, a, PURPLE, 13.5)
    y += 24 + 2 * 22 + 4
    s.text(fx + 24, y, "} // attrs;", BLUE, 14)
    y += 34
    s.text(fx + 24, y, "modules = [ ./. ];   # default.nix", BLUE, 14)

    # ./. imports — the ports
    py0 = fy + fh - 96
    s.line([(fx + 20, py0 - 18), (fx + fw - 20, py0 - 18)], GRAY, arrow=False, sw=1)
    ports_l = [("./hosts", py0 + 6), ("./users", py0 + 34), ("./assets", py0 + 62)]
    ports_r = [("./modules", py0 + 6), ("home-manager", py0 + 34)]
    for lbl, yy in ports_l:
        s.text(fx + 40, yy + 5, lbl, FG, 13.5)
        s.dot(fx, yy, RED)
    for lbl, yy in ports_r:
        s.text(fx + fw - 40, yy + 5, lbl, FG, 13.5, "end")
        s.dot(fx + fw, yy, RED)
    s.text(fx + fw - 40, py0 + 67, "nixosModule", DIM, 11, "end")

    # --- hosts (left) ----------------------------------------------------------
    hx, hy, hw, hh = 30, 300, 600, 330
    panel(s, hx, hy, hw, hh, "./hosts", RED, note="imports ./${hostName}: machine-specific only")
    s.line([(fx, ports_l[0][1]), (650, ports_l[0][1]), (650, hy + 16), (hx + hw, hy + 16)], RED)
    s.chip(hx + 30, hy + 50, 150, "./${hostName}", PURPLE)
    host_rows = [
        ("desktop", "samba share · v4l2loopback · nix-ld"),
        ("laptop", "nvidia PRIME offload · lid · openssh"),
        ("console", "jovian steam · decky · plasma 6"),
        ("server", "zfs · mergerfs + snapraid · shares"),
        ("winix", "wsl.enable · defaultUser"),
    ]
    ty = hy + 92
    s.line([(hx + 44, hy + 78), (hx + 44, ty + 4 * 34 + 14)], PURPLE, arrow=False, sw=1.5)
    for i, (n, d) in enumerate(host_rows):
        yy = ty + i * 34
        s.line([(hx + 44, yy + 14), (hx + 62, yy + 14)], PURPLE, arrow=False, sw=1.5)
        s.chip(hx + 62, yy, 110, n, GREEN)
        s.text(hx + 186, yy + 19, d, DIM, 12.5)
    s.text(hx + 62, ty + 5 * 34 + 12, "hardware-configuration.nix + my.* toggles", DIM, 11.5, italic=True)
    s.text(hx + 62, ty + 5 * 34 + 30, "desktop: my.rgb · my.apps.workstation · my.apps.swtor", YELLOW, 11.5)

    # --- users / assets (left, under hosts) ------------------------------------
    ux, uy = 30, 650
    panel(s, ux, uy, 290, 150, "./users", RED)
    s.line([(fx, ports_l[1][1]), (660, ports_l[1][1]), (660, uy + 168), (ux + 145, uy + 168),
            (ux + 145, uy + 150)], RED)
    s.chip(ux + 24, uy + 50, 170, "./${username}", PURPLE)
    s.line([(ux + 109, uy + 78), (ux + 109, uy + 96)], PURPLE, sw=1.5)
    s.chip(ux + 24, uy + 98, 112, "charlie", GREEN)
    s.chip(ux + 146, uy + 98, 120, "cwiegand", GREEN)
    s.text(ux + 24, uy + 142, "personal git + ssh key", DIM, 10.5)
    s.text(ux + 170, uy + 142, "work (winix)", DIM, 10.5)

    ax = 340
    panel(s, ax, uy, 290, 150, "./assets", RED)
    s.line([(fx, ports_l[2][1]), (670, ports_l[2][1]), (670, uy + 40), (ax + 290, uy + 40)], RED)
    s.chip(ax + 24, uy + 50, 170, "wallpaper", GREEN)

    # --- modules/core (right) ---------------------------------------------------
    cx, cy, cwid, chh = 1190, 300, 600, 330
    panel(s, cx, cy, cwid, chh, "modules/core", RED, note="every host")
    s.line([(fx + fw, ports_r[0][1]), (1160, ports_r[0][1]), (1160, cy + 16), (cx, cy + 16)], RED)
    s.chip(cx + 30, cy + 54, 130, "./nix", RED)
    s.chip(cx + 30, cy + 92, 130, "./locale", RED)
    s.chip(cx + 30, cy + 130, 130, "./ssh", RED)
    s.chip(cx + 30, cy + 168, 130, "./boot/systemd", RED, dash="5 4")
    s.text(cx + 30, cy + 216, "systemd-boot only", DIM, 11.5)
    s.text(cx + 30, cy + 231, "when DE != null", DIM, 11.5)
    s.text(cx + 30, cy + 262, "ssh: hardening only;", DIM, 11.5)
    s.text(cx + 30, cy + 277, "hosts opt in to sshd", DIM, 11.5)
    s.chip(cx + 200, cy + 54, 150, "./cli", RED)
    s.text(cx + 200, cy + 102, "CLI only, safe on", DIM, 12)
    s.text(cx + 200, cy + 120, "headless hosts", DIM, 12)
    s.text(cx + 200, cy + 200, "dev: my.cli.dev.enable", YELLOW, 11.5)
    s.text(cx + 200, cy + 216, "direnv · LSPs · devcontainer", DIM, 11.5)
    s.text(cx + 200, cy + 150, "home-manager", DIM, 12)
    s.text(cx + 200, cy + 166, "sharedModules →", DIM, 12)
    s.line([(cx + 350, cy + 68), (cx + 390, cy + 68)], RED, arrow=False, sw=1.5)
    tools = ["fish", "fonts", "starship", "tmux", "nvim", "yazi", ("dev", YELLOW, "5 4")]
    left, right = tools[:4], tools[4:]
    tree(s, cx + 404, cy + 54, left, GREEN, 86, step=34, trunk=cy + 68)
    tree(s, cx + 504, cy + 54, right, GREEN, 76, step=34, trunk=cy + 68)
    s.line([(cx + 390, cy + 68), (cx + 490, cy + 68)], GREEN, arrow=False, sw=1.5)

    # --- legend (right, under core) --------------------------------------------
    lx, ly = 1190, 650
    s.rect(lx, ly, 600, 150, stroke=GRAY, fill=PANEL, rx=10)
    s.text(lx + 16, ly + 26, "Legend", FG, 15, weight="bold")
    leg = [(RED, None, "required, every host"), (GREEN, None, "module"),
           (PURPLE, None, "path from specialArgs"), (ORANGE, "5 4", "host-specific extra")]
    s.text(lx + 24, ly + 140, "yellow dashed = off unless the host sets a my.* option", YELLOW, 12)
    for i, (c, dash, lbl) in enumerate(leg):
        col, row = i % 2, i // 2
        x0, y0 = lx + 24 + col * 290, ly + 56 + row * 46
        s.line([(x0, y0 + 12), (x0 + 50, y0 + 12)], c, dash=dash)
        s.rect(x0 + 62, y0, 40, 24, stroke=c, fill=c, rx=5, fill_op=0.15, dash=dash)
        s.text(x0 + 114, y0 + 17, lbl, c, 13)

    # --- conditional modules (bottom) ------------------------------------------
    by = 870
    # banner from ./modules port down
    bx_port = fx + fw / 2
    s.line([(bx_port, fy + fh), (bx_port, by - 20)], GREEN, sw=2.5, arrow=False)
    s.line([(155, by - 20), (1210, by - 20)], GREEN, sw=2.5, arrow=False)
    s.rect(bx_port - 70, by - 36, 140, 30, stroke=GREEN, fill=BG, rx=15)
    s.text(bx_port, by - 16, "if DE != null", GREEN, 13, "middle")
    s.text(bx_port + 80, by - 46, "modules/default.nix", DIM, 11.5)

    # hardware
    x = 30
    panel(s, x, by, 250, 360, "./hardware", GREEN)
    s.line([(x + 125, by - 20), (x + 125, by)], GREEN)
    tree(s, x + 40, by + 54, ["audio", "bluetooth", "network", "nvidia", "printing",
                               ("rgb", YELLOW, "5 4")], GREEN, 160, trunk=by + 34)
    s.text(x + 40, by + 270, "nvidia: desktop dGPU,", DIM, 11.5)
    s.text(x + 40, by + 286, "laptop via PRIME", DIM, 11.5)
    s.text(x + 40, by + 310, "rgb: my.rgb.enable", YELLOW, 11.5)
    s.text(x + 40, by + 326, "(openrgb + liquidctl)", DIM, 11.5)

    # apps
    x = 300
    panel(s, x, by, 380, 360, "./apps", GREEN, note="+ mullvad, chrome, claude")
    s.line([(x + 190, by - 20), (x + 190, by)], GREEN)
    tree(s, x + 40, by + 54, ["discord", "firefox", "jetbrains", "libreoffice", "opencode",
                               "vscodium", "./terminal"], GREEN, 140, trunk=by + 34)
    s.text(x + 40, by + 300, "terminal: kitty · wezterm", DIM, 11.5)
    s.text(x + 40, by + 316, "ghostty", DIM, 11.5)
    s.chip(x + 210, by + 54, 140, "./gaming", GREEN)
    tree(s, x + 236, by + 92, ["steam", ("swtor", YELLOW, "5 4")], GREEN, 114, trunk=by + 82)
    s.text(x + 210, by + 172, "lutris · heroic", DIM, 11.5)
    s.text(x + 210, by + 188, "prism · parsec", DIM, 11.5)
    s.text(x + 210, by + 224, "my.apps.workstation", YELLOW, 12)
    tree(s, x + 236, by + 236, [("obs", YELLOW, "5 4"), ("onlyoffice", YELLOW, "5 4"),
                                 ("blender", YELLOW, "5 4")], YELLOW, 114, trunk=by + 232)

    # virt
    x = 700
    panel(s, x, by, 230, 360, "./virt", GREEN)
    s.line([(x + 115, by - 20), (x + 115, by)], GREEN)
    tree(s, x + 40, by + 54, ["ddev", "docker", "kubernetes", "libvirt", "podman", "waydroid"], GREEN, 150, trunk=by + 34)
    s.text(x + 20, by + 274, "loads on every host;", YELLOW, 11.5)
    s.text(x + 20, by + 290, "my.virt.* default on", YELLOW, 11.5)
    s.text(x + 20, by + 306, "where DE != null", YELLOW, 11.5)
    s.text(x + 20, by + 332, "winix: docker (rootful),", DIM, 11)
    s.text(x + 20, by + 346, "podman, kubernetes", DIM, 11)

    # ./${DE}
    x = 950
    panel(s, x, by, 520, 360, "./${DE}", PURPLE, note="one module per entry in DE")
    s.line([(x + 260, by - 20), (x + 260, by)], PURPLE)
    cols = [
        ("awesome", "X11 · ly", ["betterlockscreen", "config", "dunst", "flameshot", "picom", "polybar", "rofi"]),
        ("hyprland", "wayland", ["hy3", "waybar", "rofi", "swaync", "wlogout", "swaylock"]),
        ("sway", "greetd", ["waybar", "mako", "rofi", "swaylock"]),
    ]
    for i, (name, sub, kids) in enumerate(cols):
        x0 = x + 24 + i * 166
        s.chip(x0, by + 50, 150, name, GREEN, size=14)
        s.text(x0 + 75, by + 96, sub, DIM, 11.5, "middle")
        tree(s, x0 + 30, by + 108, kids, GREEN, 120, step=32, h=26, size=12, trunk=by + 78)
    s.text(x + 24, by + 346, "desktop: awesome + hyprland   laptop: sway", DIM, 11.5)

    # extras
    x = 1490
    panel(s, x, by, 300, 360, "extra modules", ORANGE, dash="6 4")
    s.text(x + 16, by + 56, "added per host in flake.nix", DIM, 11.5)
    s.text(x + 16, by + 82, "nixos-server", YELLOW, 13)
    tree(s, x + 40, by + 92, [("modules/homelab", ORANGE, "5 4"), ("modules/agenix", ORANGE, "5 4")],
         ORANGE, 220, trunk=by + 88)
    s.text(x + 40, by + 178, "zfs-root · email · mover", DIM, 11)
    s.text(x + 40, by + 194, "podman · secrets · 17 services", DIM, 11)
    s.text(x + 16, by + 228, "nixos-console", YELLOW, 13)
    tree(s, x + 40, by + 238, [("jovian-nixos", ORANGE, "5 4")], ORANGE, 220, trunk=by + 234)
    s.text(x + 16, by + 296, "winix", YELLOW, 13)
    tree(s, x + 40, by + 306, [("NixOS-WSL", ORANGE, "5 4")], ORANGE, 100, trunk=by + 302)
    s.chip(x + 150, by + 306, 110, "modules/wsl", ORANGE, dash="5 4")
    s.text(x + 150, by + 352, "sway · nix-ld", DIM, 10.5)

    s.save("flake-structure.svg")


# ---------------------------------------------------------------------------
# Diagram 2: hosts / profiles
# ---------------------------------------------------------------------------
def kv_table(s, x, y, rows, key_w, val_w, row_h=27, val_colors=None):
    h = len(rows) * row_h + 14
    s.rect(x, y, key_w + val_w, h, stroke=GRAY, fill=BG, rx=10)
    s.line([(x + key_w, y), (x + key_w, y + h)], GRAY, arrow=False, sw=1)
    palette = val_colors or [RED, YELLOW, GREEN, AQUA, PURPLE, BLUE, ORANGE]
    for i, (k, v) in enumerate(rows):
        yy = y + 26 + i * row_h
        s.text(x + 12, yy, k, FG, 13.5)
        s.text(x + key_w + 12, yy, v, palette[i % len(palette)], 13.5)
    return y + h


def host_card(s, x, y, w, h, title, sub, color=BLUE, dash=None):
    s.rect(x, y, w, h, stroke=color, fill=PANEL, rx=14, dash=dash, sw=2)
    s.rect(x, y, w, 56, stroke=color, fill=color, rx=14, dash=dash, fill_op=0.12)
    # little nix-ish snowflake glyph made of lines
    gx, gy = x + 34, y + 28
    for k in range(6):
        import math
        a = math.radians(k * 60)
        s.add(f'<line x1="{gx}" y1="{gy}" x2="{gx + 15 * math.cos(a):.1f}" y2="{gy + 15 * math.sin(a):.1f}" '
              f'stroke="{color}" stroke-width="3.5" stroke-linecap="round"/>')
    s.text(x + w / 2, y + 35, title, FG, 18, "middle", "bold")
    if sub:
        s.text(x + w - 18, y + 35, sub, DIM, 13, "end")


def section(s, x, y, w, title, color=BLUE):
    s.line([(x, y), (x + w, y)], color, arrow=False, sw=1)
    s.text(x + 22, y + 28, title, color, 15)


def module_chips(s, x, y, w, mods):
    pad, gap = 26, 24
    total = lambda: sum(tw(m, 13) + pad for m, _ in mods) + gap * (len(mods) - 1)
    if total() > w - 40:
        pad, gap = 16, 18
    cx = x + (w - total()) / 2
    for i, (m, c) in enumerate(mods):
        mw = tw(m, 13) + pad
        s.chip(cx, y, mw, m, c, h=32, dash="5 4" if c == ORANGE else None)
        cx += mw
        if i < len(mods) - 1:
            s.text(cx + gap / 2, y + 21, "+", DIM, 15, "middle")
            cx += gap


def hosts_diagram():
    W, H = 1820, 1330
    s = SVG(W, H)

    # --- desktop -------------------------------------------------------------
    x, y, w, h = 30, 30, 820, 640
    host_card(s, x, y, w, h, "desktop", "nixos-desktop", BLUE)
    s.text(x + 30, y + 86, "System", FG, 15)
    s.text(x + 330, y + 86, "Specs", FG, 15)
    kv_table(s, x + 22, y + 98, [("user", "charlie"), ("host", "desktop"), ("kernel", "6.18"),
                                  ("shell", "fish"), ("login", "ly"), ("de/wm", "awesome+hyprland")],
             78, 210)
    kv_table(s, x + 326, y + 98, [("CPU", "Ryzen 7 9800X3D"), ("Cores", "8c / 16t"), ("RAM", "64 GB"),
                                   ("GPU", "RTX 5070 Ti"), ("vRAM", "16 GB"), ("Disk", "2 TB NVMe")],
             78, 394, val_colors=[YELLOW, GREEN, RED, GREEN, PURPLE, BLUE])
    section(s, x, y + 290, w, "Display Configuration")
    # real layout from `hyprctl monitors`, scaled
    mons = [  # x, y, w, h (logical, after rotation), label, hz, name
        (0, 548, 1080, 1920, "1080×1920", "60Hz", "Huawei AD80HW"),
        (1080, 0, 2560, 1080, "2560×1080", "60Hz", "LG UltraWide"),
        (1080, 1080, 2560, 1440, "2560×1440", "180Hz", "LG UltraGear"),
    ]
    sc = 0.09
    ox = x + (w - 3640 * sc) / 2
    oy = y + 326
    for mx, my, mw, mh, lbl, hz, name in mons:
        rx, ry, rw, rh = ox + mx * sc, oy + my * sc, mw * sc - 4, mh * sc - 4
        s.rect(rx, ry, rw, rh, stroke=FG, fill=BG, rx=8, sw=1.2)
        s.text(rx + rw / 2, ry + rh / 2 - 8, lbl, FG, 12.5, "middle")
        s.text(rx + rw / 2, ry + rh / 2 + 9, hz, YELLOW if hz != "60Hz" else DIM, 12, "middle")
        s.text(rx + rw / 2, ry + rh / 2 + 26, name, DIM, 10.5, "middle")
    section(s, x, y + 560, w, "Modules")
    module_chips(s, x, y + 596, w, [("core", RED), ("apps", GREEN), ("hardware", GREEN), ("virt", GREEN),
                                    ("awesome", PURPLE), ("hyprland", PURPLE)])

    # --- laptop --------------------------------------------------------------
    x, y, w, h = 880, 30, 440, 640
    host_card(s, x, y, w, h, "laptop", "nixos-laptop", BLUE)
    s.text(x + 30, y + 86, "System", FG, 15)
    kv_table(s, x + 22, y + 98, [("user", "charlie"), ("host", "laptop"), ("shell", "fish"),
                                  ("login", "greetd + tuigreet"), ("de/wm", "sway")], 78, 318)
    s.text(x + 30, y + 266, "Hardware (from config)", FG, 15)
    kv_table(s, x + 22, y + 278, [("CPU", "Intel"), ("GPU", "Intel iGPU"), ("dGPU", "NVIDIA, PRIME offload"),
                                   ("power", "ppd + thermald"), ("lid", "suspend")], 78, 318,
             val_colors=[YELLOW, GREEN, GREEN, AQUA, BLUE])
    s.rect(x + 22, y + 446, w - 44, 92, stroke=GRAY, fill="none", rx=10, dash="3 4")
    s.text(x + 40, y + 474, "Run games on the dGPU with", DIM, 13)
    s.text(x + 40, y + 496, "`nvidia-offload <cmd>`.", AQUA, 13)
    s.text(x + 40, y + 518, "sshd on, key from users/charlie.", DIM, 13)
    section(s, x, y + 560, w, "Modules")
    module_chips(s, x, y + 596, w, [("core", RED), ("apps", GREEN), ("hardware", GREEN), ("virt", GREEN),
                                    ("sway", PURPLE)])

    # --- console -------------------------------------------------------------
    x, y, w, h = 1350, 30, 440, 640
    host_card(s, x, y, w, h, "console", "nixos-console", BLUE)
    s.text(x + 30, y + 86, "System", FG, 15)
    kv_table(s, x + 22, y + 98, [("user", "charlie"), ("host", "console"), ("shell", "fish"),
                                  ("login", "sddm autologin"), ("de/wm", "Steam gamescope")], 78, 318)
    s.text(x + 30, y + 266, "Hardware", FG, 15)
    kv_table(s, x + 22, y + 278, [("board", "B450I ITX"), ("CPU", "AMD"), ("GPU", "AMD (amdgpu)"),
                                   ("disk", "NVMe + 489 GB HDD")], 78, 318,
             val_colors=[YELLOW, YELLOW, GREEN, BLUE])
    s.rect(x + 22, y + 420, w - 44, 118, stroke=GRAY, fill="none", rx=10, dash="3 4")
    s.text(x + 40, y + 448, "Boots straight into Steam game", DIM, 13)
    s.text(x + 40, y + 470, "mode. Plasma 6 is the desktop", DIM, 13)
    s.text(x + 40, y + 492, "session. Decky Loader, Jellyfin,", DIM, 13)
    s.text(x + 40, y + 514, "WireGuard toggle.", DIM, 13)
    section(s, x, y + 560, w, "Modules")
    module_chips(s, x, y + 596, w, [("core", RED), ("jovian-nixos", ORANGE)])

    # --- server ----------------------------------------------------------------
    x, y, w, h = 30, 700, 820, 600
    host_card(s, x, y, w, h, "server", "nixos-server · deploy-rs", BLUE)
    s.text(x + 30, y + 86, "System", FG, 15)
    kv_table(s, x + 22, y + 98, [("user", "charlie"), ("host", "server"), ("shell", "fish"),
                                  ("access", "ssh (key only)"), ("de/wm", "none")], 78, 210)
    s.text(x + 330, y + 86, "Storage", FG, 15)
    kv_table(s, x + 326, y + 98, [("root", "ZFS, wiped each boot"), ("keep", "/persist"),
                                   ("data", "data1 + data2 (mergerfs)"), ("parity", "snapraid"),
                                   ("cache", "/mnt/cache + mover")], 78, 394,
             val_colors=[AQUA, AQUA, BLUE, PURPLE, YELLOW])
    section(s, x, y + 270, w, "Services (podman + traefik)")
    svcs = ["traefik", "nextcloud", "immich", "jellyfin", "paperless-ngx", "vaultwarden", "arr",
            "qbittorrent", "grafana", "monitoring", "homepage", "filebrowser", "pingvin-share",
            "timetagger", "rreading-glasses", "redirects", "alvidaa"]
    cx0, cy0, cx = x + 26, y + 316, x + 26
    for sv in svcs:
        sw = tw(sv, 12.5) + 22
        if cx + sw > x + w - 26:
            cx, cy0 = cx0, cy0 + 38
        s.chip(cx, cy0, sw, sv, GREEN, h=28, size=12.5)
        cx += sw + 10
    s.text(x + 26, cy0 + 60, "secrets via agenix · alerts via email", DIM, 12.5)
    section(s, x, y + 500, w, "Modules")
    module_chips(s, x, y + 536, w, [("core", RED), ("homelab", ORANGE), ("agenix", ORANGE)])

    # --- winix (WSL) -----------------------------------------------------------
    x, y, w, h = 880, 700, 440, 600
    host_card(s, x, y, w, h, "winix", "WSL · work", PURPLE, dash="6 5")
    s.text(x + 30, y + 86, "System", FG, 15)
    kv_table(s, x + 22, y + 98, [("user", "cwiegand"), ("host", "winix"), ("shell", "fish"),
                                  ("de/wm", "sway in WSLg"), ("git", "work identity")], 78, 318)
    s.rect(x + 22, y + 272, w - 44, 136, stroke=GRAY, fill="none", rx=10, dash="3 4")
    s.text(x + 40, y + 300, "Work laptop, made to match the desktop.", DIM, 13)
    s.text(x + 40, y + 322, "`start-sway` runs the laptop's sway", DIM, 13)
    s.text(x + 40, y + 344, "config nested in WSLg (rofi, waybar).", DIM, 13)
    s.text(x + 40, y + 366, "docker + kind + podman, devcontainers,", DIM, 13)
    s.text(x + 40, y + 388, "IntelliJ remote dev via nix-ld.", DIM, 13)
    section(s, x, y + 500, w, "Modules", PURPLE)
    module_chips(s, x, y + 536, w, [("core", RED), ("virt", GREEN), ("sway", PURPLE), ("wsl", ORANGE)])

    # --- shared module key -------------------------------------------------------
    x, y, w, h = 1350, 700, 440, 600
    s.rect(x, y, w, h, stroke=BLUE, fill=PANEL, rx=14, sw=2)
    s.text(x + 22, y + 36, "What the modules bring", BLUE, 16, weight="bold")
    rows = [
        ("core", RED, ["nix · locale · ssh hardening", "fish starship tmux nvim yazi", "jetbrains mono nerd font"]),
        ("apps", GREEN, ["firefox discord vscodium jetbrains", "kitty wezterm ghostty", "steam lutris heroic (+swtor)"]),
        ("hardware", GREEN, ["pipewire bluetooth network", "nvidia printing rgb"]),
        ("virt", GREEN, ["kind/k8s libvirt podman", "waydroid"]),
        ("awesome · hyprland · sway", PURPLE, ["window manager, bar,", "launcher, lock, notifications"]),
        ("homelab", ORANGE, ["zfs-root, podman services,", "traefik, secrets, mover"]),
    ]
    yy = y + 76
    for name, c, lines in rows:
        s.rect(x + 22, yy - 16, 6, 18 + 20 * len(lines), stroke=c, fill=c, rx=3)
        s.text(x + 40, yy, name, c, 14, weight="bold")
        for j, ln in enumerate(lines):
            s.text(x + 40, yy + 21 + j * 20, ln, DIM, 12.5)
        yy += 36 + 20 * len(lines)

    s.save("hosts.svg")


if __name__ == "__main__":
    flake_structure()
    hosts_diagram()
