# X-Expression Examples and Patterns

## Introduction

X-expressions (xexprs) are Racket's s-expression representation of XML/HTML. This guide shows common patterns for building HTML with x-expressions in your templates.

## Basic Syntax

### Simple Element
```racket
'(p "Hello, World!")
```
→ `<p>Hello, World!</p>`

### Element with Attributes
```racket
'(a ([href "/about"] [class "nav-link"]) "About")
```
→ `<a href="/about" class="nav-link">About</a>`

### Nested Elements
```racket
'(div
  (h1 "Title")
  (p "Paragraph 1")
  (p "Paragraph 2"))
```
→ 
```html
<div>
  <h1>Title</h1>
  <p>Paragraph 1</p>
  <p>Paragraph 2</p>
</div>
```

## Dynamic Content

### Unquote for Variables
```racket
(define title "My Page")
`(h1 ,title)
```
→ `<h1>My Page</h1>`

### Unquote-Splicing for Lists
```racket
(define items '("Apple" "Banana" "Orange"))
`(ul
  ,@(map (λ (item) `(li ,item)) items))
```
→
```html
<ul>
  <li>Apple</li>
  <li>Banana</li>
  <li>Orange</li>
</ul>
```

## Common Patterns

### Navigation Menu
```racket
(define (nav-menu items)
  `(nav
    (ul ([class "menu"])
        ,@(for/list ([item items])
            `(li (a ([href ,(hash-ref item 'url)])
                    ,(hash-ref item 'title)))))))

;; Usage
(nav-menu (list (hash 'title "Home" 'url "/")
                (hash 'title "About" 'url "/about")
                (hash 'title "Contact" 'url "/contact")))
```

### Article Card
```racket
(define (article-card title date excerpt url)
  `(article ([class "card"])
    (h3 (a ([href ,url]) ,title))
    (time ([datetime ,date]) ,date)
    (p ([class "excerpt"]) ,excerpt)
    (a ([href ,url] [class "read-more"]) "Read more →")))
```

### Responsive Image
```racket
(define (responsive-image src alt)
  `(picture
    (source ([srcset ,(string-append src ".webp")]
             [type "image/webp"]))
    (img ([src ,src]
          [alt ,alt]
          [loading "lazy"]))))
```

### Code Block with Language
```racket
(define (code-block language code)
  `(pre
    (code ([class ,(string-append "language-" language)])
          ,code)))
```

### Metadata Tags
```racket
(define (meta-tags config metadata)
  `(head
    (meta ([charset "UTF-8"]))
    (meta ([name "viewport"] 
           [content "width=device-width, initial-scale=1.0"]))
    (title ,(hash-ref metadata 'title))
    (meta ([name "description"] 
           [content ,(hash-ref metadata 'description "")]))
    (meta ([property "og:title"] 
           [content ,(hash-ref metadata 'title)]))
    (meta ([property "og:description"] 
           [content ,(hash-ref metadata 'description "")]))
    (link ([rel "canonical"] 
           [href ,(string-append (hash-ref config 'site-url)
                                 (hash-ref metadata 'slug))]))))
```

## Conditional Content

### Using If
```racket
(define (post-with-author title author)
  `(article
    (h1 ,title)
    ,@(if author
          `((p ([class "author"]) "By " ,author))
          '())))
```

### Using Match
```racket
(define (format-date date-str)
  (match date-str
    ["" `(span "No date")]
    [d `(time ([datetime ,d]) ,d)]))
```

### Using Cond
```racket
(define (status-badge status)
  (cond
    [(string=? status "draft")
     `(span ([class "badge draft"]) "Draft")]
    [(string=? status "published")
     `(span ([class "badge published"]) "Published")]
    [else
     `(span ([class "badge"]) ,status)]))
```

## List Generation

### For/List
```racket
(define (post-list posts)
  `(ul ([class "posts"])
       ,@(for/list ([post posts])
           `(li
             (a ([href ,(post-url post)])
                ,(post-title post))))))
```

### For/List with Filtering
```racket
(define (featured-posts posts)
  `(div ([class "featured"])
        ,@(for/list ([post posts]
                     #:when (post-featured? post))
            (post-card post))))
```

### For/List with Index
```racket
(define (numbered-list items)
  `(ol
    ,@(for/list ([item items]
                 [i (in-naturals 1)])
        `(li ([data-index ,(number->string i)])
             ,item))))
```

## Composition Patterns

### Higher-Order Templates
```racket
(define (with-sidebar content sidebar)
  `(div ([class "layout"])
    (main ,content)
    (aside ,sidebar)))

(define (sidebar-links links)
  `(nav
    (h3 "Quick Links")
    (ul ,@(map (λ (l) `(li (a ([href ,l]) ,l))) links))))

;; Usage
(with-sidebar
  '(article (h1 "Main Content"))
  (sidebar-links '("/about" "/contact")))
```

### Template Inheritance
```racket
(define (base-template config title content)
  `(html
    (head
     (meta ([charset "UTF-8"]))
     (title ,title " | " ,(hash-ref config 'site-title)))
    (body
     (header (h1 ,(hash-ref config 'site-title)))
     (main ,content)
     (footer (p "© 2025")))))

(define (post-template config post)
  (base-template 
   config
   (hash-ref (post-metadata post) 'title)
   `(article
     (h2 ,(hash-ref (post-metadata post) 'title))
     (div ,(post-content post)))))
```

### Wrapper Functions
```racket
(define (wrap-in-section class content)
  `(section ([class ,class])
            ,content))

(define (with-container xexpr)
  `(div ([class "container"]) ,xexpr))

;; Composition
(with-container
  (wrap-in-section "hero"
    '(h1 "Welcome")))
```

## Advanced Patterns

### Recursive Structures (Table of Contents)
```racket
(define (toc-item item)
  `(li
    (a ([href ,(hash-ref item 'id)])
       ,(hash-ref item 'title))
    ,@(if (hash-has-key? item 'children)
          `((ul ,@(map toc-item (hash-ref item 'children))))
          '())))

(define (table-of-contents items)
  `(nav ([class "toc"])
    (h2 "Table of Contents")
    (ul ,@(map toc-item items))))
```

### Grid Layout Generator
```racket
(define (grid columns items)
  `(div ([class "grid"]
         [style ,(format "grid-template-columns: repeat(~a, 1fr)" columns)])
        ,@(map (λ (item) `(div ([class "grid-item"]) ,item))
               items)))
```

### Tag Cloud
```racket
(define (tag-cloud tags)
  `(div ([class "tag-cloud"])
        ,@(for/list ([tag (hash-keys tags)])
            (define count (hash-ref tags tag))
            (define size (+ 0.8 (* 0.2 (min count 5))))
            `(a ([href ,(string-append "/tags/" tag)]
                 [style ,(format "font-size: ~aem" size)])
                ,tag))))
```

## Practical Examples

### Complete Blog Post Template
```racket
(define (blog-post-template config metadata html-content)
  (define title (hash-ref metadata 'title))
  (define date (hash-ref metadata 'date))
  (define tags (hash-ref metadata 'tags '()))
  
  `(html
    (head
     (meta ([charset "UTF-8"]))
     (title ,title " | " ,(hash-ref config 'site-title))
     (link ([rel "stylesheet"] [href "/style.css"])))
    (body
     (header
      (nav
       (a ([href "/"]) "Home")
       (a ([href "/archive"]) "Archive")
       (a ([href "/about"]) "About")))
     (article
      (header
       (h1 ,title)
       (div ([class "meta"])
            (time ([datetime ,date]) ,date)
            ,@(if (not (null? tags))
                  `((span " • ")
                    (span ([class "tags"])
                          ,@(for/list ([tag tags]
                                       [i (in-naturals)])
                              `(span
                                ,@(if (> i 0) '(" ") '())
                                (a ([href ,(string-append "/tags/" tag)]) 
                                   ,tag)))))
                  '())))
      (div ([class "content"]) ,html-content))
     (footer
      (p "Built with Racket SSG")))))
```

### Homepage with Featured Posts
```racket
(define (homepage-template config featured-posts recent-posts)
  `(html
    (head
     (meta ([charset "UTF-8"]))
     (title ,(hash-ref config 'site-title))
     (link ([rel "stylesheet"] [href "/style.css"])))
    (body
     (header
      (h1 ([class "site-title"]) 
          ,(hash-ref config 'site-title))
      (p ([class "tagline"]) 
         "Exploring technology and ideas"))
     
     (section ([class "featured"])
              (h2 "Featured Posts")
              (div ([class "featured-grid"])
                   ,@(map featured-post-card featured-posts)))
     
     (section ([class "recent"])
              (h2 "Recent Posts")
              (ul ([class "post-list"])
                  ,@(map post-list-item recent-posts)))
     
     (footer
      (p "© 2025 | Powered by Racket")))))
```

## Tips and Best Practices

### 1. Use Helper Functions
Break complex templates into smaller, reusable pieces:
```racket
(define (icon name)
  `(svg ([class ,(string-append "icon-" name)])
        (use ([href ,(string-append "#icon-" name)]))))

(define (button text url)
  `(a ([href ,url] [class "button"])
      ,text))
```

### 2. Consistent Attribute Ordering
```racket
;; Good: consistent order
`(div ([class "card"] [id "main"] [data-id "123"]) ...)

;; Also good: alphabetical
`(div ([class "card"] [data-id "123"] [id "main"]) ...)
```

### 3. Document Complex Xexprs
```racket
;; Creates a responsive image gallery
;; images: list of {url: string, alt: string, caption: string}
(define (image-gallery images)
  `(div ([class "gallery"])
        ...))
```

### 4. Use Let for Clarity
```racket
(define (post-card post)
  (define title (hash-ref (post-metadata post) 'title))
  (define date (hash-ref (post-metadata post) 'date))
  (define slug (hash-ref (post-metadata post) 'slug))
  
  `(article
    (h3 (a ([href ,slug]) ,title))
    (time ,date)))
```

### 5. Validate Structure
```racket
(require xml)

;; Validate xexpr is well-formed
(define (valid-xexpr? x)
  (with-handlers ([exn:fail? (λ (_) #f)])
    (xexpr->xml x)
    #t))
```

## Resources

- [Racket XML Documentation](https://docs.racket-lang.org/xml/)
- [X-expressions Guide](https://docs.racket-lang.org/xml/index.html#%28part._xexpr%29)
- Web Server HTML: `(require web-server/http/xexpr)`

Happy templating!
-e 

---
