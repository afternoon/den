# Architecture & Design

## Overview

This static site generator follows a clean, modular architecture with well-separated concerns. Each module has a specific responsibility and communicates through well-defined contracts.

## Module Structure

```
racket-ssg/
├── config.rkt          - Configuration parsing and management
├── front-matter.rkt    - Markdown front matter parsing  
├── templates.rkt       - HTML template generation (x-expressions)
├── generator.rkt       - Main generation logic (orchestration)
├── dev-server.rkt      - Development server with live reload
├── main.rkt           - CLI entry point
└── info.rkt           - Package metadata
```

## Data Flow

```
User Config (config.rkt)
        ↓
    Generator (generator.rkt)
        ↓
    ┌───┴───────────┐
    ↓               ↓
Markdown Files → Front Matter Parser (front-matter.rkt)
    ↓               ↓
    ↓           Metadata (hash)
    ↓               ↓
    ↓           Content (string)
    ↓               ↓
Markdown → HTML     ↓
    ↓               ↓
    └───┬───────────┘
        ↓
    Templates (templates.rkt)
        ↓
    X-expressions
        ↓
    HTML Files
```

## Module Details

### config.rkt

**Purpose**: Configuration file parsing and access

**Key Functions**:
- `read-config`: Loads and evaluates a Racket configuration file
- `config-*`: Accessor functions for configuration values

**Data Structure**:
```racket
(struct site-config (site-title 
                     site-url 
                     content-dir 
                     output-dir 
                     template-fn))
```

**Design Notes**:
- Configuration files are Racket code, allowing full programmatic control
- Uses namespace evaluation for sandboxing
- Provides sensible defaults for all settings

### front-matter.rkt

**Purpose**: Parse YAML front matter from Markdown files

**Key Functions**:
- `parse-file-with-frontmatter`: Splits content into metadata and body
- `make-post`: Creates a post record
- `yaml-string->hash`: Converts YAML to Racket hash with symbol keys
- `yaml-value->racket`: Recursively converts YAML values to appropriate Racket types

**Format**:
```markdown
---
key: value
nested:
  key1: value1
  key2: value2
list:
  - item1
  - item2
---

Content here...
```

**Data Structure**:
```racket
(struct post (metadata content path))
; where metadata is a hash with symbol keys
```

**Design Notes**:
- Uses the `yaml` package for full YAML 1.1 spec support
- Converts string keys to symbols for easier access in Racket
- Handles all YAML types: strings, numbers, booleans, lists, nested maps
- Gracefully handles missing front matter
- Recursive conversion of nested structures

### templates.rkt

**Purpose**: HTML generation using x-expressions

**Key Functions**:
- `xexpr->html`: Converts x-expression to HTML string
- `default-page-template`: Base page structure
- `default-post-template`: Individual post layout
- `default-index-template`: Post listing layout

**X-Expression Format**:
```racket
; Basic element
'(tag content)

; With attributes
'(tag ([attr val] ...) content)

; Dynamic values (unquote)
`(h1 ,variable)

; Multiple children
'(div (h1 "Title") (p "Text"))
```

**Design Notes**:
- X-expressions are Racket's native HTML representation
- Type-safe at generation time
- Easy to compose and transform
- Users can provide custom template functions

### generator.rkt

**Purpose**: Orchestrate the site generation process

**Key Functions**:
- `generate-site`: Main entry point
- `find-markdown-files`: Discover content files
- `parse-post`: Convert Markdown file to post structure
- `generate-post-page`: Create individual HTML pages
- `generate-index-page`: Create listing page
- `markdown->html`: Convert Markdown to HTML

**Process**:
1. Load configuration
2. Find all Markdown files
3. Parse each file (front matter + content)
4. Sort posts by date
5. Generate individual pages
6. Generate index page

**Design Notes**:
- Uses the `markdown` package for Markdown → HTML
- Functional design with minimal side effects
- Clear separation between parsing and generation

### main.rkt

**Purpose**: Command-line interface

**Features**:
- Argument parsing with `racket/cmdline`
- Config file specification via `-c` flag
- Two modes: `build` and `serve`
- Port and host configuration for dev server

**Commands**:
- `build`: One-time site generation
- `serve`: Start development server with file watching

### dev-server.rkt

**Purpose**: Development server with file watching and live reload

**Key Functions**:
- `start-dev-server`: Main entry point for dev server
- `start-file-watcher`: Watch files for changes
- `handle-request`: HTTP request handling
- `inject-live-reload`: Add live reload script to HTML

**Features**:
- File watching using `file-watchers` package
- Built-in web server using `web-server-lib`
- Automatic site regeneration on file changes
- Live reload via JavaScript injection
- Smart debouncing (1-second cooldown)
- Graceful error handling

**Design Notes**:
- Uses `robust-watch` for cross-platform compatibility
- Watches content directory and config file
- Injects live reload script before `</body>` tag
- Provides `/__dev__/check` endpoint for polling
- Handles all common MIME types
- Runs file watchers in separate threads

## Design Principles

### 1. Modularity

Each module has a single, well-defined responsibility:
- Config: parse configuration
- Front-matter: parse metadata
- Templates: generate HTML
- Generator: orchestrate
- Main: CLI interface

### 2. Contracts

All public functions have explicit contracts:
```racket
(provide (contract-out
          [function-name (-> input-type output-type)]))
