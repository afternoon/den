# YAML Front Matter Examples

This guide shows the various YAML features you can use in your front matter, now that we're using the full `yaml` package instead of a simple parser.

## Basic Examples

### Simple Key-Value Pairs

```yaml
---
title: My Blog Post
date: 2025-01-15
author: Jane Doe
slug: my-post
---
```

### With Different Types

```yaml
---
title: Hello World        # String
view_count: 42           # Integer
rating: 4.5              # Float
published: true          # Boolean
draft: false             # Boolean
archived: null           # Null
---
```

## Lists (Sequences)

### Simple Lists

```yaml
---
title: My Post
tags:
  - racket
  - programming
  - tutorial
categories:
  - Technical
  - Web Development
---
```

### Inline List Syntax

```yaml
---
title: My Post
tags: [racket, programming, tutorial]
keywords: [web, static, generator]
---
```

## Nested Structures

### Nested Mappings

```yaml
---
title: Advanced Post
author:
  name: Jane Doe
  email: jane@example.com
  social:
    twitter: "@janedoe"
    github: "janedoe"
seo:
  description: A comprehensive guide
  keywords:
    - yaml
    - front matter
  og_title: Advanced YAML Usage
---
```

### Lists of Objects

```yaml
---
title: Multi-Author Post
authors:
  - name: Jane Doe
    role: Writer
    email: jane@example.com
  - name: John Smith
    role: Editor
    email: john@example.com
related_posts:
  - title: Introduction to YAML
    url: /intro-yaml
    date: 2025-01-10
  - title: Racket Basics
    url: /racket-basics
    date: 2025-01-12
---
```

## Practical Use Cases

### Blog Post Metadata

```yaml
---
title: Complete Guide to Static Site Generators
date: 2025-01-20
updated: 2025-01-25
author: Jane Doe
slug: ssg-guide
featured: true
excerpt: Learn everything about static site generators
tags:
  - web development
  - ssg
  - jamstack
categories:
  - Tutorials
  - Web
reading_time: 15
difficulty: intermediate
series:
  name: Static Site Generation
  part: 1
  total: 5
---
```

### SEO and Social Media

```yaml
---
title: My Article
seo:
  title: My Article - Complete Guide
  description: A comprehensive guide to the topic
  keywords:
    - keyword1
    - keyword2
    - keyword3
  canonical: https://example.com/my-article
  robots: index, follow
social:
  og_title: My Amazing Article
  og_description: Learn about this topic
  og_image: /images/article-cover.jpg
  og_type: article
  twitter_card: summary_large_image
  twitter_creator: "@username"
---
```

### Content Scheduling

```yaml
---
title: Scheduled Post
date: 2025-01-15
published: true
publish_date: 2025-01-15T09:00:00Z
expires: 2026-01-15
featured_until: 2025-02-01
show_in_feed: true
allow_comments: true
---
```

### Multi-Language Support

```yaml
---
title: Multilingual Post
lang: en
translations:
  es: /es/mi-articulo
  fr: /fr/mon-article
  de: /de/mein-artikel
alternate_versions:
  - lang: es
    title: Mi Artículo
    url: /es/mi-articulo
  - lang: fr
    title: Mon Article
    url: /fr/mon-article
---
```

### Product/Project Pages

```yaml
---
title: My Awesome Project
type: project
project:
  status: active
  version: 2.1.0
  repo: https://github.com/user/project
  demo: https://demo.example.com
  license: MIT
  technologies:
    - Racket
    - Web Development
    - Static Sites
  features:
    - Fast generation
    - X-expression templates
    - YAML front matter
  screenshots:
    - url: /images/screenshot1.png
      caption: Main interface
    - url: /images/screenshot2.png
      caption: Configuration panel
---
```

### Academic/Documentation Pages

```yaml
---
title: Research Paper
type: academic
paper:
  abstract: This paper explores...
  authors:
    - name: Dr. Jane Smith
      affiliation: University of Example
      orcid: 0000-0000-0000-0000
    - name: Prof. John Doe
      affiliation: Tech Institute
  publication:
    journal: Journal of Computer Science
    volume: 42
    issue: 3
    pages: 123-145
    year: 2025
    doi: 10.1234/jcs.2025.001
  keywords:
    - static sites
    - functional programming
    - web development
  citations:
    - Smith et al. 2024
    - Doe and Johnson 2023
---
```

