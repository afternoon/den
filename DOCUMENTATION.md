# Racket Static Site Generator

A clean, simple static site generator built in Racket, similar to Hugo or Astro. It reads Markdown files with front matter, generates HTML pages using x-expressions, and creates an index page with all posts in chronological order.

## Features

- 📝 Markdown content with YAML front matter (full YAML support via `yaml` package)
- 🎨 X-expression based HTML templates (native Racket s-expressions)
- 📦 Uses existing Racket packages (markdown, yaml, xml)
- 🔧 Configurable via Racket code
- 🎯 Clean, functional implementation following Racket best practices

## Installation

### Option 1: Standalone Binary (Recommended)

Download pre-built binaries from [GitHub Releases](https://github.com/yourusername/racket-ssg/releases):

```bash
# Linux
wget https://github.com/yourusername/racket-ssg/releases/latest/download/racket-ssg-linux-x86_64.tar.gz
tar xzf racket-ssg-linux-x86_64.tar.gz
sudo cp bin/racket-ssg /usr/local/bin/

# macOS (Apple Silicon)
wget https://github.com/yourusername/racket-ssg/releases/latest/download/racket-ssg-macos-arm64.tar.gz
tar xzf racket-ssg-macos-arm64.tar.gz
sudo cp bin/racket-ssg /usr/local/bin/

# macOS (Intel)
wget https://github.com/yourusername/racket-ssg/releases/latest/download/racket-ssg-macos-x86_64.tar.gz
tar xzf racket-ssg-macos-x86_64.tar.gz
sudo cp bin/racket-ssg /usr/local/bin/
```

No Racket installation required! The binary includes everything needed.

### Option 2: Package Managers

**Homebrew (macOS/Linux):**
```bash
brew install yourusername/tap/racket-ssg
```

**APT (Debian/Ubuntu):**
```bash
sudo add-apt-repository ppa:yourusername/racket-ssg
sudo apt update
sudo apt install racket-ssg
```

**More package managers** - See [DISTRIBUTION.md](DISTRIBUTION.md)

### Option 3: From Source

If you have Racket installed:

```bash
# Install Racket packages
raco pkg install markdown yaml file-watchers

# Build from source
make build

# Install system-wide
sudo make install
```

Note: `web-server-lib` is included in standard Racket distributions.

## Project Structure

```
racket-ssg/
├── config.rkt          # Configuration module
├── front-matter.rkt    # Front matter parsing
├── templates.rkt       # HTML template functions
├── generator.rkt       # Main generator logic
├── main.rkt           # Entry point
├── example-config.rkt # Example configuration file
└── content/           # Your markdown content
    ├── post1.md
    └── post2.md
```

## Usage

### 1. Create Configuration

Create a `site-config.rkt` file:

```racket
#lang racket/base

;; Basic site information
(define site-title "My Racket Blog")
(define site-url "https://example.com")

;; Directory paths
(define content-dir "content")
(define output-dir "public")
```

### 2. Write Content

Create Markdown files in your content directory with front matter:

```markdown
---
title: My First Post
date: 2025-01-15
slug: first-post
---

# Hello World

This is my first post!
```

Front matter fields:
- `title`: Post title (required)
- `date`: Publication date in YYYY-MM-DD format (used for sorting)
- `slug`: URL slug (optional, defaults to filename)

### 3. Generate Site

#### Build Mode (One-Time Generation)

Generate your site once:

```bash
# Using installed binary
racket-ssg build -c site-config.rkt

# Or from source
racket main.rkt build -c site-config.rkt
```

Or using the default config file:

```bash
racket-ssg build
```

This will:
1. Read all Markdown files from the content directory
2. Parse front matter and content
3. Convert Markdown to HTML
4. Generate individual HTML pages
5. Create an index page with links to all posts (sorted by date)
6. Output everything to the public directory

#### Serve Mode (Development Server) - Recommended!

Start a development server with automatic file watching and live reload:

```bash
# Using installed binary
racket-ssg serve

# Or from source
racket main.rkt serve
```

With custom options:

```bash
racket-ssg serve -c site-config.rkt -p 3000 --host 0.0.0.0
```

Features:
- 🔄 **Auto-regeneration**: Watches content and config files
- 🚀 **Live reload**: Browser refreshes automatically
- 🌐 **Built-in server**: No Python needed!
- 📝 **Error handling**: See build errors in terminal
- ⚡ **Smart debouncing**: Prevents excessive rebuilds

Options:
- `-c, --config FILE`: Configuration file (default: config.rkt)
- `-p, --port PORT`: Port number (default: 8000)
- `--host HOST`: Host address (default: 127.0.0.1)

### 4. View Your Site

With serve mode (recommended):
```bash
racket main.rkt serve
# Visit http://localhost:8000
# Edit content and see changes instantly!
```

With build mode:
```bash
cd public
python -m http.server 8000
```

## Customization

### Custom Templates

You can define custom template functions using x-expressions:

```racket
;; In your config file
(define (page-template config content)
  `(html
    (head
     (title ,(hash-ref config 'site-title))
     (link ([rel "stylesheet"] [href "/styles.css"])))
    (body
     (div ([class "container"])
          (header
           (h1 ([class "site-title"]) 
               ,(hash-ref config 'site-title)))
          (main ,content)
          (footer
           (p "© 2025 My Site"))))))
```

### X-Expression Format

X-expressions use Racket's s-expression syntax for HTML:

```racket
;; Element: (tag content...)
'(p "Hello")

;; With attributes: (tag ([attr val] ...) content...)
'(a ([href "/about"]) "About")

;; Nested structure
'(div ([class "post"])
      (h2 "Title")
      (p "Content"))

;; Unquote for dynamic values
`(h1 ,title-variable)
```

## Architecture

The generator is organized into clean, focused modules:

- **config.rkt**: Configuration parsing and management
- **front-matter.rkt**: YAML-like front matter parsing
- **templates.rkt**: X-expression based template functions
- **generator.rkt**: Core generation logic (orchestration)
- **main.rkt**: CLI entry point

Each module has well-defined contracts and follows Racket conventions.

## Example

See the included example configuration and content:

```bash
# Generate the example site
racket main.rkt -c example-config.rkt

# View the result
open public/index.html
```

## Dependencies

- `racket/base` (built-in)
- `markdown` - For Markdown parsing
- `yaml` - For YAML front matter parsing
- `xml` (built-in) - For x-expression handling
- `file-watchers` - For watching file changes in dev server
- `web-server-lib` (built-in) - For development server

## Philosophy

This generator follows Racket best practices:

1. **Contracts**: All public functions have explicit contracts
2. **Modularity**: Clean separation of concerns
3. **Functional**: Minimal side effects, composable functions
4. **Reuse**: Leverages existing packages rather than reinventing
5. **Simplicity**: Clear, readable code over clever abstractions

## License

MIT License - feel free to use and modify as needed!
-e 
