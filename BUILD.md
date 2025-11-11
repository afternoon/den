# Building Racket SSG

This guide is for developers who want to build Racket SSG from source or create distributable binaries.

## Quick Start

```bash
# Clone the repository
git clone https://github.com/yourusername/racket-ssg.git
cd racket-ssg

# Install Racket dependencies
raco pkg install --auto markdown yaml file-watchers

# Run from source
racket main.rkt serve
```

## Build Requirements

### Required
- **Racket**: Version 8.0 or newer (8.12+ recommended)
- **raco**: Comes with Racket
- **make**: For using Makefile (optional)

### Platform Support
- **Linux**: x86_64 (tested on Ubuntu, Fedora, Arch)
- **macOS**: Intel and Apple Silicon (10.15+)
- **Windows**: x86_64 (build process not fully tested)

## Development Setup

### 1. Install Racket

**macOS:**
```bash
brew install racket
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt install racket
```

**Linux (Fedora):**
```bash
sudo dnf install racket
```

**Arch Linux:**
```bash
sudo pacman -S racket
```

**From source:**
```bash
wget https://mirror.racket-lang.org/installers/8.12/racket-8.12-src.tgz
tar xzf racket-8.12-src.tgz
cd racket-8.12/src
./configure --prefix=/usr/local
make
sudo make install
```

### 2. Install Dependencies

```bash
raco pkg install --auto \
  markdown \
  yaml \
  file-watchers
```

Note: `web-server-lib` is built-in.

### 3. Run from Source

```bash
# Development server
racket main.rkt serve

# Build once
racket main.rkt build
```

## Building Standalone Executable

### Using the Build Script

```bash
racket build.rkt
```

This creates `dist/racket-ssg-dist/` with:
- `bin/racket-ssg` - Standalone executable
- `lib/` - Bundled runtime libraries
- `docs/` - Documentation
- `examples/` - Example config and content
- `INSTALL.txt` - Installation guide

### Using Make

```bash
# Build executable
make build

# Build and install system-wide
sudo make install

# Custom installation prefix
sudo make install PREFIX=/usr
```

### Manual Build Process

```bash
# 1. Create executable
raco exe -o racket-ssg main.rkt

# 2. Create distribution with all dependencies
raco distribute dist/racket-ssg-dist racket-ssg

# 3. Test it
./dist/racket-ssg-dist/bin/racket-ssg --help
```

## Build Outputs

### Directory Structure

```
dist/racket-ssg-dist/
├── bin/
│   └── racket-ssg          # Standalone executable
├── lib/
│   └── ...                 # Bundled Racket runtime & libraries
├── docs/
│   ├── README.md
│   ├── QUICKSTART.md
│   └── ...
├── examples/
│   ├── config.rkt
│   └── content/
└── INSTALL.txt
```

### File Sizes

| Component | Size |
|-----------|------|
| Executable | ~10-20 MB |
| Runtime libs | ~80-120 MB |
| Documentation | ~500 KB |
| **Total** | **~100-150 MB** |

After compression: ~30-50 MB

### Optimization

**Strip debug symbols:**
```bash
strip dist/racket-ssg-dist/bin/racket-ssg
```

**Use UPX compression** (optional):
```bash
upx --best dist/racket-ssg-dist/bin/racket-ssg
```

Result: ~15-25 MB compressed

## Testing the Build

### Basic Test

```bash
cd dist/racket-ssg-dist/examples
../bin/racket-ssg build -c config.rkt
test -f public/index.html && echo "✓ Build works"
```

### Full Test Suite

```bash
# Test build mode
cd dist/racket-ssg-dist/examples
../bin/racket-ssg build
ls public/*.html

# Test serve mode (requires manual verification)
../bin/racket-ssg serve &
SERVER_PID=$!
sleep 2
curl http://localhost:8000/ > /dev/null && echo "✓ Server works"
kill $SERVER_PID
```

## Cross-Platform Builds

### Building for Linux on macOS

Use Docker:

```dockerfile
FROM racket/racket:8.12

WORKDIR /build
COPY . .

RUN raco pkg install --auto --deps search-auto \
    markdown yaml file-watchers && \
    racket build.rkt

CMD ["tar", "czf", "/output/racket-ssg-linux.tar.gz", \
     "-C", "dist/racket-ssg-dist", "."]
```

