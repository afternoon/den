# Distribution & Packaging Guide

This guide covers building standalone binaries and distributing Racket SSG through various package managers.

## Quick Build

### Build Standalone Executable

```bash
# Using the build script
racket build.rkt

# Or using Make
make build
```

This creates a `dist/racket-ssg-dist/` directory containing:
- `bin/racket-ssg` - Standalone executable
- `lib/` - Bundled runtime libraries
- `docs/` - Documentation
- `examples/` - Example configurations and content

### Test the Binary

```bash
cd dist/racket-ssg-dist/examples
../bin/racket-ssg serve
```

## Installation Methods

### 1. System-Wide Installation (Linux/macOS)

```bash
make install
# Default: /usr/local/bin/racket-ssg

# Custom prefix
make install PREFIX=/usr
```

Uninstall:
```bash
make uninstall
```

### 2. Manual Installation

```bash
# Copy binary to PATH
sudo cp dist/racket-ssg-dist/bin/racket-ssg /usr/local/bin/

# Copy docs (optional)
sudo cp -r dist/racket-ssg-dist/docs /usr/share/doc/racket-ssg
```

### 3. User Installation (No root)

```bash
# Copy to ~/.local/bin (ensure it's in PATH)
cp dist/racket-ssg-dist/bin/racket-ssg ~/.local/bin/

# Add to PATH if needed
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
```

## Package Managers

### Homebrew (macOS/Linux)

#### For Users

Once published to a tap:
```bash
brew install yourusername/tap/racket-ssg
```

#### For Maintainers

1. **Build and calculate SHA256**:
   ```bash
   make tarball
   shasum -a 256 racket-ssg-1.1.0.tar.gz
   ```

2. **Update formula** (`packaging/homebrew/racket-ssg.rb`):
   - Update `url` to your GitHub release
   - Update `sha256` with calculated hash
   - Update `version` if needed

3. **Create a Homebrew tap**:
   ```bash
   # Create tap repository
   git init homebrew-tap
   cd homebrew-tap
   cp ../packaging/homebrew/racket-ssg.rb Formula/
   git add Formula/racket-ssg.rb
   git commit -m "Add racket-ssg formula"
   git push
   ```

4. **Users install from your tap**:
   ```bash
   brew tap yourusername/tap
   brew install racket-ssg
   ```

5. **Test the formula**:
   ```bash
   brew install --build-from-source racket-ssg
   brew test racket-ssg
   brew audit --strict racket-ssg
   ```

#### Submit to Homebrew Core

