#lang racket/base

;; Generator Module - Static Site Generation

(require racket/contract
         racket/file
         racket/path
         racket/list
         racket/string
         markdown
         "config.rkt"
         "front-matter.rkt"
         "templates.rkt")

(provide (contract-out
          [generate-site (-> path-string? void?)]))

(define (generate-site config-path)
  (define config (read-config config-path))

  (printf "Generating site...\n")
  (printf "  Site title: ~a\n" (config-site-title config))
  (printf "  Content dir: ~a\n" (config-content-dir config))
  (printf "  Output dir: ~a\n" (config-output-dir config))

  (define output-dir (config-output-dir config))
  (when (directory-exists? output-dir)
    (delete-directory/files output-dir))
  (make-directory* output-dir)

  (define content-dir (config-content-dir config))
  (define markdown-files (find-markdown-files content-dir))

  (printf "  Found ~a markdown file(s)\n" (length markdown-files))

  (define posts
    (for/list ([md-file (in-list markdown-files)])
      (parse-post md-file content-dir)))

  (define sorted-posts
    (sort posts
          (λ (a b)
            (string>? (hash-ref (post-metadata a) 'date "")
                      (hash-ref (post-metadata b) 'date "")))))

  (for ([post (in-list sorted-posts)])
    (generate-post-page config post output-dir))

  (generate-index-page config sorted-posts output-dir)

  (printf "Site generation complete!\n"))

(define (find-markdown-files dir)
  (if (directory-exists? dir)
      (for/list ([path (in-directory dir)]
                 #:when (and (file-exists? path)
                            (member (path-get-extension path) '(#".md" #".markdown"))))
        path)
      '()))

(define (parse-post md-file content-dir)
  (define content (file->string md-file))
  (define-values (metadata markdown-text) (parse-file-with-frontmatter content))

  (define slug
    (hash-ref metadata 'slug
              (path->string
               (path-replace-extension
                (file-name-from-path md-file) ""))))

  (define metadata-with-slug
    (hash-set metadata 'slug slug))

  (make-post metadata-with-slug markdown-text (path->string md-file)))

(define (generate-post-page config post output-dir)
  (define metadata (post-metadata post))
  (define markdown-text (post-content post))

  (define html-content (markdown->html markdown-text))

  (define config-hash
    (hash 'site-title (config-site-title config)
          'site-url (config-site-url config)))

  (define page-xexpr (default-post-template config-hash metadata html-content))

  (define html (xexpr->html page-xexpr))

  (define slug (hash-ref metadata 'slug "untitled"))
  (define output-path (build-path output-dir (string-append slug ".html")))

  (display-to-file html output-path #:exists 'replace)
  (printf "  Generated: ~a\n" output-path))

(define (generate-index-page config posts output-dir)
  (define config-hash
    (hash 'site-title (config-site-title config)
          'site-url (config-site-url config)))

  (define posts-metadata
    (map post-metadata posts))

  (define index-xexpr (default-index-template config-hash posts-metadata))

  (define html (xexpr->html index-xexpr))

  (define output-path (build-path output-dir "index.html"))
  (display-to-file html output-path #:exists 'replace)
  (printf "  Generated: ~a\n" output-path))

(define (markdown->html md-text)
  (define out (open-output-string))
  (parameterize ([current-output-port out])
    (parse-markdown (open-input-string md-text)))
  (get-output-string out))