Build:
```bash
docker build -t racket-ssg-builder .
docker run -v $(pwd)/output:/output racket-ssg-builder
```

### Building for macOS on Linux

Not straightforward - best to use GitHub Actions or dedicated macOS build machine.

### GitHub Actions

See `.github/workflows/release.yml` for automated multi-platform builds.

## Creating Packages

### Debian (.deb)

```bash
make deb
```

Creates: `racket-ssg_1.1.0_amd64.deb`

**Install:**
```bash
sudo dpkg -i racket-ssg_1.1.0_amd64.deb
```

### RPM (.rpm)

```bash
make rpm
```

Creates: `dist/rpm/RPMS/x86_64/racket-ssg-1.1.0-1.x86_64.rpm`

**Install:**
```bash
sudo rpm -i dist/rpm/RPMS/x86_64/racket-ssg-1.1.0-1.x86_64.rpm
```

### Tarball

```bash
make tarball
```

Creates: `racket-ssg-1.1.0.tar.gz`

### Homebrew

See `packaging/homebrew/racket-ssg.rb` and [DISTRIBUTION.md](DISTRIBUTION.md)

## Continuous Integration

### GitHub Actions

Push a tag to trigger automated builds:

```bash
git tag -a v1.1.0 -m "Release version 1.1.0"
git push origin v1.1.0
```

This triggers `.github/workflows/release.yml` which:
1. Builds for Linux and macOS (Intel + ARM)
2. Creates tarballs
3. Generates checksums
4. Creates GitHub release
5. Uploads all artifacts

### Manual Release Process

```bash
# 1. Build on each platform
make build

# 2. Create tarball
cd dist/racket-ssg-dist
tar czf ../../racket-ssg-$(uname -s)-$(uname -m).tar.gz .

# 3. Generate checksum
cd ../..
sha256sum racket-ssg-*.tar.gz > SHA256SUMS

# 4. Upload to GitHub Releases
```

## Troubleshooting

### Build Fails with "raco: command not found"

Ensure Racket is installed and in PATH:
```bash
which raco
export PATH="/usr/local/bin:$PATH"
```

### Missing Dependencies

Install all dependencies:
```bash
raco pkg install --auto markdown yaml file-watchers
```

### Executable Not Working

Check it's executable:
```bash
chmod +x dist/racket-ssg-dist/bin/racket-ssg
```

Check dependencies are bundled:
```bash
ldd dist/racket-ssg-dist/bin/racket-ssg  # Linux
otool -L dist/racket-ssg-dist/bin/racket-ssg  # macOS
```

### Size Too Large

Try:
1. Strip debug symbols: `strip racket-ssg`
2. Use UPX: `upx --best racket-ssg`
3. Use minimal Racket (CS variant)

## Development Workflow

### Quick Iteration

```bash
# Edit code
vim generator.rkt

# Test immediately
racket main.rkt serve

# Or run specific module
racket generator.rkt
```

### Adding Features

1. Edit relevant module
2. Update contracts if needed
3. Test with example content
4. Update documentation
5. Rebuild binary

### Code Style

Follow [Racket Style Guide](https://docs.racket-lang.org/style/):
- Use contracts for public functions
- 2-space indentation
- Clear function names
- Document complex logic

## Release Checklist

Before releasing a new version:

- [ ] Update version in `build.rkt`
- [ ] Update `CHANGELOG.md`
- [ ] Test on all platforms
- [ ] Build binaries
- [ ] Generate checksums
- [ ] Update documentation
- [ ] Tag release
- [ ] Push to GitHub
- [ ] Update package managers

## Contributing

If you're building this project:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

See `CONTRIBUTING.md` for detailed guidelines.

## Resources

- [Racket Documentation](https://docs.racket-lang.org/)
- [raco exe](https://docs.racket-lang.org/raco/exe.html)
- [raco distribute](https://docs.racket-lang.org/raco/exe-dist.html)
- [Racket Package System](https://docs.racket-lang.org/pkg/)

## Support

For build issues:
- Check GitHub Issues
- Ask on Racket Discourse
- Email maintainers

Happy building! 🔨
-e 

---
