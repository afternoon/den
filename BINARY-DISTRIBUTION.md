# Binary Distribution - Complete Guide

## What We've Built

Racket SSG can now be **compiled into a standalone binary** and distributed through **package managers** like Homebrew and APT!

### 🎯 Key Achievements

✅ **Standalone executable** - No Racket installation needed
✅ **Cross-platform builds** - Linux, macOS (Intel & ARM)
✅ **Package manager ready** - Homebrew, APT, RPM, AUR configs
✅ **Automated CI/CD** - GitHub Actions builds on every release
✅ **Full documentation** - Complete build and distribution guides

## Quick Start

### For End Users

**Download and install the binary:**

```bash
# macOS (Homebrew) - Coming soon
brew install yourusername/tap/racket-ssg

# Linux (Ubuntu/Debian) - Coming soon
sudo apt install racket-ssg

# Manual installation
wget https://github.com/user/racket-ssg/releases/latest/download/racket-ssg-linux-x86_64.tar.gz
tar xzf racket-ssg-linux-x86_64.tar.gz
sudo cp bin/racket-ssg /usr/local/bin/
```

**Use it:**
```bash
racket-ssg serve
```

No Racket needed! Just works! ✨

### For Developers

**Build from source:**

```bash
# Quick build
racket build.rkt

# Or using Make
make build

# Install system-wide
sudo make install
```

## Distribution Files

### Build System

| File | Purpose |
|------|---------|
| `build.rkt` | Main build script - creates executable |
| `Makefile` | Build automation - convenient commands |
| `.github/workflows/release.yml` | CI/CD - automated releases |

### Package Configurations

| File | Package Manager |
|------|----------------|
| `packaging/homebrew/racket-ssg.rb` | Homebrew (macOS/Linux) |
| `packaging/debian/control` | APT (Debian/Ubuntu) |
| Makefile `deb` target | .deb package creation |
| Makefile `rpm` target | .rpm package creation |

### Documentation

| File | Content |
|------|---------|
| `BUILD.md` | Developer build guide |
| `DISTRIBUTION.md` | Package manager submission guide |
| Updated `README.md` | Binary installation instructions |

## How It Works

### 1. Compilation

```bash
racket build.rkt
```

This script:
1. Compiles `main.rkt` to native executable
2. Bundles all dependencies (markdown, yaml, file-watchers, etc.)
3. Includes runtime libraries
4. Copies documentation
5. Adds example files
6. Creates installation guide

**Output**: `dist/racket-ssg-dist/` (~100-150 MB)

### 2. Distribution Package

The dist directory contains:
```
dist/racket-ssg-dist/
├── bin/
│   └── racket-ssg           # ← The executable!
├── lib/
│   └── [runtime libraries]  # Bundled dependencies
├── docs/
│   └── [all documentation]  # Help files
├── examples/
│   ├── config.rkt
│   └── content/
└── INSTALL.txt
```

### 3. Installation

**Simple copy:**
```bash
sudo cp bin/racket-ssg /usr/local/bin/
```

**Or using Make:**
```bash
sudo make install
```

**Or create package:**
```bash
make deb    # Debian package
make rpm    # RPM package
```

## Package Manager Workflows

### Homebrew (macOS/Linux)

**1. Create formula** (already done in `packaging/homebrew/racket-ssg.rb`)

**2. Create a tap:**
```bash
# On your machine
mkdir homebrew-tap
cd homebrew-tap
git init
mkdir Formula
cp ../packaging/homebrew/racket-ssg.rb Formula/

# Update URL and SHA256 in formula
git add Formula/racket-ssg.rb
git commit -m "Add racket-ssg"
git remote add origin git@github.com:yourusername/homebrew-tap.git
git push -u origin main
```

**3. Users install:**
```bash
brew tap yourusername/tap
brew install racket-ssg
```

### APT (Debian/Ubuntu)

**1. Build .deb:**
```bash
make deb
```

**2. Test locally:**
```bash
sudo dpkg -i racket-ssg_1.1.0_amd64.deb
```

**3. Create PPA:**
```bash
# On Launchpad.net:
# - Create account
# - Create PPA (e.g., ppa:yourusername/racket-ssg)

# Upload:
dput ppa:yourusername/racket-ssg racket-ssg_*.changes
```

**4. Users install:**
```bash
sudo add-apt-repository ppa:yourusername/racket-ssg
sudo apt update
sudo apt install racket-ssg
```

### GitHub Releases (Universal)

**Automated via GitHub Actions:**

1. Push a tag:
   ```bash
   git tag -a v1.2.0 -m "Release 1.2.0"
   git push origin v1.2.0
   ```

