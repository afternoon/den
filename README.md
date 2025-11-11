# Racket Static Site Generator - Quick Start Guide

A clean, simple static site generator built in Racket, similar to Hugo or Astro. It reads Markdown files with front matter, generates HTML pages using x-expressions, and creates an index page with all posts in chronological order.

## Installation

### Option 1: Pre-built Binary (Easiest)

```bash
# Download from GitHub Releases
wget https://github.com/yourusername/racket-ssg/releases/latest/download/racket-ssg-linux-x86_64.tar.gz
tar xzf racket-ssg-linux-x86_64.tar.gz
sudo cp bin/racket-ssg /usr/local/bin/

# Test it
racket-ssg --help
```

### Option 2: From Source

```bash
# Download the complete code file
wget https://raw.githubusercontent.com/yourusername/racket-ssg/main/racket-ssg-complete.rkt

# Install Racket dependencies
raco pkg install markdown yaml file-watchers

# Run it
racket racket-ssg-complete.rkt serve
```

## Running the Example

```bash
# Create example files
mkdir -p content

# Create a config file
cat > config.rkt << 'EOF'
#lang racket/base
(define site-title "My Blog")
(define site-url "http://localhost")
(define content-dir "content")
(define output-dir "public")
EOF

# Create a post
cat > content/hello.md << 'EOF'
---
title: Hello World
date: 2025-01-15
---
# Hello!
This is my first post.
EOF

# Start development server
racket racket-ssg-complete.rkt serve

# Visit http://localhost:8000
```

## Basic Commands

```bash
# Development server (recommended)
racket racket-ssg-complete.rkt serve

# Build once
racket racket-ssg-complete.rkt build

# Custom config and port
racket racket-ssg-complete.rkt serve -c my-config.rkt -p 3000
```

## Next Steps

1. Edit `content/hello.md` and watch it reload!
2. Add more posts
3. Customize templates in `config.rkt`
4. Read the [full documentation](DOCUMENTATION.md)

## Features

- 📝 Markdown content with YAML front matter
- 🎨 X-expression based HTML templates
- 🔄 Development server with live reload
- 📦 Uses existing Racket packages
- 🔧 Configurable via Racket code
- 🎯 Clean, functional implementation

## Documentation

- [Main Documentation](DOCUMENTATION.md) - Complete usage guide
- [Architecture & Design](ARCHITECTURE.md) - Technical architecture
- [Development Server](DEV-SERVER.md) - Dev server guide
- [X-Expression Guide](X-EXPRESSIONS.md) - HTML templating
- [YAML Examples](YAML-EXAMPLES.md) - Front matter examples
- [Quick Reference](QUICK-REFERENCE.md) - Command reference
- [Build Instructions](BUILD.md) - Building from source
- [Distribution Guide](DISTRIBUTION.md) - Creating packages
- [Binary Distribution](BINARY-DISTRIBUTION.md) - Binary releases
- [Changelog](CHANGELOG.md) - Version history
- [Project Summary](PROJECT-SUMMARY.md) - Project overview

## License

MIT License - feel free to use and modify as needed!
