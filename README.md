# 🎨 NPM Classic Dark Themes

![Version](https://img.shields.io/badge/version-1.0.2-356a9a)
![NPM](https://img.shields.io/badge/NPM-2.17.1-356a9a)
![License](https://img.shields.io/badge/license-MIT-green)
![Docker](https://img.shields.io/badge/Docker-official_image-2496ED)
![Themes](https://img.shields.io/badge/Themes-3_Dark-526b80)
![Fonts](https://img.shields.io/badge/Fonts-10_Families-7966a0)
![Switcher](https://img.shields.io/badge/Switcher-Theme_%26_Font-368b85)
![Updates](https://img.shields.io/badge/Updates-Rollback-49845d)

Custom dark themes and a font switcher for Nginx Proxy Manager.

NPM Classic Dark brings back the familiar blue-gray appearance
of Nginx Proxy Manager 2.16.0 and introduces two additional
dark themes, a dedicated theme switcher and a font switcher.

![NPM Classic Dark - AI-generated dashboard illustration](docs/images/npm-dark-themes-anthracite.webp)

Designed for users who prefer a clean, consistent and
comfortable dark interface.

## ✨ Features

- Three carefully designed dark themes.
- Original NPM appearance available at any time.
- Integrated theme switcher.
- Integrated font switcher.
- Ten additional font families.
- Persistent browser preferences.
- Native NPM light mode remains available.
- No custom Docker image required.
- No changes to your Docker Compose configuration.
- No container restart required for theme installation.
- Installation, update and uninstall scripts.
- Bootstrap installer with optional automatic Git installation.
- Automatic rollback for detected installation and update errors.

## 🎨 Available Themes

<table width="837">
  <thead>
    <tr>
      <th width="261" align="left">Theme</th>
      <th width="576" align="left">Color Palette</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="261" align="left"><strong>Classic Blue Dark</strong></td>
      <td width="576" align="left">Background: <code>#111827</code> · Surface: <code>#1F2937</code> · Accent: <code>#356A9A</code></td>
    </tr>
    <tr>
      <td width="261" align="left"><strong>Anthracite Dark</strong></td>
      <td width="576" align="left">Background: <code>#151B23</code> · Surface: <code>#22272E</code> · Accent: <code>#356A9A</code></td>
    </tr>
    <tr>
      <td width="261" align="left"><strong>Petrol Gray Dark</strong></td>
      <td width="576" align="left">Background: <code>#121A1D</code> · Surface: <code>#202A2E</code> · Accent: <code>#356A9A</code></td>
    </tr>
    <tr>
      <td width="261" align="left"><strong>NPM Original</strong></td>
      <td width="576" align="left">Native Nginx Proxy Manager appearance</td>
    </tr>
  </tbody>
</table>

### 🔵 Classic Blue Dark

Inspired by the familiar blue-gray dark interface of
Nginx Proxy Manager 2.16.0.

### ⚫ Anthracite Dark

A modern charcoal-gray interface with subtle cool tones
and a consistent steel-blue accent.

### 🟢 Petrol Gray Dark

A refined dark petrol-gray interface with muted surfaces
and carefully balanced contrast.

## 🔤 Font Switcher

Choose between the original NPM font and ten additional
font families directly from the administration interface.

- NPM Original
- Clear Sans
- Cuprum
- Dosis
- Inter
- Maven Pro
- Play
- Roboto Condensed
- Saira Condensed
- Titillium Web
- Ubuntu Condensed

All additional fonts are served locally.
No external font service is required.

## 🔗 Compatibility

<table width="837">
  <thead>
    <tr>
      <th width="261" align="left">Nginx Proxy Manager</th>
      <th width="576" align="left">Support</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td width="261" align="left"><strong>2.17.1</strong></td>
      <td width="576" align="left">Tested and supported</td>
    </tr>
    <tr>
      <td width="261" align="left">2.16.0</td>
      <td width="576" align="left">Original design reference</td>
    </tr>
    <tr>
      <td width="261" align="left">Other versions</td>
      <td width="576" align="left">Not currently supported</td>
    </tr>
  </tbody>
</table>

The installer checks the actual NPM version before
making changes to the frontend.

## 📋 Requirements

- Linux host with Bash.
- Docker and access to the Docker daemon.
- Running official `jc21/nginx-proxy-manager` container.
- Git (the bootstrap installer offers to install it if missing).
- curl for downloading release information and the bootstrap installer.
- Root privileges or appropriate sudo access for system package installation.
- Standard Linux command-line utilities.

Run the scripts on the Docker host, not inside
the Nginx Proxy Manager container.

## 🚀 Installation

### Quick Installation (Recommended)

Run the following command on your Docker host as root:

```sh
(
    set -e
    installer=$(mktemp)
    trap 'rm -f "$installer"' EXIT
    curl -fsSL https://raw.githubusercontent.com/topa-LE/npm-classic-dark/v1.0.2/bootstrap.sh -o "$installer"
    bash "$installer"
)
```

The bootstrap installer:

- Checks the required system tools.
- Offers to install Git if it is missing.
- Downloads the latest stable GitHub release.
- Installs NPM Classic Dark into the existing official NPM container.
- Stores the installation scripts in `/opt/npm-classic-dark`.

Git installation requires explicit user confirmation.
Automatic package installation is available for supported
Linux package managers.

Existing installation directories are not overwritten.
Use the update script for an existing installation.

### Manual Installation

If Git is already installed, you can also clone
the stable release manually:

```sh
git clone --branch v1.0.2 --depth 1 https://github.com/topa-LE/npm-classic-dark.git
cd npm-classic-dark
```

Install the theme extension:

```sh
./install.sh
```

The installer automatically discovers running official
Nginx Proxy Manager containers.

If multiple containers are available, select the
desired container from the displayed list.

Alternatively, specify the container name directly:

```sh
./install.sh npm
```

Replace `npm` with your actual container name.

Refresh your browser using `Ctrl+F5`.

The theme and font switchers are available in the
administration interface header.

## 🔄 Updating

Run the following commands from your installation directory
(`/opt/npm-classic-dark` when using the bootstrap installer).

Download and install the latest stable GitHub release:

```sh
./update.sh
```

Alternatively:

```sh
./update.sh npm
```

The updater checks release compatibility and creates
a temporary backup of the existing theme installation.

If a detected installation error occurs, the updater
attempts to restore the previous working installation.

## 📦 After an NPM Container Update

NPM Classic Dark is installed into the writable
frontend layer of the existing official container.

When Docker recreates the container, these modifications
are removed.

After recreating or updating NPM, run:

```sh
./update.sh
```

The updater can reinstall the extension on a clean
container running a supported NPM version.

New NPM versions require compatibility testing before
they can be supported.

Automatic reinstallation in the background is not
currently provided.

## 🗑️ Uninstallation

Run the uninstaller from your installation directory.

Restore the original NPM interface:

```sh
./uninstall.sh
```

Alternatively:

```sh
./uninstall.sh npm
```

The uninstaller restores the saved original HTML file
and removes the theme extension assets.

Refresh your browser using `Ctrl+F5`.

Browser theme and font preferences may remain in local
storage for future installations.

## 🛡️ Architecture and Safety

NPM Classic Dark is a frontend extension for the
official Nginx Proxy Manager Docker image.

It does not replace the official Docker image or
modify the NPM backend.

The scripts are designed not to modify:

- NPM database.
- User accounts.
- Proxy host configuration.
- SSL certificates.
- Docker Compose configuration.
- Persistent NPM data volumes.

The original frontend HTML is saved before installation.

Only one installation, update or uninstall operation
should be performed at a time.

Do not combine this extension with other modifications
to the same frontend files or theme asset directories.

Uninstallation restores the saved original HTML.
Independent changes made to that HTML after installation
may therefore be lost.

Always maintain a regular backup of your NPM deployment.

Automatic rollback has been tested with a controlled
installation failure. Recovery from power loss, forced
termination or Docker daemon failure is not guaranteed.

## 📁 Project Structure

```text
npm-classic-dark/
├── bootstrap.sh
├── install.sh
├── update.sh
├── uninstall.sh
├── scripts/
│   ├── common.sh
│   └── integrate-theme.cjs
├── src/
│   ├── npm-theme-base.css
│   ├── npm-classic-fonts.css
│   ├── npm-switcher-core.js
│   ├── npm-theme-switcher.js
│   ├── npm-font-switcher.js
│   ├── themes/
│   │   ├── classic-blue-dark.css
│   │   ├── anthracite-dark.css
│   │   └── petrol-gray-dark.css
│   └── fonts/
├── licenses/
├── CHANGELOG.md
├── THIRD-PARTY-NOTICES.md
└── LICENSE
```

## 📜 License

The original project code is released under the MIT License.

Bundled fonts remain subject to their respective licenses.

See [LICENSE](LICENSE) and
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)
for additional information.

## 🤝 Credits

This project is inspired by the original dark interface
of Nginx Proxy Manager.

- [Nginx Proxy Manager](https://github.com/NginxProxyManager/nginx-proxy-manager)
- [Tabler](https://github.com/tabler/tabler)

NPM Classic Dark is an independent community project.
It is not an official Nginx Proxy Manager extension
and is not affiliated with its maintainers.

## 👤 Author

Developed and maintained by
[topa-LE](https://github.com/topa-LE).

## 💬 Feedback and Support

Bug reports, suggestions and compatibility feedback
are welcome through
[GitHub Issues](https://github.com/topa-LE/npm-classic-dark/issues).