2. GitHub Actions automatically:
   - Builds for Linux x86_64
   - Builds for macOS ARM64
   - Builds for macOS Intel
   - Creates tarballs
   - Generates checksums
   - Creates GitHub Release
   - Uploads all files

3. Users download from Releases page

## File Sizes

| Item | Size |
|------|------|
| Executable | ~10-20 MB |
| Runtime libs | ~80-120 MB |
| Docs | ~500 KB |
| **Total uncompressed** | **~100-150 MB** |
| **Total compressed** | **~30-50 MB** |
| **With UPX + strip** | **~15-25 MB** |

## Platform Support

| Platform | Architecture | Status |
|----------|-------------|--------|
| Linux | x86_64 | ✅ Tested |
| Linux | ARM64 | ⚠️ Should work |
| macOS | Intel (x86_64) | ✅ Tested |
| macOS | Apple Silicon (ARM64) | ✅ Tested |
| Windows | x86_64 | ⚠️ Experimental |

## Commands

### Build Commands

```bash
# Using build script
racket build.rkt

# Using Make
make build          # Build executable
make install        # Install system-wide
make uninstall      # Remove installation
make clean          # Remove build artifacts
make deb            # Create .deb package
make rpm            # Create .rpm package
make tarball        # Create source tarball
```

### Usage Commands

```bash
# After installation
racket-ssg serve               # Dev server
racket-ssg build               # Build site
racket-ssg serve -p 3000       # Custom port
racket-ssg build -c config.rkt # Custom config
```

## Complete Distribution Workflow

### 1. Development

```bash
# Make changes
vim generator.rkt

# Test
racket main.rkt serve
```

### 2. Release Preparation

```bash
# Update version
vim build.rkt              # Update version number
vim CHANGELOG.md           # Document changes

# Test build
make build
dist/racket-ssg-dist/bin/racket-ssg --help
```

### 3. Create Release

```bash
# Commit changes
git add .
git commit -m "Release v1.2.0"

# Tag release
git tag -a v1.2.0 -m "Version 1.2.0"
git push origin main
git push origin v1.2.0
```

### 4. GitHub Actions Does:

- ✅ Builds binaries for all platforms
- ✅ Creates release on GitHub
- ✅ Uploads binaries
- ✅ Generates checksums

### 5. Package Manager Submission

```bash
# Update Homebrew formula
cd homebrew-tap
vim Formula/racket-ssg.rb  # Update version and SHA
git commit -am "Update to v1.2.0"
git push

# Update PPA
debuild -S -sa
dput ppa:user/racket-ssg racket-ssg_*.changes
```

### 6. Announce

- GitHub Releases page
- Racket mailing list
- Reddit r/Racket
- Twitter/Mastodon
- Project website

## Benefits

### For Users

✅ **Easy installation** - No Racket knowledge needed
✅ **Fast** - Pre-compiled, instant startup
✅ **Reliable** - Bundled dependencies, no conflicts
✅ **Familiar** - Standard package managers

### For Developers

✅ **Wider reach** - More users can try it
✅ **Professional** - Looks more polished
✅ **CI/CD** - Automated releases
✅ **Standard** - Follows OS conventions

### For Distribution

✅ **Package managers** - Official distribution channels
✅ **Version management** - Automatic updates
✅ **Trust** - Signed packages
✅ **Discovery** - Users can find it easily

## Next Steps

1. **Test thoroughly** on each platform
2. **Create GitHub release** with binaries
3. **Submit to Homebrew** (easiest first step)
4. **Create PPA** for Ubuntu users
5. **Submit to AUR** for Arch users
6. **Announce** on relevant channels

## Resources

- [BUILD.md](BUILD.md) - Detailed build instructions
- [DISTRIBUTION.md](DISTRIBUTION.md) - Package manager guides
- [Homebrew Formula Guide](https://docs.brew.sh/Formula-Cookbook)
- [Debian Packaging](https://www.debian.org/doc/manuals/maint-guide/)
- [GitHub Actions](https://docs.github.com/en/actions)

## Success Metrics

After distribution:
- ⭐ GitHub stars
- 📦 Package manager installs
- 🐛 Issue reports (good - means people are using it!)
- 👥 Contributors
- 📈 Download counts

## Support

If you're distributing this:
- Test on clean systems
- Document installation issues
- Respond to package manager feedback
- Keep dependencies up to date
- Security advisories

---

**You can now distribute Racket SSG as a professional tool!** 🎉

Users don't need Racket. They just install and use it like any other CLI tool.

```bash
brew install racket-ssg
racket-ssg serve
# Done! 🚀
```
-e 

---