For wider distribution:
1. Fork [homebrew-core](https://github.com/Homebrew/homebrew-core)
2. Add `Formula/racket-ssg.rb`
3. Test thoroughly
4. Submit PR

See [Homebrew's documentation](https://docs.brew.sh/How-To-Open-a-Homebrew-Pull-Request) for guidelines.

### APT (Debian/Ubuntu)

#### Build .deb Package

```bash
make deb
```

This creates `racket-ssg_1.1.0_amd64.deb`.

#### Install .deb Package

```bash
sudo dpkg -i racket-ssg_1.1.0_amd64.deb
```

#### Create a PPA (Personal Package Archive)

1. **Set up your PPA** on Launchpad:
   - Create account at launchpad.net
   - Create a PPA (e.g., ppa:yourusername/racket-ssg)

2. **Build source package**:
   ```bash
   # Install packaging tools
   sudo apt install devscripts debhelper

   # Create source package
   cd packaging/debian
   debuild -S -sa
   ```

3. **Upload to PPA**:
   ```bash
   dput ppa:yourusername/racket-ssg racket-ssg_1.1.0_source.changes
   ```

4. **Users install from PPA**:
   ```bash
   sudo add-apt-repository ppa:yourusername/racket-ssg
   sudo apt update
   sudo apt install racket-ssg
   ```

#### Submit to Debian

For official Debian repositories:
1. Read the [Debian New Maintainers' Guide](https://www.debian.org/doc/manuals/maint-guide/)
2. Find a sponsor or become a Debian Maintainer
3. Package must meet Debian Policy
4. Submit through the Debian mentors system

### RPM (Fedora/RHEL/CentOS)

#### Build .rpm Package

```bash
make rpm
```

Output in `dist/rpm/RPMS/`.

#### Install .rpm Package

```bash
sudo rpm -i dist/rpm/RPMS/x86_64/racket-ssg-1.1.0-1.x86_64.rpm
```

#### Create a COPR Repository

1. **Set up COPR**:
   - Create account at [copr.fedorainfracloud.org](https://copr.fedorainfracloud.org)
   - Create a new project

2. **Upload SRPM**:
   ```bash
   copr-cli create --chroot fedora-39-x86_64 racket-ssg
   copr-cli build racket-ssg dist/rpm/SRPMS/racket-ssg-1.1.0-1.src.rpm
   ```

3. **Users install**:
   ```bash
   sudo dnf copr enable yourusername/racket-ssg
   sudo dnf install racket-ssg
   ```

### AUR (Arch Linux)

Create a PKGBUILD:

```bash
# packaging/arch/PKGBUILD
pkgname=racket-ssg
pkgver=1.1.0
pkgrel=1
pkgdesc="Static site generator built in Racket"
arch=('x86_64')
url="https://github.com/yourusername/racket-ssg"
license=('MIT')
depends=('racket')
makedepends=('git')
source=("$pkgname-$pkgver.tar.gz::$url/archive/v$pkgver.tar.gz")
sha256sums=('YOUR_SHA256')

build() {
    cd "$pkgname-$pkgver"
    raco pkg install --auto --skip-installed markdown yaml file-watchers
    racket build.rkt
}

package() {
    cd "$pkgname-$pkgver"
    install -Dm755 "dist/racket-ssg-dist/bin/racket-ssg" \
        "$pkgdir/usr/bin/racket-ssg"
    install -Dm644 LICENSE "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
```

Submit to AUR:
```bash
git clone ssh://aur@aur.archlinux.org/racket-ssg.git
cd racket-ssg
cp ../packaging/arch/PKGBUILD .
makepkg --printsrcinfo > .SRCINFO
git add PKGBUILD .SRCINFO
git commit -m "Initial commit"
git push
```

### Snap (Universal Linux)

Create `snapcraft.yaml`:

```yaml
name: racket-ssg
version: '1.1.0'
summary: Static site generator built in Racket
description: |
  A clean, functional static site generator with x-expression templates,
  full YAML front matter, and development server with live reload.

base: core22
confinement: strict
grade: stable

apps:
  racket-ssg:
    command: bin/racket-ssg
    plugs: [home, network, network-bind]

parts:
  racket-ssg:
    plugin: nil
    source: .
    build-packages:
      - racket
    override-build: |
      raco pkg install --auto markdown yaml file-watchers
      racket build.rkt
      cp -r dist/racket-ssg-dist/* $SNAPCRAFT_PART_INSTALL/
```

Build and publish:
```bash
snapcraft
snapcraft upload --release=stable racket-ssg_1.1.0_amd64.snap
```

### Flatpak

Create `org.example.RacketSSG.yml`:

```yaml
app-id: org.example.RacketSSG
runtime: org.freedesktop.Platform
runtime-version: '23.08'
sdk: org.freedesktop.Sdk
command: racket-ssg

modules:
  - name: racket
    buildsystem: simple
    build-commands:
      - ./configure --prefix=/app
      - make
      - make install
    sources:
      - type: archive
        url: https://mirror.racket-lang.org/installers/8.11/racket-8.11-src.tgz
  
  - name: racket-ssg
    buildsystem: simple
    build-commands:
      - raco pkg install --auto markdown yaml file-watchers
      - racket build.rkt
      - cp -r dist/racket-ssg-dist/* /app/
    sources:
      - type: git
        url: https://github.com/yourusername/racket-ssg.git
        tag: v1.1.0
```

## Binary Distribution

### GitHub Releases

1. **Build for multiple platforms**:
   ```bash
   # On each platform (Linux, macOS, Windows)
   make build
   tar czf racket-ssg-1.1.0-$(uname -s)-$(uname -m).tar.gz \
       -C dist/racket-ssg-dist .
   ```

2. **Create release on GitHub**:
   - Go to Releases → Create new release
   - Tag: `v1.1.0`
   - Upload tarballs for each platform

3. **Users download and install**:
   ```bash
   # Linux/macOS
   wget https://github.com/user/racket-ssg/releases/download/v1.1.0/racket-ssg-1.1.0-Linux-x86_64.tar.gz
   tar xzf racket-ssg-1.1.0-Linux-x86_64.tar.gz
   sudo cp bin/racket-ssg /usr/local/bin/
   ```

### Direct Binary Hosting

Host on your own server:
```bash
# Upload to server
scp racket-ssg-1.1.0-*.tar.gz user@server:/var/www/downloads/

# Create download page
cat > index.html <<EOF
<h1>Racket SSG Downloads</h1>
<ul>
  <li><a href="racket-ssg-1.1.0-Linux-x86_64.tar.gz">Linux x86_64</a></li>
  <li><a href="racket-ssg-1.1.0-Darwin-x86_64.tar.gz">macOS Intel</a></li>
  <li><a href="racket-ssg-1.1.0-Darwin-arm64.tar.gz">macOS Apple Silicon</a></li>
</ul>
EOF
```

## Cross-Platform Building

### Using Docker

Build for Linux from any platform:

```dockerfile
# Dockerfile
FROM racket/racket:8.11

WORKDIR /build
COPY . .

RUN raco pkg install --auto --deps search-auto \
    markdown yaml file-watchers && \
    racket build.rkt

CMD ["cp", "-r", "dist/racket-ssg-dist", "/output/"]
```

Build:
```bash
docker build -t racket-ssg-builder .
docker run -v $(pwd)/output:/output racket-ssg-builder
```

### GitHub Actions

Automate builds for multiple platforms:

```yaml
# .github/workflows/release.yml
name: Release

on:
  push:
    tags:
      - 'v*'

jobs:
  build:
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest]
    runs-on: ${{ matrix.os }}
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Install Racket
        uses: Bogdanp/setup-racket@v1.9
        with:
          version: '8.11'
      
      - name: Install dependencies
        run: raco pkg install --auto markdown yaml file-watchers
      
      - name: Build
        run: racket build.rkt
      
      - name: Create tarball
        run: |
          cd dist/racket-ssg-dist
          tar czf ../../racket-ssg-${{ matrix.os }}.tar.gz .
      
      - name: Upload to release
        uses: softprops/action-gh-release@v1
        with:
          files: racket-ssg-${{ matrix.os }}.tar.gz
```

## Platform-Specific Notes

### Linux
- Binary works on most distributions
- Requires glibc (not musl)
- Test on Ubuntu, Fedora, Arch

### macOS
- Build on oldest supported macOS version
- Sign and notarize for Gatekeeper:
  ```bash
  codesign --sign "Developer ID" racket-ssg
  xcrun notarytool submit racket-ssg.zip
  ```

### Windows
- Build creates `.exe`
- Consider Windows Installer (WiX, NSIS)
- Or publish to winget

## Size Optimization

Reduce executable size:

```bash
# Strip debug symbols
strip dist/racket-ssg-dist/bin/racket-ssg

# Use UPX (optional)
upx --best dist/racket-ssg-dist/bin/racket-ssg
```

Typical sizes:
- Raw binary: ~50-100 MB
- With libraries: ~100-150 MB
- Compressed: ~30-50 MB
- Stripped + UPX: ~15-25 MB

## Verification

### Create checksums

```bash
cd dist/racket-ssg-dist
sha256sum bin/racket-ssg > SHA256SUMS
gpg --clearsign SHA256SUMS
```

### Users verify

```bash
sha256sum -c SHA256SUMS
gpg --verify SHA256SUMS.asc
```

## Documentation for Package Managers

Include in package description:
- One-line summary: "Static site generator with live reload"
- Features list
- System requirements
- Homepage URL
- License (MIT)

## Support Channels

After publishing:
- GitHub Issues for bug reports
- GitHub Discussions for questions
- README badges for package managers
- Update project website with installation instructions

## Maintenance

Regular tasks:
- Update dependencies
- Test on new OS versions
- Rebuild for security updates
- Monitor package manager feedback
- Update documentation

## Next Steps

1. Choose primary distribution method (Homebrew recommended to start)
2. Build and test on target platforms
3. Create GitHub release with binaries
4. Submit to 1-2 package managers
5. Announce on Racket mailing list, Reddit, etc.
6. Iterate based on user feedback

Happy distributing! 🚀
-e 

---