```

This provides:
- Self-documenting code
- Runtime type checking
- Clear API boundaries

### 3. Functional Design

- Minimal mutable state
- Pure functions where possible
- Data transformation pipeline
- Composable operations

### 4. Extensibility

Multiple extension points:
- Custom configuration values
- Custom template functions
- Custom metadata fields
- Extensible front matter format

### 5. Reusability

Leverage existing packages:
- `markdown` for Markdown parsing
- `yaml` for YAML front matter parsing
- `xml` for x-expression handling
- `racket/file` for file operations
- `racket/cmdline` for CLI

## X-Expression Philosophy

X-expressions are superior to string templates because:

1. **Type Safety**: Errors caught at generation time
2. **Composability**: Functions return data structures
3. **Transformation**: Easy to manipulate before rendering
4. **Native**: No template language to learn
5. **Power**: Full Racket available

Example transformation:
```racket
(define (add-class xexpr class)
  (match xexpr
    [`(,tag ([,attrs ,vals] ...) ,children ...)
     `(,tag ([,@attrs] [class ,class]) ,@children)]
    [`(,tag ,children ...)
     `(,tag ([class ,class]) ,@children)]))
```

## Extension Examples

### Custom Metadata Fields

Add to front matter:
```yaml
---
title: My Post
date: 2025-01-15
author: Jane Doe
tags: racket, programming
featured: true
---
```

Access in templates:
```racket
(hash-ref metadata 'author "Anonymous")
(hash-ref metadata 'tags "")
```

### Custom Template Functions

In config file:
```racket
(define (custom-post-template config metadata html)
  (page-template
   config
   `(article
     ,@(if (hash-ref metadata 'featured #f)
           '((div ([class "featured-badge"]) "Featured"))
           '())
     (h1 ,(hash-ref metadata 'title))
     (div ([class "content"]) ,html))))
```

### Plugin Architecture

Could add plugin support:
```racket
; In config
(define plugins '(sitemap-plugin 
                  rss-plugin 
                  syntax-highlighting-plugin))

; Generator calls plugin hooks
(for ([plugin plugins])
  (plugin-after-generation plugin config posts))
```

## Performance Considerations

- **File I/O**: Batch operations, avoid repeated reads
- **Sorting**: Done once after parsing all posts
- **Templating**: X-expressions compile to code
- **Caching**: Could add output caching for unchanged files

## Future Enhancements

Possible additions:
- RSS/Atom feed generation
- Sitemap generation
- Taxonomy support (tags, categories)
- Draft post support
- Asset copying/processing
- Incremental builds
- Watch mode for development
- Live reload server
- Pagination support
- Search index generation
- Syntax highlighting for code blocks

## Comparison to Other SSGs

### vs Hugo (Go)
- **Racket SSG**: More programmable, Lisp flexibility
- **Hugo**: Faster, more features out-of-box

### vs Jekyll (Ruby)
- **Racket SSG**: Simpler, x-expressions vs Liquid templates
- **Jekyll**: Mature ecosystem, plugin library

### vs Astro (JavaScript)
- **Racket SSG**: Functional purity, contract safety
- **Astro**: Component islands, framework integration

## Why Racket?

Racket excels at this task because:

1. **S-expressions**: Native HTML representation
2. **Metaprogramming**: Easy to extend and customize
3. **Contracts**: Built-in API documentation and validation
4. **Modules**: Clean namespace management
5. **Batteries included**: File I/O, parsing, CLI all built-in
6. **Macros**: Could add DSLs for templating
7. **Documentation**: DrRacket integration, Scribble

This architecture provides a solid foundation for a static site generator while remaining simple and maintainable.
-e 

---