## Advanced Patterns

### Conditional Content

```yaml
---
title: Platform-Specific Post
platforms:
  web:
    enabled: true
    path: /web/article
  mobile:
    enabled: false
  desktop:
    enabled: true
    path: /desktop/article
---
```

### Feature Flags

```yaml
---
title: Beta Features
features:
  comments: true
  reactions: true
  share_buttons: true
  related_posts: true
  table_of_contents: false
experimental:
  - ai_summaries
  - voice_reader
---
```

### Workflow Metadata

```yaml
---
title: Draft Article
workflow:
  status: review
  assigned_to: editor@example.com
  due_date: 2025-02-01
  checklist:
    - proofread: true
    - images_optimized: false
    - seo_checked: true
    - links_verified: false
  reviewers:
    - name: Alice
      status: approved
    - name: Bob
      status: pending
---
```

## Accessing Front Matter in Templates

In your Racket templates, front matter values are available in the metadata hash:

```racket
;; Simple values
(hash-ref metadata 'title)
(hash-ref metadata 'date)
(hash-ref metadata 'published #f)  ; with default

;; Lists
(hash-ref metadata 'tags '())

;; Nested values
(define author (hash-ref metadata 'author))
(hash-ref author 'name)
(hash-ref author 'email)

;; Checking if key exists
(hash-has-key? metadata 'featured)

;; Iterating over lists
(for/list ([tag (hash-ref metadata 'tags '())])
  `(a ([href ,(string-append "/tags/" tag)])
      ,tag))
```

## Tips and Best Practices

### 1. Use Consistent Date Formats

```yaml
date: 2025-01-15              # Good: ISO format
date: 2025-01-15T09:00:00Z    # Even better: with time
```

### 2. Quote Special Characters

```yaml
title: "Post: A Guide"        # Colon needs quotes
title: "It's working!"        # Apostrophe is safe but can quote
title: 'Use "quotes" here'    # Single quotes preserve double quotes
```

### 3. Multiline Strings

```yaml
# Literal style (preserves line breaks)
description: |
  This is a multiline
  description that preserves
  line breaks.

# Folded style (folds into single line)
excerpt: >
  This is a long excerpt
  that will be folded into
  a single line.
```

### 4. Use Anchors and Aliases (Advanced)

```yaml
---
defaults: &defaults
  author: Default Author
  category: Uncategorized

post1:
  <<: *defaults
  title: First Post

post2:
  <<: *defaults
  title: Second Post
  author: Special Author  # Override
---
```

### 5. Validation

Consider defining expected fields for your posts:

```racket
;; In your templates
(define required-fields '(title date slug))
(define optional-fields '(author tags excerpt featured))

(define (validate-metadata metadata)
  (for ([field required-fields])
    (unless (hash-has-key? metadata field)
      (error 'validate "Missing required field:" field))))
```

## Common Pitfalls

### 1. Indentation Matters

```yaml
# Wrong - invalid indentation
tags:
- tag1
  - tag2

# Right - consistent indentation
tags:
  - tag1
  - tag2
```

### 2. Mixing Tabs and Spaces

YAML requires spaces for indentation, not tabs.

### 3. Colons in Strings

```yaml
title: My Post: A Guide    # Wrong - might parse incorrectly
title: "My Post: A Guide"  # Right - quoted
```

### 4. Boolean Values

```yaml
published: yes      # Parses as boolean true
published: no       # Parses as boolean false
published: true     # Also boolean true
published: "yes"    # Parses as string "yes"
```

## Resources

- [YAML Specification](https://yaml.org/spec/)
- [Racket YAML Package Docs](https://docs.racket-lang.org/yaml/)
- [YAML Lint](http://www.yamllint.com/) - Validate your YAML online

## Migration from Simple Parser

If you were using the simple key:value parser before, your existing posts will continue to work. But now you can enhance them with:

- Lists for tags and categories
- Nested author information
- Rich SEO metadata
- Complex project data
- Multi-language support
- And much more!

Happy YAMLing! 🎉
-e 

---
