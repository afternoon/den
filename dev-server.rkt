#lang racket/base

;; Development Server Module - Live Reload Dev Server

(require racket/contract
         racket/file
         racket/path
         racket/string
         racket/match
         racket/port
         web-server/servlet-env
         web-server/http
         web-server/http/response-structs
         file-watchers
         json
         "generator.rkt"
         "config.rkt")

(provide (contract-out
          [start-dev-server (->* (path-string?)
                                 (#:port exact-nonnegative-integer?
                                  #:host string?)
                                 void?)]))

(define regeneration-time (box (current-seconds)))

(define (start-dev-server config-path
                          #:port [port 8000]
                          #:host [host "127.0.0.1"])

  (printf "~n")
  (printf "╔════════════════════════════════════════╗~n")
  (printf "║  Racket Static Site Generator - Dev   ║~n")
  (printf "╚════════════════════════════════════════╝~n")
  (printf "~n")

  (printf "→ Generating site...~n")
  (generate-site config-path)
  (printf "✓ Initial generation complete~n~n")

  (define config (read-config config-path))
  (define output-dir (simplify-path (config-output-dir config)))
  (define content-dir (simplify-path (config-content-dir config)))

  (start-file-watcher content-dir config-path)
  (start-file-watcher config-path config-path)

  (printf "→ Starting web server...~n")
  (printf "  • URL: http://~a:~a~n" host port)
  (printf "  • Serving: ~a~n" output-dir)
  (printf "~n")
  (printf "✓ Development server ready!~n")
  (printf "  Press Ctrl+C to stop~n~n")

  (serve/servlet
   (λ (req) (handle-request req output-dir))
   #:launch-browser? #f
   #:port port
   #:listen-ip host
   #:servlet-path "/__dev__"
   #:servlet-regexp #rx"^/__dev__/"
   #:extra-files-paths (list output-dir)
   #:command-line? #f
   #:log-file #f
   #:file-not-found-responder
   (λ (req)
     (response/full
      404
      #"Not Found"
      (current-seconds)
      #"text/html; charset=utf-8"
      '()
      (list #"<html><body><h1>404 - Not Found</h1></body></html>")))))

(define (start-file-watcher watch-path config-path)
  (thread
   (λ ()
     (printf "→ Watching: ~a~n" watch-path)
     (robust-watch watch-path)

     (define last-regen 0)
     (define cooldown 1)

     (let loop ()
       (define msg (try-file-watcher-msg))
       (when msg
         (match msg
           [(list 'robust event-type path)
            (define now (current-seconds))
            (when (and (> (- now last-regen) cooldown)
                       (not (regexp-match? #rx"~$|#" path)))
              (set! last-regen now)
              (printf "~n  • ~a: ~a~n" event-type path)
              (printf "→ Regenerating site...~n")
              (with-handlers ([exn:fail?
                              (λ (e)
                                (printf "✗ Error: ~a~n~n" (exn-message e)))])
                (generate-site config-path)
                (set-box! regeneration-time (current-seconds))
                (printf "✓ Regeneration complete~n~n")))]
           [_ (void)]))
       (sleep 0.1)
       (loop)))))

(define (handle-request req output-dir)
  (define uri (request-uri req))
  (define path-str (url->string uri))

  (cond
    [(string-suffix? path-str "/__dev__/check")
     (response/json (hasheq 'timestamp (unbox regeneration-time)))]

    [else
     (define request-path (url-path uri))
     (define file-path
       (if (or (null? request-path) (equal? request-path ""))
           (build-path output-dir "index.html")
           (apply build-path output-dir
                  (map path/param-path request-path))))

     (cond
       [(not (file-exists? file-path))
        (response/full
         404
         #"Not Found"
         (current-seconds)
         #"text/html; charset=utf-8"
         '()
         (list #"<html><body><h1>404 - Not Found</h1></body></html>"))]

       [(member (path-get-extension file-path) '(#".html" #".htm"))
        (define content (file->string file-path))
        (define injected (inject-live-reload content))
        (response/full
         200
         #"OK"
         (current-seconds)
         #"text/html; charset=utf-8"
         '()
         (list (string->bytes/utf-8 injected)))]

       [else
        (response/full
         200
         #"OK"
         (current-seconds)
         (path->mime-type file-path)
         '()
         (list (file->bytes file-path)))])]))

(define (inject-live-reload html-content)
  (define script
    "<script>
(function() {
  let lastCheck = Date.now();
  function check() {
    fetch('/__dev__/check')
      .then(r => r.json())
      .then(d => {
        if (d.timestamp * 1000 > lastCheck) {
          console.log('[Live Reload] Changes detected, reloading...');
          location.reload();
        }
        lastCheck = Date.now();
      })
      .catch(() => {});
  }
  setInterval(check, 2000);
  console.log('[Live Reload] Enabled - checking every 2 seconds');
})();
</script>")

  (regexp-replace #rx"</body>" html-content
                  (string-append script "</body>")))

(define (response/json data)
  (response/full
   200
   #"OK"
   (current-seconds)
   #"application/json; charset=utf-8"
   '()
   (list (string->bytes/utf-8 (jsexpr->string data)))))

(define (path->mime-type path)
  (define ext (path-get-extension path))
  (cond
    [(member ext '(#".html" #".htm")) #"text/html; charset=utf-8"]
    [(equal? ext #".css") #"text/css; charset=utf-8"]
    [(equal? ext #".js") #"application/javascript; charset=utf-8"]
    [(equal? ext #".json") #"application/json"]
    [(equal? ext #".png") #"image/png"]
    [(member ext '(#".jpg" #".jpeg")) #"image/jpeg"]
    [(equal? ext #".gif") #"image/gif"]
    [(equal? ext #".svg") #"image/svg+xml"]
    [(equal? ext #".ico") #"image/x-icon"]
    [(equal? ext #".woff") #"font/woff"]
    [(equal? ext #".woff2") #"font/woff2"]
    [(equal? ext #".ttf") #"font/ttf"]
    [(equal? ext #".xml") #"application/xml"]
    [(equal? ext #".pdf") #"application/pdf"]
    [else #"application/octet-stream"]))
