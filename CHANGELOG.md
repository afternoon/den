# Changelog

## Version 1.2 - Binary Distribution Release

### New Features

**Standalone Binary Compilation**

Added complete build system for creating distributable binaries:

```bash
racket build.rkt  # Creates standalone executable
make build        # Using Makefile
make install      # System-wide installation
```

Features:
- 📦 **Self-contained**: No Racket installation needed
- 🚀 **Fast startup**: Pre-compiled bytecode
- 🌍 **Cross-platform**: Linux, macOS (Intel & ARM)
- 📋 **Package ready**: Configurations for Homebrew, APT, RPM, AUR
- 🤖 **CI/CD**: GitHub Actions for automated releases

**Build System** (`build.rkt`, `Makefile`)

Complete build infrastructure:
- Automated executable creation
- Distribution packaging
- Documentation bundling
- Example files inclusion
- Checksum generation

**Package Manager Support**

Configurations for:
- **Homebrew** (macOS/Linux) - `packaging/homebrew/racket-ssg.rb`
- **APT** (Debian/Ubuntu) - `packaging/debian/control`
- **RPM** (Fedora/RHEL) - Spec file generation
- **AUR** (Arch Linux) - PKGBUILD template
- **GitHub Releases** - Automated binary distribution

**CI/CD Pipeline** (`.github/workflows/release.yml`)

Automated multi-platform builds:
- Builds for Linux x86_64
- Builds for macOS ARM64 (Apple Silicon)
- Builds for macOS x86_64 (Intel)
- Generates checksums
- Creates GitHub releases
- Uploads all artifacts

### Installation Methods

**Binary Installation (New)**:
```bash
# Download from GitHub Releases
wget https://github.com/user/racket-ssg/releases/latest/download/racket-ssg-linux-x86_64.tar.gz
tar xzf racket-ssg-linux-x86_64.tar.gz
sudo cp bin/racket-ssg /usr/local/bin/
```

**Package Managers (Coming Soon)**:
```bash
brew install racket-ssg           # Homebrew
sudo apt install racket-ssg       # APT
```

**From Source (Still Available)**:
```bash
make build && sudo make install
```

### Documentation

- **BUILD.md** - Developer build guide
- **DISTRIBUTION.md** - Package manager submission guide
- Updated **README.md** with binary installation options
- Updated **SUMMARY.md** with distribution info

### Technical Details

- Uses `raco exe` for compilation
- Uses `raco distribute` for packaging
- Includes all runtime dependencies
- Strips debug symbols for size
- ~50MB compressed distribution
- ~100-150MB uncompressed

### Files Added

- `build.rkt` - Build script
- `Makefile` - Build automation
- `.github/workflows/release.yml` - CI/CD
- `packaging/homebrew/racket-ssg.rb` - Homebrew formula
- `packaging/debian/control` - Debian control file
- `BUILD.md` - Build documentation
- `DISTRIBUTION.md` - Distribution guide

### Breaking Changes

None! All existing workflows continue to work:
- `racket main.rkt serve` still works
- `racket main.rkt build` still works
- Source installation unchanged

The binary just provides an additional, more convenient installation method.

## Version 1.1 - Development Server Release

### New Features

**Development Server** (`dev-server.rkt`)

Added a built-in development server with file watching and live reload functionality!

```bash
racket main.rkt serve
```

Features:
- 🔄 **Automatic file watching**: Monitors content directory and config file
- 🚀 **Live reload**: Browser automatically refreshes when files change
- 🌐 **Built-in web server**: No need for Python or other external tools
- 📝 **Graceful error handling**: Shows errors without crashing
- ⚡ **Smart debouncing**: 1-second cooldown prevents excessive rebuilds

