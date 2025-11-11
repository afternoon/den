#lang racket/base

;; Templates Module - HTML Template Generation with X-Expressions

(require racket/contract
         racket/list
         racket/string
         xml)

(provide (contract-out
          [xexpr->html (-> xexpr/c string?)]
          [default-page-template (-> hash? string? xexpr/c)]
          [default-index-template (-> hash? (listof hash?) xexpr/c)]
          [default-post-template (-> hash? hash? string? xexpr/c)]))

(define (xexpr->html xexpr)
  (define out (open-output-string))
  (write-string "<!DOCTYPE html>\n" out)
  (write-xexpr xexpr out)
  (get-output-string out))

(define (default-page-template config content-xexpr)
  `(html
    (head
     (meta ([charset "UTF-8"]))
     (meta ([name "viewport"] [content "width=device-width, initial-scale=1.0"]))
     (title ,(hash-ref config 'site-title "My Site"))
     (style ([type "text/css"])
            "body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; "
            "max-width: 800px; margin: 0 auto; padding: 2rem; line-height: 1.6; } "
            "h1 { color: #333; } "
            "a { color: #0066cc; text-decoration: none; } "
            "a:hover { text-decoration: underline; } "
            ".post-meta { color: #666; font-size: 0.9em; margin-bottom: 2rem; } "
            ".post-list { list-style: none; padding: 0; } "
            ".post-list li { margin-bottom: 1.5rem; } "
            ".post-list .date { color: #666; font-size: 0.9em; }"))
    (body
     (header
      (h1 (a ([href "/"]) ,(hash-ref config 'site-title "My Site"))))
     (main ,content-xexpr)
     (footer
      (p "Generated with Racket Static Site Generator")))))

(define (default-post-template config metadata html-content)
  (default-page-template
   config
   `(article
     (h2 ,(hash-ref metadata 'title "Untitled"))
     (div ([class "post-meta"])
          ,(format "Published: ~a" (hash-ref metadata 'date "Unknown date")))
     (div ([class "content"])
          ,(xml->xexpr (document-element
                        (read-xml/document
                         (open-input-string
                          (string-append "<div>" html-content "</div>")))))))))

(define (default-index-template config posts)
  (default-page-template
   config
   `(div
     (h2 "Recent Posts")
     (ul ([class "post-list"])
         ,@(for/list ([post-meta (in-list posts)])
             `(li
               (div
                (a ([href ,(string-append "/" (hash-ref post-meta 'slug "") ".html")])
                   ,(hash-ref post-meta 'title "Untitled"))
                (span ([class "date"])
                      " — "
                      ,(hash-ref post-meta 'date "Unknown date")))))))))
