#lang racket/base

;; Front Matter Module - YAML Front Matter Parsing

(require racket/contract
         racket/string
         racket/match
         yaml)

(provide (contract-out
          [parse-file-with-frontmatter (-> string? (values hash? string?))]
          [post? predicate/c]
          [make-post (-> hash? string? string? post?)]
          [post-metadata (-> post? hash?)]
          [post-content (-> post? string?)]
          [post-path (-> post? string?)]))

(struct post (metadata content path)
  #:transparent)

(define (parse-file-with-frontmatter text)
  (define lines (string-split text "\n"))

  (cond
    [(and (not (empty? lines))
          (string=? (string-trim (first lines)) "---"))
     (define-values (fm-lines rest-lines)
       (split-at-delimiter (rest lines) "---"))

     (define yaml-text (string-join fm-lines "\n"))
     (define metadata (yaml-string->hash yaml-text))
     (define content (string-join rest-lines "\n"))
     (values metadata content)]
    [else
     (values (hash) text)]))

(define (split-at-delimiter lines delimiter)
  (define idx
    (for/or ([line (in-list lines)]
             [i (in-naturals)])
      (and (string=? (string-trim line) delimiter) i)))

  (if idx
      (values (take lines idx) (drop lines (add1 idx)))
      (values '() lines)))

(define (yaml-string->hash yaml-text)
  (if (string=? (string-trim yaml-text) "")
      (hash)
      (let ([parsed (string->yaml yaml-text)])
        (cond
          [(hash? parsed)
           (for/hash ([(k v) (in-hash parsed)])
             (values (if (string? k) (string->symbol k) k)
                     (yaml-value->racket v)))]
          [else (hash)]))))

(define (yaml-value->racket v)
  (cond
    [(hash? v) (for/hash ([(k val) (in-hash v)])
                 (values (if (string? k) (string->symbol k) k)
                         (yaml-value->racket val)))]
    [(list? v) (map yaml-value->racket v)]
    [else v]))