Technical details:
- Uses `file-watchers` package with `robust-watch` for cross-platform support
- Built on Racket's `web-server-lib`
- JavaScript live reload via polling (checks every 2 seconds)
- Special `/__dev__/check` endpoint returns generation timestamp
- Watches: content files, config file (ignores temp files ~, #)

**Updated CLI** (`main.rkt`)

Changed from simple config-only CLI to command-based interface:
- `racket main.rkt build` - Generate site once (old behavior)
- `racket main.rkt serve` - Start development server (new!)
- Options: `-c` (config), `-p` (port), `--host` (host address)

### Dependencies Added

- `file-watchers` - Cross-platform file system watching
- `web-server-lib` - HTTP server (already in standard Racket)

### Documentation

- **DEV-SERVER.md** - Comprehensive development server guide
- Updated **README.md** with serve mode documentation
- Updated **QUICKSTART.md** with dev workflow
- Updated **ARCHITECTURE.md** with dev-server module details
- Updated **QUICK-REFERENCE.md** with new commands
- Updated **SUMMARY.md** with dev server features

### Migration Guide

No breaking changes! The new command-based CLI is backward compatible:

**Before (still works):**
```bash
# This still works for one-time generation
racket main.rkt -c config.rkt
```

**After (recommended):**
```bash
# Build mode (explicit)
racket main.rkt build -c config.rkt

# Serve mode (new!)
racket main.rkt serve -c config.rkt
```

## Version 1.0 - Initial Release

### Core Features
- Static site generation from Markdown files
- X-expression based HTML templating
- Configuration via Racket files
- Chronological post sorting
- Automatic index page generation

### Front Matter Parser Update

**Before**: Simple custom parser supporting only basic `key: value` pairs

**After**: Full YAML support using the `yaml` package

#### What Changed

1. **Dependency Added**
   - Added `yaml` package to dependencies
   - Installation: `raco pkg install yaml`

2. **Enhanced Front Matter Parsing** (`front-matter.rkt`)
   - Replaced custom key:value parser with full YAML parser
   - Now supports all YAML 1.1 features:
     - Lists/sequences
     - Nested mappings
     - All scalar types (strings, numbers, booleans, null)
     - Multi-line strings
     - Anchors and aliases
   - Automatic conversion of string keys to symbols for easier Racket access
   - Recursive handling of nested structures

3. **Backward Compatibility**
   - Existing simple front matter continues to work
   - No breaking changes to existing posts

4. **New Capabilities**

   **Lists:**
   ```yaml
   tags:
     - racket
     - web
     - tutorial
   ```

   **Nested Structures:**
   ```yaml
   author:
     name: Jane Doe
     email: jane@example.com
     social:
       twitter: "@janedoe"
   ```

   **Complex Metadata:**
   ```yaml
   seo:
     description: My post
     keywords:
       - web
       - dev
     og_image: /image.png
   ```

5. **Documentation Updates**
   - Updated README.md with YAML installation
   - Updated QUICKSTART.md
   - Enhanced ARCHITECTURE.md with YAML parser details
   - Created YAML-EXAMPLES.md with comprehensive examples
   - Added example post demonstrating YAML features

#### Migration Guide

No migration needed! Your existing posts with simple `key: value` front matter will continue to work. But you can now enhance them with:

**Before:**
```yaml
---
title: My Post
tags: racket, web, tutorial
---
```

**After (enhanced):**
```yaml
---
title: My Post
tags:
  - racket
  - web
  - tutorial
author:
  name: Jane Doe
  email: jane@example.com
---
```

#### Benefits

1. **More Expressive** - Rich metadata structures
2. **Standard Format** - Compatible with Hugo, Jekyll, etc.
3. **Type Safety** - Proper parsing of numbers and booleans
4. **Extensibility** - Easy to add complex metadata
5. **Better Documentation** - Standard YAML references apply

#### Technical Details

**New Functions in `front-matter.rkt`:**
- `yaml-string->hash`: Converts YAML string to Racket hash
- `yaml-value->racket`: Recursively converts YAML types to Racket types

**Key Changes:**
- Uses `string->yaml` from yaml package
- Converts all hash keys to symbols
- Handles nested structures recursively
- Preserves type information (numbers stay numbers, etc.)

**Example Racket Access:**
```racket
;; Simple values
(hash-ref metadata 'title)
(hash-ref metadata 'published #f)

;; Lists
(define tags (hash-ref metadata 'tags '()))
(for/list ([tag tags]) ...)

;; Nested structures
(define author (hash-ref metadata 'author))
(hash-ref author 'name)
(hash-ref (hash-ref author 'social) 'twitter)
```

## Future Enhancements

Possible next steps:
- [ ] Custom YAML tags for Racket-specific types
- [ ] Schema validation for front matter
- [ ] Default values in config
- [ ] Front matter inheritance
- [ ] Template access helpers for nested values

## Credits

- YAML parsing: [yaml package](https://pkgs.racket-lang.org/package/yaml) by Erik Silkensen
- Markdown parsing: [markdown package](https://pkgs.racket-lang.org/package/markdown) by Greg Hendershott
-e 

---
