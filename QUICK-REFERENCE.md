# Quick Reference Card

## Installation

```bash
raco pkg install markdown yaml file-watchers
```

## Basic Commands

```bash
# Development server (recommended!)
racket main.rkt serve

# Development server with options
racket main.rkt serve -c my-config.rkt -p 3000

# Build once
racket main.rkt build

# Build with custom config
racket main.rkt build -c my-config.rkt
```

## Front Matter Template

```yaml
---
title: Post Title
date: 2025-01-15
slug: post-slug
tags:
  - tag1
  - tag2
author:
  name: Your Name
  email: you@example.com
---

# Your content here
```

## Configuration Template

```racket
#lang racket/base

(define site-title "My Site")
(define site-url "https://example.com")
(define content-dir "content")
(define output-dir "public")

;; Optional: Custom template
(define (page-template config content)
  `(html
    (head (title ,(hash-ref config 'site-title)))
    (body ,content)))
```

## Common X-Expression Patterns

```racket
;; Element
'(p "text")

;; With attributes
'(a ([href "/page"]) "link")

;; Dynamic value
`(h1 ,title)

;; Multiple children
'(div (h1 "Title") (p "Text"))

;; Unquote-splicing for lists
`(ul ,@(map (λ (x) `(li ,x)) items))
```

## Accessing Front Matter

```racket
;; Simple values
(hash-ref metadata 'title)
(hash-ref metadata 'date)

;; With default
(hash-ref metadata 'author "Anonymous")

;; Lists
(hash-ref metadata 'tags '())

;; Nested
(define author (hash-ref metadata 'author))
(hash-ref author 'name)

;; Check existence
(hash-has-key? metadata 'featured)
```

## Project Structure

```
my-site/
├── config.rkt          # Site configuration
├── content/            # Markdown posts
│   ├── post1.md
│   └── post2.md
└── public/             # Generated output
    ├── index.html
    ├── post1.html
    └── post2.html
```

## Common Tasks

### Create a New Post

```bash
cat > content/my-post.md << 'EOF'
---
title: My New Post
date: 2025-01-15
slug: my-post
---

# Hello World

This is my post content.
EOF
```

### Add Tags

```yaml
tags:
  - racket
  - tutorial
  - web
```

### Add Custom Metadata

```yaml
reading_time: 5
difficulty: intermediate
featured: true
```

### Custom CSS

```racket
(define (page-template config content)
  `(html
    (head
     (link ([rel "stylesheet"] [href "/style.css"])))
    (body ,content)))
```

## Troubleshooting

### Front Matter Not Parsing
- Check for three dashes `---` at start and end
- Ensure proper YAML indentation (spaces, not tabs)
- Quote strings with special characters

### Template Errors
- Ensure all `hash-ref` calls have defaults
- Check for unmatched quotes in x-expressions
- Verify attribute lists have proper format `([key val] ...)`

### Generation Errors
- Ensure markdown and yaml packages are installed
- Check file permissions on output directory
- Verify all referenced files exist

## Documentation Files

- `README.md` - Main documentation
- `QUICKSTART.md` - Getting started
- `ARCHITECTURE.md` - Design details
- `XEXPR-GUIDE.md` - X-expression patterns
- `YAML-EXAMPLES.md` - Front matter examples
- `CHANGELOG.md` - Version history

## Links

- Racket: https://racket-lang.org/
- X-expressions: https://docs.racket-lang.org/xml/
- YAML Spec: https://yaml.org/
- Markdown: https://commonmark.org/

## Tips

1. Use ISO date format: `2025-01-15`
2. Quote titles with colons: `"Title: Subtitle"`
3. Consistent indentation in YAML (2 spaces)
4. Test YAML at yamllint.com
5. Keep slugs URL-friendly (lowercase, hyphens)
6. Use `hash-ref` with defaults for optional fields
7. Validate x-expressions before generating
8. Version control your content directory

## Quick Examples

### Simple Post
```yaml
---
title: Hello World
date: 2025-01-15
---
My first post!
```

### Rich Metadata
```yaml
---
title: Advanced Post
date: 2025-01-15
tags: [racket, web]
author:
  name: Jane Doe
featured: true
---
```

### Custom Template
```racket
(define (post-template config metadata html)
  `(article
    (h1 ,(hash-ref metadata 'title))
    (time ,(hash-ref metadata 'date))
    (div ,html)))
```
-e 

---
