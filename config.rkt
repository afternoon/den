#lang racket/base

;; Configuration Module - Site Configuration Management

(require racket/contract
         racket/file
         racket/path
         racket/string)

(provide (contract-out
          [site-config? predicate/c]
          [read-config (-> path-string? site-config?)]
          [config-site-title (-> site-config? string?)]
          [config-site-url (-> site-config? string?)]
          [config-content-dir (-> site-config? path-string?)]
          [config-output-dir (-> site-config? path-string?)]
          [config-template-fn (-> site-config? procedure?)]))

(struct site-config (site-title site-url content-dir output-dir template-fn)
  #:transparent)

(define (read-config config-path)
  (unless (file-exists? config-path)
    (error 'read-config "Config file not found: ~a" config-path))

  (define config-ns (make-base-namespace))
  (parameterize ([current-namespace config-ns])
    (void (eval '(require racket/base)))
    (load config-path))

  (define (get-config-value sym default)
    (namespace-variable-value sym #t (λ () default) config-ns))

  (site-config
   (get-config-value 'site-title "My Site")
   (get-config-value 'site-url "http://localhost")
   (get-config-value 'content-dir "content")
   (get-config-value 'output-dir "public")
   (get-config-value 'page-template (λ (config content) '(html (body ,content))))))
