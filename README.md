# Sanaei Subscription Template

![Repository](https://img.shields.io/badge/GitHub-Repository-181717?style=for-the-badge&logo=github)
![Responsive](https://img.shields.io/badge/Layout-Responsive-2ea44f?style=for-the-badge)
![Bilingual](https://img.shields.io/badge/Languages-FA%20%7C%20EN-4078c0?style=for-the-badge)

A modern, bilingual subscription page for Sanaei, 3x-ui, and X-UI panels.

[Persian guide](README_FA.md) | [Telegram channel](https://t.me/proxystore11) | [Private Telegram](https://t.me/proxystoreadmin)

## What This Template Does

Instead of showing users a raw subscription response, the template presents it as a clear dashboard: traffic usage, expiration date, configurations, QR codes, and quick import actions.

The panel renders the template with Go `html/template` and fills in the subscription data (`{{ .subUrl }}`, `{{ .links }}`, `{{ .used }}`, and so on). The page then works entirely in the browser—no external service is used for QR codes, copying, or status display.

## Features

- Persian and English interface with full RTL support; the choice is saved in the browser
- Dark and light themes with system preference detection; the choice is saved in the browser
- Responsive layout for Android, iPhone, Windows, tablets, and desktop browsers
- Traffic usage ring with unlimited, warning (50%+), quota-exceeded (80%+), and over-limit states
- Expiration date, remaining time, last connection, and live online status
- Quick actions: copy Clash URL, copy JSON URL, subscription QR, support link
- One-click import buttons for supported Android, iOS, and Windows apps
- Configurations grouped by protocol, with search, protocol filter, copy, QR, and copy-all
- Live status refresh every 10 seconds via `?format=info` (when the panel supports it)
- Announcement banner and custom page title from the panel settings
- Custom logo from `/sub/assets/logo.png` when available; otherwise an inline SVG shield icon (no embedded or external logo image)
- QR codes are generated locally in the browser

## Screenshots

### Persian Interface, Light Theme

![Persian light theme preview](preview-fa-light.png)

### English Interface, Dark Theme

![English dark theme preview](preview-en-dark.png)

## What Subscribers See

### Subscription Status

- **Subscription status:** shows whether the subscription is active.
- **Live connection:** shows whether a connection is currently detected.
- **User ID:** shows the user identity supplied by the panel.

### Traffic Usage

- **Used:** traffic consumed so far.
- **Remaining:** traffic left in the subscription.
- **Total:** the subscription limit.
- **Usage ring:** a visual percentage indicator. Unlimited subscriptions use a full cyan ring; 50% or more turns the ring amber (warning) and 80% or more turns it red.

### Expiration And Activity

- **Expiration:** the expiration date. With the Persian interface the date is shown in the Persian calendar unless the panel's calendar setting is Gregorian.
- **Last online:** the last connection time, or "Never".
- **Remaining time:** days, hours, and minutes left, or "Expired".
- Unlimited or non-expiring values are shown clearly instead of an incorrect date.

### Quick Actions

- **Copy Clash URL:** copies the Clash subscription URL.
- **Copy JSON URL:** copies the JSON subscription URL.
- **Subscription QR:** opens a QR code for the subscription URL (generated in the browser).
- **Support:** opens the support link configured in the panel. The button is hidden when the panel provides no support URL.

### Quick Import With the Subscription URL

When the panel provides a subscription URL, the quick import area can offer direct import buttons. The app must be installed on the device for its button to work.

- **Android:** v2rayNG, Hiddify, Happ, V2Box, and Incy.
- **iOS:** Hiddify, Happ, V2Box, Incy, Streisand, and Shadowrocket.
- **Windows:** Hiddify and Happ.

### Configurations

Configurations are grouped by protocol (VLESS, VMess, Trojan, Shadowsocks, ShadowsocksR, Hysteria, Hysteria 2, TUIC, Telegram proxy, HTTP/HTTPS, and unknown). Open a configuration to view its full URL, copy it, or create a QR code. Use the search box and protocol filters to find a specific configuration, or copy all of them at once.

When the interface language is switched, the configuration names (decoded from the link labels) are shown again in the new language where applicable.

### Announcement

If the panel has an announcement configured (`Subscription -> Announce`), it is shown at the top of the page.

### Popular Apps

A list of recommended apps with official download links for Android, iOS, and Windows (v2rayNG, Hiddify, Happ, V2Box, Incy, Streisand, Shadowrocket, v2rayN, Nekoray).

### Language And Theme

The two switches in the top bar change the interface language (FA/EN) and the theme (dark/light). Both choices are stored in the browser's local storage.

## Requirements

### Server

- A Linux server with Sanaei, 3x-ui, or X-UI installed
- SSH access with `root` or `sudo` permission
- `bash` (the installer uses bash features such as `[[ ]]` and arrays; dash/sh is not enough)
- `curl` or `wget`
- Standard coreutils/binutils tools: `mktemp`, `grep`, `wc`, `date`, `cp`, `mv`, `chmod`
- Outbound HTTPS access from the server to `raw.githubusercontent.com` (or a mirror, see Troubleshooting)

### Network And Ports

- The installer does not open any port and the template does not run a service of its own.
- The page is served by the panel on the panel's existing subscription port and path (the path is configured in the panel, usually `/sub/`).
- HTTPS is strongly recommended: browsers only allow the modern clipboard API in a secure context, and opening `tg:`/app links is more reliable. On plain HTTP the copy buttons fall back to a legacy copy method, which some mobile browsers block.
- The page loads the Vazirmatn font from `fonts.googleapis.com` / `fonts.gstatic.com`. If the visitor cannot reach Google Fonts, the page falls back to Tahoma/Arial and still works.

## Installation

### 1. Run The Installer

Run this single command as `root` on the Linux server:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/miladfaryad11/sanaei-sub-template/main/install.sh)
```

From Windows, run the same command in WSL or in an SSH terminal connected to the Linux server.

### 2. What The Installer Does

1. Downloads the latest `sub.html` from the repository's `main` branch.
2. Validates the download: not empty, at most 5 MB, contains the HTML document and the template data block (`id="server-subUrl"`).
3. Creates the destination directory (default `/etc/x-ui/sub`) and an empty `assets` subfolder for an optional custom logo. Existing files in `assets/` are never overwritten or removed.
4. If a previous `sub.html` exists, copies it to `sub.html.bak.YYYYMMDD-HHMMSS` in the same directory (a numeric suffix is added if a backup with the same timestamp already exists).
5. Writes the new file inside the destination directory and moves it into place with an atomic rename, with mode `0644`.

Installed file:

```text
/etc/x-ui/sub/sub.html
```

### Installer Options

```text
sudo bash install.sh                 # default URL and /etc/x-ui/sub
sudo bash install.sh --url URL       # download from another URL (or a mirror)
sudo bash install.sh --dir /path     # install into another absolute directory
sudo bash install.sh --help
```

- `--url URL` and `--url=URL` both work. The URL must start with `http://` or `https://`.
- `--dir DIR` and `--dir=DIR` both work. `DIR` must be an absolute path, must not be `/`, and must not contain `.` or `..` segments.
- The environment variable `TEMPLATE_URL` can be used instead of `--url`:

```bash
TEMPLATE_URL=https://raw.githubusercontent.com/miladfaryad11/sanaei-sub-template/main/sub.html bash install.sh
```

### Running As A Non-Root User

- If the script is started from a file (`bash install.sh`) and you are not root, it re-runs itself with `sudo` and keeps your arguments.
- If it is started from a pipe or process substitution (`bash <(curl ...)` or `curl ... | bash`), it cannot re-run itself because the script no longer exists as a file. Run it as root instead:

```bash
curl -fsSL https://raw.githubusercontent.com/miladfaryad11/sanaei-sub-template/main/install.sh | sudo bash -s
```

or save it first:

```bash
curl -fsSL https://raw.githubusercontent.com/miladfaryad11/sanaei-sub-template/main/install.sh -o install.sh
sudo bash install.sh
```

### 3. Point The Panel At The Template

1. Open the panel settings.
2. Go to **Settings -> Subscription -> Information**.
3. Find **Subscription page template folder** (called **Sub Theme Directory** in newer 3x-ui versions).
4. Set it to the install directory:

```text
/etc/x-ui/sub
```

5. Save the settings and open a subscription link again.

The panel looks for `sub.html` (preferred) or `index.html` inside that folder, renders it with the subscription data, and serves the result. Changes to the file are picked up automatically.

## Changing The Domain Or Subscription URL

The template does not store a domain. The subscription URL comes from the panel itself: the host/domain, port, and path that the panel builds when it creates the subscription link. The page only displays what the panel puts into it (`{{ .subUrl }}`, `{{ .subJsonUrl }}`, `{{ .subClashUrl }}`).

To change the domain your subscribers use, change it in the panel (host settings and the subscription/panel domain, and your reverse proxy or DNS if you use one), not in `sub.html`. The template then uses the new URL automatically because the panel re-renders the page on every request.

## Changing The Logo

### Default Logo

The page has no embedded or external logo image. If the custom logo file is available it is shown; otherwise the logo slot shows an inline SVG shield icon (a check mark inside a shield) colored with the theme accent, so it matches both light and dark themes. Nothing is fetched from the internet for the logo and the page adds no extra bytes for a default image.

### Custom Logo File

The page first tries to load a custom logo from this browser URL (a root-relative path, independent of the subscription link):

```text
/sub/assets/logo.png
```

For the default install directory, put your file here:

```text
/etc/x-ui/sub/assets/logo.png
```

Example commands:

```bash
sudo mkdir -p /etc/x-ui/sub/assets
sudo cp /path/to/my-logo.png /etc/x-ui/sub/assets/logo.png
sudo chmod 0644 /etc/x-ui/sub/assets/logo.png
```

How it behaves:

1. The page requests `/sub/assets/logo.png` from the same host and port as the subscription page, i.e. `https://<panel-host>/sub/assets/logo.png` — regardless of how many segments the subscription link has (for example `/sub/<id>` or `/sub/<name>/<id>`). The server file `/etc/x-ui/sub/assets/logo.png` is a filesystem path and is only reachable in the browser through a web URL like that one.
2. If the image loads, it is shown in the logo slot.
3. If the file is missing, is not an image, or cannot be reached, the page silently shows the inline SVG shield icon instead. The page never breaks and never shows a broken image or an empty logo slot because of a missing logo.

**Important:** the panel's subscription service only serves the rendered `sub.html`; it does not serve other files from the template folder. If `/sub/assets/logo.png` is not reachable through your proxy, the page will simply keep showing the inline SVG shield. To make the custom file reachable, expose it with nginx in front of the subscription service:

```nginx
# The subscription service must be moved to another local port (for example 2097)
# in the panel settings, because nginx now listens on the public subscription port.
server {
    listen 2096 ssl;
    server_name <panel-host>;

    ssl_certificate     /path/to/fullchain.pem;
    ssl_certificate_key /path/to/privkey.pem;

    location ^~ /sub/assets/ {
        alias /etc/x-ui/sub/assets/;
        autoindex off;
        try_files $uri =404;
        types { image/png png; image/webp webp; image/jpeg jpg jpeg; image/gif gif; image/svg+xml svg; }
        add_header Cache-Control "public, max-age=3600";
    }

    location / {
        proxy_pass https://127.0.0.1:2097;   # or http://127.0.0.1:2097, whichever the sub service speaks
        proxy_ssl_verify off;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto https;
    }
}
```

If you use a different subscription path (not `/sub/`), adjust the location to match. The logo check and fallback work either way.

**Supported formats:** any image format the browser displays in an `<img>` element—PNG, SVG, WebP, JPEG, GIF. A PNG or SVG with a transparent background looks best.

**Recommended size:** the logo slot is a 56×56 CSS-pixel circle (48×48 on small screens) and the image is scaled with `object-fit: contain` inside a 50% border-radius mask. A square image of 128×128 or 256×256 pixels is ideal; the fallback shield is a 24×24 SVG drawn in the theme accent color. Resize large files, for example with ImageMagick:

```bash
magick /path/to/my-logo.png -resize 256x256 -strip /etc/x-ui/sub/assets/logo.png
```

or to WebP (change `CUSTOM_LOGO_SRC` to `/sub/assets/logo.webp`):

```bash
cwebp -q 85 -resize 256 256 /path/to/my-logo.png -o /etc/x-ui/sub/assets/logo.webp
```

**Using a different path:** open `sub.html`, find this line near the top of the script, and change the value:

```js
var CUSTOM_LOGO_SRC = "/sub/assets/logo.png";
```

Set it to another same-origin path (root-relative like `/sub-assets/logo.png`, or relative to the folder above the subscription id like `assets/logo.png`), or to `""` to always use the inline SVG shield.

### Changing The Fallback Shield

If you prefer not to host a separate file at all, edit the inline SVG instead. In `sub.html`, the `<svg id="brandFallback">` element holds the fallback icon (a shield with a check mark). Replace its `<path>` elements with the paths of any other 24×24 SVG icon; it uses `currentColor`, so it automatically follows the light and dark theme accent color. No server configuration is needed.

## Telegram Channel, Admin ID And Support Link

- **Telegram channel:** [@proxystore11](https://t.me/proxystore11) — https://t.me/proxystore11
- **Private messages (admin):** [@proxystoreadmin](https://t.me/proxystoreadmin) — https://t.me/proxystoreadmin

The **Support** button on the subscription page does not use these links directly. It opens the support URL configured in the panel (`{{ .subSupportUrl }}`, for example `Subscription -> Information -> Support link`). Set it to `https://t.me/proxystoreadmin` (or your own support contact) to make the button open Telegram. If the panel has no support URL, the button is hidden.

To change the links shown in this guide, edit the two links at the top of `README.md` and `README_FA.md` and the two lines in the "Telegram Support" section at the bottom of both files.

## Updating The Template

Run the same install command again. The installer downloads the latest `sub.html`, backs up the current file with a timestamp, validates the new file, and replaces it atomically. No panel restart is needed; the page reloads with the new template on the next subscription request.

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/miladfaryad11/sanaei-sub-template/main/install.sh)
```

## Troubleshooting

### The installer fails with `curl: (6) Could not resolve host: -o` or `URL rejected: No host part in the URL`

This is an argument-order problem in the installer's `download()` function (an older version of the script), not a network problem. In `curl`, every argument after `--` is treated as a URL, so `-o` and the output file path are requested as if they were hosts. The curl line must put `-o` before `--` and the URL last:

```bash
curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 --max-time 120 \
  --proto '=http,https' --proto-redir '=http,https' \
  -o "$output_file" -- "$source_url"
```

Download the current `install.sh` again (see Installation) or fix your local copy:

```bash
sed -i 's|-- "$source_url" -o "$output_file"|-o "$output_file" -- "$source_url"|' install.sh
```

### `Could not resolve host: raw.githubusercontent.com` (real DNS failure)

Check DNS on the server:

```bash
cat /etc/resolv.conf
getent ahostsv4 raw.githubusercontent.com
nslookup raw.githubusercontent.com 8.8.8.8
curl -vI --max-time 20 https://raw.githubusercontent.com
```

- If `nslookup ... 8.8.8.8` works but `getent` does not, fix `/etc/resolv.conf` (for example add `nameserver 8.8.8.8` or `nameserver 1.1.1.1`).
- If DNS cannot be fixed, install from a mirror instead (see below).

### Download is blocked or times out (firewall / filtering)

Use a proxy with curl (the installer's curl honours the standard proxy environment variables):

```bash
https_proxy=http://PROXY_HOST:PORT bash <(curl -x http://PROXY_HOST:PORT -fsSL https://raw.githubusercontent.com/miladfaryad11/sanaei-sub-template/main/install.sh)
```

Or use the jsDelivr mirror of this repository:

```bash
curl -fsSL https://cdn.jsdelivr.net/gh/miladfaryad11/sanaei-sub-template@main/install.sh -o install.sh
sudo bash install.sh --url https://cdn.jsdelivr.net/gh/miladfaryad11/sanaei-sub-template@main/sub.html
```

### `Error: root or sudo access is required` or `root access is required. This script was started from a pipe...`

The script needs root. When it is started with `bash <(curl ...)` it cannot re-run itself with `sudo`. Run it as root, or use:

```bash
curl -fsSL https://raw.githubusercontent.com/miladfaryad11/sanaei-sub-template/main/install.sh | sudo bash -s
```

### `Error: Could not create directory: /etc/x-ui/sub` or `Could not create a temporary file in`

Check permissions and disk space:

```bash
ls -ld /etc/x-ui /etc/x-ui/sub
df -h /etc
sudo mkdir -p /etc/x-ui/sub && sudo chown root:root /etc/x-ui/sub && sudo chmod 0755 /etc/x-ui/sub
```

The installed `sub.html` must be readable by the user the panel runs as (the installer sets `0644`).

### `Error: The downloaded file is not a subscription template` or `is not valid HTML`

The URL returned an error page instead of `sub.html`. Check what the URL returns:

```bash
curl -fsSL -o /tmp/sub.html -w 'code=%{http_code} size=%{size_download}\n' https://raw.githubusercontent.com/miladfaryad11/sanaei-sub-template/main/sub.html
grep -c 'id="server-subUrl"' /tmp/sub.html
```

### The subscription page still looks like the panel's default page

- Confirm the **Subscription page template folder** / **Sub Theme Directory** setting points to the exact directory that contains `sub.html` (`/etc/x-ui/sub`).
- Confirm the file name is `sub.html` or `index.html`.
- The panel falls back to its built-in page if the template fails to parse; check the panel log for a message about the custom template.

### The page shows literal `{{ .subUrl }}` or `{{ .used }}`

The template file was opened directly (for example in a browser or as a static file) instead of being served by the panel, or the panel version does not provide that variable. Open the subscription link from the panel; the panel fills the values in. Unknown or missing values are ignored by the page.

### The custom logo is not shown (the default brand logo appears instead)

The file `/etc/x-ui/sub/assets/logo.png` is a filesystem path, not a URL. The browser requests it at `https://<panel-host>/sub/assets/logo.png` (same host and port as the subscription page, path `/sub/assets/logo.png`). The panel's subscription service does not serve files from the template folder, so without a reverse-proxy rule this URL returns 404 and the page silently keeps the built-in logo. Check it on the server:

```bash
ls -l /etc/x-ui/sub/assets/logo.png
file /etc/x-ui/sub/assets/logo.png
stat -c '%a %U:%G %n' /etc/x-ui /etc/x-ui/sub /etc/x-ui/sub/assets /etc/x-ui/sub/assets/logo.png
curl -sS -o /dev/null -D - https://<panel-host>/sub/assets/logo.png | head -15
```

- `curl` must return `200` with `Content-Type: image/png` (or `image/svg+xml`, `image/webp`, `image/jpeg`). `404` means the URL is not routed to the folder: add the reverse-proxy rule from "Changing The Logo" (nginx `location /sub/assets/`), or change `CUSTOM_LOGO_SRC` in `sub.html` to a path your server does serve.
- Permissions: the file must be world-readable (`0644`) and the directories traversable (`0755`):

```bash
sudo chmod 0755 /etc/x-ui/sub /etc/x-ui/sub/assets
sudo chmod 0644 /etc/x-ui/sub/assets/logo.png
```

- The file name is case-sensitive on Linux: `logo.png` works, `Logo.png` or `logo.PNG` does not.
- If you serve the logo under a different path, also change `CUSTOM_LOGO_SRC` in `sub.html` to that path; the default `/sub/assets/logo.png` is root-relative and works for any subscription link shape (including `/sub/<name>/<id>`).
- If the panel or a CDN sits in front and caches the 404, purge the cache or reload with a hard refresh (Ctrl+F5).

### Copy buttons do not work

Clipboard access in modern browsers requires HTTPS (a secure context). On plain HTTP the page falls back to a legacy copy method that some mobile browsers block. Serve the subscription page over HTTPS.

### Live status does not refresh

The page polls `<subscription URL>?format=info` every 10 seconds. If your panel version does not answer that request with JSON, the page simply keeps showing the values rendered when it was loaded.

### QR codes do not open

QR codes are drawn on a `<canvas>` in the browser; very long configuration links that do not fit in a QR code show a message instead. For the subscription QR, the page falls back to the subscription URL when a single configuration is too long.

## Uninstalling Or Reverting

### Revert To The Previous Version

Each install leaves a timestamped backup next to the template:

```bash
ls -l /etc/x-ui/sub/sub.html.bak.*
sudo cp -a /etc/x-ui/sub/sub.html.bak.YYYYMMDD-HHMMSS /etc/x-ui/sub/sub.html
```

### Disable The Custom Template

Clear the **Subscription page template folder** / **Sub Theme Directory** setting in the panel and save. The panel then serves its built-in subscription page again.

### Remove Everything The Installer Added

```bash
sudo rm -rf /etc/x-ui/sub
```

Then clear the template folder setting in the panel as above. Nothing else on the server (panel, database, certificates) is modified by the installer.

## Reporting Bugs And Feature Requests

Please open an Issue for a bug or feature request:

[Create a GitHub Issue](https://github.com/miladfaryad11/sanaei-sub-template/issues/new/choose)

Include:

- Panel name and version
- Browser, operating system, and device
- Exact steps to reproduce the problem
- What you expected and what actually happened
- A screenshot or short screen recording when useful
- The relevant error message

Never publish a complete private subscription URL. Remove its token or replace it with `REDACTED` before sharing.

## Telegram Support

- **Channel:** [@proxystore11](https://t.me/proxystore11)
- **Private messages:** [@proxystoreadmin](https://t.me/proxystoreadmin)
